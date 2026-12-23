#if os(macOS)
import Foundation
import SecurityPrivate

private let errUnknownFormat: OSStatus = -25257, errNoSigningTime: OSStatus = -67894

/// What is behind a CMSDecoderRef: reads a signed message.
final class Decoder: SecurityObject {
    override class var type: CFTypeID { ObjectType.decoder }
    var received = Data()
    var isFinal = false
    var message: SignedMessage?
    var detached: Data?

    /// What the signatures are of, if it is here.
    var content: Data? { message?.content ?? detached }

    func finalized() throws -> Decoder {
        guard isFinal else { throw Failure(errSecParam) }
        return self
    }
}

private func decoder(_ object: AnyObject?) throws -> Decoder {
    guard let decoder = object as? Decoder else { throw Failure(errSecParam) }
    return decoder
}

@_cdecl("CMSDecoderCreate") public func createDecoder(_ result: Output) -> OSStatus {
    result.give(Decoder())
    return errSecSuccess
}

@_cdecl("CMSDecoderUpdateMessage") public func updateMessage(_ object: AnyObject?, _ data: UnsafeRawPointer?, _ count: Int) -> OSStatus {
    status {
        let decoder = try decoder(object)
        guard !decoder.isFinal else { throw Failure(errSecParam) }
        decoder.received += copy(data, count)
        // A message is a sequence, as everybody can see from the first byte. The rest is known when all is there.
        guard decoder.received.first ?? 0x30 == 0x30 else { throw Failure(errUnknownFormat) }
    }
}

@_cdecl("CMSDecoderFinalizeMessage") public func finalizeMessage(_ object: AnyObject?) -> OSStatus {
    status {
        let decoder = try decoder(object)
        guard !decoder.isFinal, !decoder.received.isEmpty else { throw Failure(errSecParam) }
        guard let message = SignedMessage(decoder.received) else { throw Failure(errUnknownFormat) }
        (decoder.message, decoder.isFinal) = (message, true)
    }
}

@_cdecl("CMSDecoderSetDetachedContent") public func setDetachedContent(_ object: AnyObject?, _ content: AnyObject?) -> OSStatus {
    status { try decoder(object).detached = content as? Data }
}

@_cdecl("CMSDecoderCopyDetachedContent") public func copyDetachedContent(_ object: AnyObject?, _ result: Output) -> OSStatus {
    status { result.give(try decoder(object).detached as NSData?) }
}

@_cdecl("CMSDecoderGetNumSigners") public func signerCount(_ object: AnyObject?, _ count: UnsafeMutablePointer<Int>?) -> OSStatus {
    status {
        let message = try decoder(object).finalized().message
        count?.pointee = message?.signers.count ?? 0
    }
}

@_cdecl("CMSDecoderIsContentEncrypted") public func isContentEncrypted(_ object: AnyObject?, _ isEncrypted: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus {
    status {
        _ = try decoder(object).finalized()
        // Messages that are would not have been read.
        isEncrypted?.pointee = false
    }
}

@_cdecl("CMSDecoderCopyContent") public func copyContent(_ object: AnyObject?, _ result: Output) -> OSStatus {
    status { result.give(try decoder(object).finalized().message?.content as NSData?) }
}

@_cdecl("CMSDecoderCopyEncapsulatedContentType") public func copyContentType(_ object: AnyObject?, _ result: Output) -> OSStatus {
    status { result.give(try decoder(object).finalized().message?.contentType as NSData?) }
}

@_cdecl("CMSDecoderCopyAllCerts") public func copyMessageCertificates(_ object: AnyObject?, _ result: Output) -> OSStatus {
    status {
        let certificates = try decoder(object).finalized().message?.certificates ?? []
        result.give(certificates.isEmpty ? nil : certificates.map(CertificateReference.init) as NSArray)
    }
}

private func signer(_ object: AnyObject?, _ index: Int) throws -> (SignedMessage, SignedMessage.Signer) {
    guard let message = try decoder(object).finalized().message, message.signers.indices.contains(index) else { throw Failure(errSecParam) }
    return (message, message.signers[index])
}

/// Whether a signature is right, and whether its certificate is trusted.
@_cdecl("CMSDecoderCopySignerStatus")
public func copySignerStatus(_ object: AnyObject?, _ index: Int, _ policies: AnyObject?, _ evaluates: DarwinBoolean,
                             _ signerStatus: UnsafeMutablePointer<UInt32>?, _ trustResult: Output, _ code: UnsafeMutablePointer<OSStatus>?) -> OSStatus {
    status {
        let decoder = try decoder(object).finalized()
        trustResult.give(nil)
        code?.pointee = 0
        func give(_ status: CMSSignerStatus) { signerStatus?.pointee = status.rawValue }
        guard let message = decoder.message, !message.signers.isEmpty else { return give(.unsigned) }
        // QUIRK: an index that is too high is a status, not an error, on macOS 27.0; Tests/main.m, "messages".
        guard message.signers.indices.contains(index) else { return give(.invalidIndex) }
        guard let content = decoder.content else { return give(.needsDetachedContent) }
        let signer = message.signers[index]
        guard let certificate = message.certificate(of: signer) else { return give(.invalidCert) }
        guard message.isValid(signer, of: content, by: certificate) else { return give(.invalidSignature) }
        let all = [certificate] + message.certificates.filter { $0 !== certificate }
        let given = (policies as? [Policy]) ?? (policies as? Policy).map { [$0] }
        guard let given, !given.isEmpty else { throw Failure(errSecParam) }
        let evaluation = Trust(all.map(CertificateReference.init), given)
        trustResult.give(evaluation)
        guard evaluates.boolValue, let problem = evaluation.result.outcome.gravest?.problem else { return give(.valid) }
        code?.pointee = problem.legacyStatus
        give(.invalidCert)
    }
}

@_cdecl("CMSDecoderCopySignerCert") public func copySignerCertificate(_ object: AnyObject?, _ index: Int, _ result: Output) -> OSStatus {
    status {
        let (message, signer) = try signer(object, index)
        guard let certificate = message.certificate(of: signer) else { throw Failure(errSecItemNotFound) }
        result.give(CertificateReference(certificate))
    }
}

@_cdecl("CMSDecoderCopySignerEmailAddress") public func copySignerAddress(_ object: AnyObject?, _ index: Int, _ result: Output) -> OSStatus {
    status {
        let (message, signer) = try signer(object, index)
        guard let address = message.certificate(of: signer)?.emails.first else { throw Failure(errSecItemNotFound) }
        result.give(address as NSString)
    }
}

@_cdecl("CMSDecoderCopySignerSigningTime") public func copySigningTime(_ object: AnyObject?, _ index: Int, _ time: UnsafeMutablePointer<CFAbsoluteTime>?) -> OSStatus {
    status {
        guard let found = try signer(object, index).1.time else { throw Failure(errNoSigningTime) }
        time?.pointee = found
    }
}
#endif
