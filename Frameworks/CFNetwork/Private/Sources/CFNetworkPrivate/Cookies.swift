import Foundation

/// A cookie, and the rules for reading and matching it.
public struct Cookie: Equatable, Sendable {
    public var name: String
    public var value: String
    /// Begins with a dot when the cookie is for subdomains too.
    public var domain: String
    public var path: String
    public var version = 0
    public var expires: Date?
    public var isSecure = false
    public var isHTTPOnly = false
    public var sameSite: String?
    public var comment: String?
    public var commentURL: String?
    public var ports: [Int]?
    public var created: Date

    /// QUIRK: no cookie lives longer than this from when it is made. Observed with NSHTTPCookie on macOS 27.0; `cookieLifetimes()` in the
    /// private tests pins it.
    public static let longestLife: TimeInterval = 400 * 86400

    public init(name: String, value: String, domain: String, path: String, expires: Date? = nil, now: Date = Date()) {
        (self.name, self.value, self.domain, self.path, created) = (name, value, domain, path, now)
        self.expires = expires.map { min($0, now + Self.longestLife) }
    }

    public var isSessionOnly: Bool { expires == nil }
    public func isExpired(at now: Date) -> Bool { expires.map { $0 <= now } ?? false }

    /// Whether another cookie would take this one's place.
    public func replaces(_ other: Cookie) -> Bool {
        name == other.name && domain.lowercased() == other.domain.lowercased() && path == other.path
    }

    /// Whether a request to a URL sends the cookie.
    public func matches(host: String, path requestPath: String, isSecure secure: Bool, port: Int? = nil) -> Bool {
        (secure || !isSecure) && Self.domain(domain, matches: host) && Self.path(path, matches: requestPath)
            && (ports == nil || port == nil || ports == [0] || ports!.contains(port!))
    }

    static func domain(_ domain: String, matches host: String) -> Bool {
        let domain = domain.lowercased(), host = host.lowercased()
        return domain.hasPrefix(".") ? host == domain.dropFirst() || host.hasSuffix(domain) : host == domain
    }

    static func path(_ path: String, matches request: String) -> Bool {
        let request = request.isEmpty ? "/" : request
        guard request.hasPrefix(path) else { return false }
        return request.count == path.count || path.hasSuffix("/") || request.dropFirst(path.count).first == "/"
    }

    /// The path of a cookie that has none: the directory of the URL's.
    static func defaultPath(_ path: String) -> String {
        guard path.hasPrefix("/"), let slash = path.lastIndex(of: "/"), slash != path.startIndex else { return "/" }
        return String(path[..<slash])
    }

    static func isAddress(_ host: String) -> Bool {
        host.contains(":") || host.split(separator: ".").count == 4 && host.allSatisfy { $0 == "." || $0.isNumber }
    }

    /// The value of the Cookie field for these.
    public static func header(_ cookies: [Cookie]) -> String { cookies.map { $0.name + "=" + $0.value }.joined(separator: "; ") }

    // MARK: Reading

    /// The cookies of a Set-Cookie field. Several can be in one, with commas between them.
    public static func parse(_ field: String, host: String, path: String, isSecure: Bool, now: Date = Date()) -> [Cookie] {
        separate(field).compactMap { parseOne($0, host: host, path: path, isSecure: isSecure, now: now) }
    }

    /// A comma ends a cookie only when a name and an equals sign follow it: dates have commas too.
    static func separate(_ field: String) -> [String] {
        var result: [String] = []
        for piece in HTTPHeaders.split(field, by: ",") {
            let name = piece.prefix { $0 != "=" && $0 != ";" }
            let startsCookie = piece.dropFirst(name.count).first == "=" && !name.isEmpty && name.utf8.allSatisfy(HTTPHeaders.isToken)
            if result.isEmpty || startsCookie { result.append(piece) } else { result[result.count - 1] += ", " + piece }
        }
        return result
    }

    private static func parseOne(_ text: String, host: String, path: String, isSecure: Bool, now: Date) -> Cookie? {
        let pieces = HTTPHeaders.split(text, by: ";")
        let first = halves(pieces[0])
        guard !first.name.isEmpty, let value = first.value else { return nil }
        var cookie = Cookie(name: first.name, value: value, domain: host, path: defaultPath(path), now: now)
        var expires: Date?, age: Double?
        for piece in pieces.dropFirst() {
            let (name, value) = halves(piece)
            let plain = HTTPHeaders.unquoted(value ?? "")
            switch name.lowercased() {
            case "domain" where !plain.isEmpty: cookie.domain = plain.hasPrefix(".") || isAddress(plain) ? plain : "." + plain
            case "path" where !plain.isEmpty: cookie.path = plain
            case "expires": expires = HTTPDate.date(plain)
            case "max-age": age = Double(plain)
            case "secure": cookie.isSecure = true
            case "httponly": cookie.isHTTPOnly = true
            case "samesite": cookie.sameSite = plain.lowercased()
            case "version": cookie.version = Int(plain) ?? 0
            case "comment": cookie.comment = plain
            case "commenturl": cookie.commentURL = plain
            case "port": cookie.ports = ports(plain, isQuoted: value?.hasPrefix("\"") == true)
            default: break
            }
        }
        if let date = age.map({ now + max(0, $0) }) ?? expires { cookie.expires = min(date, now + longestLife) }
        // QUIRK: a secure cookie from a server that isn't isn't taken. Observed on macOS 27.0; `cookieParsing()` pins it.
        return cookie.isSecure && !isSecure ? nil : cookie
    }

    /// QUIRK: a quoted list of ports reads as port 0. Observed on macOS 27.0; `cookieParsing()` pins it.
    private static func ports(_ text: String, isQuoted: Bool) -> [Int] {
        isQuoted && text.contains(",") ? [0] : text.split(separator: ",").compactMap { Int(HTTPHeaders.trimmed($0)) }
    }

    private static func halves(_ text: String) -> (name: String, value: String?) {
        guard let equals = text.firstIndex(of: "=") else { return (text, nil) }
        return (HTTPHeaders.trimmed(text[..<equals]), HTTPHeaders.trimmed(text[text.index(after: equals)...]))
    }
}

/// The cookies of a storage.
public struct CookieJar: Sendable {
    /// Which cookies are taken from responses, numbered as NSHTTPCookieAcceptPolicy is.
    public enum Policy: Int, Sendable { case always, never, mainDocument, currentMainDocument }

    public private(set) var cookies: [Cookie] = []
    public var policy = Policy.mainDocument

    public init(cookies: [Cookie] = []) { self.cookies = cookies }

    /// Keeps a cookie in place of the one it replaces; one that is already over only removes that.
    public mutating func set(_ cookie: Cookie, now: Date = Date()) {
        cookies.removeAll { cookie.replaces($0) || $0.isExpired(at: now) }
        if !cookie.isExpired(at: now) { cookies.append(cookie) }
    }

    /// Keeps the cookies of a response, as the policy allows. `mainHost` is the host of the page the response is for.
    public mutating func set(_ new: [Cookie], host: String?, mainHost: String?, now: Date = Date()) {
        guard policy != .never else { return }
        for cookie in new {
            if let host, !Cookie.domain(cookie.domain, matches: host) { continue }
            // A whole top-level domain can't have cookies.
            if cookie.domain.hasPrefix("."), !cookie.domain.dropFirst().contains(".") { continue }
            if policy != .always, let mainHost, let host, Self.site(host) != Self.site(mainHost) { continue }
            set(cookie, now: now)
        }
    }

    public mutating func delete(_ cookie: Cookie) { cookies.removeAll { cookie.replaces($0) } }
    public mutating func removeAll(since date: Date) { cookies.removeAll { $0.created >= date } }
    public mutating func removeSessionCookies() { cookies.removeAll(where: \.isSessionOnly) }

    /// The cookies to send, those with the longest paths first.
    public func cookies(host: String, path: String, isSecure: Bool, port: Int? = nil, now: Date = Date()) -> [Cookie] {
        cookies.enumerated().filter { !$1.isExpired(at: now) && $1.matches(host: host, path: path, isSecure: isSecure, port: port) }
            .sorted { ($1.element.path.count, $0.offset) < ($0.element.path.count, $1.offset) }.map(\.element)
    }

    /// The last two names of a host, which stand for its site: there is no list of public suffixes here.
    static func site(_ host: String) -> String {
        Cookie.isAddress(host) ? host : host.lowercased().split(separator: ".").suffix(2).joined(separator: ".")
    }
}
