/// How the texels of a pixel format are stored: in blocks of so many bytes, each of so many texels.
public struct PixelFormat: Equatable, Sendable {
    /// The bytes of a block.
    public let bytesPerBlock: Int
    /// The texels a block has across.
    public let blockWidth: Int
    /// The rows of texels a block has.
    public let blockHeight: Int
    /// The fewest texels across that an image of the format takes the memory of.
    public let minimumWidth: Int
    /// The fewest rows that an image of the format takes the memory of.
    public let minimumHeight: Int
    /// Whether images are given whole, not in rows.
    public let isPVRTC: Bool

    init(_ bytesPerBlock: Int, width: Int = 1, height: Int = 1, isPVRTC: Bool = false) {
        (self.bytesPerBlock, blockWidth, blockHeight, self.isPVRTC) = (bytesPerBlock, width, height, isPVRTC)
        (minimumWidth, minimumHeight) = isPVRTC ? (width * 2, height * 2) : (1, 1)
    }

    /// The sizes of the ASTC formats' blocks, in the order of their numbers. No format has the sixth number.
    private static let astcBlocks = [(4, 4), (5, 4), (5, 5), (6, 5), (6, 6), nil, (8, 5), (8, 6), (8, 8), (10, 5), (10, 6), (10, 8), (10, 10), (12, 10), (12, 12)]

    /// The format with one of Metal's numbers, if there is one.
    public init?(rawValue: Int) {
        switch rawValue {
        case 1, 10...14, 253: self.init(1) // One 8-bit channel, or a stencil.
        case 20, 22...25, 30...34, 40...43, 250: self.init(2)
        case 45...48: self.init(3)
        case 53...55, 60, 62...65, 70...74, 80, 81, 90...94, 252, 255, 262, 554, 555: self.init(4)
        case 95...99: self.init(6)
        case 103...105, 110, 112...115, 260, 261, 552, 553: self.init(8)
        case 120...122: self.init(12)
        case 123...125: self.init(16)
        case 130, 131, 140, 141, 170, 172, 180...183: self.init(8, width: 4, height: 4) // BC1, BC4, and ETC2 without much alpha.
        case 132...135, 142, 143, 150...153, 174, 176, 178, 179: self.init(16, width: 4, height: 4)
        case 160, 161, 164, 165: self.init(8, width: 8, height: 4, isPVRTC: true)
        case 162, 163, 166, 167: self.init(8, width: 4, height: 4, isPVRTC: true)
        case 240, 241: self.init(4, width: 2) // Two texels share their colour.
        case 186...200, 204...218, 222...236:
            let first = rawValue >= 222 ? 222 : rawValue >= 204 ? 204 : 186
            guard let (width, height) = Self.astcBlocks[rawValue - first] else { return nil }
            self.init(16, width: width, height: height)
        default: return nil
        }
    }

    /// The rows of blocks that so many rows of texels take.
    public func rows(_ height: Int) -> Int { (max(height, minimumHeight) + blockHeight - 1) / blockHeight }

    /// The bytes of one image, without anything between its rows.
    public func imageLength(width: Int, height: Int) -> Int {
        (max(width, minimumWidth) + blockWidth - 1) / blockWidth * bytesPerBlock * rows(height)
    }

    /// The bytes that images in a program's memory take, from the first to the last one used. Images whose distance is 0
    /// follow each other.
    public func transferLength(width: Int, height: Int, depth: Int, bytesPerRow: Int, bytesPerImage: Int) -> Int {
        guard width > 0, height > 0, depth > 0 else { return 0 }
        let image = isPVRTC && bytesPerRow == 0 ? imageLength(width: width, height: height) : bytesPerRow * rows(height)
        return (bytesPerImage == 0 ? image : bytesPerImage) * (depth - 1) + image
    }
}

/// How many levels a texture has down to a single texel.
public func mipmapLevels(width: Int, height: Int, depth: Int = 1) -> Int {
    let size = max(width, height, depth, 1)
    return Int.bitWidth - size.leadingZeroBitCount
}

/// About how many bytes a texture takes, with all of its levels, slices and samples.
public func textureLength(format: Int, width: Int, height: Int, depth: Int, levels: Int, samples: Int, slices: Int) -> Int {
    guard let format = PixelFormat(rawValue: format) else { return 0 }
    var length = 0
    for level in 0..<max(levels, 1) {
        length += format.imageLength(width: max(width >> level, 1), height: max(height >> level, 1)) * max(depth >> level, 1)
    }
    return length * max(samples, 1) * max(slices, 1)
}
