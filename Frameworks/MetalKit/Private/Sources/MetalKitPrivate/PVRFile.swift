/// A texture in a PVR file, version 3: a header of 52 bytes, data about the texture, and then its levels from the largest on.
///
/// The format is described in Imagination's "PVR File Format Specification".
public struct PVRFile {
    /// Why a file isn't read.
    public enum Failure: Error { case header, format, short }

    /// The levels, each with the texels of every layer and face.
    public let levels: [Texels]
    public let layers: Int
    public let isCube: Bool

    /// Whether the data starts like a PVR file whose numbers have their low bytes first.
    public static func matches(_ data: [UInt8]) -> Bool { data.starts(with: [0x50, 0x56, 0x52, 0x03]) }

    /// How the texels of a format are stored: the bytes of a block, and its size.
    struct Block: Equatable {
        var format: UInt
        var bytes: Int
        var width = 1
        var height = 1
        /// The fewest blocks a side has.
        var fewest = 1
    }

    /// The Metal format of a PVR one.
    static func block(_ format: UInt64) -> Block? {
        switch format {
        case 0, 1: return Block(format: format == 0 ? 160 : 164, bytes: 8, width: 8, height: 4, fewest: 2)    // PVRTC, 2 bits
        case 2, 3: return Block(format: format == 2 ? 162 : 166, bytes: 8, width: 4, height: 4, fewest: 2)    // PVRTC, 4 bits
        case 6, 22: return Block(format: 180, bytes: 8, width: 4, height: 4)      // ETC1, which ETC2 can read, and ETC2
        case 7: return Block(format: 130, bytes: 8, width: 4, height: 4)          // BC1
        case 9: return Block(format: 132, bytes: 16, width: 4, height: 4)         // BC2
        case 11: return Block(format: 134, bytes: 16, width: 4, height: 4)        // BC3
        case 12: return Block(format: 140, bytes: 8, width: 4, height: 4)         // BC4
        case 13: return Block(format: 142, bytes: 16, width: 4, height: 4)        // BC5
        case 14: return Block(format: 151, bytes: 16, width: 4, height: 4)        // BC6, without a sign
        case 15: return Block(format: 152, bytes: 16, width: 4, height: 4)        // BC7
        case 23: return Block(format: 178, bytes: 16, width: 4, height: 4)        // ETC2 with alpha
        case 24: return Block(format: 182, bytes: 8, width: 4, height: 4)         // ETC2 with one bit of alpha
        case 25: return Block(format: 170, bytes: 8, width: 4, height: 4)         // EAC, one channel
        case 26: return Block(format: 174, bytes: 16, width: 4, height: 4)        // EAC, two channels
        case 27...40:
            let sizes = [(4, 4), (5, 4), (5, 5), (6, 5), (6, 6), (8, 5), (8, 6), (8, 8), (10, 5), (10, 6), (10, 8), (10, 10), (12, 10), (12, 12)]
            let index = Int(format - 27)
            // Metal's numbers leave one out after the fifth.
            return Block(format: UInt(204 + index + (index > 4 ? 1 : 0)), bytes: 16, width: sizes[index].0, height: sizes[index].1)
        // The channels' names are in the low half, and their bits in the high half.
        case 0x0808_0808_6162_6772: return Block(format: TextureFormat.rgba8, bytes: 4)
        case 0x0808_0808_6172_6762: return Block(format: TextureFormat.bgra8, bytes: 4)
        case 0x0000_0008_0000_0072: return Block(format: TextureFormat.r8, bytes: 1)
        case 0x0000_0808_0000_6772: return Block(format: TextureFormat.rg8, bytes: 2)
        default: return nil
        }
    }

    public init(_ data: [UInt8]) throws {
        guard Self.matches(data), data.count >= 52 else { throw Failure.header }
        func number(_ index: Int) -> Int {
            (0..<4).reduce(0) { $0 | Int(data[index * 4 + $1]) << (8 * $1) }
        }
        guard var block = Self.block(UInt64(number(2)) | UInt64(number(3)) << 32) else { throw Failure.format }
        if number(4) == 1 { block.format = TextureFormat.sRGB(block.format) }
        let height = number(6), width = number(7), depth = number(8), layers = number(9), faces = number(10), count = max(number(11), 1)
        guard (1...16384).contains(width), (1...16384).contains(height), depth == 1, (1...2048).contains(layers),
              faces == 1 || (faces == 6 && width == height),
              count <= TextureSize.levels(width: width, height: height) else { throw Failure.header }
        var start = 52 + number(12)
        var levels: [Texels] = []
        for level in 0..<count {
            let width = TextureSize.side(width, level: level), height = TextureSize.side(height, level: level)
            let columns = max((width + block.width - 1) / block.width, block.fewest)
            let rows = max((height + block.height - 1) / block.height, block.fewest)
            let size = columns * block.bytes * rows * layers * faces
            guard size <= data.count - start else { throw Failure.short }
            levels.append(Texels(format: block.format, width: width, height: height, bytesPerRow: columns * block.bytes, rows: rows,
                                 bytes: Array(data[start..<start + size])))
            start += size
        }
        self.levels = levels
        self.layers = layers
        isCube = faces == 6
    }

    /// Whether a format is stored in blocks, whose rows can't be put in another order.
    public static func isCompressed(_ format: UInt) -> Bool { (130...218).contains(format) }
}
