import Foundation

/// A request or a response of HTTP/1 that a program puts together, or that is read from bytes as they come.
public struct MessageRecord: Equatable, Sendable {
    public let isRequest: Bool
    public private(set) var version: String?
    /// Of a request: the method, and what is asked for as it is sent.
    public private(set) var method: String?, target: String?
    /// Of a response. One without a status line has 200.
    public private(set) var status = 200
    public private(set) var reason: String?
    public private(set) var headers = HTTPHeaders()
    /// `nil` if there is none, not even an empty one.
    public var body: Data?
    /// Whether the empty line after the fields came. It never does for a message that is only put together.
    public private(set) var isComplete = false
    /// What came of the head so far.
    private var pending = Data()
    /// The URL of a request that wasn't read.
    private var madeURL: URL?

    /// An empty message, to be read.
    public init(isRequest: Bool) { self.isRequest = isRequest }

    public init(method: String, url: URL, version: String) {
        isRequest = true
        self.method = HTTPMethod.canonical(method)
        self.version = version
        madeURL = url.absoluteURL
        target = method.uppercased() == "CONNECT" && url.host == nil ? url.absoluteString : Self.target(of: url)
    }

    public init(status: Int, reason: String?, version: String) {
        isRequest = false
        (self.status, self.version) = (status, version)
        self.reason = reason ?? Self.usualReason(status)
    }

    /// The path and query of a URL, as a request names them.
    public static func target(of url: URL) -> String {
        let parts = URLComponents(url: url, resolvingAgainstBaseURL: true)
        let path = parts?.percentEncodedPath ?? ""
        return (path.isEmpty ? "/" : path) + (parts?.percentEncodedQuery.map { "?" + $0 } ?? "")
    }

    /// A value of `nil` takes the field away. A name or a value with a line break in it changes nothing.
    public mutating func set(_ name: String, _ value: String?) {
        let isUsable = !name.isEmpty && !(name + (value ?? "")).utf8.contains { $0 == 13 || $0 == 10 || $0 == 0 } && !name.contains(":")
        if isUsable { headers[name] = value }
    }

    // MARK: Reading

    /// Adds bytes: to the head until it is complete, and then to the body.
    public mutating func append(_ bytes: Data) {
        guard !isComplete else { body = (body ?? Data()) + bytes; return }
        // The end of the head may be split between two pieces.
        let from = max(0, pending.count - 3)
        pending.append(bytes)
        guard let end = Self.endOfHead(pending, from: from) else { return }
        let head = Data(pending.prefix(end.head)), rest = Data(pending.dropFirst(end.body))
        isComplete = true
        // QUIRK: what doesn't begin with a status line counts as the body of a response, all of it. Of a request that doesn't begin with
        // a request line nothing is kept. Observed on macOS 27.0; TestMessages pins it.
        if read(head) { if !rest.isEmpty { body = (body ?? Data()) + rest } } else if !isRequest { body = pending }
        pending = Data()
    }

    /// Where the head ends, and where the body begins.
    private static func endOfHead(_ data: Data, from: Int) -> (head: Int, body: Int)? {
        let bytes = Array(data)
        // Without any fields the empty line comes first.
        if from == 0 {
            if bytes.first == 10 { return (0, 1) }
            if bytes.starts(with: [13, 10]) { return (0, 2) }
        }
        var index = from
        while index < bytes.count {
            if bytes[index] == 10 {
                if index + 1 < bytes.count, bytes[index + 1] == 10 { return (index, index + 2) }
                if index + 2 < bytes.count, bytes[index + 1] == 13, bytes[index + 2] == 10 { return (index, index + 3) }
            }
            index += 1
        }
        return nil
    }

    private mutating func read(_ head: Data) -> Bool {
        var lines = Self.text(head).unicodeScalars.split(separator: "\n", omittingEmptySubsequences: false).map { line in
            String(line.last == "\r" ? line.dropLast() : line)
        }
        if startLine == nil {
            guard !lines.isEmpty, readStart(lines.removeFirst()) else { return false }
        }
        var fields: [(name: String, value: String)] = []
        for line in lines {
            if let first = line.first, first == " " || first == "\t" {
                // The value goes on.
                if !fields.isEmpty { fields[fields.count - 1].value += " " + HTTPHeaders.trimmed(line) }
            } else if let colon = line.firstIndex(of: ":"), colon != line.startIndex {
                fields.append((HTTPHeaders.trimmed(line[..<colon]), HTTPHeaders.trimmed(line[line.index(after: colon)...])))
            }
        }
        for field in fields { headers.add(field.value, to: field.name, separator: ", ") }
        return true
    }

    private mutating func readStart(_ line: String) -> Bool {
        if isRequest {
            let words = line.split(separator: " ")
            guard words.count >= 3, let last = words.last, Self.isVersion(last) else { return false }
            (method, version) = (String(words[0]), String(last))
            target = words[1..<(words.count - 1)].joined(separator: " ")
            return true
        }
        let words = line.split(separator: " ", maxSplits: 2, omittingEmptySubsequences: false)
        guard words.count >= 2, Self.isVersion(words[0]), words[1].utf8.count == 3, let status = Int(words[1]), status >= 0 else { return false }
        (version, self.status, reason) = (String(words[0]), status, words.count > 2 ? String(words[2]) : nil)
        return true
    }

    private static func isVersion(_ text: Substring) -> Bool {
        let bytes = Array(text.utf8)
        return bytes.count == 8 && bytes.starts(with: "HTTP/".utf8) && (48...57).contains(bytes[5]) && bytes[6] == 46 && (48...57).contains(bytes[7])
    }

    /// Every byte is a letter of Latin-1, so that a message is written as it was read.
    private static func text(_ data: Data) -> String { String(data: data, encoding: .isoLatin1) ?? "" }

    // MARK: Writing

    /// The first line, without its end. An empty message has none.
    public var startLine: String? {
        guard let version else { return nil }
        if isRequest { return "\(method ?? "") \(isAbsolute ? Self.withoutHost(target ?? "/") : target ?? "/") \(version)" }
        // QUIRK: only the last three digits of a number are written. Observed on macOS 27.0; TestMessages pins it.
        let number = String(abs(status) % 1000), digits = String(repeating: "0", count: 3 - number.count) + number
        return "\(version) \(digits)" + (reason.map { " " + $0 } ?? "")
    }

    private var isAbsolute: Bool { target?.contains("://") == true && target?.hasPrefix("/") == false }
    private static func withoutHost(_ text: String) -> String { URL(string: text).map(target(of:)) ?? text }

    /// The whole message, or `nil` for a request that has no first line.
    ///
    /// QUIRK: a response without one is written as empty, whatever it holds. Observed on macOS 27.0; TestMessages pins it.
    public var bytes: Data? {
        guard let startLine else { return isRequest ? nil : Data("\r\n\r\n".utf8) }
        // The host comes first (RFC 9110, section 7.2).
        let fields = headers.fields.filter { $0.name == "Host" } + headers.fields.filter { $0.name != "Host" }
        let text = startLine + "\r\n" + fields.map { "\($0.name): \($0.value)\r\n" }.joined() + "\r\n"
        return (text.data(using: .isoLatin1) ?? Data(text.utf8)) + (body ?? Data())
    }

    /// The URL of a request. If it was read, that is what it asks for, at the host it names.
    ///
    /// QUIRK: a request that names no host has a URL at "fake://host/". Observed on macOS 27.0; TestMessages pins it.
    public var url: URL? {
        if let madeURL { return madeURL }
        guard isRequest, let target, let method else { return nil }
        if isAbsolute || method == "CONNECT" { return URL(string: target) }
        let base = headers["Host"].flatMap { URL(string: "http://\($0)/") } ?? URL(string: "fake://host/")
        return URL(string: target, relativeTo: base) ?? target.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed).flatMap { URL(string: $0, relativeTo: base) }
    }

    // MARK: Status

    /// What is usually written after a status (RFC 9110). An unknown one gets the words of its class.
    public static func usualReason(_ status: Int) -> String {
        if let known = reasons[status] { return known }
        switch status {
        case ..<200: return "Continue"
        case ..<300: return "OK"
        case ..<400: return "Multiple Choices"
        case ..<500: return "Bad Request"
        default: return "Internal Server Error"
        }
    }

    private static let reasons = [
        100: "Continue", 101: "Switching Protocols", 200: "OK", 201: "Created", 202: "Accepted", 203: "Non-Authoritative Information", 204: "No Content",
        205: "Reset Content", 206: "Partial Content", 300: "Multiple Choices", 301: "Moved Permanently", 302: "Found", 303: "See Other", 304: "Not Modified",
        305: "Use Proxy", 307: "Temporary Redirect", 308: "Permanent Redirect", 400: "Bad Request", 401: "Unauthorized", 402: "Payment Required",
        403: "Forbidden", 404: "Not Found", 405: "Method Not Allowed", 406: "Not Acceptable", 407: "Proxy Authentication Required", 408: "Request Timeout",
        409: "Conflict", 410: "Gone", 411: "Length Required", 412: "Precondition Failed", 413: "Content Too Large", 414: "URI Too Long",
        415: "Unsupported Media Type", 416: "Range Not Satisfiable", 417: "Expectation Failed", 421: "Misdirected Request", 422: "Unprocessable Content",
        426: "Upgrade Required", 500: "Internal Server Error", 501: "Not Implemented", 502: "Bad Gateway", 503: "Service Unavailable", 504: "Gateway Timeout",
        505: "HTTP Version Not Supported",
    ]
}
