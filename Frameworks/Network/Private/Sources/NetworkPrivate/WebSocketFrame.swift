/// The frames of the WebSocket protocol (RFC 6455, section 5).
public enum WebSocketOpcode {
    public static let continuation: UInt8 = 0, text: UInt8 = 1, binary: UInt8 = 2, close: UInt8 = 8, ping: UInt8 = 9, pong: UInt8 = 10
}

/// The numbers that say why a connection is closed.
public enum WebSocketCloseCode {
    public static let normal: UInt16 = 1000, protocolError: UInt16 = 1002, tooBig: UInt16 = 1009
    /// Stands for a close frame without a number. It is never sent.
    public static let none: UInt16 = 1005
}

/// A frame for the wire. A client gives the four bytes that mask it, a server none.
public func webSocketFrame(_ opcode: UInt8, _ payload: [UInt8], isFinal: Bool = true, mask: [UInt8]? = nil) -> [UInt8] {
    var frame: [UInt8] = [(isFinal ? 0x80 : 0) | opcode & 0x0f]
    let flag: UInt8 = mask == nil ? 0 : 0x80
    switch payload.count {
    case ..<126: frame.append(flag | UInt8(payload.count))
    case ...0xffff: frame += [flag | 126, UInt8(payload.count >> 8), UInt8(payload.count & 0xff)]
    default: frame += [flag | 127] + (0..<8).map { UInt8(truncatingIfNeeded: UInt64(payload.count) >> (56 - 8 * UInt64($0))) }
    }
    if let mask {
        frame += mask
        frame += payload.indices.lazy.map { payload[$0] ^ mask[$0 & 3] }
    } else {
        frame += payload
    }
    return frame
}

/// The payload of a close frame.
public func webSocketClosing(_ code: UInt16, reason: [UInt8] = []) -> [UInt8] {
    code == WebSocketCloseCode.none ? [] : [UInt8(code >> 8), UInt8(code & 0xff)] + reason
}

/// Puts the messages together that frames bring.
public struct WebSocketReader {
    public struct Message: Equatable, Sendable {
        public let opcode: UInt8
        /// Without the number, for a close message.
        public let payload: [UInt8]
        /// ``WebSocketCloseCode/none`` for all but a close message with a number.
        public let closeCode: UInt16

        public init(opcode: UInt8, payload: [UInt8], closeCode: UInt16 = WebSocketCloseCode.none) {
            (self.opcode, self.payload, self.closeCode) = (opcode, payload, closeCode)
        }
    }

    /// The peer didn't keep to the protocol, or the message is longer than wanted.
    public enum Problem: Error { case violation, tooBig }

    private let expectsMask: Bool
    private let limit: Int
    private var input = ByteQueue()
    private var fragments: (opcode: UInt8, payload: [UInt8])?

    /// - Parameters:
    ///   - expectsMask: Whether the peer is a client, whose frames are masked.
    ///   - limit: The most bytes a message may have, or 0 for any number.
    public init(expectsMask: Bool, limit: Int) { (self.expectsMask, self.limit) = (expectsMask, limit) }

    public mutating func add(_ bytes: [UInt8]) { input.append(bytes) }

    /// The next message, or `nil` if it isn't all there.
    public mutating func next() throws(Problem) -> Message? {
        while let (isFinal, opcode, payload) = try frame() {
            switch opcode {
            case WebSocketOpcode.text, WebSocketOpcode.binary:
                guard fragments == nil else { throw .violation }
                if isFinal { return Message(opcode: opcode, payload: payload) }
                fragments = (opcode, payload)
            case WebSocketOpcode.continuation:
                guard let (opcode, begun) = fragments else { throw .violation }
                fragments = nil
                if isFinal { return Message(opcode: opcode, payload: begun + payload) }
                fragments = (opcode, begun + payload)
            case WebSocketOpcode.close:
                if payload.isEmpty { return Message(opcode: opcode, payload: []) }
                guard payload.count >= 2 else { throw .violation }
                return Message(opcode: opcode, payload: Array(payload[2...]), closeCode: UInt16(payload[0]) << 8 | UInt16(payload[1]))
            case WebSocketOpcode.ping, WebSocketOpcode.pong:
                return Message(opcode: opcode, payload: payload)
            default:
                throw .violation
            }
        }
        return nil
    }

    private mutating func frame() throws(Problem) -> (Bool, UInt8, [UInt8])? {
        let head = Array(input.peek(14))
        guard head.count >= 2 else { return nil }
        let opcode = head[0] & 0x0f, isFinal = head[0] & 0x80 != 0
        // The three bits belong to extensions, which nobody agreed on.
        guard head[0] & 0x70 == 0, (head[1] & 0x80 != 0) == expectsMask else { throw .violation }
        var length = UInt64(head[1] & 0x7f)
        // Control frames are short, and in one piece.
        if opcode >= 8, !isFinal || length > 125 { throw .violation }
        var start = 2
        if length > 125 {
            start += length == 126 ? 2 : 8
            guard head.count >= start else { return nil }
            length = head[2..<start].reduce(0) { $0 << 8 | UInt64($1) }
            guard length < 1 << 63 else { throw .violation }
        }
        let begun = opcode < 8 ? fragments?.payload.count ?? 0 : 0
        if limit > 0, length > UInt64(max(limit - begun, 0)) { throw .tooBig }
        let mask = expectsMask ? Array(head.dropFirst(start).prefix(4)) : []
        if expectsMask { start += 4 }
        guard length <= UInt64(Int.max - start), input.count >= start + Int(length) else { return nil }
        input.drop(start)
        var payload = input.take(Int(length))
        if expectsMask { for index in payload.indices { payload[index] ^= mask[index & 3] } }
        return (isFinal, opcode, payload)
    }
}
