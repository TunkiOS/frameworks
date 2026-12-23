import Foundation

/// The fields of a request or a response. Names are found without regard to case, and keep the case they were last set with.
public struct HTTPHeaders: Equatable, Sendable {
    public private(set) var fields: [(name: String, value: String)] = []

    public init() {}
    public init(_ values: [String: String]) {
        for (name, value) in values.sorted(by: { $0.key < $1.key }) { self[name] = value }
    }

    public subscript(name: String) -> String? {
        get { index(name).map { fields[$0].value } }
        set {
            let place = index(name)
            switch (place, newValue) {
            case (let place?, let value?): fields[place] = (Self.canonicalName(name), value)
            case (let place?, nil): fields.remove(at: place)
            case (nil, let value?): fields.append((Self.canonicalName(name), value))
            case (nil, nil): break
            }
        }
    }

    /// Adds a value to those the field has, after a separator.
    public mutating func add(_ value: String, to name: String, separator: String = ",") {
        self[name] = self[name].map { $0 + separator + value } ?? value
    }

    public var dictionary: [String: String] { Dictionary(fields.map { ($0.name, $0.value) }, uniquingKeysWith: { $1 }) }
    public var isEmpty: Bool { fields.isEmpty }
    public static func == (a: Self, b: Self) -> Bool { a.dictionary == b.dictionary }

    private func index(_ name: String) -> Int? {
        let name = name.lowercased()
        return fields.firstIndex { $0.name.lowercased() == name }
    }

    /// QUIRK: the names HTTP defines are written the usual way whatever case they are given in; other names are kept. Observed with
    /// NSMutableURLRequest and NSHTTPURLResponse on macOS 27.0; `headers()` in the private tests pins it.
    public static func canonicalName(_ name: String) -> String { known[name.lowercased()] ?? name }

    private static let known: [String: String] = Dictionary(uniqueKeysWithValues: [
        "Accept", "Accept-Charset", "Accept-Encoding", "Accept-Language", "Accept-Ranges", "Age", "Allow", "Authorization", "Cache-Control",
        "Connection", "Content-Disposition", "Content-Encoding", "Content-Language", "Content-Length", "Content-Location", "Content-Range",
        "Content-Type", "Cookie", "Date", "ETag", "Expect", "Expires", "From", "Host", "If-Match", "If-Modified-Since", "If-None-Match",
        "If-Range", "If-Unmodified-Since", "Last-Modified", "Location", "Max-Forwards", "Pragma", "Proxy-Authenticate",
        "Proxy-Authorization", "Range", "Referer", "Retry-After", "Server", "Set-Cookie", "TE", "Trailer", "Transfer-Encoding", "Upgrade",
        "User-Agent", "Vary", "Via", "Warning", "WWW-Authenticate",
    ].map { ($0.lowercased(), $0) })

    /// Whether a field can be sent: a name of token characters, and a value that can't start another line.
    public static func isValid(name: String, value: String) -> Bool {
        !name.isEmpty && name.utf8.allSatisfy(isToken) && !value.utf8.contains { $0 == 10 || $0 == 13 || $0 == 0 }
    }

    static func isToken(_ byte: UInt8) -> Bool {
        switch byte {
        case 48...57, 65...90, 97...122: return true
        default: return "!#$%&'*+-.^_`|~".utf8.contains(byte)
        }
    }

    /// The pieces between separators, leaving those inside quotes alone.
    static func split(_ text: String, by separator: Character) -> [String] {
        var pieces = [""], isQuoted = false, isEscaped = false
        for character in text {
            if character == separator, !isQuoted { pieces.append(""); continue }
            if isEscaped { isEscaped = false } else if character == "\"" { isQuoted.toggle() } else if character == "\\", isQuoted { isEscaped = true }
            pieces[pieces.count - 1].append(character)
        }
        return pieces.map(trimmed)
    }

    static func trimmed(_ text: some StringProtocol) -> String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// A quoted string without its quotes and escapes; other text as it is.
    static func unquoted(_ text: String) -> String {
        guard text.count >= 2, text.first == "\"", text.last == "\"" else { return text }
        var result = "", isEscaped = false
        for character in text.dropFirst().dropLast() {
            if character == "\\", !isEscaped { isEscaped = true } else { result.append(character); isEscaped = false }
        }
        return result
    }

    /// The directives of a field such as Cache-Control, with lower-case names.
    static func directives(_ text: String?) -> [String: String] {
        var result: [String: String] = [:]
        for piece in split(text ?? "", by: ",") where !piece.isEmpty {
            let halves = piece.split(separator: "=", maxSplits: 1).map(trimmed)
            if let name = halves.first { result[name.lowercased()] = halves.count > 1 ? unquoted(halves[1]) : "" }
        }
        return result
    }
}

/// What a method is sent as.
public enum HTTPMethod {
    /// QUIRK: the usual methods become upper-case, and others are kept. Observed with NSMutableURLRequest on macOS 27.0; `methods()` in
    /// the private tests pins it.
    public static func canonical(_ method: String) -> String {
        let upper = method.uppercased()
        return ["GET", "HEAD", "POST", "PUT", "DELETE", "CONNECT", "OPTIONS", "TRACE", "PATCH"].contains(upper) ? upper : method
    }
    /// Whether sending it twice does what sending it once does, so that a lost connection can be tried again.
    public static func isIdempotent(_ method: String) -> Bool { ["GET", "HEAD", "PUT", "DELETE", "OPTIONS", "TRACE"].contains(method) }
}
