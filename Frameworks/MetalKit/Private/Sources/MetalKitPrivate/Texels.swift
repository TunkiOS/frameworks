/// One level of a texture's texels: every face or layer, one after another.
public struct Texels: Equatable {
    /// The raw value of the Metal pixel format.
    public var format: UInt
    public var width: Int
    public var height: Int
    public var bytesPerRow: Int
    /// The rows of one face or layer: rows of blocks, in a compressed format.
    public var rows: Int
    public var bytes: [UInt8]

    public init(format: UInt, width: Int, height: Int, bytesPerRow: Int, rows: Int? = nil, bytes: [UInt8]) {
        self.format = format
        self.width = width
        self.height = height
        self.bytesPerRow = bytesPerRow
        self.rows = rows ?? height
        self.bytes = bytes
    }

    public var bytesPerFace: Int { bytesPerRow * rows }

    /// Puts the last row first, in each face.
    public mutating func flip() {
        guard bytesPerFace > 0 else { return }
        var flipped: [UInt8] = []
        flipped.reserveCapacity(bytes.count)
        for face in stride(from: 0, through: bytes.count - bytesPerFace, by: bytesPerFace) {
            for row in (0..<rows).reversed() {
                let start = face + row * bytesPerRow
                flipped += bytes[start..<start + bytesPerRow]
            }
        }
        bytes = flipped
    }

    /// Takes a column of six squares apart into the faces of a cube, or returns nil when it isn't one.
    public func cube() -> Texels? {
        guard width > 0, height == width * 6, rows == height else { return nil }
        return Texels(format: format, width: width, height: width, bytesPerRow: bytesPerRow, bytes: bytes)
    }
}

/// How the bytes of a decoded picture are laid out.
public struct PictureLayout {
    public enum Alpha: Sendable { case none, first, last, ignoredFirst, ignoredLast }
    public enum Order: Sendable { case big, little16, little32 }

    public var width: Int
    public var height: Int
    public var bitsPerChannel: Int
    public var bitsPerPixel: Int
    public var bytesPerRow: Int
    /// 1 for gray, 3 for red, green and blue.
    public var colors: Int
    public var alpha: Alpha
    public var isPremultiplied: Bool
    public var order: Order

    public init(width: Int, height: Int, bitsPerChannel: Int, bitsPerPixel: Int, bytesPerRow: Int, colors: Int,
                alpha: Alpha, isPremultiplied: Bool, order: Order) {
        self.width = width
        self.height = height
        self.bitsPerChannel = bitsPerChannel
        self.bitsPerPixel = bitsPerPixel
        self.bytesPerRow = bytesPerRow
        self.colors = colors
        self.alpha = alpha
        self.isPremultiplied = isPremultiplied
        self.order = order
    }

    private var channels: Int { colors + (alpha == .none ? 0 : 1) }

    private func holds(_ bytes: [UInt8]) -> Bool {
        width > 0 && height > 0 && bytesPerRow * 8 >= width * bitsPerPixel
            && bytes.count >= bytesPerRow * (height - 1) + (width * bitsPerPixel + 7) / 8
    }

    /// The texels of a picture as it is in memory, not one byte changed. Only gray and four-channel pictures with 8 bits have
    /// a format like that.
    public func texelsAsTheyAre(_ bytes: [UInt8]) -> Texels? {
        guard bitsPerChannel == 8, holds(bytes) else { return nil }
        let format: UInt
        switch (colors, bitsPerPixel, alpha) {
        case (1, 8, .none): format = TextureFormat.r8
        case (3, 32, .first), (3, 32, .ignoredFirst): format = TextureFormat.bgra8
        case (3, 32, _): format = TextureFormat.rgba8
        default: return nil
        }
        let row = width * bitsPerPixel / 8
        var packed: [UInt8] = []
        packed.reserveCapacity(row * height)
        for y in 0..<height { packed += bytes[y * bytesPerRow..<y * bytesPerRow + row] }
        return Texels(format: format, width: width, height: height, bytesPerRow: row, bytes: packed)
    }

    /// The texels of a picture read from a file: gray, gray with alpha, or color with alpha, which is blue first with 8 bits and
    /// red first with 16. Colors aren't multiplied by alpha.
    public func texels(_ bytes: [UInt8]) -> Texels? {
        guard bitsPerChannel == 8 || bitsPerChannel == 16, colors == 1 || colors == 3, holds(bytes) else { return nil }
        let size = bitsPerChannel / 8, pixel = bitsPerPixel / 8
        // A picture without alpha can have a channel that is nothing.
        guard bitsPerPixel == pixel * 8, pixel >= channels * size, pixel <= 8 else { return nil }
        let hasAlpha = alpha == .first || alpha == .last
        let alphaFirst = alpha == .first || alpha == .ignoredFirst
        let full = bitsPerChannel == 8 ? 0xFF : 0xFFFF
        let made = colors == 1 ? (hasAlpha ? 2 : 1) : 4
        let format: UInt = switch (made, size) {
        case (1, 1): TextureFormat.r8
        case (1, _): TextureFormat.r16
        case (2, 1): TextureFormat.rg8
        case (2, _): 60
        case (_, 1): TextureFormat.bgra8
        default: TextureFormat.rgba16
        }
        // Where the bytes of a channel are: the order can turn around those of a sample, or of four bytes.
        func byte(_ index: Int) -> Int {
            switch order {
            case .big: index
            case .little16: index ^ 1
            case .little32: index ^ 3
            }
        }
        var result = [UInt8](repeating: 0, count: width * height * made * size)
        var target = 0
        for y in 0..<height {
            for x in 0..<width {
                let start = y * bytesPerRow + x * pixel
                func channel(_ index: Int) -> Int {
                    size == 1 ? Int(bytes[start + byte(index)])
                        : Int(bytes[start + byte(index * 2)]) << 8 | Int(bytes[start + byte(index * 2 + 1)])
                }
                let opacity = hasAlpha ? channel(alphaFirst ? 0 : colors) : full
                func color(_ index: Int) -> Int {
                    let value = channel(index + (alphaFirst ? 1 : 0))
                    guard isPremultiplied, hasAlpha else { return value }
                    return opacity == 0 ? 0 : min((value * full + opacity / 2) / opacity, full)
                }
                func write(_ value: Int) {
                    result[target] = UInt8(value & 0xFF)
                    if size == 2 { result[target + 1] = UInt8(value >> 8) }
                    target += size
                }
                if colors == 1 {
                    write(color(0))
                    if hasAlpha { write(opacity) }
                } else {
                    let blueFirst = size == 1
                    write(color(blueFirst ? 2 : 0))
                    write(color(1))
                    write(color(blueFirst ? 0 : 2))
                    write(opacity)
                }
            }
        }
        return Texels(format: format, width: width, height: height, bytesPerRow: width * made * size, bytes: result)
    }
}
