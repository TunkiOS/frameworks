import Foundation

/// The frames of RFC 6455, and the messages they make.
public enum WebSocket {
    public enum Opcode: UInt8, Sendable { case more = 0, text = 1, binary = 2, close = 8, ping = 9, pong = 10 }

    /// What the server's Sec-WebSocket-Accept must be for a key.
    public static func accept(key: String) -> String { Data(Hash.sha1(Array((key + "258EAFA5-E914-47DA-95CA-C5AB0DC85B11").utf8))).base64EncodedString() }

    /// Whether a response opens the connection.
    public static func isAccepted(status: Int, headers: HTTPHeaders, key: String) -> Bool {
        status == 101 && headers["Upgrade"]?.lowercased() == "websocket" && headers["Connection"]?.lowercased().contains("upgrade") == true
            && headers["Sec-WebSocket-Accept"] == accept(key: key) && headers["Sec-WebSocket-Extensions"] == nil
    }

    /// A frame with a whole message, masked as a client's must be.
    public static func frame(_ opcode: Opcode, _ payload: Data, mask: [UInt8]) -> Data {
        var frame = Data([0x80 | opcode.rawValue])
        switch payload.count {
        case ..<126: frame.append(0x80 | UInt8(payload.count))
        case ..<65536: frame += [0xfe, UInt8(payload.count >> 8), UInt8(payload.count & 255)]
        default: frame += [0xff] + (0..<8).map { UInt8(truncatingIfNeeded: payload.count >> (56 - 8 * $0)) }
        }
        frame += mask
        frame.append(contentsOf: payload.enumerated().map { $1 ^ mask[$0 % 4] })
        return frame
    }

    /// A close frame's payload. Codes that only programs use, and 0, are not sent.
    public static func closePayload(code: Int, reason: Data?) -> Data {
        guard isSendable(code) else { return Data() }
        return Data([UInt8(code >> 8 & 255), UInt8(code & 255)]) + (reason ?? Data()).prefix(123)
    }
    static func isSendable(_ code: Int) -> Bool { (1000...4999).contains(code) && ![1004, 1005, 1006, 1015].contains(code) }

    @frozen public enum Event: Equatable, Sendable {
        case text(String), binary(Data), ping(Data), pong(Data)
        /// The code is 1005 when the server gave none.
        case close(code: Int, reason: Data)
    }
    public enum Failure: Error, Equatable {
        case protocolError, badText, tooBig
        /// The code to close with.
        public var code: Int {
            switch self {
            case .protocolError: return 1002
            case .badText: return 1007
            case .tooBig: return 1009
            }
        }
    }

    /// Joins the frames a server sends to messages.
    public struct Reader: Sendable {
        private var buffer = Data()
        private var message = Data()
        private var kind: Opcode?
        /// The largest message to take.
        public var limit: Int

        public init(limit: Int) { self.limit = limit }

        public mutating func read(_ data: Data) throws -> [Event] {
            buffer.append(data)
            var events: [Event] = []
            while let event = try next() { if let event = event.event { events.append(event) } }
            return events
        }

        private mutating func next() throws -> (event: Event?, Void)? {
            let bytes = [UInt8](buffer.prefix(10))
            guard bytes.count >= 2 else { return nil }
            let isFinal = bytes[0] & 0x80 != 0
            // No extension was agreed on, so the reserved bits are 0, and servers don't mask.
            guard bytes[0] & 0x70 == 0, bytes[1] & 0x80 == 0, let opcode = Opcode(rawValue: bytes[0] & 15) else { throw Failure.protocolError }
            var length = Int(bytes[1]), start = 2
            if length >= 126 {
                start += length == 126 ? 2 : 8
                guard bytes.count >= start else { return nil }
                guard length == 126 || bytes[2] == 0 else { throw Failure.tooBig }
                length = bytes[2..<start].reduce(0) { $0 << 8 | Int($1) }
            }
            if opcode.rawValue >= 8, !isFinal || length > 125 { throw Failure.protocolError }
            if opcode.rawValue < 8, length > limit - message.count { throw Failure.tooBig }
            guard buffer.count >= start + length else { return nil }
            let payload = Data(buffer.dropFirst(start).prefix(length))
            buffer = Data(buffer.dropFirst(start + length))
            switch opcode {
            case .ping: return (.ping(payload), ())
            case .pong: return (.pong(payload), ())
            case .close:
                guard !payload.isEmpty else { return (.close(code: 1005, reason: Data()), ()) }
                let code = payload.prefix(2).reduce(0) { $0 << 8 | Int($1) }
                guard payload.count >= 2, WebSocket.isSendable(code) else { throw Failure.protocolError }
                return (.close(code: code, reason: Data(payload.dropFirst(2))), ())
            case .text, .binary, .more:
                guard (opcode == .more) == (kind != nil) else { throw Failure.protocolError }
                kind = kind ?? opcode
                message += payload
                guard isFinal else { return (nil, ()) }
                defer { message = Data(); kind = nil }
                guard kind == .text else { return (.binary(message), ()) }
                guard let text = String(data: message, encoding: .utf8) else { throw Failure.badText }
                return (.text(text), ())
            }
        }
    }
}
