import Foundation
import SecurityPrivate

/// What is behind a SecCertificateRef.
final class CertificateReference: SecurityObject {
    override class var type: CFTypeID { ObjectType.certificate }
    let certificate: Certificate
    init(_ certificate: Certificate) { self.certificate = certificate }

    override func isEqual(_ object: Any?) -> Bool { (object as? CertificateReference)?.certificate.der == certificate.der }
    override var hash: Int { certificate.der.hashValue }
    override var description: String {
        "<cert(\(Unmanaged.passUnretained(self).toOpaque())) s: \(certificate.summary ?? "") i: \(certificate.issuer.texts("2.5.4.3").last ?? "")>"
    }

    /// The structure for the older functions that give out the bytes without a copy.
    private(set) lazy var oldData: UnsafeMutablePointer<OldData> = {
        let result = UnsafeMutablePointer<OldData>.allocate(capacity: 1)
        result.initialize(to: OldData(length: certificate.der.count, bytes: allocated(certificate.der)))
        hasOldData = true
        return result
    }()
    private var hasOldData = false
    deinit {
        guard hasOldData else { return }
        free(oldData.pointee.bytes)
        oldData.deallocate()
    }
}

private func certificate(_ object: AnyObject?) throws -> Certificate {
    guard let certificate = (object as? CertificateReference)?.certificate else { throw Failure(errSecParam) }
    return certificate
}

@_cdecl("SecCertificateCreateWithData") public func createCertificate(_ allocator: AnyObject?, _ data: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((data as? Data).flatMap { Certificate(der: $0) }.map(CertificateReference.init))
}

@_cdecl("SecCertificateCreateFromData")
public func createOldCertificate(_ data: UnsafeRawPointer?, _ type: UInt32, _ encoding: UInt32, _ result: Output) -> OSStatus {
    status {
        guard let data = OldData.read(data), let certificate = Certificate(der: data) else { throw Failure(-25257) }
        result.give(CertificateReference(certificate))
    }
}

@_cdecl("SecCertificateCopyData") public func copyCertificateData(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((try? certificate(object))?.der as NSData?)
}

@_cdecl("SecCertificateGetData") public func certificateData(_ object: AnyObject?, _ data: UnsafeMutableRawPointer?) -> OSStatus {
    guard let certificate = object as? CertificateReference, let data else { return errSecParam }
    data.storeBytes(of: certificate.oldData.pointee, as: OldData.self)
    return errSecSuccess
}

@_cdecl("SecCertificateCopySubjectSummary") public func copySummary(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((try? certificate(object))?.summary as NSString?)
}

@_cdecl("SecCertificateCopyShortDescription")
public func copyShortDescription(_ allocator: AnyObject?, _ object: AnyObject?, _ error: Output) -> Unmanaged<AnyObject>? { copySummary(object) }
@_cdecl("SecCertificateCopyLongDescription")
public func copyLongDescription(_ allocator: AnyObject?, _ object: AnyObject?, _ error: Output) -> Unmanaged<AnyObject>? { copySummary(object) }

@_cdecl("SecCertificateCopyCommonName") public func copyCommonName(_ object: AnyObject?, _ result: Output) -> OSStatus {
    status {
        // QUIRK: a certificate without one gives this error, not success with nothing, on macOS 27.0; Tests/main.m, "certificates".
        guard let name = try certificate(object).commonName else { throw Failure(-26276) }
        result.give(name as NSString)
    }
}

@_cdecl("SecCertificateCopyEmailAddresses") public func copyEmailAddresses(_ object: AnyObject?, _ result: Output) -> OSStatus {
    status { result.give(try certificate(object).emails as NSArray) }
}

@_cdecl("SecCertificateCopyKey") public func copyCertificateKey(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((try? certificate(object))?.key.map(Key.init))
}

private func givePublicKey(_ object: AnyObject?, _ result: Output) -> OSStatus {
    status {
        guard let key = try certificate(object).key else { throw Failure(errSecUnsupportedKeyFormat) }
        result.give(Key(key))
    }
}
private let errSecUnsupportedKeyFormat: OSStatus = -67734

// The next two have other names than on iOS, where functions with the same ones were others. x86_64 has the names that they had before.
#if os(macOS)
#if arch(x86_64)
@_cdecl("SecCertificateCopyPublicKey") public func copyOldPublicKey(_ object: AnyObject?, _ result: Output) -> OSStatus { givePublicKey(object, result) }
@_cdecl("SecCertificateCopySerialNumber") public func copyOldSerialNumber(_ object: AnyObject?, _ error: Output) -> Unmanaged<AnyObject>? {
    copySerialNumber(object, error)
}
#else
@_cdecl("SecCertificateCopyPublicKey$LEGACYMAC") public func copyOldPublicKey(_ object: AnyObject?, _ result: Output) -> OSStatus { givePublicKey(object, result) }
@_cdecl("SecCertificateCopySerialNumber$LEGACYMAC") public func copyOldSerialNumber(_ object: AnyObject?, _ error: Output) -> Unmanaged<AnyObject>? {
    copySerialNumber(object, error)
}
#endif
#endif

@_cdecl("SecCertificateCopySerialNumberData") public func copySerialNumber(_ object: AnyObject?, _ error: Output) -> Unmanaged<AnyObject>? {
    part(of: object, error) { $0.serial as NSData }
}
@_cdecl("SecCertificateCopyNormalizedIssuerSequence") public func copyIssuerSequence(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((try? certificate(object))?.issuer.der as NSData?)
}
@_cdecl("SecCertificateCopyNormalizedSubjectSequence") public func copySubjectSequence(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((try? certificate(object))?.subject.der as NSData?)
}
@_cdecl("SecCertificateCopyNormalizedIssuerContent") public func copyIssuerContent(_ object: AnyObject?, _ error: Output) -> Unmanaged<AnyObject>? {
    part(of: object, error) { $0.issuer.der as NSData }
}
@_cdecl("SecCertificateCopyNormalizedSubjectContent") public func copySubjectContent(_ object: AnyObject?, _ error: Output) -> Unmanaged<AnyObject>? {
    part(of: object, error) { $0.subject.der as NSData }
}
@_cdecl("SecCertificateCopyNotValidBeforeDate") public func copyFirstDate(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((try? certificate(object)).map { NSDate(timeIntervalSinceReferenceDate: $0.notBefore) })
}
@_cdecl("SecCertificateCopyNotValidAfterDate") public func copyLastDate(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((try? certificate(object)).map { NSDate(timeIntervalSinceReferenceDate: $0.notAfter) })
}

/// Something of a certificate, or an error.
private func part(of certificateObject: AnyObject?, _ error: Output, _ body: (Certificate) -> AnyObject?) -> Unmanaged<AnyObject>? {
    object(error) { body(try certificate(certificateObject)) }
}

// MARK: Fields

/// The keys and types in the description of a field. Only macOS has constants for them.
private func dictionary(_ field: CertificateField) -> NSDictionary {
    func content(_ value: CertificateProperty) -> (type: String, value: Any) {
        switch value {
        case .string(let text): ("string", text)
        case .data(let data): ("data", data)
        case .number(let number): ("number", number)
        case .date(let time): ("date", Date(timeIntervalSinceReferenceDate: time))
        case .array(let values): ("array", values.map { content($0).value })
        case .section(let fields): ("section", fields.map(dictionary))
        }
    }
    let (type, value) = content(field.value)
    return ["type": type, "label": field.label, "value": value]
}

/// The fields of a certificate by their object identifiers, all of them or those that are asked for.
@_cdecl("SecCertificateCopyValues") public func copyValues(_ object: AnyObject?, _ keys: AnyObject?, _ error: Output) -> Unmanaged<AnyObject>? {
    let keys = keys as? [String]
    return part(of: object, error) { certificate in
        let result = NSMutableDictionary()
        for (identifier, field) in certificate.fields where keys?.contains(identifier) ?? true { result[identifier] = dictionary(field) }
        return result
    }
}
