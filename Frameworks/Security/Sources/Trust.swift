import Foundation
import SecurityPrivate

/// What is behind a SecTrustRef: certificates to evaluate, how, and what came out.
final class Trust: SecurityObject {
    override class var type: CFTypeID { ObjectType.trust }

    private struct Settings {
        var policies: [Policy]
        var anchors: [CertificateReference]?
        /// Whether the system's anchors are trusted as well as those given; nil if the program didn't say.
        var usesOnlyAnchors: Bool?
        var date: Date?
        var options: UInt32 = 0
        var allowsNetwork = true
        var exceptions: Exceptions?
    }

    /// What came out, and the objects that functions give out without a reference for the caller.
    struct Result {
        let outcome: TrustOutcome
        let chain: [CertificateReference]
        let date: Date
        let isExcused: Bool
        var isTrusted: Bool { outcome.isTrusted || isExcused }
        /// Trusted without the user having said so; trusted by the program or the user; or not trusted, which they could overrule.
        var type: SecTrustResultType { outcome.isTrusted ? .unspecified : isExcused ? .proceed : .recoverableTrustFailure }
    }

    /// Problems of a chain that the user accepts, for the same leaf.
    struct Exceptions: Codable, Equatable {
        let leaf: Data
        let problems: [[Int]]
        init(_ outcome: TrustOutcome) {
            leaf = HashKind.sha256.hash(outcome.chain[0].der)
            problems = outcome.problems.map { $0.map(\.rawValue) }
        }
        func excuses(_ outcome: TrustOutcome) -> Bool {
            leaf == HashKind.sha256.hash(outcome.chain[0].der) && outcome.problems.enumerated().allSatisfy { index, found in
                index < problems.count ? found.allSatisfy { problems[index].contains($0.rawValue) } : found.isEmpty
            }
        }
    }

    let certificates: [CertificateReference]
    private let lock = NSRecursiveLock()
    private var settings: Settings
    private var cached: Result?
    private var evidence: UnsafeMutableRawPointer?

    init(_ certificates: [CertificateReference], _ policies: [Policy]) {
        self.certificates = certificates
        settings = Settings(policies: policies)
    }
    deinit { free(evidence) }

    override var description: String { "<SecTrustRef: \(Unmanaged.passUnretained(self).toOpaque())>" }

    private func change<T>(_ body: (inout Settings) -> T) -> T {
        lock.withLock {
            cached = nil
            return body(&settings)
        }
    }
    private func read<T>(_ value: KeyPath<Settings, T>) -> T { lock.withLock { settings[keyPath: value] } }

    var policies: [Policy] { get { read(\.policies) } set { change { $0.policies = newValue } } }
    var anchors: [CertificateReference]? { get { read(\.anchors) } set { change { ($0.anchors, $0.usesOnlyAnchors) = (newValue, nil) } } }
    var date: Date? { get { read(\.date) } set { change { $0.date = newValue } } }
    var allowsNetwork: Bool { get { read(\.allowsNetwork) } set { change { $0.allowsNetwork = newValue } } }
    func useOnlyAnchors(_ only: Bool) { change { $0.usesOnlyAnchors = only } }
    func setOptions(_ options: UInt32) { change { $0.options = options } }

    /// Evaluates the certificates if that wasn't done since something changed.
    var result: Result {
        lock.withLock {
            if let cached { return cached }
            let date = settings.date ?? Date()
            var evaluator = TrustEvaluator(time: date.timeIntervalSinceReferenceDate)
            evaluator.policies = settings.policies.map(\.policy)
            evaluator.anchors = settings.anchors?.map(\.certificate) ?? []
            if !(settings.usesOnlyAnchors ?? (settings.anchors != nil)) { evaluator.anchors += SystemAnchors.certificates }
            evaluator.allowsExpired = settings.options & SecTrustOptionFlags.allowExpired.rawValue != 0
            evaluator.allowsExpiredRoot = settings.options & SecTrustOptionFlags.allowExpiredRoot.rawValue != 0
            let outcome = evaluator.evaluate(certificates.map(\.certificate))
            // The objects the program gave stay the same ones.
            let chain = outcome.chain.map { found in certificates.first { $0.certificate.der == found.der } ?? CertificateReference(found) }
            let result = Result(outcome: outcome, chain: chain, date: date, isExcused: !outcome.isTrusted && settings.exceptions?.excuses(outcome) ?? false)
            cached = result
            return result
        }
    }

    func setExceptions(_ data: Data?) -> Bool {
        guard let data, let exceptions = try? JSONDecoder().decode(Exceptions.self, from: data),
              exceptions.leaf == HashKind.sha256.hash(certificates[0].certificate.der) else {
            change { $0.exceptions = nil }
            return false
        }
        change { $0.exceptions = exceptions }
        return true
    }

    /// Why the certificates aren't trusted.
    var error: NSError? {
        let result = result
        guard !result.isTrusted, let (problem, index) = result.outcome.gravest else { return nil }
        let name = result.chain[index].certificate.summary ?? ""
        let detail = NSError(domain: NSOSStatusErrorDomain, code: Int(problem.status), userInfo: [
            NSLocalizedDescriptionKey: "Certificate \(index), “\(name)”: " + result.outcome.problems[index].map(\.explanation).joined(separator: ", ") + ".",
        ])
        return NSError(domain: NSOSStatusErrorDomain, code: Int(problem.status), userInfo: [
            NSLocalizedDescriptionKey: "The certificate “\(name)” \(problem.explanation).", NSUnderlyingErrorKey: detail,
        ])
    }

    /// What each certificate of the chain is, for the older interface: an array of structures of 48 bytes, with bits, the number of
    /// problems, their numbers and the place in the chain. It is there until the next time.
    func makeEvidence() -> UnsafeMutableRawPointer? {
        lock.withLock {
            let result = result, size = 48, time = result.date.timeIntervalSinceReferenceDate
            let codes = result.outcome.problems.reduce(0) { $0 + $1.count }
            free(evidence)
            evidence = calloc(1, result.chain.count * size + codes * 4)
            guard let evidence else { return nil }
            var next = evidence + result.chain.count * size
            let anchors = Set((settings.anchors ?? []).map(\.certificate.der)).union(settings.anchors == nil ? SystemAnchors.certificates.map(\.der) : [])
            for (index, item) in result.chain.enumerated() {
                let certificate = item.certificate, problems = result.outcome.problems[index], entry = evidence + index * size
                var bits: UInt32 = 0
                if time > certificate.notAfter { bits |= 1 }
                if time < certificate.notBefore { bits |= 2 }
                if certificates.contains(item) { bits |= 4 }
                if anchors.contains(certificate.der) { bits |= 8 }
                if certificate.isSelfIssued { bits |= 16 }
                entry.storeBytes(of: bits, as: UInt32.self)
                entry.storeBytes(of: UInt32(problems.count), toByteOffset: 4, as: UInt32.self)
                entry.storeBytes(of: UInt32(index), toByteOffset: 16, as: UInt32.self)
                guard !problems.isEmpty else { continue }
                entry.storeBytes(of: next, toByteOffset: 8, as: UnsafeMutableRawPointer?.self)
                for problem in problems {
                    next.storeBytes(of: problem.legacyStatus, as: Int32.self)
                    next += 4
                }
            }
            return evidence
        }
    }
}

private func trust(_ object: AnyObject?) throws -> Trust {
    guard let trust = object as? Trust else { throw Failure(errSecParam) }
    return trust
}

/// One object, or an array of at least one.
private func objects<T>(_ object: AnyObject?) throws -> [T] {
    if let one = object as? T { return [one] }
    guard let all = object as? [AnyObject], !all.isEmpty else { throw Failure(errSecParam) }
    let result = all.compactMap { $0 as? T }
    guard result.count == all.count else { throw Failure(errSecParam) }
    return result
}

@_cdecl("SecTrustCreateWithCertificates") public func createTrust(_ certificates: AnyObject?, _ policies: AnyObject?, _ result: Output) -> OSStatus {
    status { result.give(Trust(try objects(certificates), try policies.map { try objects($0) } ?? [Policy(.basic)])) }
}

// MARK: Settings

@_cdecl("SecTrustSetPolicies") public func setTrustPolicies(_ object: AnyObject?, _ policies: AnyObject?) -> OSStatus {
    status { try trust(object).policies = try objects(policies) }
}

@_cdecl("SecTrustCopyPolicies") public func copyTrustPolicies(_ object: AnyObject?, _ result: Output) -> OSStatus {
    status { result.give(try trust(object).policies as NSArray) }
}

@_cdecl("SecTrustSetAnchorCertificates") public func setAnchors(_ object: AnyObject?, _ anchors: AnyObject?) -> OSStatus {
    status {
        let trust = try trust(object)
        guard let anchors else { return trust.anchors = nil }
        guard let all = anchors as? [CertificateReference] else { throw Failure(errSecParam) }
        trust.anchors = all
    }
}

@_cdecl("SecTrustSetAnchorCertificatesOnly") public func setAnchorsOnly(_ object: AnyObject?, _ only: DarwinBoolean) -> OSStatus {
    status { try trust(object).useOnlyAnchors(only.boolValue) }
}

@_cdecl("SecTrustCopyCustomAnchorCertificates") public func copyAnchors(_ object: AnyObject?, _ result: Output) -> OSStatus {
    status { result.give(try trust(object).anchors as NSArray?) }
}

@_cdecl("SecTrustCopyAnchorCertificates") public func copySystemAnchors(_ result: Output) -> OSStatus {
    status { result.give(SystemAnchors.certificates.map(CertificateReference.init) as NSArray) }
}

@_cdecl("SecTrustSetVerifyDate") public func setVerifyDate(_ object: AnyObject?, _ date: AnyObject?) -> OSStatus {
    status { try trust(object).date = date as? Date }
}

@_cdecl("SecTrustGetVerifyTime") public func verifyTime(_ object: AnyObject?) -> CFAbsoluteTime {
    ((try? trust(object))?.date ?? Date()).timeIntervalSinceReferenceDate
}

@_cdecl("SecTrustSetNetworkFetchAllowed") public func setNetworkFetchAllowed(_ object: AnyObject?, _ allows: DarwinBoolean) -> OSStatus {
    status { try trust(object).allowsNetwork = allows.boolValue }
}

@_cdecl("SecTrustGetNetworkFetchAllowed") public func networkFetchAllowed(_ object: AnyObject?, _ allows: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus {
    status { allows?.pointee = DarwinBoolean(try trust(object).allowsNetwork) }
}

@_cdecl("SecTrustSetOptions") public func setTrustOptions(_ object: AnyObject?, _ options: UInt32) -> OSStatus {
    status { try trust(object).setOptions(options) }
}

@_cdecl("SecTrustCopyExceptions") public func copyExceptions(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    guard let outcome = (try? trust(object))?.result.outcome else { return nil }
    return owned(try? JSONEncoder().encode(Trust.Exceptions(outcome)) as NSData)
}

@_cdecl("SecTrustSetExceptions") public func setExceptions(_ object: AnyObject?, _ data: AnyObject?) -> Bool {
    (try? trust(object))?.setExceptions(data as? Data) ?? false
}

// These are taken, but there are no keychains with certificates of issuers, no answers about revocation that are checked, and no logs.
@_cdecl("SecTrustSetKeychains") public func setTrustKeychains(_ object: AnyObject?, _ keychains: AnyObject?) -> OSStatus { status { _ = try trust(object) } }
@_cdecl("SecTrustSetParameters") public func setTrustParameters(_ object: AnyObject?, _ action: UInt32, _ data: AnyObject?) -> OSStatus { status { _ = try trust(object) } }
@_cdecl("SecTrustSetOCSPResponse") public func setRevocationResponse(_ object: AnyObject?, _ response: AnyObject?) -> OSStatus { status { _ = try trust(object) } }
@_cdecl("SecTrustSetSignedCertificateTimestamps") public func setCertificateTimestamps(_ object: AnyObject?, _ timestamps: AnyObject?) -> OSStatus {
    status { _ = try trust(object) }
}

// MARK: Evaluation

@_cdecl("SecTrustEvaluateWithError") public func evaluateTrust(_ object: AnyObject?, _ error: Output) -> Bool {
    error.give(nil)
    guard let trust = try? trust(object) else {
        report(Failure(errSecParam), to: error)
        return false
    }
    error.give(trust.error)
    return trust.result.isTrusted
}

@_cdecl("SecTrustEvaluate") public func evaluateOldTrust(_ object: AnyObject?, _ result: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    status {
        let type = try trust(object).result.type
        result?.pointee = type.rawValue
    }
}

@_cdecl("SecTrustGetTrustResult") public func trustResult(_ object: AnyObject?, _ result: UnsafeMutablePointer<UInt32>?) -> OSStatus { evaluateOldTrust(object, result) }

/// Something that is only given to another thread.
private struct Transferred<T>: @unchecked Sendable { let value: T }

@_cdecl("SecTrustEvaluateAsync")
public func evaluateLater(_ object: AnyObject?, _ queue: AnyObject?, _ done: @escaping @convention(block) (AnyObject, UInt32) -> Void) -> OSStatus {
    status {
        let trust = Transferred(value: (try trust(object), done))
        (queue as? DispatchQueue ?? .main).async { trust.value.1(trust.value.0, trust.value.0.result.type.rawValue) }
    }
}

@_cdecl("SecTrustEvaluateAsyncWithError")
public func evaluateLaterWithError(_ object: AnyObject?, _ queue: AnyObject?, _ done: @escaping @convention(block) (AnyObject, Bool, AnyObject?) -> Void) -> OSStatus {
    status {
        guard let queue = queue as? DispatchQueue else { throw Failure(errSecParam) }
        let trust = Transferred(value: (try trust(object), done))
        queue.async { trust.value.1(trust.value.0, trust.value.0.result.isTrusted, trust.value.0.error) }
    }
}

// MARK: Results

@_cdecl("SecTrustGetCertificateCount") public func certificateCount(_ object: AnyObject?) -> Int { (try? trust(object))?.result.chain.count ?? 0 }

@_cdecl("SecTrustGetCertificateAtIndex") public func certificate(_ object: AnyObject?, at index: Int) -> Unmanaged<AnyObject>? {
    guard let chain = (try? trust(object))?.result.chain, chain.indices.contains(index) else { return nil }
    return borrowed(chain[index])
}

@_cdecl("SecTrustCopyCertificateChain") public func copyChain(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((try? trust(object))?.result.chain as NSArray?)
}

@_cdecl("SecTrustCopyKey") public func copyTrustKey(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((try? trust(object))?.certificates[0].certificate.key.map(Key.init))
}
@_cdecl("SecTrustCopyPublicKey") public func copyTrustPublicKey(_ object: AnyObject?) -> Unmanaged<AnyObject>? { copyTrustKey(object) }

@_cdecl("SecTrustCopyResult") public func copyTrustResult(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    guard let result = (try? trust(object))?.result else { return nil }
    // QUIRK: the details have no constant. They are an entry for each certificate, with the numbers of its problems, on macOS 27.0;
    // Tests/main.m, "results of trust".
    let details = result.outcome.problems.map { problems -> [String: Any] in problems.isEmpty ? [:] : ["StatusCodes": problems.map { Int($0.legacyStatus) }] }
    return owned(["TrustEvaluationDate": result.date, "TrustResultValue": Int(result.type.rawValue), "TrustResultDetails": details] as NSDictionary)
}

@_cdecl("SecTrustGetCssmResultCode") public func oldTrustResult(_ object: AnyObject?, _ code: UnsafeMutablePointer<OSStatus>?) -> OSStatus {
    status { code?.pointee = try trust(object).result.outcome.gravest?.problem.legacyStatus ?? 0 }
}

@_cdecl("SecTrustGetResult")
public func detailedTrustResult(_ object: AnyObject?, _ result: UnsafeMutablePointer<UInt32>?, _ chain: Output,
                                _ evidence: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> OSStatus {
    status {
        let trust = try trust(object)
        result?.pointee = trust.result.type.rawValue
        chain.give(trust.result.chain as NSArray)
        evidence?.pointee = trust.makeEvidence()
    }
}

// MARK: Trust settings

// The system trusts its anchors. Neither the user nor an administrator can have settings here.
private let systemDomain: UInt32 = 2, errSecNoTrustSettings: OSStatus = -25263

@_cdecl("SecTrustSettingsCopyCertificates") public func copyTrustedCertificates(_ domain: UInt32, _ result: Output) -> OSStatus {
    domain == systemDomain ? copySystemAnchors(result) : errSecNoTrustSettings
}

@_cdecl("SecTrustSettingsCopyTrustSettings") public func copyTrustSettings(_ object: AnyObject?, _ domain: UInt32, _ result: Output) -> OSStatus {
    status {
        guard let certificate = object as? CertificateReference else { throw Failure(errSecParam) }
        guard domain == systemDomain, SystemAnchors.certificates.contains(where: { $0.der == certificate.certificate.der }) else { throw Failure(errSecItemNotFound) }
        // No constraints: a root that is trusted for all.
        result.give(NSArray())
    }
}
