import Dispatch
import Foundation
import SecurityPrivate

// The objects by which Network lets a program say how TLS is to be done, and tells it what came out.

/// What is behind sec_certificate_t, sec_identity_t and sec_trust_t: another object of the framework.
final class CertificateWrapper: NSObject {
    let certificate: CertificateReference
    init(_ certificate: CertificateReference) { self.certificate = certificate }
}
final class TrustWrapper: NSObject {
    let trust: Trust
    init(_ trust: Trust) { self.trust = trust }
}
final class IdentityWrapper: NSObject {
    let identity: Identity
    /// Those to send with the identity's own, if the program gave them.
    let certificates: [CertificateReference]?
    init(_ identity: Identity, _ certificates: [CertificateReference]?) { (self.identity, self.certificates) = (identity, certificates) }
}

@_cdecl("sec_retain") public func retain(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned(object) }
@_cdecl("sec_release") public func release(_ object: UnsafeRawPointer?) { if let object { Unmanaged<AnyObject>.fromOpaque(object).release() } }

@_cdecl("sec_certificate_create") public func wrapCertificate(_ certificate: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((certificate as? CertificateReference).map(CertificateWrapper.init))
}
@_cdecl("sec_certificate_copy_ref") public func copyWrappedCertificate(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned((object as? CertificateWrapper)?.certificate) }

@_cdecl("sec_trust_create") public func wrapTrust(_ trust: AnyObject?) -> Unmanaged<AnyObject>? { owned((trust as? Trust).map(TrustWrapper.init)) }
@_cdecl("sec_trust_copy_ref") public func copyWrappedTrust(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned((object as? TrustWrapper)?.trust) }

@_cdecl("sec_identity_create") public func wrapIdentity(_ identity: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((identity as? Identity).map { IdentityWrapper($0, nil) })
}
@_cdecl("sec_identity_create_with_certificates") public func wrapIdentity(_ identity: AnyObject?, _ certificates: AnyObject?) -> Unmanaged<AnyObject>? {
    guard let identity = identity as? Identity, let certificates = certificates as? [CertificateReference] else { return nil }
    return owned(IdentityWrapper(identity, certificates))
}
@_cdecl("sec_identity_copy_ref") public func copyWrappedIdentity(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned((object as? IdentityWrapper)?.identity) }
@_cdecl("sec_identity_copy_certificates_ref") public func copyWrappedCertificates(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((object as? IdentityWrapper)?.certificates as NSArray?)
}
@_cdecl("sec_identity_access_certificates") public func accessCertificates(_ object: AnyObject?, _ body: @convention(block) (AnyObject) -> Void) -> Bool {
    guard let certificates = (object as? IdentityWrapper)?.certificates else { return false }
    certificates.forEach { body(CertificateWrapper($0)) }
    return true
}

// MARK: Options

/// What is behind sec_protocol_options_t. Network makes them.
final class ProtocolOptions: NSObject {
    /// Things to turn on.
    struct Features: OptionSet {
        let rawValue: Int
        static let tickets = Features(rawValue: 1), falseStart = Features(rawValue: 2), resumption = Features(rawValue: 4)
        static let renegotiation = Features(rawValue: 8), statusRequest = Features(rawValue: 16), timestamps = Features(rawValue: 32)
        static let fallback = Features(rawValue: 64), peerIsRequired = Features(rawValue: 128), peerIsOptional = Features(rawValue: 256)
        static let encryptedHello = Features(rawValue: 512), oldQUIC = Features(rawValue: 1024)
    }
    struct SharedKey: Equatable { var key, identity: Data }
    /// A block of the program's and where it is called. Two are the same if they are the same objects.
    struct Callback: Equatable {
        let block: AnyObject
        let queue: DispatchQueue
        static func == (a: Callback, b: Callback) -> Bool { a.block === b.block && a.queue === b.queue }
    }
    struct Settings: Equatable {
        var minimum: UInt16?, maximum: UInt16?
        var protocols: [String] = []
        var suites: [UInt16] = []
        var groups: [UInt16] = []
        var name: String?
        var identity: IdentityWrapper?
        var features: Features = []
        var sharedKeys: [SharedKey] = []
        var keyHint: Data?
        var parameters: Data?
        var verify, challenge, keyUpdate, keySelection: Callback?
    }
    let settings = Guarded(Settings())
}

private func change(_ object: AnyObject?, _ body: (inout ProtocolOptions.Settings) -> Void) { (object as? ProtocolOptions)?.settings.access(body) }
private func set(_ object: AnyObject?, _ feature: ProtocolOptions.Features, _ isOn: Bool) {
    change(object) { if isOn { $0.features.insert(feature) } else { $0.features.remove(feature) } }
}
private func has(_ object: AnyObject?, _ feature: ProtocolOptions.Features) -> Bool { (object as? ProtocolOptions)?.settings.value.features.contains(feature) ?? false }

enum SecurityVersion {
    /// The number that TLS itself has for a version, for one of Secure Transport's.
    static func number(_ old: Int32) -> UInt16? {
        switch old {
        case 4: 0x0301
        case 7: 0x0302
        case 8: 0x0303
        case 10, 999: 0x0304
        case 9: 0xfeff
        case 11: 0xfefd
        default: nil
        }
    }
}

/// QUIRK: the versions were observed on macOS 27.0; Tests/main.m, "options".
@_cdecl("sec_protocol_options_get_default_min_tls_protocol_version") public func defaultMinimum() -> UInt16 { 0x0303 }
@_cdecl("sec_protocol_options_get_default_max_tls_protocol_version") public func defaultMaximum() -> UInt16 { 0x0304 }
@_cdecl("sec_protocol_options_get_default_min_dtls_protocol_version") public func defaultDatagramMinimum() -> UInt16 { 0xfefd }
@_cdecl("sec_protocol_options_get_default_max_dtls_protocol_version") public func defaultDatagramMaximum() -> UInt16 { 0xfefd }

@_cdecl("sec_protocol_options_are_equal") public func areEqual(_ a: AnyObject?, _ b: AnyObject?) -> Bool {
    guard let a = a as? ProtocolOptions, let b = b as? ProtocolOptions else { return false }
    return a === b || a.settings.value == b.settings.value
}

@_cdecl("sec_protocol_options_set_min_tls_protocol_version") public func setMinimum(_ object: AnyObject?, _ version: UInt16) { change(object) { $0.minimum = version } }
@_cdecl("sec_protocol_options_set_max_tls_protocol_version") public func setMaximum(_ object: AnyObject?, _ version: UInt16) { change(object) { $0.maximum = version } }
@_cdecl("sec_protocol_options_set_tls_min_version") public func setOldMinimum(_ object: AnyObject?, _ old: Int32) { change(object) { $0.minimum = SecurityVersion.number(old) } }
@_cdecl("sec_protocol_options_set_tls_max_version") public func setOldMaximum(_ object: AnyObject?, _ old: Int32) { change(object) { $0.maximum = SecurityVersion.number(old) } }

@_cdecl("sec_protocol_options_add_tls_application_protocol") public func addProtocol(_ object: AnyObject?, _ name: UnsafePointer<CChar>?) {
    if let name { change(object) { $0.protocols.append(String(cString: name)) } }
}
@_cdecl("sec_protocol_options_append_tls_ciphersuite") public func appendSuite(_ object: AnyObject?, _ suite: UInt16) { change(object) { $0.suites.append(suite) } }
@_cdecl("sec_protocol_options_add_tls_ciphersuite") public func addSuite(_ object: AnyObject?, _ suite: UInt16) { appendSuite(object, suite) }
@_cdecl("sec_protocol_options_append_tls_ciphersuite_group") public func appendGroup(_ object: AnyObject?, _ group: UInt16) { change(object) { $0.groups.append(group) } }
@_cdecl("sec_protocol_options_add_tls_ciphersuite_group") public func addGroup(_ object: AnyObject?, _ group: Int32) {
    appendGroup(object, UInt16(truncatingIfNeeded: group))
}
@_cdecl("sec_protocol_options_set_tls_server_name") public func setServerName(_ object: AnyObject?, _ name: UnsafePointer<CChar>?) {
    change(object) { $0.name = name.map { String(cString: $0) } }
}
@_cdecl("sec_protocol_options_set_local_identity") public func setIdentity(_ object: AnyObject?, _ identity: AnyObject?) {
    change(object) { $0.identity = identity as? IdentityWrapper }
}

@_cdecl("sec_protocol_options_set_tls_tickets_enabled") public func setTickets(_ object: AnyObject?, _ isOn: Bool) { set(object, .tickets, isOn) }
@_cdecl("sec_protocol_options_set_tls_false_start_enabled") public func setFalseStart(_ object: AnyObject?, _ isOn: Bool) { set(object, .falseStart, isOn) }
@_cdecl("sec_protocol_options_set_tls_resumption_enabled") public func setResumption(_ object: AnyObject?, _ isOn: Bool) { set(object, .resumption, isOn) }
@_cdecl("sec_protocol_options_set_tls_renegotiation_enabled") public func setRenegotiation(_ object: AnyObject?, _ isOn: Bool) { set(object, .renegotiation, isOn) }
@_cdecl("sec_protocol_options_set_tls_ocsp_enabled") public func setStatusRequest(_ object: AnyObject?, _ isOn: Bool) { set(object, .statusRequest, isOn) }
@_cdecl("sec_protocol_options_set_tls_sct_enabled") public func setTimestamps(_ object: AnyObject?, _ isOn: Bool) { set(object, .timestamps, isOn) }
@_cdecl("sec_protocol_options_set_tls_is_fallback_attempt") public func setFallback(_ object: AnyObject?, _ isOn: Bool) { set(object, .fallback, isOn) }
@_cdecl("sec_protocol_options_set_peer_authentication_required") public func setPeerRequired(_ object: AnyObject?, _ isOn: Bool) { set(object, .peerIsRequired, isOn) }
@_cdecl("sec_protocol_options_set_peer_authentication_optional") public func setPeerOptional(_ object: AnyObject?, _ isOn: Bool) { set(object, .peerIsOptional, isOn) }
@_cdecl("sec_protocol_options_set_enable_encrypted_client_hello") public func setEncryptedHello(_ object: AnyObject?, _ isOn: Bool) { set(object, .encryptedHello, isOn) }
@_cdecl("sec_protocol_options_get_enable_encrypted_client_hello") public func encryptedHello(_ object: AnyObject?) -> Bool { has(object, .encryptedHello) }
@_cdecl("sec_protocol_options_set_quic_use_legacy_codepoint") public func setOldQUIC(_ object: AnyObject?, _ isOn: Bool) { set(object, .oldQUIC, isOn) }
@_cdecl("sec_protocol_options_get_quic_use_legacy_codepoint") public func oldQUIC(_ object: AnyObject?) -> Bool { has(object, .oldQUIC) }

private func data(_ object: AnyObject?) -> Data? { (object as? DispatchData).map { Data($0) } }

@_cdecl("sec_protocol_options_add_pre_shared_key") public func addSharedKey(_ object: AnyObject?, _ key: AnyObject?, _ identity: AnyObject?) {
    guard let key = data(key), let identity = data(identity) else { return }
    change(object) { $0.sharedKeys.append(.init(key: key, identity: identity)) }
}
@_cdecl("sec_protocol_options_set_tls_pre_shared_key_identity_hint") public func setKeyHint(_ object: AnyObject?, _ hint: AnyObject?) {
    change(object) { $0.keyHint = data(hint) }
}
@_cdecl("sec_protocol_options_set_tls_diffie_hellman_parameters") public func setParameters(_ object: AnyObject?, _ parameters: AnyObject?) {
    change(object) { $0.parameters = data(parameters) }
}

/// A block outlives the function that it is given to once it is copied.
private func callback(_ block: AnyObject?, _ queue: AnyObject?) -> ProtocolOptions.Callback? {
    guard let block = block as? NSObject, let queue = queue as? DispatchQueue else { return nil }
    return .init(block: block.copy() as AnyObject, queue: queue)
}

@_cdecl("sec_protocol_options_set_verify_block") public func setVerifyBlock(_ object: AnyObject?, _ block: AnyObject?, _ queue: AnyObject?) {
    change(object) { $0.verify = callback(block, queue) }
}
@_cdecl("sec_protocol_options_set_challenge_block") public func setChallengeBlock(_ object: AnyObject?, _ block: AnyObject?, _ queue: AnyObject?) {
    change(object) { $0.challenge = callback(block, queue) }
}
@_cdecl("sec_protocol_options_set_key_update_block") public func setKeyUpdateBlock(_ object: AnyObject?, _ block: AnyObject?, _ queue: AnyObject?) {
    change(object) { $0.keyUpdate = callback(block, queue) }
}
@_cdecl("sec_protocol_options_set_pre_shared_key_selection_block") public func setKeySelectionBlock(_ object: AnyObject?, _ block: AnyObject?, _ queue: AnyObject?) {
    change(object) { $0.keySelection = callback(block, queue) }
}

// MARK: What came out

/// What is behind sec_protocol_metadata_t: what the two sides agreed on. Network makes them.
final class ProtocolMetadata: NSObject {
    /// Text that the functions give out as long as the object is there.
    final class Text {
        let pointer: UnsafeMutablePointer<CChar>
        init(_ text: String) { pointer = strdup(text) }
        deinit { free(pointer) }
    }
    struct Facts {
        var version: UInt16 = 0, suite: UInt16 = 0
        var protocolName, serverName: Text?
        /// The peer's certificate and those of its issuers.
        var certificates: [CertificateReference] = []
        var acceptedEarlyData = false
        /// What a peer asks of a certificate: the ways to sign, and the names of issuers.
        var signatures: [UInt16] = []
        var issuers: [Data] = []
        var statusResponses: [Data] = []
        var sharedKeys: [ProtocolOptions.SharedKey] = []
        /// Makes secrets from the connection's own, for a label, context and length.
        var export: ((Data, Data?, Int) -> Data?)?
    }
    let facts = Guarded(Facts())
}

private func facts(_ object: AnyObject?) -> ProtocolMetadata.Facts { (object as? ProtocolMetadata)?.facts.value ?? .init() }

private func dispatchData(_ data: Data) -> AnyObject { data.withUnsafeBytes { DispatchData(bytes: $0) } as AnyObject }

@_cdecl("sec_protocol_metadata_get_negotiated_protocol") public func negotiatedProtocol(_ object: AnyObject?) -> UnsafePointer<CChar>? {
    UnsafePointer(facts(object).protocolName?.pointer)
}
/// The caller frees this and the other copy.
@_cdecl("sec_protocol_metadata_copy_negotiated_protocol") public func copyNegotiatedProtocol(_ object: AnyObject?) -> UnsafeMutablePointer<CChar>? {
    facts(object).protocolName.map { strdup($0.pointer) }
}
@_cdecl("sec_protocol_metadata_get_server_name") public func serverName(_ object: AnyObject?) -> UnsafePointer<CChar>? { UnsafePointer(facts(object).serverName?.pointer) }
@_cdecl("sec_protocol_metadata_copy_server_name") public func copyServerName(_ object: AnyObject?) -> UnsafeMutablePointer<CChar>? {
    facts(object).serverName.map { strdup($0.pointer) }
}
@_cdecl("sec_protocol_metadata_get_negotiated_tls_protocol_version") public func negotiatedVersion(_ object: AnyObject?) -> UInt16 { facts(object).version }
@_cdecl("sec_protocol_metadata_get_negotiated_protocol_version") public func oldNegotiatedVersion(_ object: AnyObject?) -> Int32 {
    let version = facts(object).version
    return [4, 7, 8, 10, 9, 11].first { SecurityVersion.number($0) == version } ?? 0
}
@_cdecl("sec_protocol_metadata_get_negotiated_tls_ciphersuite") public func negotiatedSuite(_ object: AnyObject?) -> UInt16 { facts(object).suite }
@_cdecl("sec_protocol_metadata_get_negotiated_ciphersuite") public func oldNegotiatedSuite(_ object: AnyObject?) -> UInt16 { facts(object).suite }
@_cdecl("sec_protocol_metadata_get_early_data_accepted") public func acceptedEarlyData(_ object: AnyObject?) -> Bool { facts(object).acceptedEarlyData }

/// Calls a block for each of some things. False says that there are none.
private func each<T>(_ all: [T], _ body: (T) -> Void) -> Bool {
    all.forEach(body)
    return !all.isEmpty
}
@_cdecl("sec_protocol_metadata_access_peer_certificate_chain") public func accessPeer(_ object: AnyObject?, _ body: @convention(block) (AnyObject) -> Void) -> Bool {
    each(facts(object).certificates) { body(CertificateWrapper($0)) }
}
@_cdecl("sec_protocol_metadata_access_ocsp_response") public func accessResponses(_ object: AnyObject?, _ body: @convention(block) (AnyObject) -> Void) -> Bool {
    each(facts(object).statusResponses) { body(dispatchData($0)) }
}
@_cdecl("sec_protocol_metadata_access_distinguished_names") public func accessIssuers(_ object: AnyObject?, _ body: @convention(block) (AnyObject) -> Void) -> Bool {
    each(facts(object).issuers) { body(dispatchData($0)) }
}
@_cdecl("sec_protocol_metadata_access_supported_signature_algorithms")
public func accessSignatures(_ object: AnyObject?, _ body: @convention(block) (UInt16) -> Void) -> Bool { each(facts(object).signatures) { body($0) } }
@_cdecl("sec_protocol_metadata_access_pre_shared_keys")
public func accessSharedKeys(_ object: AnyObject?, _ body: @convention(block) (AnyObject, AnyObject) -> Void) -> Bool {
    each(facts(object).sharedKeys) { body(dispatchData($0.key), dispatchData($0.identity)) }
}

@_cdecl("sec_protocol_metadata_copy_peer_public_key") public func copyPeerKey(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    owned(facts(object).certificates.first?.certificate.key.map { dispatchData($0.external) })
}

@_cdecl("sec_protocol_metadata_peers_are_equal") public func peersAreEqual(_ a: AnyObject?, _ b: AnyObject?) -> Bool {
    guard a is ProtocolMetadata, b is ProtocolMetadata else { return false }
    return facts(a).certificates == facts(b).certificates
}
@_cdecl("sec_protocol_metadata_challenge_parameters_are_equal") public func challengesAreEqual(_ a: AnyObject?, _ b: AnyObject?) -> Bool {
    guard a is ProtocolMetadata, b is ProtocolMetadata else { return false }
    let (a, b) = (facts(a), facts(b))
    return a.signatures == b.signatures && a.issuers == b.issuers
}

@_cdecl("sec_protocol_metadata_create_secret")
public func createSecret(_ object: AnyObject?, _ labelCount: Int, _ label: UnsafeRawPointer?, _ count: Int) -> Unmanaged<AnyObject>? {
    owned(facts(object).export?(copy(label, labelCount), nil, count).map(dispatchData))
}
@_cdecl("sec_protocol_metadata_create_secret_with_context")
public func createSecret(_ object: AnyObject?, _ labelCount: Int, _ label: UnsafeRawPointer?, _ contextCount: Int, _ context: UnsafeRawPointer?,
                         _ count: Int) -> Unmanaged<AnyObject>? {
    owned(facts(object).export?(copy(label, labelCount), copy(context, contextCount), count).map(dispatchData))
}
