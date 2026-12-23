import Foundation

/// A way to a server: straight, through a proxy, or as a script says.
@frozen public enum ProxyRoute: Equatable, Sendable {
    case direct
    case http(host: String, port: Int), https(host: String, port: Int), ftp(host: String, port: Int), socks(host: String, port: Int)
    case scriptAt(String), script(String)
}

/// Which proxies the settings of a network name for a URL.
public struct ProxyRules: Equatable, Sendable {
    public struct Server: Equatable, Sendable {
        public let host: String, port: Int?
        public init(host: String, port: Int?) { (self.host, self.port) = (host, port) }
    }
    public var http, https, ftp, socks: Server?
    public var scriptAddress, script: String?
    /// Hosts to go to straight: a name, a name's end after a star, or a range of addresses such as `10.0.0.0/8`.
    public var exceptions: [String] = []
    public var excludesSimpleNames = false

    public init() {}

    /// The ways to try, in order.
    public func routes(scheme: String, host: String) -> [ProxyRoute] {
        guard !isExcepted(host.lowercased()) else { return [.direct] }
        var routes: [ProxyRoute] = []
        if let scriptAddress { routes.append(.scriptAt(scriptAddress)) } else if let script { routes.append(.script(script)) }
        switch scheme.lowercased() {
        case "http": if let http { routes.append(.http(host: http.host, port: http.port ?? 80)) }
        case "https": if let https { routes.append(.https(host: https.host, port: https.port ?? 443)) }
        case "ftp": if let ftp { routes += [.http(host: ftp.host, port: ftp.port ?? 21), .ftp(host: ftp.host, port: ftp.port ?? 21)] }
        default: break
        }
        if let socks { routes.append(.socks(host: socks.host, port: socks.port ?? 1080)) }
        // A script alone may fail, so that there is a way without it.
        if !routes.contains(where: { if case .scriptAt = $0 { false } else if case .script = $0 { false } else { true } }) { routes.append(.direct) }
        return routes
    }

    private func isExcepted(_ host: String) -> Bool {
        if host == "localhost" || host == "::1" || Self.number(host).map({ $0 >> 24 == 127 }) == true { return true }
        if excludesSimpleNames, !host.contains("."), !host.contains(":") { return true }
        return exceptions.contains { exception in
            let pattern = exception.lowercased()
            if pattern.hasPrefix("*") { return host.hasSuffix(pattern.dropFirst()) }
            if let slash = pattern.firstIndex(of: "/"), let address = Self.number(host), let bits = Int(pattern[pattern.index(after: slash)...]), (0...32).contains(bits) {
                // The end of the range's address may be left out.
                let parts = pattern[..<slash].split(separator: "."), whole = (parts + Array(repeating: "0", count: max(0, 4 - parts.count))).joined(separator: ".")
                return Self.number(whole).map { bits == 0 || ($0 ^ address) >> (32 - bits) == 0 } ?? false
            }
            return host == pattern
        }
    }

    private static func number(_ address: String) -> UInt32? {
        let parts = address.split(separator: ".", omittingEmptySubsequences: false).map { UInt8($0) }
        guard parts.count == 4 else { return nil }
        return parts.reduce(UInt32?(0)) { whole, part in whole.flatMap { whole in part.map { whole << 8 | UInt32($0) } } }
    }

    // MARK: Scripts

    /// What a script's answer names: `DIRECT`, `PROXY host:port` or `SOCKS host:port`, with semicolons between.
    ///
    /// QUIRK: other words, such as `HTTPS` and `SOCKS5`, are left out. Observed on macOS 27.0; TestProxies pins it.
    public static func routes(answer: String) -> [ProxyRoute] {
        answer.split(separator: ";").compactMap { item in
            let words = item.split { $0 == " " || $0 == "\t" }
            guard let kind = words.first?.uppercased() else { return nil }
            if kind == "DIRECT" { return .direct }
            guard kind == "PROXY" || kind == "SOCKS", words.count > 1 else { return nil }
            var host = words[1], port = 80
            // An IPv6 address is in brackets.
            if let colon = host.lastIndex(of: ":"), host.last != "]" { (host, port) = (host[..<colon], Int(host[host.index(after: colon)...]) ?? 0) }
            if host.first == "[", host.last == "]" { host = host.dropFirst().dropLast() }
            return kind == "PROXY" ? .http(host: String(host), port: port) : .socks(host: String(host), port: port)
        }
    }

    /// The URL that a script is asked about. It isn't told the path and the query.
    public static func shortened(_ url: URL) -> String {
        guard let scheme = url.scheme, let host = url.host else { return url.absoluteString }
        return "\(scheme)://\(host.contains(":") ? "[\(host)]" : host)\(url.port.map { ":\($0)" } ?? "")/"
    }

    /// What every script finds already defined, over the native function `dnsResolve`: the functions of Netscape's description of proxy
    /// auto-configuration files.
    public static let scriptFunctions = #"""
    function isPlainHostName(host) { return host.indexOf(".") < 0; }
    function dnsDomainIs(host, domain) { return host.length >= domain.length && host.slice(host.length - domain.length) == domain; }
    function localHostOrDomainIs(host, name) { return host == name || (isPlainHostName(host) && name.indexOf(host + ".") == 0); }
    function isResolvable(host) { return dnsResolve(host) != null; }
    function dnsDomainLevels(host) { return host.split(".").length - 1; }
    function myIpAddress() { return "127.0.0.1"; }
    function isInNet(host, network, mask) {
        function bits(text) { return text.split(".").reduce(function (whole, part) { return (whole * 256 + Number(part)) >>> 0; }, 0); }
        var address = /^\d+(\.\d+){3}$/.test(host) ? host : dnsResolve(host);
        return address != null && ((bits(address) ^ bits(network)) & bits(mask)) == 0;
    }
    function shExpMatch(text, pattern) {
        var quoted = pattern.replace(/[.+^${}()|\[\]\\]/g, "\\$&").replace(/\*/g, ".*").replace(/\?/g, ".");
        return new RegExp("^" + quoted + "$").test(text);
    }
    var weekdayRange, dateRange, timeRange;
    (function () {
        var days = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"];
        var months = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"];
        // The arguments without a "GMT" at the end, and the time now, in the zone that is meant.
        function read(given) {
            var values = Array.prototype.slice.call(given), isGMT = values[values.length - 1] == "GMT", now = new Date();
            if (isGMT) values.pop(); else now = new Date(now.getTime() - now.getTimezoneOffset() * 60000);
            return { values: values, now: now };
        }
        // Whether something is between two others, of which the second can come before the first in the next round.
        function isBetween(value, first, last) { return first <= last ? first <= value && value <= last : value >= first || value <= last; }
        weekdayRange = function () {
            var it = read(arguments), first = days.indexOf(it.values[0]), last = it.values.length > 1 ? days.indexOf(it.values[1]) : first;
            return first >= 0 && last >= 0 && isBetween(it.now.getUTCDay(), first, last);
        };
        timeRange = function () {
            var it = read(arguments), v = it.values, half = v.length / 2;
            function seconds(parts, filler) { return Number(parts[0]) * 3600 + (parts.length > 1 ? Number(parts[1]) : filler) * 60 + (parts.length > 2 ? Number(parts[2]) : filler); }
            var now = seconds([it.now.getUTCHours(), it.now.getUTCMinutes(), it.now.getUTCSeconds()], 0);
            if (v.length == 1) return it.now.getUTCHours() == Number(v[0]);
            if (half != 1 && half != 2 && half != 3) return false;
            return isBetween(now, seconds(v.slice(0, half), 0), seconds(v.slice(half), half == 3 ? 0 : 59));
        };
        dateRange = function () {
            var it = read(arguments), v = it.values, half = Math.max(1, Math.floor(v.length / 2));
            // A day, a month and a year, as far as they are given, make one number.
            function number(parts, values) {
                return parts.reduce(function (whole, part) {
                    if (typeof part == "string") return whole + (values ? values.month : months.indexOf(part)) * 100;
                    return whole + (part > 31 ? (values ? values.year : part) * 10000 : values ? values.day : part);
                }, 0);
            }
            var today = { day: it.now.getUTCDate(), month: it.now.getUTCMonth(), year: it.now.getUTCFullYear() };
            var first = v.slice(0, half), last = v.length > 1 ? v.slice(half) : first;
            return isBetween(number(first, today), number(first), number(last));
        };
    })();
    """#
}
