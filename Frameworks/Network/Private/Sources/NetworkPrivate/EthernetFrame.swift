/// A frame of an Ethernet (IEEE 802.3), perhaps with a tag for a virtual network (802.1Q).
public struct EthernetFrame: Equatable, Sendable {
    public var destination, source: [UInt8]
    /// 0 without one.
    public var tag: UInt16
    public var type: UInt16
    public var payload: [UInt8]

    public init(destination: [UInt8], source: [UInt8], tag: UInt16 = 0, type: UInt16, payload: [UInt8]) {
        (self.destination, self.source, self.tag, self.type, self.payload) = (destination, source, tag, type, payload)
    }

    private static let tagType: UInt16 = 0x8100

    public init?(_ bytes: some Collection<UInt8>) {
        let bytes = Array(bytes)
        func number(_ offset: Int) -> UInt16 { UInt16(bytes[offset]) << 8 | UInt16(bytes[offset + 1]) }
        guard bytes.count >= 14 else { return nil }
        (destination, source, type, tag) = (Array(bytes[..<6]), Array(bytes[6..<12]), number(12), 0)
        guard type == Self.tagType else {
            payload = Array(bytes[14...])
            return
        }
        guard bytes.count >= 18 else { return nil }
        (tag, type, payload) = (number(14), number(16), Array(bytes[18...]))
    }

    public var bytes: [UInt8] {
        (destination + source) + (tag == 0 ? [] : [Self.tagType, tag]).flatMap(Self.pair) + Self.pair(type) + payload
    }

    private static func pair(_ number: UInt16) -> [UInt8] { [UInt8(number >> 8), UInt8(number & 0xff)] }

    /// The frames in what a packet filter gives: each comes after a header with its length and that of the header itself.
    public static func captured(in buffer: [UInt8]) -> [EthernetFrame] {
        func number(_ offset: Int, _ size: Int) -> Int { (0..<size).reduce(0) { $0 | Int(buffer[offset + $1]) << ($1 * 8) } }
        var frames: [EthernetFrame] = [], start = 0
        while start + 18 <= buffer.count {
            let length = number(start + 8, 4), headerLength = number(start + 16, 2), begin = start + headerLength
            guard headerLength >= 18, begin + length <= buffer.count else { break }
            if let frame = EthernetFrame(buffer[begin..<(begin + length)]) { frames.append(frame) }
            start += (headerLength + length + 3) & ~3
        }
        return frames
    }
}
