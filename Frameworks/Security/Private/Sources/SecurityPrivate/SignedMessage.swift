#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif

/// Basic Encoding Rules (ITU-T X.690, 8), which leave more freedom than the distinguished ones.
enum BER {
    /// The same as distinguished rules have it: with definite lengths, and strings of bytes in one piece. Nil if it can't be read.
    static func distinguished(_ data: Data) -> Data? {
        var rest = [UInt8](data)[...]
        guard let result = element(&rest, 0), rest.isEmpty else { return nil }
        return Data(result)
    }

    private static func element(_ rest: inout ArraySlice<UInt8>, _ depth: Int) -> [UInt8]? {
        guard depth < 64, let tag = rest.popFirst(), tag & 0x1f != 0x1f, let first = rest.popFirst() else { return nil }
        let isConstructed = tag & 0x20 != 0
        var length = Int(first)
        var parts: [[UInt8]] = []
        if first == 0x80 {
            guard isConstructed else { return nil }
            while !rest.starts(with: [0, 0]) {
                guard let part = element(&rest, depth + 1) else { return nil }
                parts.append(part)
            }
            rest = rest.dropFirst(2)
        } else {
            if first > 0x80 {
                let count = length & 0x7f
                guard count <= 4, rest.count >= count else { return nil }
                length = rest.prefix(count).reduce(0) { $0 << 8 | Int($1) }
                rest = rest.dropFirst(count)
            }
            guard rest.count >= length else { return nil }
            var content = rest.prefix(length)
            rest = rest.dropFirst(length)
            guard isConstructed else { return DER.element(tag, Array(content)) }
            while !content.isEmpty {
                guard let part = element(&content, depth + 1) else { return nil }
                parts.append(part)
            }
        }
        // The pieces of a string.
        if tag == 0x20 | DERElement.octetString {
            var joined: [UInt8] = []
            for part in parts {
                guard let piece = DERElement(Data(part)), piece.tag == DERElement.octetString else { return nil }
                joined += piece.content
            }
            return DER.element(DERElement.octetString, joined)
        }
        return DER.element(tag, parts.flatMap { $0 })
    }
}

/// A signed message in the Cryptographic Message Syntax (RFC 5652, 5).
public struct SignedMessage: Sendable {
    public struct Signer: Sendable {
        enum Name: Sendable {
            case issuer(DistinguishedName, serial: Data)
            case keyIdentifier(Data)
        }

        let name: Name
        let hash: HashKind?
        /// The object identifier of the signature's algorithm.
        let algorithm: String
        let signature: Data
        /// The attributes that are signed with the content, as the set that the signature is of.
        let signedAttributes: Data?
        let contentType: Data?
        let digest: Data?
        /// When it says that it was signed, in seconds since the start of 2001.
        public let time: Double?
    }

    static let identifier = "1.2.840.113549.1.7.2"

    /// The contents of the object identifier of the content's type.
    public let contentType: Data
    /// What is signed, or nil if it is elsewhere.
    public let content: Data?
    public let certificates: [Certificate]
    public let signers: [Signer]

    public init?(_ data: Data) {
        guard let der = BER.distinguished(data), let parts = DERElement(der)?.elements(DERElement.sequence), parts.count == 2,
              parts[0].identifier == Self.identifier, parts[1].tag == 0xa0, let fields = DERElement(parts[1].content)?.elements(DERElement.sequence),
              fields.count >= 4, let inner = fields[2].elements(DERElement.sequence), let type = inner.first, type.tag == DERElement.objectIdentifier,
              let infos = fields.last?.elements(DERElement.set) else { return nil }
        contentType = type.content
        content = inner.count > 1 && inner[1].tag == 0xa0 ? DERElement(inner[1].content)?.content : nil
        certificates = fields[3...].filter { $0.tag == 0xa0 }.flatMap { $0.elements ?? [] }.compactMap { Certificate(der: $0.raw) }
        var signers: [Signer] = []
        for info in infos {
            guard let signer = Signer(info) else { return nil }
            signers.append(signer)
        }
        self.signers = signers
    }

    public func certificate(of signer: Signer) -> Certificate? {
        certificates.first {
            switch signer.name {
            case .issuer(let name, let serial): $0.serial == serial && $0.issuer.matches(name)
            case .keyIdentifier(let identifier): $0.keyIdentifier == identifier
            }
        }
    }

    /// Whether a signature is a certificate's and of the content.
    public func isValid(_ signer: Signer, of content: Data, by certificate: Certificate) -> Bool {
        guard let hash = signer.hash, let key = certificate.key else { return false }
        let scheme: KeyAlgorithm.Signature
        switch signer.algorithm {
        case "1.2.840.113549.1.1.1", "1.2.840.113549.1.1.5", "1.2.840.113549.1.1.14", "1.2.840.113549.1.1.11", "1.2.840.113549.1.1.12", "1.2.840.113549.1.1.13":
            scheme = .pkcs1
        case "1.2.840.10045.2.1", "1.2.840.10045.4.1", "1.2.840.10045.4.3.1", "1.2.840.10045.4.3.2", "1.2.840.10045.4.3.3", "1.2.840.10045.4.3.4":
            scheme = .x962
        default: return false
        }
        var signed = content
        if let attributes = signer.signedAttributes {
            // The content is only signed by its digest and type among them (5.4).
            guard signer.digest == hash.hash(content), signer.contentType == contentType else { return false }
            signed = attributes
        } else if contentType != Data([0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 1, 7, 1]) {
            // Without attributes only plain data can be signed (5.3).
            return false
        }
        return key.verify(signed, signature: signer.signature, .sign(scheme, hash, hashesMessage: true))
    }
}

extension SignedMessage.Signer {
    init?(_ info: DERElement) {
        guard var fields = info.elements(DERElement.sequence)?[...], fields.count >= 5 else { return nil }
        fields.removeFirst()
        let who = fields.removeFirst()
        if who.tag == 0x80 {
            name = .keyIdentifier(who.content)
        } else {
            guard let parts = who.elements(DERElement.sequence), parts.count == 2, let issuer = DistinguishedName(parts[0]) else { return nil }
            name = .issuer(issuer, serial: parts[1].content)
        }
        guard let digestName = fields.removeFirst().elements(DERElement.sequence)?.first?.identifier else { return nil }
        hash = HashKind.allCases.first { $0.identifier == digestName }
        var signed: Data?, type: Data?, digest: Data?, time: Double?
        if let attributes = fields.first, attributes.tag == 0xa0 {
            fields.removeFirst()
            for attribute in attributes.elements ?? [] {
                guard let parts = attribute.elements(DERElement.sequence), parts.count == 2, let values = parts[1].elements(DERElement.set), values.count == 1
                else { continue }
                switch parts[0].identifier {
                case "1.2.840.113549.1.9.3": type = values[0].content
                case "1.2.840.113549.1.9.4": digest = values[0].content
                case "1.2.840.113549.1.9.5": time = values[0].time
                default: break
                }
            }
            signed = Data([DERElement.set]) + attributes.raw.dropFirst()
        }
        guard fields.count >= 2, let algorithm = fields.removeFirst().elements(DERElement.sequence)?.first?.identifier,
              let signature = fields.first, signature.tag == DERElement.octetString else { return nil }
        (self.algorithm, self.signature, signedAttributes) = (algorithm, signature.content, signed)
        (contentType, self.digest, self.time) = (type, digest, time)
    }
}
