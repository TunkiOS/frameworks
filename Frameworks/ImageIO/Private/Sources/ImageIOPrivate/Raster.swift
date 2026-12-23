/// What the numbers of a pixel mean.
@frozen public enum PixelModel: Sendable {
    /// One number, from black to white.
    case gray
    /// Red, green and blue.
    case rgb
    /// Four inks.
    case cmyk
}

/// Pixels in rows from the top. A pixel of colors always takes four numbers, of which the last is alpha or means nothing; a gray one takes
/// one, or two with alpha. Numbers of 16 bits have their high byte first.
public struct Raster: Equatable, Sendable {
    public let width: Int
    public let height: Int
    public let model: PixelModel
    public let hasAlpha: Bool
    /// Whether the colors were multiplied by alpha.
    public var isPremultiplied = false
    /// 8 or 16.
    public let depth: Int
    public var pixels: [UInt8]

    /// The longest side that is read, so that a damaged header can't ask for more memory than there is.
    static let longestSide = 65535

    /// How many numbers a pixel has.
    public var channels: Int { model == .gray ? (hasAlpha ? 2 : 1) : 4 }
    /// The bytes of a pixel, and of a row.
    public var pixelBytes: Int { channels * depth / 8 }
    public var rowBytes: Int { width * pixelBytes }

    /// Pixels that are all there; nil when the count of the bytes or a side is wrong.
    public init?(width: Int, height: Int, model: PixelModel, hasAlpha: Bool, depth: Int = 8, pixels: [UInt8]) {
        guard Raster.isPossible(width, height) else { return nil }
        self.init(unchecked: width, height, model, hasAlpha, depth, pixels)
        guard pixels.count == rowBytes * height else { return nil }
    }

    /// Pixels that are all zero.
    init(blank width: Int, _ height: Int, model: PixelModel, hasAlpha: Bool, depth: Int = 8) {
        self.init(unchecked: width, height, model, hasAlpha, depth, [])
        pixels = [UInt8](repeating: 0, count: rowBytes * height)
    }

    private init(unchecked width: Int, _ height: Int, _ model: PixelModel, _ hasAlpha: Bool, _ depth: Int, _ pixels: [UInt8]) {
        (self.width, self.height, self.model, self.hasAlpha, self.depth, self.pixels) = (width, height, model, hasAlpha, depth, pixels)
    }

    static func isPossible(_ width: Int, _ height: Int) -> Bool {
        width > 0 && height > 0 && width <= longestSide && height <= longestSide && width * height <= 1 << 29
    }

    /// The same with numbers of 8 bits.
    public var eightBit: Raster {
        guard depth == 16 else { return self }
        var result = Raster(blank: width, height, model: model, hasAlpha: hasAlpha)
        result.isPremultiplied = isPremultiplied
        for index in result.pixels.indices {
            let value = Int(pixels[index * 2]) << 8 | Int(pixels[index * 2 + 1])
            result.pixels[index] = UInt8((value * 255 + 32767) / 65535)
        }
        return result
    }

    /// The same as red, green, blue and alpha of 8 bits, not multiplied.
    public var straight: Raster {
        let source = eightBit
        var result = Raster(blank: width, height, model: .rgb, hasAlpha: hasAlpha)
        for index in 0..<width * height {
            let (from, to) = (index * source.channels, index * 4)
            var alpha = 255
            switch source.model {
            case .gray:
                for channel in 0..<3 { result.pixels[to + channel] = source.pixels[from] }
                if hasAlpha { alpha = Int(source.pixels[from + 1]) }
            case .rgb:
                for channel in 0..<3 { result.pixels[to + channel] = source.pixels[from + channel] }
                if hasAlpha { alpha = Int(source.pixels[from + 3]) }
            case .cmyk:
                let black = 255 - Int(source.pixels[from + 3])
                for channel in 0..<3 { result.pixels[to + channel] = UInt8((255 - Int(source.pixels[from + channel])) * black / 255) }
            }
            if source.isPremultiplied, hasAlpha {
                for channel in 0..<3 {
                    result.pixels[to + channel] = alpha == 0 ? 0 : UInt8(min(255, (Int(result.pixels[to + channel]) * 255 + alpha / 2) / alpha))
                }
            }
            result.pixels[to + 3] = UInt8(alpha)
        }
        return result
    }

    /// The same without alpha, over a color.
    public func flattened(over color: (red: Int, green: Int, blue: Int) = (255, 255, 255)) -> Raster {
        guard hasAlpha else { return self }
        let source = straight
        var result = Raster(blank: width, height, model: .rgb, hasAlpha: false)
        let under = [color.red, color.green, color.blue]
        for at in stride(from: 0, to: result.pixels.count, by: 4) {
            let alpha = Int(source.pixels[at + 3])
            for channel in 0..<3 {
                result.pixels[at + channel] = UInt8((Int(source.pixels[at + channel]) * alpha + under[channel] * (255 - alpha) + 127) / 255)
            }
            result.pixels[at + 3] = 255
        }
        return result
    }

    /// The size of an image whose longer side is a given one.
    public static func fitted(_ width: Int, _ height: Int, longest: Int) -> (width: Int, height: Int) {
        let scale = Double(longest) / Double(max(width, height))
        // QUIRK: a half of the shorter side is dropped: 40 by 30 in 10 is 10 by 7, and in 7 it is 7 by 5.
        // Observed on macOS 27.0; the public test pins it.
        func short(_ value: Int) -> Int {
            let exact = Double(value) * scale
            return max(1, Int(exact - exact.rounded(.down) > 0.5 ? exact.rounded(.up) : exact.rounded(.down)))
        }
        return width >= height ? (longest, short(height)) : (short(width), longest)
    }

    /// The image at another size: averages where it gets smaller, and values between pixels where it gets bigger.
    public func resized(width newWidth: Int, height newHeight: Int) -> Raster {
        guard newWidth != width || newHeight != height else { return self }
        let source = eightBit
        let count = source.channels
        let alphaAt = hasAlpha && !isPremultiplied ? count - 1 : nil
        /// For each new place, the old ones that it covers and how much of each.
        func weights(_ from: Int, _ to: Int) -> [(first: Int, shares: [Double])] {
            let scale = Double(from) / Double(to)
            return (0..<to).map { index in
                if scale > 1 {
                    let (start, end) = (Double(index) * scale, min(Double(from), Double(index + 1) * scale))
                    let first = Int(start), last = min(from - 1, Int(end.rounded(.up)) - 1)
                    return (first, (first...last).map { (min(end, Double($0 + 1)) - max(start, Double($0))) / (end - start) })
                }
                let center = max(0, min(Double(from - 1), (Double(index) + 0.5) * scale - 0.5))
                let first = min(from - 1, Int(center)), share = center - Double(first)
                return first + 1 < from && share > 0 ? (first, [1 - share, share]) : (first, [1])
            }
        }
        let columns = weights(width, newWidth), rows = weights(height, newHeight)
        var result = Raster(blank: newWidth, newHeight, model: model, hasAlpha: hasAlpha)
        result.isPremultiplied = isPremultiplied
        source.pixels.withUnsafeBufferPointer { input in
            var sums = [Double](repeating: 0, count: count)
            for y in 0..<newHeight {
                for x in 0..<newWidth {
                    for channel in 0..<count { sums[channel] = 0 }
                    for (rowOffset, rowShare) in rows[y].shares.enumerated() {
                        for (columnOffset, columnShare) in columns[x].shares.enumerated() {
                            let at = ((rows[y].first + rowOffset) * width + columns[x].first + columnOffset) * count
                            let share = rowShare * columnShare
                            // Colors count as much as they are seen.
                            let seen = alphaAt.map { Double(input[at + $0]) / 255 } ?? 1
                            for channel in 0..<count { sums[channel] += Double(input[at + channel]) * share * (channel == alphaAt ? 1 : seen) }
                        }
                    }
                    let seen = alphaAt.map { sums[$0] / 255 } ?? 1
                    for channel in 0..<count {
                        let value = channel == alphaAt ? sums[channel] : seen == 0 ? 0 : sums[channel] / seen
                        result.pixels[(y * newWidth + x) * count + channel] = UInt8(max(0, min(255, value.rounded())))
                    }
                }
            }
        }
        return result
    }

    /// The image turned and mirrored so that it is upright, from one of TIFF's eight orientations.
    public func upright(from orientation: Int) -> Raster {
        guard (2...8).contains(orientation) else { return self }
        let turns = orientation >= 5
        var result = Raster(blank: turns ? height : width, turns ? width : height, model: model, hasAlpha: hasAlpha, depth: depth)
        result.isPremultiplied = isPremultiplied
        let size = pixelBytes
        for y in 0..<result.height {
            for x in 0..<result.width {
                let (fromX, fromY): (Int, Int) = switch orientation {
                case 2: (width - 1 - x, y)
                case 3: (width - 1 - x, height - 1 - y)
                case 4: (x, height - 1 - y)
                case 5: (y, x)
                case 6: (y, height - 1 - x)
                case 7: (width - 1 - y, height - 1 - x)
                default: (width - 1 - y, x)
                }
                let (from, to) = ((fromY * width + fromX) * size, (y * result.width + x) * size)
                for byte in 0..<size { result.pixels[to + byte] = pixels[from + byte] }
            }
        }
        return result
    }
}
