import Foundation

/// QuickTime sample descriptions, whose layout the QuickTime File Format specification
/// gives. Files store them big-endian; programs read them in the machine's order.
public enum SampleDescription {
    /// Widths of the fields that start every description: size, format, six reserved
    /// bytes, and the index of the data reference.
    private static let common = [4, 4, 4, 2, 2]
    /// Version, revision, vendor, the two qualities, width, height, the two resolutions,
    /// data size and frame count. The compressor's name (32 characters) follows.
    private static let video = [2, 2, 4, 4, 4, 2, 2, 4, 4, 4, 2]
    /// Depth and color table.
    private static let videoEnd = [2, 2]
    /// Version, revision, vendor, channels, sample size, compression, packet size and rate.
    private static let sound = [2, 2, 4, 2, 2, 2, 2, 4]
    /// What version 1 adds: samples a packet, and bytes a packet, a frame and a sample.
    private static let soundOne = [4, 4, 4, 4]
    /// What version 2 adds: size, rate (a double), channels, a constant, bits a channel,
    /// flags, and bytes and frames a packet.
    private static let soundTwo = [4, 8, 4, 4, 4, 4, 4, 4]

    /// Reverses the bytes of a video description's fields, and of the sizes and types of
    /// the atoms after them. The atoms' contents stay as the file has them.
    public static func swapVideo(_ description: Data) -> Data {
        var swapper = Swapper(description)
        swapper.swap(common + video)
        swapper.skip(32)
        swapper.swap(videoEnd)
        return swapper.finish()
    }

    /// The same for a big-endian sound description, whose version decides its fields.
    public static func swapSound(_ description: Data) -> Data {
        var swapper = Swapper(description)
        let bytes = [UInt8](description)
        let version = bytes.count >= 18 ? Int(bytes[16]) << 8 | Int(bytes[17]) : 0
        swapper.swap(common + sound)
        if version == 1 { swapper.swap(soundOne) }
        if version == 2 { swapper.swap(soundTwo) }
        return swapper.finish()
    }

    private struct Swapper {
        private var bytes: [UInt8]
        private var offset = 0

        init(_ data: Data) { bytes = [UInt8](data) }

        mutating func skip(_ count: Int) { offset += count }

        mutating func swap(_ widths: [Int]) {
            for width in widths {
                guard offset + width <= bytes.count else { offset = bytes.count; return }
                bytes[offset..<offset + width].reverse()
                offset += width
            }
        }

        mutating func finish() -> Data {
            while offset + 8 <= bytes.count {
                let size = bytes[offset..<offset + 4].reduce(0) { $0 << 8 | Int($1) }
                swap([4, 4])
                guard size >= 8 else { break }
                skip(size - 8)
            }
            return Data(bytes)
        }
    }
}
