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
}

/// A picture as OpenGL takes it: rows without gaps, red first and alpha last.
public struct TexturePicture: Equatable {
    public var width: Int
    public var height: Int
    /// 1 for gray, 2 for gray with alpha, 3 for color, 4 for color with a fourth channel.
    public var channels: Int
    /// 1 or 2. A channel of two bytes has the low one first.
    public var bytesPerChannel: Int
    /// Whether the last channel says how opaque a pixel is, and isn't nothing.
    public var hasAlpha: Bool
    public var isPremultiplied: Bool
    public var bytes: [UInt8]

    public var bytesPerRow: Int { width * channels * bytesPerChannel }

    public init(width: Int, height: Int, channels: Int, bytesPerChannel: Int, hasAlpha: Bool, isPremultiplied: Bool, bytes: [UInt8]) {
        self.width = width
        self.height = height
        self.channels = channels
        self.bytesPerChannel = bytesPerChannel
        self.hasAlpha = hasAlpha
        self.isPremultiplied = isPremultiplied
        self.bytes = bytes
    }

    /// Puts the channels of a decoded picture in OpenGL's order, or returns nil for one with other channels than of 8 or 16 bits.
    public init?(_ source: [UInt8], _ layout: PictureLayout) {
        let size = layout.bitsPerChannel / 8, pixel = layout.bitsPerPixel / 8
        let made = layout.colors + (layout.alpha == .none ? 0 : 1)
        guard [8, 16].contains(layout.bitsPerChannel), [1, 3].contains(layout.colors), layout.width > 0, layout.height > 0,
              pixel * 8 == layout.bitsPerPixel, pixel >= made * size, pixel <= 8, layout.bytesPerRow >= layout.width * pixel,
              source.count >= layout.bytesPerRow * (layout.height - 1) + layout.width * pixel else { return nil }
        let alphaFirst = layout.alpha == .first || layout.alpha == .ignoredFirst
        // Where a channel's bytes are: the order can turn around those of two or of four bytes.
        let mask = switch layout.order {
        case .big: 0
        case .little16: 1
        case .little32: 3
        }
        var result = [UInt8](repeating: 0, count: layout.width * layout.height * made * size)
        var target = 0
        for y in 0..<layout.height {
            for x in 0..<layout.width {
                let start = y * layout.bytesPerRow + x * pixel
                for channel in 0..<made {
                    let place = (alphaFirst ? (channel + 1) % made : channel) * size
                    result[target] = source[start + ((place + size - 1) ^ mask)]
                    if size == 2 { result[target + 1] = source[start + (place ^ mask)] }
                    target += size
                }
            }
        }
        self.init(width: layout.width, height: layout.height, channels: made, bytesPerChannel: size,
                  hasAlpha: layout.alpha == .first || layout.alpha == .last, isPremultiplied: layout.isPremultiplied, bytes: result)
    }

    /// Leaves out a fourth channel that means nothing.
    public mutating func dropNothing() {
        guard channels == 4, !hasAlpha else { return }
        let pixel = 4 * bytesPerChannel, kept = 3 * bytesPerChannel
        bytes = stride(from: 0, to: bytes.count, by: pixel).flatMap { bytes[$0..<$0 + kept] }
        channels = 3
    }

    /// Puts the last row first.
    public mutating func flip() {
        let row = bytesPerRow
        bytes = (0..<height).reversed().flatMap { bytes[$0 * row..<($0 + 1) * row] }
    }

    /// Multiplies colors by alpha, once.
    public mutating func premultiply() {
        guard hasAlpha, !isPremultiplied else { return }
        isPremultiplied = true
        let size = bytesPerChannel, full = size == 1 ? 0xFF : 0xFFFF
        func value(_ index: Int) -> Int { size == 1 ? Int(bytes[index]) : Int(bytes[index]) | Int(bytes[index + 1]) << 8 }
        for pixel in stride(from: 0, to: bytes.count, by: channels * size) {
            let opacity = value(pixel + (channels - 1) * size)
            for channel in 0..<channels - 1 {
                let index = pixel + channel * size, product = (value(index) * opacity + full / 2) / full
                bytes[index] = UInt8(product & 0xFF)
                if size == 2 { bytes[index + 1] = UInt8(product >> 8) }
            }
        }
    }

    /// The six faces of a cube that are in one picture, above or beside each other, or nil when they aren't squares.
    public var faces: [TexturePicture]? {
        let side = min(width, height)
        guard side > 0, max(width, height) == side * 6 else { return nil }
        let face = side * channels * bytesPerChannel
        return (0..<6).map { index in
            var result = self
            (result.width, result.height) = (side, side)
            result.bytes = (0..<side).flatMap { row -> ArraySlice<UInt8> in
                let start = height > width ? (index * side + row) * face : row * bytesPerRow + index * face
                return bytes[start..<start + face]
            }
            return result
        }
    }

    /// How many smaller pictures there are until one has a single pixel.
    public var smallerLevels: Int { Int.bitWidth - 1 - max(width, height, 1).leadingZeroBitCount }

    /// The number of the OpenGL format to keep this in, or nil when there is no sRGB one.
    public func internalFormat(sRGB: Bool) -> Int32? {
        switch (channels, bytesPerChannel, sRGB) {
        case (1, 1, false): 0x8229
        case (1, 2, false): 0x822A
        case (2, 1, false): 0x822B
        case (2, 2, false): 0x822C
        case (3, 1, false): 0x8051
        case (3, 2, false): 0x8054
        case (4, 1, false): 0x8058
        case (4, 2, false): 0x805B
        case (3, 1, true): 0x8C41
        case (4, 1, true): 0x8C43
        default: nil
        }
    }

    /// The numbers of the OpenGL format and type of the bytes.
    public var format: UInt32 { [0x1903, 0x8227, 0x1907, 0x1908][channels - 1] }
    public var type: UInt32 { bytesPerChannel == 1 ? 0x1401 : 0x1403 }

    /// The same picture with 8 bits for each channel.
    public var withBytes: TexturePicture {
        guard bytesPerChannel == 2 else { return self }
        var result = self
        result.bytesPerChannel = 1
        result.bytes = stride(from: 1, to: bytes.count, by: 2).map { bytes[$0] }
        return result
    }

    /// The number of the OpenGL ES format of the bytes, where gray is luminance, or alpha if that is asked for.
    public func embeddedFormat(grayscaleAsAlpha: Bool) -> UInt32 {
        channels == 1 && grayscaleAsAlpha ? 0x1906 : [0x1909, 0x190A, 0x1907, 0x1908][channels - 1]
    }

    /// The number of the OpenGL ES format to keep this in, which is that of the bytes but for sRGB, or nil when there is no sRGB one.
    public func embeddedInternalFormat(sRGB: Bool, grayscaleAsAlpha: Bool) -> Int32? {
        sRGB ? internalFormat(sRGB: true) : Int32(embeddedFormat(grayscaleAsAlpha: grayscaleAsAlpha))
    }
}
