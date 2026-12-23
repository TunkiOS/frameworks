#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif

/// A name of X.500: attributes with their types' object identifiers (RFC 5280, 4.1.2.4).
public struct DistinguishedName: Sendable {
    public struct Attribute: Sendable {
        public var type: String
        /// The value's text, or nil if it isn't of a string type.
        public var text: String?
        public var raw: Data
    }

    /// The DER of the name.
    public let der: Data
    public let attributes: [Attribute]
    /// The relative names in a form that is the same for all spellings that match (RFC 5280, 7.1).
    let comparable: [[String]]

    init?(_ element: DERElement) {
        guard let sets = element.elements(DERElement.sequence) else { return nil }
        var attributes: [Attribute] = [], comparable: [[String]] = []
        for set in sets {
            guard let members = set.elements(DERElement.set), !members.isEmpty else { return nil }
            var names: [String] = []
            for member in members {
                guard let parts = member.elements(DERElement.sequence), parts.count == 2, let type = parts[0].identifier else { return nil }
                let text = parts[1].text
                attributes.append(Attribute(type: type, text: text, raw: parts[1].raw))
                let folded = text?.split(whereSeparator: \.isWhitespace).joined(separator: " ").lowercased()
                names.append(type + "=" + (folded ?? parts[1].raw.base64EncodedString()))
            }
            comparable.append(names.sorted())
        }
        (der, self.attributes, self.comparable) = (element.raw, attributes, comparable)
    }

    public func texts(_ type: String) -> [String] { attributes.filter { $0.type == type }.compactMap(\.text) }

    func matches(_ other: DistinguishedName) -> Bool { comparable == other.comparable }
}

/// One of the names that a certificate has besides its subject (RFC 5280, 4.2.1.6).
public enum GeneralName: Sendable {
    case email(String)
    case dns(String)
    case directory(DistinguishedName)
    case uri(String)
    case ip(Data)
    case other(UInt8)

    init?(_ element: DERElement) {
        switch element.tag {
        case 0x81, 0x82, 0x86:
            guard element.content.allSatisfy({ $0 < 0x80 && $0 != 0 }) else { return nil }
            let text = String(decoding: element.content, as: UTF8.self)
            self = element.tag == 0x81 ? .email(text) : element.tag == 0x82 ? .dns(text) : .uri(text)
        case 0xa4:
            guard let inner = DERElement(element.content), let name = DistinguishedName(inner) else { return nil }
            self = .directory(name)
        case 0x87: self = .ip(Data(element.content))
        default: self = .other(element.tag)
        }
    }
}

/// How a certificate was signed.
struct SignatureAlgorithm: Equatable, Sendable {
    enum Scheme: Sendable { case pkcs1, pss, ecdsa }
    var scheme: Scheme
    var hash: HashKind

    init?(_ element: DERElement) {
        guard let parts = element.elements(DERElement.sequence), let identifier = parts.first?.identifier else { return nil }
        switch identifier {
        case "1.2.840.113549.1.1.5": (scheme, hash) = (.pkcs1, .sha1)
        case "1.2.840.113549.1.1.14": (scheme, hash) = (.pkcs1, .sha224)
        case "1.2.840.113549.1.1.11": (scheme, hash) = (.pkcs1, .sha256)
        case "1.2.840.113549.1.1.12": (scheme, hash) = (.pkcs1, .sha384)
        case "1.2.840.113549.1.1.13": (scheme, hash) = (.pkcs1, .sha512)
        case "1.2.840.10045.4.1": (scheme, hash) = (.ecdsa, .sha1)
        case "1.2.840.10045.4.3.1": (scheme, hash) = (.ecdsa, .sha224)
        case "1.2.840.10045.4.3.2": (scheme, hash) = (.ecdsa, .sha256)
        case "1.2.840.10045.4.3.3": (scheme, hash) = (.ecdsa, .sha384)
        case "1.2.840.10045.4.3.4": (scheme, hash) = (.ecdsa, .sha512)
        case "1.2.840.113549.1.1.10":
            // RFC 4055, 3.1. The hash is SHA-1 if none is named. Only a mask with the same hash and a salt as long are known here.
            guard parts.count == 2, let options = parts[1].elements(DERElement.sequence) else { return nil }
            func named(_ element: DERElement?) -> HashKind? {
                guard let element else { return .sha1 }
                let identifier = element.elements(DERElement.sequence)?.first?.identifier
                return HashKind.allCases.first { $0.identifier == identifier }
            }
            func option(_ tag: UInt8) -> DERElement? { options.first { $0.tag == tag }.flatMap { DERElement($0.content) } }
            guard let hash = named(option(0xa0)) else { return nil }
            let mask = option(0xa1)?.elements(DERElement.sequence)
            guard named(mask.flatMap { $0.count == 2 ? $0[1] : nil }) == hash, (option(0xa2)?.number ?? 20) == hash.length else { return nil }
            (scheme, self.hash) = (.pss, hash)
        default: return nil
        }
    }

    func verifies(_ signature: Data, of message: Data, by key: KeyMaterial) -> Bool {
        let scheme: KeyAlgorithm.Signature = switch self.scheme {
        case .pkcs1: .pkcs1
        case .pss: .pss
        case .ecdsa: .x962
        }
        return key.verify(message, signature: signature, .sign(scheme, hash, hashesMessage: true))
    }
}

/// A certificate of X.509 (RFC 5280).
public final class Certificate: Sendable {
    public struct Extension: Sendable {
        public let identifier: String
        public let isCritical: Bool
        /// The DER of what the extension says.
        public let value: Data
    }

    static let commonName = "2.5.4.3", emailAddress = "1.2.840.113549.1.9.1"
    static let subjectKeyIdentifier = "2.5.29.14", keyUsageIdentifier = "2.5.29.15", alternativeName = "2.5.29.17"
    static let basicConstraints = "2.5.29.19", nameConstraints = "2.5.29.30", authorityKeyIdentifier = "2.5.29.35", extendedKeyUsage = "2.5.29.37"

    public let der: Data
    /// What is signed.
    let signedPart: Data
    /// 1, 2 or 3.
    public let version: Int
    /// The bytes of the number as they are in the certificate.
    public let serial: Data
    public let issuer: DistinguishedName
    public let subject: DistinguishedName
    /// Both in seconds since the start of 2001.
    public let notBefore: Double
    public let notAfter: Double
    let keyInfo: DERElement
    public let key: KeyMaterial?
    public let extensions: [Extension]
    let algorithm: DERElement
    let signatureAlgorithm: SignatureAlgorithm?
    public let signature: Data

    // What the extensions that are known here say.
    public let alternativeNames: [GeneralName]
    /// Whether it is an authority, or nil if it doesn't say.
    let isAuthority: Bool?
    /// How many authorities can be between this and the last certificate.
    let pathLength: Int?
    /// Bit n is the one with number n, or nil if all are allowed.
    let keyUsage: UInt32?
    /// Object identifiers, or nil if all are allowed.
    let extendedUsages: [String]?
    let keyIdentifier: Data?
    let issuerKeyIdentifier: Data?
    let constraints: NameConstraints?
    /// Whether an extension that must be understood isn't.
    let hasUnknownCriticalExtension: Bool

    /// Reads a certificate. Bytes after it are left out.
    public init?(der data: Data) {
        guard let whole = DERElement(prefixOf: Data(data)), let parts = whole.elements(DERElement.sequence), parts.count == 3,
              var fields = parts[0].elements(DERElement.sequence), let signature = parts[2].bits else { return nil }
        var version = 1
        if fields.first?.tag == 0xa0 {
            guard let number = DERElement(fields.removeFirst().content)?.number, (0...2).contains(number) else { return nil }
            version = number + 1
        }
        // The algorithm is there twice, and both have to be the same (4.1.1.2).
        guard fields.count >= 6, fields[0].tag == DERElement.integer, !fields[0].content.isEmpty, fields[1].raw == parts[1].raw,
              let issuer = DistinguishedName(fields[2]), let subject = DistinguishedName(fields[4]),
              let validity = fields[3].elements(DERElement.sequence), validity.count == 2, let start = validity[0].time, let end = validity[1].time,
              let info = PublicKeyInfo(fields[5].raw) else { return nil }
        var extensions: [Extension] = []
        for field in fields[6...] where field.tag == 0xa3 {
            guard version == 3, let list = DERElement(field.content)?.elements(DERElement.sequence) else { return nil }
            for item in list {
                guard let parts = item.elements(DERElement.sequence), (2...3).contains(parts.count), let identifier = parts[0].identifier,
                      let value = parts.last, value.tag == DERElement.octetString, let isCritical = parts.count == 3 ? parts[1].truth : false,
                      !extensions.contains(where: { $0.identifier == identifier }) else { return nil }
                extensions.append(Extension(identifier: identifier, isCritical: isCritical, value: value.content))
            }
        }

        var names: [GeneralName] = [], isAuthority: Bool?, pathLength: Int?, keyUsage: UInt32?, usages: [String]?, constraints: NameConstraints?
        var identifier: Data?, issuerIdentifier: Data?, isUnknown = false
        for item in extensions {
            guard let element = DERElement(item.value) else {
                if item.isCritical { return nil }
                continue
            }
            switch item.identifier {
            case Self.alternativeName:
                guard let list = element.elements(DERElement.sequence) else { return nil }
                for name in list {
                    guard let name = GeneralName(name) else { return nil }
                    names.append(name)
                }
            case Self.basicConstraints:
                guard let list = element.elements(DERElement.sequence) else { return nil }
                isAuthority = list.first?.truth ?? false
                if let last = list.last, last.tag == DERElement.integer {
                    guard let number = last.number, number >= 0 else { return nil }
                    pathLength = number
                }
            case Self.keyUsageIdentifier:
                guard element.tag == DERElement.bitString, element.content.count >= 1 else { return nil }
                var bits: UInt32 = 0
                for (index, byte) in element.content.dropFirst().prefix(2).enumerated() {
                    for bit in 0..<8 where byte & (0x80 >> bit) != 0 { bits |= 1 << (index * 8 + bit) }
                }
                keyUsage = bits
            case Self.extendedKeyUsage:
                guard let list = element.elements(DERElement.sequence) else { return nil }
                usages = list.compactMap(\.identifier)
            case Self.nameConstraints:
                guard let read = NameConstraints(element) else { return nil }
                constraints = read
            case Self.subjectKeyIdentifier: identifier = element.tag == DERElement.octetString ? element.content : nil
            case Self.authorityKeyIdentifier: issuerIdentifier = element.elements(DERElement.sequence)?.first { $0.tag == 0x80 }?.content
            // Policies are only restricted by extensions that aren't known here.
            case "2.5.29.32": break
            default: if item.isCritical { isUnknown = true }
            }
        }

        (der, signedPart, self.version, serial) = (whole.raw, parts[0].raw, version, fields[0].content)
        (self.issuer, self.subject, notBefore, notAfter) = (issuer, subject, start, end)
        (keyInfo, key, self.extensions) = (fields[5], KeyMaterial(info), extensions)
        (algorithm, signatureAlgorithm, self.signature) = (parts[1], SignatureAlgorithm(parts[1]), signature)
        (alternativeNames, self.isAuthority, self.pathLength, self.keyUsage) = (names, isAuthority, pathLength, keyUsage)
        (extendedUsages, self.constraints, keyIdentifier, issuerKeyIdentifier) = (usages, constraints, identifier, issuerIdentifier)
        hasUnknownCriticalExtension = isUnknown
    }

    public var isSelfIssued: Bool { issuer.matches(subject) }

    func isSigned(by other: Certificate) -> Bool {
        guard let signatureAlgorithm, let key = other.key else { return false }
        return signatureAlgorithm.verifies(signature, of: signedPart, by: key)
    }

    public var commonName: String? { subject.texts(Self.commonName).last }

    /// The addresses among the other names, and then those in the subject.
    public var emails: [String] {
        var result: [String] = []
        for case .email(let address) in alternativeNames { result.append(address) }
        return result + subject.texts(Self.emailAddress).filter { !result.contains($0) }
    }

    /// Text that a person knows the certificate by.
    public var summary: String? {
        commonName ?? emails.first ?? subject.texts("2.5.4.11").last ?? subject.texts("2.5.4.10").last
    }
}

/// The names that the certificates below an authority can have (RFC 5280, 4.2.1.10).
struct NameConstraints: Sendable {
    var permitted: [GeneralName] = []
    var excluded: [GeneralName] = []

    init?(_ element: DERElement) {
        guard let lists = element.elements(DERElement.sequence) else { return nil }
        for list in lists {
            guard let trees = list.elements else { return nil }
            for tree in trees {
                // The distances have to be the defaults, so there is only the name.
                guard let parts = tree.elements(DERElement.sequence), parts.count == 1, let name = GeneralName(parts[0]) else { return nil }
                switch list.tag {
                case 0xa0: permitted.append(name)
                case 0xa1: excluded.append(name)
                default: return nil
                }
            }
        }
    }

    /// Whether all names of a certificate are allowed.
    func allow(_ certificate: Certificate) -> Bool {
        var names = certificate.alternativeNames
        if !certificate.subject.attributes.isEmpty { names.append(.directory(certificate.subject)) }
        // An address in the subject counts if there is none in the extension.
        if !names.contains(where: { if case .email = $0 { true } else { false } }) {
            names += certificate.subject.texts(Certificate.emailAddress).map(GeneralName.email)
        }
        return names.allSatisfy { name in
            if excluded.contains(where: { Self.isSameKind($0, name) && Self.contains($0, name) != false }) { return false }
            let candidates = permitted.filter { Self.isSameKind($0, name) }
            return candidates.isEmpty || candidates.contains { Self.contains($0, name) == true }
        }
    }

    private static func isSameKind(_ a: GeneralName, _ b: GeneralName) -> Bool {
        switch (a, b) {
        case (.email, .email), (.dns, .dns), (.directory, .directory), (.uri, .uri), (.ip, .ip): true
        case (.other(let a), .other(let b)): a == b
        default: false
        }
    }

    /// Whether a name is in a subtree, or nil if that can't be said.
    private static func contains(_ tree: GeneralName, _ name: GeneralName) -> Bool? {
        func isHost(_ host: some StringProtocol, in domain: String) -> Bool {
            let host = host.lowercased(), domain = domain.lowercased()
            return domain.isEmpty || host == domain || host.hasSuffix(domain.hasPrefix(".") ? domain : "." + domain)
        }
        switch (tree, name) {
        case (.dns(let tree), .dns(let name)): return isHost(name, in: tree)
        case (.email(let tree), .email(let name)):
            if tree.contains("@") { return tree.lowercased() == name.lowercased() }
            guard let host = name.split(separator: "@", omittingEmptySubsequences: false).last else { return nil }
            return tree.hasPrefix(".") ? host.lowercased().hasSuffix(tree.lowercased()) : host.lowercased() == tree.lowercased()
        case (.uri(let tree), .uri(let name)):
            guard let start = name.firstRange(of: "://") else { return nil }
            var host = name[start.upperBound...].prefix { !"/?#".contains($0) }
            if let user = host.lastIndex(of: "@") { host = host[host.index(after: user)...] }
            guard !host.hasPrefix("[") else { return nil }
            host = host.prefix { $0 != ":" }
            return tree.hasPrefix(".") ? host.lowercased().hasSuffix(tree.lowercased()) : host.lowercased() == tree.lowercased()
        case (.ip(let tree), .ip(let name)):
            // The address and then the mask.
            guard tree.count == 2 * name.count else { return false }
            return zip(name, zip(tree, tree.dropFirst(name.count))).allSatisfy { $0 & $1.1 == $1.0 & $1.1 }
        case (.directory(let tree), .directory(let name)): return name.comparable.starts(with: tree.comparable)
        default: return nil
        }
    }
}

// MARK: - The fields that programs show

/// A value among those that describe a certificate.
public indirect enum CertificateProperty: Equatable, Sendable {
    case string(String)
    case data(Data)
    case number(Double)
    /// Seconds since the start of 2001.
    case date(Double)
    case array([CertificateProperty])
    case section([CertificateField])
}

/// A value and what it is called.
public struct CertificateField: Equatable, Sendable {
    public var label: String
    public var value: CertificateProperty
}

extension Certificate {
    /// The serial number: with decimal digits if it is short, or else its bytes in hexadecimal.
    var serialText: String {
        if serial.count <= 8, let first = serial.first, first & 0x80 == 0 { return String(serial.reduce(UInt64(0)) { $0 << 8 | UInt64($1) }) }
        let digits = Array("0123456789ABCDEF")
        return serial.map { String([digits[Int($0 >> 4)], digits[Int($0 & 15)]]) }.joined(separator: " ")
    }

    /// The fields by object identifier.
    ///
    /// QUIRK: Which there are, what they are called and of which type each is, was observed with
    /// `SecCertificateCopyValues` on macOS 27.0. `certificateFields` in the tests pins it.
    public var fields: [(identifier: String, field: CertificateField)] {
        func names(_ name: DistinguishedName) -> CertificateProperty {
            .section(name.attributes.map { CertificateField(label: $0.type, value: $0.text.map { .string($0) } ?? .data($0.raw)) })
        }
        func algorithm(_ element: DERElement?) -> CertificateProperty {
            let parts = element?.elements ?? []
            var fields = [CertificateField(label: "Algorithm", value: .string(parts.first?.identifier ?? ""))]
            if parts.count > 1 {
                fields.append(parts[1].tag == DERElement.null ? CertificateField(label: "Parameters", value: .string("none"))
                                                              : CertificateField(label: "Unparsed Parameters", value: .data(parts[1].raw)))
            }
            return .section(fields)
        }
        func truth(_ value: Bool) -> CertificateProperty { .string(value ? "Yes" : "No") }

        let key = keyInfo.elements ?? [], field = "2.16.840.1.113741.2.1.1.1.", signed = "2.16.840.1.113741.2.1.3.2."
        var result: [(String, CertificateField)] = [
            (field + "2", CertificateField(label: "Version", value: .string(String(version)))),
            (field + "3", CertificateField(label: "Serial Number", value: .string(serialText))),
            (field + "5", CertificateField(label: "Issuer Name", value: names(issuer))),
            (field + "6", CertificateField(label: "Not Valid Before", value: .number(notBefore))),
            (field + "7", CertificateField(label: "Not Valid After", value: .number(notAfter))),
            (field + "8", CertificateField(label: "Subject Name", value: names(subject))),
            (field + "9", CertificateField(label: "Public Key Algorithm", value: algorithm(key.first))),
            (field + "10", CertificateField(label: "Public Key Data", value: .data(key.last?.bits ?? Data()))),
            (signed + "1", CertificateField(label: "Signature Algorithm", value: algorithm(self.algorithm))),
            (signed + "2", CertificateField(label: "Signature", value: .data(signature))),
            ("2.5.29.24", CertificateField(label: "Expires", value: .date(notAfter))),
            ("Fingerprints", CertificateField(label: "Fingerprints", value: .section([
                CertificateField(label: "SHA-256", value: .data(HashKind.sha256.hash(der))),
                CertificateField(label: "SHA-1", value: .data(HashKind.sha1.hash(der))),
            ]))),
        ]
        let commonNames = subject.texts(Self.commonName)
        if !commonNames.isEmpty { result.append((Self.commonName, CertificateField(label: "CN", value: .array(commonNames.map { .string($0) })))) }
        for item in extensions {
            let critical = CertificateField(label: "Critical", value: truth(item.isCritical))
            func section(_ fields: [CertificateField]) { result.append((item.identifier, CertificateField(label: item.identifier, value: .section([critical] + fields)))) }
            switch item.identifier {
            case Self.subjectKeyIdentifier: section([CertificateField(label: "Key Identifier", value: .data(keyIdentifier ?? Data()))])
            case Self.authorityKeyIdentifier: section(issuerKeyIdentifier.map { [CertificateField(label: "Key Identifier", value: .data($0))] } ?? [])
            case Self.basicConstraints: section([CertificateField(label: "Certificate Authority", value: truth(isAuthority ?? false))])
            case Self.keyUsageIdentifier:
                // The highest bit says that the extension is critical.
                let bits = (keyUsage ?? 0) | (item.isCritical ? 1 << 31 : 0)
                result.append((item.identifier, CertificateField(label: "Key Usage", value: .number(Double(Int32(bitPattern: bits))))))
            case Self.extendedKeyUsage:
                let usages = DERElement(item.value)?.elements ?? []
                result.append((item.identifier, CertificateField(label: "Extended Key Usage", value: .array(usages.map { .data($0.content) }))))
            case Self.alternativeName:
                section(alternativeNames.compactMap { name in
                    switch name {
                    case .dns(let text): CertificateField(label: "DNS Name", value: .string(text))
                    case .email(let text): CertificateField(label: "Email Address", value: .string(text))
                    case .uri(let text): CertificateField(label: "URI", value: .string(text))
                    case .ip(let bytes): CertificateField(label: "IP Address", value: .string(IPAddress.text(bytes)))
                    case .directory(let name): CertificateField(label: "Directory Name", value: names(name))
                    case .other: nil
                    }
                })
            default: section([CertificateField(label: "Data", value: .data(item.value))])
            }
        }
        return result
    }
}

/// Addresses of IP in bytes and text.
enum IPAddress {
    /// The bytes of an address with dots or colons, or nil if the text is none.
    static func bytes(_ text: String) -> Data? {
        func four(_ text: some StringProtocol) -> [UInt8]? {
            let parts = text.split(separator: ".", omittingEmptySubsequences: false)
            let bytes = parts.compactMap { part in part.allSatisfy { ("0"..."9").contains($0) } ? UInt8(part) : nil }
            return parts.count == 4 && bytes.count == 4 ? bytes : nil
        }
        guard text.contains(":") else { return four(text).map { Data($0) } }
        func groups(_ text: some StringProtocol) -> [UInt8]? {
            guard !text.isEmpty else { return [] }
            var result: [UInt8] = []
            let parts = text.split(separator: ":", omittingEmptySubsequences: false)
            for (index, part) in parts.enumerated() {
                if index == parts.count - 1, let last = four(part) {
                    result += last
                } else {
                    guard (1...4).contains(part.count), part.allSatisfy(\.isHexDigit), let value = UInt16(part, radix: 16) else { return nil }
                    result += [UInt8(value >> 8), UInt8(value & 0xff)]
                }
            }
            return result
        }
        guard let gap = text.firstRange(of: "::") else { return groups(text).flatMap { $0.count == 16 ? Data($0) : nil } }
        guard let head = groups(text[..<gap.lowerBound]), let tail = groups(text[gap.upperBound...]), head.count + tail.count <= 14 else { return nil }
        return Data(head + [UInt8](repeating: 0, count: 16 - head.count - tail.count) + tail)
    }

    static func text(_ bytes: Data) -> String {
        let bytes = [UInt8](bytes)
        guard bytes.count == 16 else { return bytes.map(String.init).joined(separator: ".") }
        return stride(from: 0, to: 16, by: 2).map { String(UInt16(bytes[$0]) << 8 | UInt16(bytes[$0 + 1]), radix: 16) }.joined(separator: ":")
    }
}
