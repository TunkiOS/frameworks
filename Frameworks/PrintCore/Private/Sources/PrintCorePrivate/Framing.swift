/// The wrapper of a zlib stream (RFC 1950) around deflated bytes.
public enum ZlibFraming {
    /// Puts the header before deflated bytes, and the checksum of the plain ones after.
    public static func wrap(deflated: [UInt8], plain: [UInt8]) -> [UInt8] {
        let sum = checksum(plain)
        return [0x78, 0x9c] + deflated + [24, 16, 8, 0].map { UInt8(truncatingIfNeeded: sum >> $0) }
    }

    /// The deflated bytes of a stream, and the checksum its plain bytes have to have.
    public static func unwrap(_ stream: [UInt8]) -> (deflated: [UInt8], checksum: UInt32)? {
        guard stream.count > 6, stream[0] & 15 == 8, stream[1] & 0x20 == 0,
            (Int(stream[0]) << 8 | Int(stream[1])) % 31 == 0
        else { return nil }
        return (Array(stream[2..<stream.count - 4]), stream.suffix(4).reduce(0) { $0 << 8 | UInt32($1) })
    }

    /// Adler-32.
    public static func checksum(_ bytes: [UInt8]) -> UInt32 {
        var low: UInt32 = 1, high: UInt32 = 0
        for byte in bytes {
            low = (low + UInt32(byte)) % 65521
            high = (high + low) % 65521
        }
        return high << 16 | low
    }
}
