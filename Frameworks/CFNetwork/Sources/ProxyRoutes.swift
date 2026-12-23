import CFNetworkPrivate
import Foundation

// The routes go to Proxies.m as arrays: a kind, which is the end of the name of a proxy type's constant, and then a host and a port, or a
// script or its address.

private func plain(_ route: ProxyRoute) -> NSArray {
    switch route {
    case .direct: return ["None"]
    case .http(let host, let port): return ["HTTP", host, port]
    case .https(let host, let port): return ["HTTPS", host, port]
    case .ftp(let host, let port): return ["FTP", host, port]
    case .socks(let host, let port): return ["SOCKS", host, port]
    case .scriptAt(let address): return ["AutoConfigurationURL", address]
    case .script(let text): return ["AutoConfigurationJavaScript", text]
    }
}

/// The routes to a URL with settings that have the keys of `kCFNetworkProxies…`.
@_cdecl("CFNProxyRoutes")
func proxyRoutes(_ url: NSURL, _ settings: NSDictionary) -> NSArray {
    func isOn(_ key: String) -> Bool { (settings[key] as? NSNumber)?.boolValue ?? false }
    func server(_ kind: String) -> ProxyRules.Server? {
        guard isOn(kind + "Enable"), let host = settings[kind + "Proxy"] as? String, !host.isEmpty else { return nil }
        return ProxyRules.Server(host: host, port: (settings[kind + "Port"] as? NSNumber)?.intValue)
    }
    var rules = ProxyRules()
    (rules.http, rules.https, rules.ftp, rules.socks) = (server("HTTP"), server("HTTPS"), server("FTP"), server("SOCKS"))
    if isOn("ProxyAutoConfigEnable") {
        rules.scriptAddress = settings["ProxyAutoConfigURLString"] as? String
        rules.script = settings["ProxyAutoConfigJavaScript"] as? String
    }
    rules.exceptions = settings["ExceptionsList"] as? [String] ?? []
    rules.excludesSimpleNames = isOn("ExcludeSimpleHostnames")
    return rules.routes(scheme: url.scheme ?? "", host: url.host ?? "").map(plain) as NSArray
}

@_cdecl("CFNProxyAnswer")
func proxyAnswer(_ answer: NSString) -> NSArray { ProxyRules.routes(answer: answer as String).map(plain) as NSArray }
@_cdecl("CFNProxyFunctions")
func proxyFunctions() -> NSString { ProxyRules.scriptFunctions as NSString }
@_cdecl("CFNProxyURL")
func proxyURL(_ url: NSURL) -> NSString { ProxyRules.shortened(url as URL) as NSString }
