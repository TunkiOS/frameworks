import Foundation

/// A request as it goes to a server.
public enum HTTPRequestMessage {
    /// The first line and the fields. Fields that can't be sent are left out.
    public static func head(method: String, target: String, headers: HTTPHeaders) -> Data {
        var text = "\(method) \(target.isEmpty ? "/" : target) HTTP/1.1\r\n"
        for field in headers.fields where HTTPHeaders.isValid(name: field.name, value: field.value) { text += "\(field.name): \(field.value)\r\n" }
        return Data((text + "\r\n").utf8)
    }

    /// The Host field: the port is left out when it is the scheme's own.
    public static func host(_ host: String, port: Int?, isSecure: Bool) -> String {
        let name = host.contains(":") && !host.hasPrefix("[") ? "[\(host)]" : host
        return port == nil || port == (isSecure ? 443 : 80) ? name : "\(name):\(port!)"
    }

    /// A piece of a body whose length isn't known before it is sent.
    public static func chunk(_ data: Data) -> Data { Data((String(data.count, radix: 16) + "\r\n").utf8) + data + Data("\r\n".utf8) }
    public static let lastChunk = Data("0\r\n\r\n".utf8)
}

/// Reads a response as it comes, in pieces of any size.
public struct HTTPResponseReader: Sendable {
    public struct Head: Equatable, Sendable {
        public var status: Int
        public var reason: String
        public var version: String
        public var headers: HTTPHeaders
        /// How many bytes it came in.
        public var size: Int
        /// Whether the server takes another request after this response.
        public var keepsAlive: Bool
    }
    @frozen public enum Event: Equatable, Sendable {
        /// A response before the real one, such as 100 Continue.
        case informational(Head)
        case head(Head)
        case data(Data)
        /// The body is complete; `rest` is what came after it.
        case end(rest: Data)
    }
    public enum Failure: Error, Equatable { case lost, badResponse }

    private enum State: Equatable { case head, length(Int64), chunkSize, chunk(Int64), chunkEnd, trailer, untilClose, done }
    private var state = State.head
    private var buffer = Data()
    private let method: String
    private static let largestHead = 1 << 20

    /// The method matters: the response to HEAD has no body, whatever its fields say.
    public init(method: String) { self.method = method }

    public var isDone: Bool { state == .done }
    public var hasStarted: Bool { state != .head || !buffer.isEmpty }

    public mutating func read(_ data: Data) throws -> [Event] {
        buffer.append(data)
        var events: [Event] = []
        while try step(&events) {}
        return events
    }

    /// The connection closed.
    public mutating func close() throws -> [Event] {
        switch state {
        case .done: return []
        case .untilClose: state = .done; return [.end(rest: Data())]
        case .head where !buffer.isEmpty && !Self.mayBeHead(buffer): return try oldResponse(isClosed: true)
        default: throw Failure.lost
        }
    }

    private static func mayBeHead(_ data: Data) -> Bool { data.prefix(5).elementsEqual("HTTP/".utf8.prefix(data.count)) }

    /// QUIRK: an answer that doesn't begin as HTTP is a body alone, with status 200, as HTTP/0.9 had it. Observed with NSURLSession on
    /// macOS 27.0; `messageWithoutHead()` in the private tests pins it.
    private mutating func oldResponse(isClosed: Bool) throws -> [Event] {
        let head = Head(status: 200, reason: "", version: "HTTP/0.9", headers: HTTPHeaders(), size: 0, keepsAlive: false)
        defer { buffer = Data(); state = isClosed ? .done : .untilClose }
        return [.head(head), .data(buffer)] + (isClosed ? [.end(rest: Data())] : [])
    }

    private mutating func step(_ events: inout [Event]) throws -> Bool {
        switch state {
        case .done: return false
        case .head:
            guard !buffer.isEmpty else { return false }
            guard Self.mayBeHead(buffer) else { events += try oldResponse(isClosed: false); return false }
            guard let end = Self.endOfHead(buffer) else {
                if buffer.count > Self.largestHead { throw Failure.badResponse }
                return false
            }
            var head = try Self.parse(buffer.prefix(end))
            buffer = Data(buffer.dropFirst(end))
            if (100..<200).contains(head.status), head.status != 101 { events.append(.informational(head)); return true }
            state = body(of: head)
            if state == .untilClose { head.keepsAlive = false }
            events.append(.head(head))
            if state == .length(0) || head.status == 101 { finish(&events) }
            return state != .done
        case .length(let left), .chunk(let left):
            guard !buffer.isEmpty else { return false }
            let piece = Data(buffer.prefix(Int(clamping: left)))
            buffer = Data(buffer.dropFirst(piece.count))
            events.append(.data(piece))
            let rest = left - Int64(piece.count)
            if case .chunk = state { state = rest == 0 ? .chunkEnd : .chunk(rest) } else { state = .length(rest); if rest == 0 { finish(&events) } }
            return true
        case .untilClose:
            if !buffer.isEmpty { events.append(.data(buffer)); buffer = Data() }
            return false
        case .chunkSize:
            guard let line = try takeLine() else { return false }
            guard let size = Int64(HTTPHeaders.trimmed(line.prefix { $0 != ";" }), radix: 16), size >= 0 else { throw Failure.badResponse }
            state = size == 0 ? .trailer : .chunk(size)
            return true
        case .chunkEnd:
            guard let line = try takeLine() else { return false }
            guard line.isEmpty else { throw Failure.badResponse }
            state = .chunkSize
            return true
        case .trailer:
            guard let line = try takeLine() else { return false }
            if line.isEmpty { finish(&events) }
            return true
        }
    }

    private mutating func finish(_ events: inout [Event]) {
        state = .done
        events.append(.end(rest: buffer))
        buffer = Data()
    }

    private mutating func takeLine() throws -> String? {
        guard let end = buffer.firstIndex(of: 10) else {
            if buffer.count > 65536 { throw Failure.badResponse }
            return nil
        }
        var line = buffer[..<end]
        if line.last == 13 { line = line.dropLast() }
        buffer = Data(buffer[buffer.index(after: end)...])
        return String(decoding: line, as: UTF8.self)
    }

    private func body(of head: Head) -> State {
        if method == "HEAD" || [204, 304].contains(head.status) || (method == "CONNECT" && (200..<300).contains(head.status)) { return .length(0) }
        if let coding = head.headers["Transfer-Encoding"], coding.lowercased().contains("chunked") { return .chunkSize }
        let length = ResponseInfo.contentLength(head.headers["Content-Length"])
        return length >= 0 ? .length(length) : .untilClose
    }

    /// Where the empty line that ends the fields ends.
    private static func endOfHead(_ data: Data) -> Int? {
        var lineIsEmpty = false
        for (offset, byte) in data.enumerated() {
            if byte == 10 { if lineIsEmpty { return offset + 1 }; lineIsEmpty = true } else if byte != 13 { lineIsEmpty = false }
        }
        return nil
    }

    private static func parse(_ data: Data) throws -> Head {
        // Fields are Latin-1 at worst, and UTF-8 more often.
        let text = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .isoLatin1) ?? ""
        var lines: [String] = []
        for line in text.split(separator: "\n", omittingEmptySubsequences: false).flatMap({ $0.split(separator: "\r\n", omittingEmptySubsequences: false) }) {
            let line = line.hasSuffix("\r") ? line.dropLast() : line
            // A line that begins with a space goes on with the field before.
            if let first = line.first, first == " " || first == "\t", lines.count > 1 { lines[lines.count - 1] += " " + HTTPHeaders.trimmed(line) } else { lines.append(String(line)) }
        }
        let parts = lines[0].split(separator: " ", maxSplits: 2)
        guard parts.count >= 2, let status = Int(parts[1]), (100..<1000).contains(status) else { throw Failure.badResponse }
        var headers = HTTPHeaders()
        for line in lines.dropFirst() {
            guard let colon = line.firstIndex(of: ":"), colon != line.startIndex else { continue }
            headers.add(HTTPHeaders.trimmed(line[line.index(after: colon)...]), to: HTTPHeaders.trimmed(line[..<colon]), separator: ", ")
        }
        let version = String(parts[0]), connection = (headers["Connection"] ?? "").lowercased()
        let keepsAlive = version == "HTTP/1.0" ? connection.contains("keep-alive") : !connection.contains("close")
        return Head(status: status, reason: parts.count > 2 ? String(parts[2]) : "", version: version, headers: headers, size: data.count, keepsAlive: keepsAlive)
    }
}

/// Where a redirect leads, and with what request.
public enum Redirect {
    /// How many are followed before the load fails.
    /// QUIRK: observed with NSURLSession on macOS 27.0; the public test pins it.
    public static let limit = 20

    public static func isRedirect(status: Int) -> Bool { [301, 302, 303, 307, 308].contains(status) }

    /// QUIRK: 303 changes HEAD to GET as well. Observed with NSURLSession on macOS 27.0; `redirects()` in the private tests pins it.
    public static func method(status: Int, method: String) -> String {
        switch status {
        case 301, 302: return method == "POST" ? "GET" : method
        case 303: return "GET"
        default: return method
        }
    }

    /// The new URL. It keeps the fragment of the old one unless it has its own.
    public static func url(location: String, from url: URL) -> URL? {
        let text = HTTPHeaders.trimmed(location)
        let escaped = text.unicodeScalars.map { $0.value < 33 || $0.value > 126 ? String($0).utf8.map { "%" + Hash.hex([$0]).uppercased() }.joined() : String($0) }.joined()
        guard !text.isEmpty, let target = URL(string: escaped, relativeTo: url)?.absoluteURL else { return nil }
        guard target.fragment == nil, let fragment = url.fragment else { return target }
        return URL(string: target.absoluteString + "#" + fragment) ?? target
    }

    /// Whether two URLs have the same scheme, host and port, so that a password for one can go to the other.
    public static func isSameOrigin(_ a: URL, _ b: URL) -> Bool { origin(a) == origin(b) }
    public static func origin(_ url: URL) -> String {
        let scheme = (url.scheme ?? "").lowercased()
        return "\(scheme)://\((url.host ?? "").lowercased()):\(url.port ?? (["https", "wss"].contains(scheme) ? 443 : 80))"
    }
}
