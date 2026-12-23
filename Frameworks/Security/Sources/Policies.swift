import Foundation
import SecurityPrivate

/// What is behind a SecPolicyRef.
final class Policy: SecurityObject {
    override class var type: CFTypeID { ObjectType.policy }
    var policy: TrustPolicy
    var revocationFlags: UInt?
    init(_ policy: TrustPolicy, revocationFlags: UInt? = nil) { (self.policy, self.revocationFlags) = (policy, revocationFlags) }

    override func isEqual(_ object: Any?) -> Bool { (object as? Policy).map { $0.policy == policy && $0.revocationFlags == revocationFlags } ?? false }
    override var hash: Int { policy.identifier.hashValue }
    override var description: String { "<SecPolicyRef \(policy.identifier)>" }

    /// The keys that describe a policy. Only macOS has constants for some.
    var properties: [String: Any] {
        // QUIRK: one for servers or clients only has the identifier of the policy for both, as macOS 27.0 has it; Tests/main.m, "policies".
        var result: [String: Any] = ["SecPolicyOid": policy.kind == .tls ? TrustPolicy.tlsIdentifier : policy.identifier]
        result["SecPolicyName"] = policy.name
        if policy.kind == .tls, !policy.isServer { result["SecPolicyClient"] = true }
        return result
    }
}

@_cdecl("SecPolicyCreateBasicX509") public func createBasicPolicy() -> Unmanaged<AnyObject>? { owned(Policy(.basic)) }

@_cdecl("SecPolicyCreateSSL") public func createTLSPolicy(_ isServer: DarwinBoolean, _ name: AnyObject?) -> Unmanaged<AnyObject>? {
    owned(Policy(.tls(isServer: isServer.boolValue, name: name as? String)))
}

@_cdecl("SecPolicyCreateRevocation") public func createRevocationPolicy(_ flags: UInt) -> Unmanaged<AnyObject>? {
    // Without a method there is nothing to check.
    guard flags != 0 else { return nil }
    return owned(Policy(.revocation(isNeeded: flags & 8 != 0), revocationFlags: flags))
}

@_cdecl("SecPolicyCreateWithProperties") public func createPolicy(_ identifier: AnyObject?, _ properties: AnyObject?) -> Unmanaged<AnyObject>? {
    guard let identifier = identifier as? String else { return nil }
    let properties = properties as? [String: Any] ?? [:]
    if identifier == TrustPolicy.revocationIdentifier { return createRevocationPolicy((properties["SecPolicyRevocationFlags"] as? NSNumber)?.uintValue ?? 3) }
    // Several names can be given; one policy here is for one.
    let name = properties["SecPolicyName"] as? String ?? (properties["SecPolicyName"] as? [String])?.first
    return owned(TrustPolicy(identifier: identifier, isServer: !(properties["SecPolicyClient"] as? Bool ?? false), name: name).map { Policy($0) })
}

@_cdecl("SecPolicyCopyProperties") public func copyPolicyProperties(_ policy: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((policy as? Policy)?.properties as NSDictionary?)
}

// MARK: Policies of the older interface

/// The policy whose object identifier is given as its bytes.
private func policy(_ identifier: Data) -> TrustPolicy? {
    let apple = Data([0x2a, 0x86, 0x48, 0x86, 0xf7, 0x63, 0x64, 1])
    guard identifier.count == 9, identifier.prefix(8) == apple else { return nil }
    return TrustPolicy(identifier: TrustPolicy.prefix + String(identifier.last!))
}

/// Looks for policies by an identifier, of which there is one at most.
final class PolicySearch: SecurityObject {
    override class var type: CFTypeID { ObjectType.policySearch }
    var next: Policy?
    init(_ policy: Policy?) { next = policy }
}

private let errSecPolicyNotFound: OSStatus = -25241

@_cdecl("SecPolicyCopy") public func copyPolicy(_ certificateType: UInt32, _ identifier: UnsafeRawPointer?, _ result: Output) -> OSStatus {
    status {
        guard let identifier = OldData.read(identifier) else { throw Failure(errSecParam) }
        guard let policy = policy(identifier) else { throw Failure(errSecPolicyNotFound) }
        result.give(Policy(policy))
    }
}

@_cdecl("SecPolicySearchCreate")
public func createPolicySearch(_ certificateType: UInt32, _ identifier: UnsafeRawPointer?, _ value: UnsafeRawPointer?, _ result: Output) -> OSStatus {
    status {
        guard let identifier = OldData.read(identifier) else { throw Failure(errSecParam) }
        result.give(PolicySearch(policy(identifier).map { Policy($0) }))
    }
}

@_cdecl("SecPolicySearchCopyNext") public func nextPolicy(_ search: AnyObject?, _ result: Output) -> OSStatus {
    status {
        guard let search = search as? PolicySearch else { throw Failure(errSecInvalidSearchReference) }
        guard let next = search.next else { throw Failure(errSecPolicyNotFound) }
        search.next = nil
        result.give(next)
    }
}
let errSecInvalidSearchReference: OSStatus = -25305

/// Sets what a TLS policy is for: a structure with a version, the length of the server's name, the name, and flags of which the lowest
/// is for a client's certificate.
@_cdecl("SecPolicySetValue") public func setPolicyValue(_ policy: AnyObject?, _ value: UnsafeRawPointer?) -> OSStatus {
    status {
        guard let policy = policy as? Policy, policy.policy.kind == .tls, let item = value?.load(as: OldData.self), item.length >= 20, let options = item.bytes,
              options.loadUnaligned(as: UInt32.self) == 1 else { throw Failure(errSecParam) }
        let name = copy(options.loadUnaligned(fromByteOffset: 8, as: UnsafeRawPointer?.self), Int(options.loadUnaligned(fromByteOffset: 4, as: UInt32.self)))
        policy.policy.name = name.isEmpty ? nil : String(decoding: name.prefix { $0 != 0 }, as: UTF8.self)
        policy.policy.isServer = options.loadUnaligned(fromByteOffset: 16, as: UInt32.self) & 1 == 0
    }
}
