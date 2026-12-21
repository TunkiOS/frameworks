import Foundation

/// A byte stream to a service on a device.
public protocol DeviceLinkChannel: AnyObject {
    /// Sends all of the bytes; false if they could not be sent.
    func send(_ bytes: [UInt8]) -> Bool
    /// Waits up to `timeout` milliseconds for bytes: how many came (at most
    /// `count`), 0 when the time ran out, or nil when the stream has failed.
    func receive(into buffer: UnsafeMutableRawPointer, count: Int, timeout: UInt32) -> Int?
}

/// The device-link protocol that services such as mobilebackup2 speak: each
/// message is a binary property list (an array whose first item names the
/// message) behind a four byte big-endian length, and files go as raw
/// length-prefixed chunks between messages.
public final class DeviceLink {
    /// The stream the messages go over.
    public let channel: DeviceLinkChannel
    /// How long a read waits for the device, in milliseconds.
    public var wait: UInt32 = 120_000

    /// The longest message accepted.
    public static let maximumLength = 64 << 20
    /// What an empty text or detail of a status response is sent as.
    public static let emptyParameter = "___EmptyParameterString___"

    /// A link over the stream.
    public init(_ channel: DeviceLinkChannel) { self.channel = channel }

    /// Exactly `count` bytes, or nil if the stream fails or goes quiet for longer than `wait`.
    public func read(_ count: Int) -> [UInt8]? {
        var bytes = [UInt8](repeating: 0, count: count)
        var done = 0
        while done < count {
            let got = bytes.withUnsafeMutableBytes { channel.receive(into: $0.baseAddress! + done, count: count - done, timeout: wait) }
            guard let got, got > 0 else { return nil }
            done += got
        }
        return bytes
    }

    /// Sends the bytes; true for none.
    public func write(_ bytes: [UInt8]) -> Bool { bytes.isEmpty || channel.send(bytes) }

    /// A number as four big-endian bytes.
    public static func number(_ value: Int) -> [UInt8] {
        [UInt8(truncatingIfNeeded: value >> 24), UInt8(truncatingIfNeeded: value >> 16), UInt8(truncatingIfNeeded: value >> 8), UInt8(truncatingIfNeeded: value)]
    }

    /// Reads a four byte big-endian number.
    public func readNumber() -> Int? {
        guard let bytes = read(4) else { return nil }
        return bytes.reduce(0) { ($0 << 8) | Int($1) }
    }

    /// Sends a property list as a message.
    @discardableResult
    public func send(_ message: Any) -> Bool {
        guard let body = try? PropertyListSerialization.data(fromPropertyList: message, format: .binary, options: 0) else { return false }
        return write(Self.number(body.count) + Array(body))
    }

    /// Reads the next message; nil if the stream ends or the message cannot be read.
    public func receive() -> Any? {
        guard let length = readNumber(), length > 0, length < Self.maximumLength, let body = read(length) else { return nil }
        return try? PropertyListSerialization.propertyList(from: Data(body), options: [], format: nil)
    }

    /// Sends a `DLMessageProcessMessage` that carries the dictionary.
    @discardableResult
    public func process(_ dictionary: [String: Any]) -> Bool { send(["DLMessageProcessMessage", dictionary] as [Any]) }

    /// Sends a `DLMessageStatusResponse` with a code, a text and a detail.
    @discardableResult
    public func status(_ code: Int, _ text: String? = nil, _ detail: Any? = nil) -> Bool {
        send(["DLMessageStatusResponse", code, text ?? Self.emptyParameter, detail ?? Self.emptyParameter] as [Any])
    }
}

/// Reading the loosely typed values of device-link messages.
enum Message {
    static func int(_ value: Any?) -> Int? {
        switch value {
        case let value as Int: return value
        case let value as Double: return Int(value)
        case let value as Bool: return value ? 1 : 0
        case let value as NSNumber: return value.intValue
        default: return nil
        }
    }

    static func double(_ value: Any?) -> Double? {
        switch value {
        case let value as Double: return value
        case let value as Int: return Double(value)
        case let value as NSNumber: return value.doubleValue
        default: return nil
        }
    }
}
