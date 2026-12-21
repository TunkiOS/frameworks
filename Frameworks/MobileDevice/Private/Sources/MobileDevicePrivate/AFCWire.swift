/// The byte layout of AFC packets: a 40 byte header of five little-endian
/// 64-bit words after an eight byte tag, then the payload.
public enum AFCWire {
    /// The tag every packet starts with.
    public static let tag: [UInt8] = Array("CFA6LPAA".utf8)
    /// The size of a packet's header.
    public static let headerSize = 40

    /// Operation codes of requests.
    public enum Operation {
        public static let readDirectory: UInt64 = 0x03
        public static let removePath: UInt64 = 0x08
        public static let makeDirectory: UInt64 = 0x09
        public static let getFileInfo: UInt64 = 0x0A
        public static let getDeviceInfo: UInt64 = 0x0B
        public static let openFile: UInt64 = 0x0D
        public static let read: UInt64 = 0x0F
        public static let write: UInt64 = 0x10
        public static let seek: UInt64 = 0x11
        public static let close: UInt64 = 0x14
        public static let truncate: UInt64 = 0x15
        public static let rename: UInt64 = 0x18
        public static let lock: UInt64 = 0x1B
        public static let removePathAndContents: UInt64 = 0x22
    }

    /// Codes of replies.
    public enum Reply {
        public static let status: UInt64 = 1
        public static let data: UInt64 = 2
        public static let fileHandle: UInt64 = 0x0E
    }

    /// A little-endian encoding of a word.
    public static func word(_ value: UInt64) -> [UInt8] {
        (0..<8).map { UInt8(truncatingIfNeeded: value >> (8 * UInt64($0))) }
    }

    /// The word at an offset of some bytes, or nil if they are too short.
    public static func word(in bytes: [UInt8], at offset: Int) -> UInt64? {
        guard offset >= 0, offset + 8 <= bytes.count else { return nil }
        return (0..<8).reduce(0) { $0 | UInt64(bytes[offset + $1]) << (8 * UInt64($1)) }
    }

    /// A request packet: header, payload, then data that follows the payload (a write's bytes).
    public static func request(operation: UInt64, packet: UInt64, payload: [UInt8], data: [UInt8] = []) -> [UInt8] {
        let header = UInt64(headerSize + payload.count)
        return tag + word(header + UInt64(data.count)) + word(header) + word(packet) + word(operation) + payload + data
    }

    /// The parts of a reply's header.
    public struct ReplyHeader: Equatable {
        /// The length of the whole packet, header included.
        public var entireLength: UInt64
        /// The packet number the reply answers.
        public var packet: UInt64
        /// The reply code.
        public var code: UInt64
        /// How many bytes follow the header.
        public var bodyLength: Int { Int(clamping: entireLength) > headerSize ? Int(clamping: entireLength) - headerSize : 0 }
    }

    /// Reads a reply header, or nil if the bytes are not one.
    public static func replyHeader(_ bytes: [UInt8]) -> ReplyHeader? {
        guard bytes.count >= headerSize, Array(bytes.prefix(8)) == tag,
              let entire = word(in: bytes, at: 8), let packet = word(in: bytes, at: 24), let code = word(in: bytes, at: 32) else { return nil }
        return ReplyHeader(entireLength: entire, packet: packet, code: code)
    }

    /// The zero-terminated strings of a reply body.
    public static func strings(in body: [UInt8]) -> [String] {
        body.split(separator: 0, omittingEmptySubsequences: true).map { String(decoding: $0, as: UTF8.self) }
    }

    /// Strings taken two at a time as key and value; a last unpaired string is dropped.
    public static func pairs(_ strings: [String]) -> [(String, String)] {
        stride(from: 0, to: strings.count - 1, by: 2).map { (strings[$0], strings[$0 + 1]) }
    }

    /// A path as the zero-terminated bytes a request carries.
    public static func path(_ text: String) -> [UInt8] { Array(text.utf8) + [0] }
}
