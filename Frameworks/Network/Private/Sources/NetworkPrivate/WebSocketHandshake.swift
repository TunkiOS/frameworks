/// A field of an HTTP message.
public struct HeaderField: Equatable, Sendable {
    public let name, value: String
    public init(_ name: String, _ value: String) { (self.name, self.value) = (name, value) }

    /// Whether the field can be sent: one with a line break in it would be read as more than one.
    var isSafe: Bool { !name.isEmpty && !(name + value).utf8.contains { $0 == 13 || $0 == 10 || $0 == 0 } }
}

/// The first line and the fields of an HTTP message (RFC 9112).
public struct MessageHead: Equatable, Sendable {
    public let start: String
    public let fields: [HeaderField]

    public init(_ text: String) {
        // A line's end is one character, which consists of two.
        let lines = text.split(separator: "\r\n", omittingEmptySubsequences: true)
        start = lines.first.map(String.init) ?? ""
        fields = lines.dropFirst().compactMap { line in
            line.firstIndex(of: ":").map { HeaderField(String(Self.trimmed(line[..<$0])), String(Self.trimmed(line[line.index(after: $0)...]))) }
        }
    }

    static func trimmed(_ text: Substring) -> Substring {
        var text = text
        while let first = text.first, first == " " || first == "\t" { text.removeFirst() }
        while let last = text.last, last == " " || last == "\t" { text.removeLast() }
        return text
    }

    public func value(_ name: String) -> String? { fields.first { $0.name.lowercased() == name.lowercased() }?.value }

    /// What the fields of a name list, with commas between.
    public func list(_ name: String) -> [String] {
        fields.filter { $0.name.lowercased() == name.lowercased() }.flatMap { $0.value.split(separator: ",") }.map { String(Self.trimmed($0)) }.filter { !$0.isEmpty }
    }

    func lists(_ name: String, _ word: String) -> Bool { list(name).contains { $0.lowercased() == word } }

    /// Takes a head from the bytes that came, or `nil` as long as its end is missing.
    public static func take(from input: inout ByteQueue) throws(WebSocketHandshake.Problem) -> MessageHead? {
        let bytes = Array(input.peek(longest + 4))
        var index = 3
        while index < bytes.count {
            if bytes[index] == 10, bytes[index - 1] == 13, bytes[index - 2] == 10, bytes[index - 3] == 13 {
                input.drop(index + 1)
                return MessageHead(String(decoding: bytes[..<(index - 3)], as: UTF8.self))
            }
            index += 1
        }
        guard bytes.count < longest else { throw .refused }
        return nil
    }

    /// More than this is not a handshake.
    static let longest = 1 << 16
}

/// The HTTP request and response with which a WebSocket connection begins (RFC 6455, section 4).
public enum WebSocketHandshake {
    /// The peer's part isn't what the protocol wants.
    public enum Problem: Error { case refused }

    /// What a server says with a client's key.
    public static func accepting(_ key: String) -> String { base64(sha1((key + "258EAFA5-E914-47DA-95CA-C5AB0DC85B11").utf8)) }

    /// - Parameter key: Sixteen random bytes in Base64.
    public static func request(for address: ResourceAddress, key: String, subprotocols: [String], fields: [HeaderField]) -> [UInt8] {
        var host = address.host.contains(":") ? "[\(address.host)]" : address.host
        if address.port != ResourceAddress.usualPort(of: address.scheme) { host += ":\(address.port)" }
        var all = [HeaderField("Host", host), HeaderField("Upgrade", "websocket"), HeaderField("Connection", "Upgrade"),
                   HeaderField("Sec-WebSocket-Key", key), HeaderField("Sec-WebSocket-Version", "13")]
        if !subprotocols.isEmpty { all.append(HeaderField("Sec-WebSocket-Protocol", subprotocols.joined(separator: ", "))) }
        return message("GET \(address.target) HTTP/1.1", all + fields)
    }

    /// What a client wants from a server.
    public struct Offer: Equatable, Sendable {
        public let key: String
        public let subprotocols: [String]
        /// All fields but those of the protocol itself.
        public let fields: [HeaderField]

        public init(_ head: MessageHead) throws(Problem) {
            let start = head.start.split(separator: " ")
            guard start.count == 3, start[0] == "GET", start[2] == "HTTP/1.1", head.lists("Upgrade", "websocket"), head.lists("Connection", "upgrade"),
                  let key = head.value("Sec-WebSocket-Key"), !key.isEmpty, head.value("Sec-WebSocket-Version") == "13" else { throw .refused }
            self.key = key
            subprotocols = head.list("Sec-WebSocket-Protocol")
            fields = others(head.fields)
        }
    }

    public static func acceptance(of offer: Offer, subprotocol: String?, fields: [HeaderField]) -> [UInt8] {
        var all = [HeaderField("Upgrade", "websocket"), HeaderField("Connection", "Upgrade"), HeaderField("Sec-WebSocket-Accept", accepting(offer.key))]
        if let subprotocol { all.append(HeaderField("Sec-WebSocket-Protocol", subprotocol)) }
        return message("HTTP/1.1 101 Switching Protocols", all + fields)
    }

    public static var refusal: [UInt8] { message("HTTP/1.1 400 Bad Request", [HeaderField("Content-Length", "0")]) }

    /// What a server agreed to.
    public struct Agreement: Equatable, Sendable {
        public let subprotocol: String?
        /// All fields but those of the protocol itself.
        public let fields: [HeaderField]

        public init(_ head: MessageHead, key: String, offered: [String]) throws(Problem) {
            let start = head.start.split(separator: " ")
            guard start.count >= 2, start[0] == "HTTP/1.1", start[1] == "101", head.lists("Upgrade", "websocket"), head.lists("Connection", "upgrade"),
                  head.value("Sec-WebSocket-Accept") == accepting(key) else { throw .refused }
            subprotocol = head.value("Sec-WebSocket-Protocol")
            if let subprotocol, !offered.contains(subprotocol) { throw .refused }
            fields = others(head.fields)
        }
    }

    private static func others(_ fields: [HeaderField]) -> [HeaderField] {
        fields.filter { !["upgrade", "connection"].contains($0.name.lowercased()) && !$0.name.lowercased().hasPrefix("sec-websocket-") }
    }

    private static func message(_ start: String, _ fields: [HeaderField]) -> [UInt8] {
        Array((start + "\r\n" + fields.filter(\.isSafe).map { "\($0.name): \($0.value)\r\n" }.joined() + "\r\n").utf8)
    }
}
