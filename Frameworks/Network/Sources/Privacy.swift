import Foundation

// Contexts, proxies and resolvers are kept with what the program says of them. Connections use none of them.

/// What is behind nw_privacy_context_t.
final class PrivacyContext: NSObject, OS_nw_privacy_context {
    struct Settings {
        var proxies: [ProxyConfiguration] = []
        var isLogged = true, needsEncryptedNames = false
        var resolver: ResolverConfiguration?
    }
    let name: String
    let settings = Guarded(Settings())
    init(_ name: String) { self.name = name }
    static let standard = PrivacyContext("Default Network Context")
    override var description: String { "<nw_context \(name) (private)>" }
}

/// What is behind nw_resolver_config_t.
final class ResolverConfiguration: NSObject, OS_nw_resolver_config {
    let provider: EndpointObject
    let addresses = Guarded<[EndpointObject]>([])
    init(_ provider: EndpointObject) { self.provider = provider }
}

/// What is behind nw_relay_hop_t.
final class RelayHop: NSObject, OS_nw_relay_hop {
    let http3, http2: EndpointObject?
    let security: Options?
    let fields = Guarded<[(String, String)]>([])
    init(http3: EndpointObject?, http2: EndpointObject?, security: Options?) { (self.http3, self.http2, self.security) = (http3, http2, security) }
    override var description: String { (http3 ?? http2)?.description ?? "" }
}

/// What is behind nw_proxy_config_t.
final class ProxyConfiguration: NSObject, OS_nw_proxy_config {
    enum Way {
        case connect(EndpointObject, Options?)
        case socks(EndpointObject)
        case relay(RelayHop, RelayHop?)
        case oblivious(RelayHop, path: String, key: [UInt8])
    }
    struct Settings {
        var allowsFailover = false
        var name, password: String?
        var matches: [String] = [], exclusions: [String] = []
    }
    let way: Way
    let settings = Guarded(Settings())
    init(_ way: Way) { self.way = way }

    override var description: String {
        switch way {
        case .connect(let endpoint, _): "http-connect Proxy: \(endpoint)"
        case .socks(let endpoint): "socksv5 Proxy: \(endpoint)"
        case .relay(let first, let second): "relay Proxy: \(first)" + (second.map { ", \($0)" } ?? "")
        case .oblivious(let relay, let path, _): "oblivious-http Proxy: \(relay)\(path)"
        }
    }
}

@_cdecl("nw_privacy_context_create") public func createPrivacy(_ name: CText?) -> Unmanaged<AnyObject>? { owned(name.map { PrivacyContext(String(cString: $0)) }) }
/// There is no cache.
@_cdecl("nw_privacy_context_flush_cache") public func flushPrivacy(_ object: AnyObject?) {}
@_cdecl("nw_privacy_context_disable_logging") public func disableLogging(_ object: AnyObject?) { (object as? PrivacyContext)?.settings.access { $0.isLogged = false } }
@_cdecl("nw_privacy_context_require_encrypted_name_resolution") public func requireEncryptedNames(_ object: AnyObject?, _ isOn: Bool, _ resolver: AnyObject?) {
    (object as? PrivacyContext)?.settings.access { ($0.needsEncryptedNames, $0.resolver) = (isOn, resolver as? ResolverConfiguration) }
}
@_cdecl("nw_privacy_context_add_proxy") public func addProxy(_ object: AnyObject?, _ proxy: AnyObject?) {
    if let proxy = proxy as? ProxyConfiguration { (object as? PrivacyContext)?.settings.access { $0.proxies.append(proxy) } }
}
@_cdecl("nw_privacy_context_clear_proxies") public func clearProxies(_ object: AnyObject?) { (object as? PrivacyContext)?.settings.access { $0.proxies = [] } }

/// QUIRK: only a URL names a server for HTTPS. Observed on macOS 27.0; Tests/main.m, "privacy".
@_cdecl("nw_resolver_config_create_https") public func createHTTPSResolver(_ endpoint: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((endpoint as? EndpointObject).flatMap { $0.resource == nil ? nil : ResolverConfiguration($0) })
}
@_cdecl("nw_resolver_config_create_tls") public func createTLSResolver(_ endpoint: AnyObject?) -> Unmanaged<AnyObject>? { owned((endpoint as? EndpointObject).map(ResolverConfiguration.init)) }
@_cdecl("nw_resolver_config_add_server_address") public func addResolverAddress(_ object: AnyObject?, _ address: AnyObject?) {
    if let address = address as? EndpointObject, address.address != nil { (object as? ResolverConfiguration)?.addresses.access { $0.append(address) } }
}

@_cdecl("nw_relay_hop_create") public func createHop(_ http3: AnyObject?, _ http2: AnyObject?, _ security: AnyObject?) -> Unmanaged<AnyObject>? {
    let http3 = http3 as? EndpointObject, http2 = http2 as? EndpointObject
    return http3 == nil && http2 == nil ? nil : owned(RelayHop(http3: http3, http2: http2, security: security as? Options))
}
@_cdecl("nw_relay_hop_add_additional_http_header_field") public func addHopField(_ object: AnyObject?, _ name: CText?, _ value: CText?) {
    guard let name, let value else { return }
    (object as? RelayHop)?.fields.access { $0.append((String(cString: name), String(cString: value))) }
}

@_cdecl("nw_proxy_config_create_http_connect") public func createConnectProxy(_ endpoint: AnyObject?, _ security: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((endpoint as? EndpointObject).map { ProxyConfiguration(.connect($0, security as? Options)) })
}
@_cdecl("nw_proxy_config_create_socksv5") public func createSocksProxy(_ endpoint: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((endpoint as? EndpointObject).map { ProxyConfiguration(.socks($0)) })
}
@_cdecl("nw_proxy_config_create_relay") public func createRelayProxy(_ first: AnyObject?, _ second: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((first as? RelayHop).map { ProxyConfiguration(.relay($0, second as? RelayHop)) })
}
@_cdecl("nw_proxy_config_create_oblivious_http")
public func createObliviousProxy(_ relay: AnyObject?, _ path: CText?, _ key: UnsafePointer<UInt8>?, _ count: Int) -> Unmanaged<AnyObject>? {
    guard let relay = relay as? RelayHop, let path, let key else { return nil }
    return owned(ProxyConfiguration(.oblivious(relay, path: String(cString: path), key: Array(UnsafeBufferPointer(start: key, count: count)))))
}
private func change(_ object: AnyObject?, _ body: (inout ProxyConfiguration.Settings) -> Void) { (object as? ProxyConfiguration)?.settings.access(body) }
@_cdecl("nw_proxy_config_set_username_and_password") public func setCredentials(_ object: AnyObject?, _ name: CText?, _ password: CText?) {
    change(object) { ($0.name, $0.password) = (name.map { String(cString: $0) }, password.map { String(cString: $0) }) }
}
@_cdecl("nw_proxy_config_set_failover_allowed") public func setFailover(_ object: AnyObject?, _ isOn: Bool) { change(object) { $0.allowsFailover = isOn } }
@_cdecl("nw_proxy_config_get_failover_allowed") public func failover(_ object: AnyObject?) -> Bool { (object as? ProxyConfiguration)?.settings.value.allowsFailover ?? false }
@_cdecl("nw_proxy_config_add_match_domain") public func addMatch(_ object: AnyObject?, _ domain: CText?) { if let domain { change(object) { $0.matches.append(String(cString: domain)) } } }
@_cdecl("nw_proxy_config_clear_match_domains") public func clearMatches(_ object: AnyObject?) { change(object) { $0.matches = [] } }
@_cdecl("nw_proxy_config_add_excluded_domain") public func addExclusion(_ object: AnyObject?, _ domain: CText?) { if let domain { change(object) { $0.exclusions.append(String(cString: domain)) } } }
@_cdecl("nw_proxy_config_clear_excluded_domains") public func clearExclusions(_ object: AnyObject?) { change(object) { $0.exclusions = [] } }
@_cdecl("nw_proxy_config_enumerate_match_domains") public func eachMatch(_ object: AnyObject?, _ body: @convention(block) (CText) -> Void) {
    (object as? ProxyConfiguration)?.settings.value.matches.forEach { body($0) }
}
@_cdecl("nw_proxy_config_enumerate_excluded_domains") public func eachExclusion(_ object: AnyObject?, _ body: @convention(block) (CText) -> Void) {
    (object as? ProxyConfiguration)?.settings.value.exclusions.forEach { body($0) }
}
