/// What a connection needs from the text of a URL: whom to reach, and what to ask for there.
public struct ResourceAddress: Equatable, Sendable {
    /// In small letters.
    public let scheme: String
    /// As it is written, without the brackets of an IPv6 address.
    public let host: String
    /// The one that is written, or else the scheme's. 0 if there is neither.
    public let port: UInt16
    /// The path and the query, for a request. It begins with a slash.
    public let target: String

    /// `nil` for a text without a scheme.
    public init?(_ text: String) {
        guard let colon = text.firstIndex(of: ":"), let first = text.unicodeScalars.first, first.isASCII, first.properties.isAlphabetic,
              text[..<colon].utf8.allSatisfy({ Self.isSchemeByte($0) }) else { return nil }
        scheme = text[..<colon].lowercased()
        let usual = Self.usualPort(of: scheme)
        var rest = text[text.index(after: colon)...]
        // Without the two slashes there is no authority, as in "mailto:a@b".
        guard rest.hasPrefix("//") else {
            (host, port, target) = ("", 0, "/")
            return
        }
        rest = rest.dropFirst(2)
        let end = rest.firstIndex { $0 == "/" || $0 == "?" || $0 == "#" } ?? rest.endIndex
        var authority = rest[..<end]
        let request = rest[end...].prefix { $0 != "#" }
        target = request.hasPrefix("/") ? String(request) : "/" + request
        if let at = authority.lastIndex(of: "@") { authority = authority[authority.index(after: at)...] }

        var number: Substring = ""
        if authority.hasPrefix("["), let close = authority.firstIndex(of: "]") {
            host = String(authority[authority.index(after: authority.startIndex)..<close])
            let behind = authority[authority.index(after: close)...]
            if behind.hasPrefix(":") { number = behind.dropFirst() }
        } else if let separator = authority.lastIndex(of: ":") {
            host = String(authority[..<separator])
            number = authority[authority.index(after: separator)...]
        } else {
            host = String(authority)
        }
        port = host.isEmpty ? 0 : UInt16(number) ?? usual
    }

    private static func isSchemeByte(_ byte: UInt8) -> Bool {
        switch byte {
        case UInt8(ascii: "a")...UInt8(ascii: "z"), UInt8(ascii: "A")...UInt8(ascii: "Z"), UInt8(ascii: "0")...UInt8(ascii: "9"),
             UInt8(ascii: "+"), UInt8(ascii: "-"), UInt8(ascii: "."): true
        default: false
        }
    }

    /// The port that the servers of a scheme have.
    public static func usualPort(of scheme: String) -> UInt16 {
        switch scheme {
        case "http", "ws": 80
        case "https", "wss": 443
        case "ftp": 21
        default: 0
        }
    }
}
