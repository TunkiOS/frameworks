/// How long a sound file plays, read from its header.
///
/// `SKAction.playSoundFileNamed(_:waitForCompletion:)` waits as long as the sound plays when it
/// is asked to wait, so its length must be known when the action is made.
public enum SoundFileLength {
    /// The length in seconds of a RIFF WAVE file: its data chunk's size over the format chunk's
    /// bytes a second. `nil` when the bytes are not a WAVE file or lack either chunk.
    public static func seconds(ofWAVE bytes: [UInt8]) -> Double? {
        guard bytes.count >= 12, bytes[0..<4].elementsEqual("RIFF".utf8), bytes[8..<12].elementsEqual("WAVE".utf8) else { return nil }
        func word(_ offset: Int) -> Int {
            (0..<4).reduce(0) { $0 | Int(bytes[offset + $1]) << (8 * $1) }
        }
        var offset = 12
        var bytesPerSecond: Int?
        while offset + 8 <= bytes.count {
            let size = word(offset + 4)
            if bytes[offset..<offset + 4].elementsEqual("fmt ".utf8), offset + 20 <= bytes.count {
                bytesPerSecond = word(offset + 16)
            }
            if bytes[offset..<offset + 4].elementsEqual("data".utf8) {
                guard let rate = bytesPerSecond, rate > 0 else { return nil }
                return Double(size) / Double(rate)
            }
            // Chunks are padded to an even size.
            offset += 8 + size + (size & 1)
        }
        return nil
    }
}
