#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif

/// What can be wrong with a certificate in a chain, the gravest first: that is the one a failure is reported as.
///
/// QUIRK: The order was observed with `SecTrustEvaluateWithError` for certificates with two problems each, on macOS 27.0.
/// `gravestProblem` in the tests pins it.
public enum TrustProblem: Int, Comparable, Sendable, CaseIterable {
    /// The issuer's certificate isn't there.
    case noIssuer
    /// The chain ends with a certificate that isn't trusted.
    case untrustedRoot
    case weakDigest
    case weakKey
    case tooLongValidity
    case unknownCriticalExtension
    case notAuthority
    case tooLongPath
    case nameConstraints
    case keyUsage
    case extendedKeyUsage
    case hostName
    case emailAddress
    case expired
    /// A check of revocation was demanded, and can't be done.
    case revocationUnknown

    public static func < (a: TrustProblem, b: TrustProblem) -> Bool { a.rawValue < b.rawValue }

    /// The result code that programs get.
    public var status: Int32 {
        switch self {
        case .noIssuer: -25318
        case .untrustedRoot: -67843
        case .weakDigest: -67815
        case .weakKey: -67735
        case .tooLongValidity: -67901
        case .unknownCriticalExtension: -67603
        case .notAuthority: -67605
        case .tooLongPath: -67611
        case .nameConstraints: -67689
        case .keyUsage: -67608
        case .extendedKeyUsage: -67609
        case .hostName: -67602
        case .emailAddress: -67623
        case .expired: -67818
        case .revocationUnknown: -67635
        }
    }

    /// The code that the older interface has for it.
    public var legacyStatus: Int32 {
        switch self {
        case .noIssuer, .untrustedRoot: -2_147_409_622
        case .weakDigest: -2_147_415_789
        case .tooLongValidity: -2_147_409_651
        case .hostName: -2_147_408_896
        case .expired: -2_147_409_654
        case .revocationUnknown: -2_147_408_861
        default: -2_147_409_622
        }
    }

    /// What it says of the certificate, to go after its name.
    public var explanation: String {
        switch self {
        case .noIssuer: "has an issuer that isn't known"
        case .untrustedRoot: "isn't trusted"
        case .weakDigest: "is signed with a hash that is too weak"
        case .weakKey: "has a key that is too short"
        case .tooLongValidity: "is valid for too long"
        case .unknownCriticalExtension: "has a critical extension that isn't known"
        case .notAuthority: "isn't one of an authority"
        case .tooLongPath: "has too many authorities below it"
        case .nameConstraints: "has a name that its issuer can't give"
        case .keyUsage: "has a key that isn't for this use"
        case .extendedKeyUsage: "isn't for this use"
        case .hostName: "isn't for this host"
        case .emailAddress: "isn't for this address"
        case .expired: "isn't valid at this time"
        case .revocationUnknown: "may have been revoked"
        }
    }
}

/// What a certificate is to be good for.
public struct TrustPolicy: Equatable, Sendable {
    public enum Kind: Sendable { case basic, tls, email, codeSigning, timeStamping, revocation }

    /// The object identifier that programs name the policy by.
    public var identifier: String
    public var kind: Kind
    /// For TLS, whether the certificate is a server's.
    public var isServer = true
    /// The host, or the address for mail.
    public var name: String?
    /// Whether a certificate is bad if it isn't known not to be revoked.
    public var needsRevocationCheck = false

    public static let prefix = "1.2.840.113635.100.1."
    public static let basicIdentifier = prefix + "2", tlsIdentifier = prefix + "3", revocationIdentifier = prefix + "21"

    /// A policy with one of the identifiers, or nil if none is known by it.
    public init?(identifier: String, isServer: Bool = true, name: String? = nil) {
        guard identifier.hasPrefix(Self.prefix) else { return nil }
        switch identifier.dropFirst(Self.prefix.count) {
        case "2": kind = .basic
        case "3": kind = .tls
        case "3.1": (kind, self.isServer) = (.tls, true)
        case "3.2": (kind, self.isServer) = (.tls, false)
        case "8": kind = .email
        case "16": kind = .codeSigning
        case "20": kind = .timeStamping
        case "21": kind = .revocation
        // Extensible authentication and IPsec have no rules of their own here.
        case "9", "9.1", "9.2", "11", "11.1", "11.2": kind = .basic
        default: return nil
        }
        self.identifier = identifier
        if identifier == Self.tlsIdentifier { self.isServer = isServer }
        self.name = name
    }

    public static var basic: TrustPolicy { TrustPolicy(identifier: basicIdentifier)! }
    public static func tls(isServer: Bool, name: String?) -> TrustPolicy { TrustPolicy(identifier: tlsIdentifier, isServer: isServer, name: name)! }
    public static func revocation(isNeeded: Bool) -> TrustPolicy {
        var policy = TrustPolicy(identifier: revocationIdentifier)!
        policy.needsRevocationCheck = isNeeded
        return policy
    }

    /// The first moment of July 2019. Since then certificates of TLS servers have to be as Apple demands
    /// (https://support.apple.com/en-us/103769).
    private static let strictTime: Double = 583_632_000

    /// Whether some of the usages are among those a certificate allows. All are if it doesn't say.
    private static func allows(_ certificate: Certificate, _ usages: [String]) -> Bool {
        guard let allowed = certificate.extendedUsages else { return true }
        return allowed.contains { usages.contains($0) }
    }

    /// What the policy finds wrong with a certificate at a place in a chain.
    func problems(_ certificate: Certificate, at index: Int, isRoot: Bool) -> [TrustProblem] {
        var result: [TrustProblem] = []
        let purpose = "1.3.6.1.5.5.7.3.", any = "2.5.29.37.0", isLeaf = index == 0
        switch kind {
        case .basic, .revocation: break
        case .tls:
            let isStrict = isServer && certificate.notBefore >= Self.strictTime
            let usages = isServer ? [purpose + "1"] : [purpose + "2", any]
            // An authority's usages limit those of what it issues, but a root is trusted for all.
            if !isRoot || isLeaf, !Self.allows(certificate, usages + (isLeaf ? [] : [any])) || isLeaf && isStrict && certificate.extendedUsages == nil {
                result.append(.extendedKeyUsage)
            }
            if isServer {
                // Nothing depends on how a root is signed.
                if !isRoot, certificate.signatureAlgorithm?.hash == .sha1 { result.append(.weakDigest) }
                if let key = certificate.key, key.isRSA, key.bits < 2048 { result.append(.weakKey) }
                if isLeaf, isStrict, certificate.notAfter - certificate.notBefore > 825 * 86400 + 3600 { result.append(.tooLongValidity) }
            }
            if isLeaf, let name, !Self.matches(certificate, host: name) { result.append(.hostName) }
        case .email:
            if !isRoot || isLeaf, !Self.allows(certificate, [purpose + "4", any]) { result.append(.extendedKeyUsage) }
            if isLeaf, let name, !certificate.emails.contains(where: { $0.lowercased() == name.lowercased() }) { result.append(.emailAddress) }
        case .codeSigning:
            if isLeaf, certificate.extendedUsages?.contains(purpose + "3") != true { result.append(.extendedKeyUsage) }
        case .timeStamping:
            if isLeaf, certificate.extendedUsages?.contains(purpose + "8") != true { result.append(.extendedKeyUsage) }
        }
        if isLeaf, needsRevocationCheck { result.append(.revocationUnknown) }
        return result
    }

    /// Whether a certificate is for a host (RFC 9525, 6). Only the names of the extension count, not the subject's.
    static func matches(_ certificate: Certificate, host: String) -> Bool {
        if let address = IPAddress.bytes(host.hasPrefix("[") && host.hasSuffix("]") ? String(host.dropFirst().dropLast()) : host) {
            return certificate.alternativeNames.contains { if case .ip(let bytes) = $0 { bytes == address } else { false } }
        }
        func labels(_ name: String) -> [String] {
            (name.hasSuffix(".") ? name.dropLast() : name[...]).lowercased().split(separator: ".", omittingEmptySubsequences: false).map(String.init)
        }
        let wanted = labels(host)
        guard !wanted.contains("") else { return false }
        return certificate.alternativeNames.contains { name in
            guard case .dns(let text) = name else { return false }
            let given = labels(text)
            guard given.count == wanted.count, !given.contains("") else { return false }
            // An asterisk stands for all of the first label, and not directly below a top-level domain.
            guard given[0] == "*" else { return given == wanted }
            return given.count > 2 && given.dropFirst() == wanted.dropFirst()
        }
    }
}

/// A chain that was built and what is wrong with each of its certificates.
public struct TrustOutcome: Sendable {
    /// The last certificate first.
    public var chain: [Certificate]
    public var problems: [[TrustProblem]]

    public var isTrusted: Bool { problems.allSatisfy(\.isEmpty) }

    /// The gravest problem, and the place of the certificate that has it.
    public var gravest: (problem: TrustProblem, index: Int)? {
        problems.enumerated().compactMap { place, list in list.min().map { ($0, place) } }.min { ($0.0, $0.1) < ($1.0, $1.1) }
    }
}

/// Finds chains from a certificate to those that are trusted, and validates them (RFC 5280, 6.1).
public struct TrustEvaluator: Sendable {
    public var policies: [TrustPolicy] = [.basic]
    /// The time to look at, in seconds since the start of 2001.
    public var time: Double
    public var anchors: [Certificate] = []
    public var allowsExpired = false
    public var allowsExpiredRoot = false

    /// How many certificates a chain can have.
    static let longestChain = 16
    /// How many signatures are looked at for one evaluation. Certificates that sign each other in many ways would never end else.
    static let mostSignatures = 200

    public init(time: Double) { self.time = time }

    /// Evaluates the first certificate, with the others as possible issuers.
    public func evaluate(_ certificates: [Certificate]) -> TrustOutcome {
        guard let leaf = certificates.first else { return TrustOutcome(chain: [], problems: []) }
        let anchorBytes = Set(anchors.map(\.der))
        var budget = Self.mostSignatures, best: TrustOutcome?

        func isBetter(_ a: TrustOutcome, than b: TrustOutcome) -> Bool {
            guard let first = a.gravest else { return !b.isTrusted }
            guard let second = b.gravest else { return false }
            // One that only lacks a trusted root says more than one that breaks off.
            return first.problem != second.problem ? first.problem > second.problem : a.chain.count > b.chain.count
        }
        func finish(_ chain: [Certificate], _ end: TrustProblem?) {
            let outcome = validate(chain, end)
            if best.map({ isBetter(outcome, than: $0) }) ?? true { best = outcome }
        }
        /// Goes on from the end of a chain, and says whether a good one was found.
        func extend(_ chain: [Certificate]) -> Bool {
            let last = chain.last!
            if anchorBytes.contains(last.der) {
                finish(chain, nil)
                return best!.isTrusted
            }
            var found = false
            if chain.count < Self.longestChain {
                var candidates = (anchors + certificates.dropFirst()).filter { candidate in
                    candidate.subject.matches(last.issuer) && !chain.contains { $0.der == candidate.der }
                }
                if let wanted = last.issuerKeyIdentifier {
                    // Those with the right key first.
                    candidates = candidates.filter { $0.keyIdentifier == wanted } + candidates.filter { $0.keyIdentifier != wanted }
                }
                var seen: Set<Data> = []
                for candidate in candidates where seen.insert(candidate.der).inserted {
                    guard budget > 0 else { break }
                    budget -= 1
                    guard last.isSigned(by: candidate) else { continue }
                    found = true
                    if extend(chain + [candidate]) { return true }
                }
            }
            if !found { finish(chain, last.isSelfIssued && last.isSigned(by: last) ? .untrustedRoot : .noIssuer) }
            return false
        }
        _ = extend([leaf])
        // There is none only if the signatures ran out on the way.
        return best ?? validate([leaf], .noIssuer)
    }

    private func validate(_ chain: [Certificate], _ end: TrustProblem?) -> TrustOutcome {
        var problems = [[TrustProblem]](repeating: [], count: chain.count)
        // How many authorities are below one, without those that only have a new key.
        var below = 0
        for (index, certificate) in chain.enumerated() {
            let isLast = index == chain.count - 1, isRoot = isLast && end == nil
            var found: [TrustProblem] = []
            let mayBeExpired = allowsExpired || allowsExpiredRoot && isLast && certificate.isSelfIssued
            if !(certificate.notBefore...max(certificate.notBefore, certificate.notAfter)).contains(time), !mayBeExpired { found.append(.expired) }
            if certificate.hasUnknownCriticalExtension { found.append(.unknownCriticalExtension) }
            if index > 0 {
                // An old root can't say what it is, and is one because it is trusted.
                if certificate.isAuthority != true, !(isRoot && certificate.version < 3) { found.append(.notAuthority) }
                if let usage = certificate.keyUsage, usage & 1 << 5 == 0 { found.append(.keyUsage) }
                if let length = certificate.pathLength, below > length { found.append(.tooLongPath) }
                if !certificate.isSelfIssued { below += 1 }
                if let constraints = certificate.constraints {
                    for (place, lower) in chain[..<index].enumerated() where place == 0 || !lower.isSelfIssued {
                        if !constraints.allow(lower), !problems[place].contains(.nameConstraints) { problems[place].append(.nameConstraints) }
                    }
                }
            }
            for policy in policies { found += policy.problems(certificate, at: index, isRoot: isRoot).filter { !found.contains($0) } }
            if isLast, let end { found.append(end) }
            problems[index] += found
        }
        return TrustOutcome(chain: chain, problems: problems)
    }
}

/// The certificates that the system trusts, which it has in a file.
public enum SystemAnchors {
    static let paths = ["/etc/ssl/certs/ca-certificates.crt", "/etc/pki/tls/certs/ca-bundle.crt", "/etc/ssl/cert.pem"]

    /// Read once.
    public static let certificates: [Certificate] = {
        for path in paths {
            guard let file = try? Data(contentsOf: URL(fileURLWithPath: path)) else { continue }
            return PEM.blocks(String(decoding: file, as: UTF8.self)).filter { $0.label == "CERTIFICATE" }.compactMap { Certificate(der: $0.data) }
        }
        return []
    }()
}

/// The text form of binary data with a label (RFC 7468).
public enum PEM {
    public static func blocks(_ text: String) -> [(label: String, data: Data)] {
        var result: [(String, Data)] = [], label: String?, body = ""
        for line in text.split(whereSeparator: \.isNewline) {
            if line.hasPrefix("-----BEGIN "), line.hasSuffix("-----") {
                (label, body) = (String(line.dropFirst(11).dropLast(5)), "")
            } else if line.hasPrefix("-----END "), let name = label {
                if let data = Data(base64Encoded: body) { result.append((name, data)) }
                label = nil
            } else if label != nil {
                body += line.filter { !$0.isWhitespace }
            }
        }
        return result
    }

    public static func text(_ data: Data, label: String) -> String {
        let digits = Array(data.base64EncodedString())
        let lines = stride(from: 0, to: digits.count, by: 64).map { String(digits[$0..<min($0 + 64, digits.count)]) }
        return (["-----BEGIN \(label)-----"] + lines + ["-----END \(label)-----", ""]).joined(separator: "\n")
    }
}
