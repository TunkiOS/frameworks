/// Sound in a RIFF WAVE file: where its samples are, and what they are.
public struct WaveFile: Equatable, Sendable {
    /// The number of the format in al.h.
    public let format: Int32
    public let rate: Int32
    /// The bytes of the file that are samples.
    public let samples: Range<Int>

    /// Finds the sound in a file's bytes. Only uncompressed sound of 8 or 16 bits and one or two channels is known.
    public init?(_ bytes: UnsafeRawBufferPointer) {
        func number(_ offset: Int, _ size: Int) -> Int { (0..<size).reduce(0) { $0 | Int(bytes[offset + $1]) << (8 * $1) } }
        func isTag(_ tag: StaticString, at offset: Int) -> Bool {
            offset + 4 <= bytes.count && (0..<4).allSatisfy { bytes[offset + $0] == tag.utf8Start[$0] }
        }
        guard isTag("RIFF", at: 0), isTag("WAVE", at: 8) else { return nil }
        var found: (format: Int32, rate: Int32)?
        var offset = 12
        while offset + 8 <= bytes.count {
            let start = offset + 8, size = number(offset + 4, 4)
            let end = min(start + size, bytes.count)
            if isTag("fmt ", at: offset) {
                guard end - start >= 16 else { return nil }
                // Kind 1 is plain samples; the extensible kind says so in its first bytes after the size.
                let kind = number(start, 2), isPlain = kind == 1 || (kind == 0xFFFE && end - start >= 26 && number(start + 24, 2) == 1)
                switch (isPlain, number(start + 2, 2), number(start + 14, 2)) {
                case (true, 1, 8): found = (0x1100, Int32(truncatingIfNeeded: number(start + 4, 4)))
                case (true, 1, 16): found = (0x1101, Int32(truncatingIfNeeded: number(start + 4, 4)))
                case (true, 2, 8): found = (0x1102, Int32(truncatingIfNeeded: number(start + 4, 4)))
                case (true, 2, 16): found = (0x1103, Int32(truncatingIfNeeded: number(start + 4, 4)))
                default: return nil
                }
            } else if isTag("data", at: offset) {
                guard let found else { return nil }
                (format, rate, samples) = (found.format, found.rate, start..<end)
                return
            }
            // A chunk of an odd size has a byte after it that doesn't count.
            offset = start + size + size % 2
        }
        return nil
    }
}
