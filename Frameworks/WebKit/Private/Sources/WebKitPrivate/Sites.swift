/// Names of sites, and what belongs to which.
public enum Sites {
    /// The schemes that web views load by themselves.
    ///
    /// QUIRK: `applewebdata` is one, too. As Apple's on macOS 27.0; `schemes` pins it.
    private static let native: Set = ["about", "applewebdata", "blob", "data", "file", "ftp", "http", "https", "javascript", "ws", "wss"]

    public static func isNative(scheme: String) -> Bool { native.contains(scheme.lowercased()) }

    /// Whether it can be a scheme by RFC 3986.
    public static func isValid(scheme: String) -> Bool {
        guard let first = scheme.unicodeScalars.first, first.isASCII, first.properties.isAlphabetic else { return false }
        return scheme.unicodeScalars.allSatisfy { $0.isASCII && ($0.properties.isAlphabetic || $0.properties.numericType != nil || "+-.".unicodeScalars.contains($0)) }
    }

    /// The part of a host's name that somebody registered. Below countries' domains, usual names such as `co` are known as not that part.
    public static func registered(host: String) -> String {
        let host = host.hasPrefix(".") ? String(host.dropFirst()) : host
        let labels = host.split(separator: ".")
        guard labels.count > 2, !host.contains(":"), !host.allSatisfy({ $0.isNumber || $0 == "." }) else { return host }
        let isShared = labels.last!.count == 2 && shared.contains(String(labels[labels.count - 2]))
        return labels.suffix(isShared ? 3 : 2).joined(separator: ".")
    }
    private static let shared: Set = ["ac", "co", "com", "edu", "gob", "gov", "go", "ltd", "mil", "ne", "net", "nom", "or", "org", "plc", "sch"]

    /// Whether a cookie goes with a request, by RFC 6265.
    ///
    /// QUIRK: this machine counts as safe without encryption. As Apple's on macOS 27.0; `cookies` pins it.
    public static func sends(domain: String, path: String, isSecure: Bool, toHost host: String, path requested: String, isEncrypted: Bool) -> Bool {
        let host = host.lowercased(), domain = domain.lowercased(), requested = requested.isEmpty ? "/" : requested
        if isSecure, !isEncrypted, !["localhost", "127.0.0.1", "::1"].contains(host) { return false }
        guard domain.hasPrefix(".") ? host == domain.dropFirst() || host.hasSuffix(domain) : host == domain else { return false }
        return requested == path || requested.hasPrefix(path.hasSuffix("/") ? path : path + "/")
    }
}
