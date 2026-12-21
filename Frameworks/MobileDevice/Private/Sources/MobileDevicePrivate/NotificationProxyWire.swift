import Foundation

/// The notification proxy's messages: a property list in XML behind a four byte big-endian length.
public enum NotificationProxyWire {
    /// The longest message accepted.
    public static let maximumLength = 16 << 20

    /// A framed command, with the notification name when there is one.
    public static func frame(command: String, name: String?) -> [UInt8]? {
        var message: [String: String] = ["Command": command]
        if let name { message["Name"] = name }
        guard let body = try? PropertyListSerialization.data(fromPropertyList: message, format: .xml, options: 0) else { return nil }
        let length = UInt32(body.count)
        return (0..<4).map { UInt8(truncatingIfNeeded: length >> (8 * UInt32(3 - $0))) } + Array(body)
    }

    /// What a decoded message carries.
    public struct Message: Equatable {
        public var command: String?
        public var name: String?
    }

    /// Reads the command and name of a message body.
    public static func decode(_ body: [UInt8]) -> Message? {
        guard let object = try? PropertyListSerialization.propertyList(from: Data(body), options: [], format: nil),
              let dictionary = object as? [String: Any] else { return nil }
        return Message(command: dictionary["Command"] as? String, name: dictionary["Name"] as? String)
    }

    /// Cuts a stream of bytes into message bodies.
    public struct FrameReader {
        private var buffer: [UInt8] = []

        public init() {}

        /// Adds received bytes.
        public mutating func append(_ bytes: [UInt8]) { buffer += bytes }

        /// The next complete body; nil if more bytes are needed, and `.failure` for a length that cannot be right.
        public mutating func next() -> Result<[UInt8], FrameError>? {
            guard buffer.count >= 4 else { return nil }
            let length = buffer[0..<4].reduce(0) { $0 << 8 | Int($1) }
            guard length > 0, length < NotificationProxyWire.maximumLength else { return .failure(.badLength(length)) }
            guard buffer.count >= 4 + length else { return nil }
            let body = Array(buffer[4..<(4 + length)])
            buffer.removeFirst(4 + length)
            return .success(body)
        }
    }

    /// Why a stream cannot be read further.
    public enum FrameError: Error, Equatable {
        case badLength(Int)
    }
}
