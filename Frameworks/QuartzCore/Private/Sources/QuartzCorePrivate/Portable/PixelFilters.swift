import Foundation

/// A straight color, or a premultiplied one where the context says so, with parts from 0 to 1.
public struct PixelColor: Equatable, Sendable {
    public var red: Double, green: Double, blue: Double, alpha: Double
    public init(_ red: Double, _ green: Double, _ blue: Double, _ alpha: Double = 1) {
        self.red = red; self.green = green; self.blue = blue; self.alpha = alpha
    }

    /// The luminance of the color's parts, with the weights of ITU-R BT.709.
    public var luminance: Double { 0.2126 * red + 0.7152 * green + 0.0722 * blue }
}

/// A change of color, as a matrix of four rows (red, green, blue and alpha of the result) and five columns (the parts of
/// the color it is made from and a constant).
public struct ColorMatrix: Equatable, Sendable {
    /// The twenty numbers, row by row.
    public var values: [Double]

    /// Makes a matrix of twenty numbers; nil for another count.
    public init?(_ values: [Double]) {
        guard values.count == 20 else { return nil }
        self.values = values
    }

    private init(red: [Double], green: [Double], blue: [Double]) { values = red + green + blue + [0, 0, 0, 1, 0] }

    /// Leaves colors as they are.
    public static let identity = ColorMatrix(red: [1, 0, 0, 0, 0], green: [0, 1, 0, 0, 0], blue: [0, 0, 1, 0, 0])

    /// Moves colors away from their gray, or toward it for an amount under 1.
    public static func saturate(_ amount: Double) -> ColorMatrix {
        let gray = [0.2126, 0.7152, 0.0722].map { $0 * (1 - amount) }
        return ColorMatrix(red: [gray[0] + amount, gray[1], gray[2], 0, 0], green: [gray[0], gray[1] + amount, gray[2], 0, 0],
                           blue: [gray[0], gray[1], gray[2] + amount, 0, 0])
    }

    /// Adds an amount to each part.
    public static func brightness(_ amount: Double) -> ColorMatrix {
        ColorMatrix(red: [1, 0, 0, 0, amount], green: [0, 1, 0, 0, amount], blue: [0, 0, 1, 0, amount])
    }

    /// Moves each part away from the middle, or toward it for an amount under 1.
    public static func contrast(_ amount: Double) -> ColorMatrix {
        let middle = (1 - amount) / 2
        return ColorMatrix(red: [amount, 0, 0, 0, middle], green: [0, amount, 0, 0, middle], blue: [0, 0, amount, 0, middle])
    }

    /// The opposite of each part.
    public static let invert = ColorMatrix(red: [-1, 0, 0, 0, 1], green: [0, -1, 0, 0, 1], blue: [0, 0, -1, 0, 1])

    /// Turns hues by an angle in radians: the hue-rotate matrix of the W3C's Filter Effects.
    public static func hueRotate(_ angle: Double) -> ColorMatrix {
        let c = cos(angle), s = sin(angle)
        return ColorMatrix(red: [0.213 + c * 0.787 - s * 0.213, 0.715 - c * 0.715 - s * 0.715, 0.072 - c * 0.072 + s * 0.928, 0, 0],
                           green: [0.213 - c * 0.213 + s * 0.143, 0.715 + c * 0.285 + s * 0.140, 0.072 - c * 0.072 - s * 0.283, 0, 0],
                           blue: [0.213 - c * 0.213 - s * 0.787, 0.715 - c * 0.715 + s * 0.715, 0.072 + c * 0.928 + s * 0.072, 0, 0])
    }

    /// The color a straight color becomes, each part kept between 0 and 1.
    public func apply(_ color: PixelColor) -> PixelColor {
        func row(_ index: Int) -> Double {
            let sum = values[index] * color.red + values[index + 1] * color.green + values[index + 2] * color.blue
            return min(max(sum + values[index + 3] * color.alpha + values[index + 4], 0), 1)
        }
        return PixelColor(row(0), row(5), row(10), row(15))
    }
}

/// How the content of a layer shows by what it lets through of the backdrop behind it.
public enum Vibrancy: Equatable, Sendable {
    /// Content of any color shows the backdrop's colors through a matrix, by its alpha.
    case matrix(ColorMatrix)
    /// The backdrop is dodged by the first gray where the content is light, then mixed with the second color where the
    /// result is dark. Black content leaves the backdrop alone.
    case dark(PixelColor, PixelColor)
    /// The backdrop is burned by the first gray, times the content, then mixed with the second color where the result is
    /// light.
    case light(PixelColor, PixelColor)

    /// The opaque color seen where `content`, premultiplied, lies over an opaque `backdrop`.
    ///
    /// QUIRK: none of this is documented. The three formulas were found by rendering content of chosen colors with these
    /// filters over chosen backdrops with CARenderer on macOS 27.0, and give its results to one level in 255; pinned by
    /// vibrancyMatchesTheSystem and runBackdropTests.
    public func over(_ backdrop: PixelColor, content: PixelColor) -> PixelColor {
        func clamped(_ value: Double) -> Double { min(max(value, 0), 1) }
        let source = [content.red, content.green, content.blue], behind = [backdrop.red, backdrop.green, backdrop.blue]
        let alpha = content.alpha
        var seen: [Double]
        let mixed: PixelColor
        switch self {
        case .matrix(let matrix):
            let through = matrix.apply(backdrop)
            seen = zip([through.red, through.green, through.blue], behind).map { $0 * alpha + $1 * (1 - alpha) }
            return PixelColor(seen[0], seen[1], seen[2])
        case .dark(let first, let second):
            let gray = [first.red, first.green, first.blue]
            seen = (0..<3).map { part in
                let dodged = behind[part] / max(1 - gray[part] * first.alpha, 1.0 / 255)
                return clamped(behind[part] + source[part] * (dodged - behind[part]))
            }
            mixed = second
        case .light(let first, let second):
            let gray = [first.red, first.green, first.blue]
            seen = (0..<3).map { part in
                let burned = 1 - (1 - behind[part]) / max(1 - (1 - gray[part]) * first.alpha, 1.0 / 255)
                return clamped(source[part] * burned + (1 - alpha) * behind[part])
            }
            mixed = second
        }
        // The second color lies over the result by the fourth power of how light it is, or how dark.
        let light = PixelColor(seen[0], seen[1], seen[2]).luminance
        let reach: Double
        if case .light = self { reach = pow(light, 4) } else { reach = pow(max(1 - light, 0), 4) }
        let share = mixed.alpha * reach, parts = [mixed.red, mixed.green, mixed.blue]
        seen = (0..<3).map { clamped(seen[$0] * (1 - share * alpha) + parts[$0] * share * source[$0]) }
        return PixelColor(seen[0], seen[1], seen[2])
    }
}

/// A picture of 8-bit pixels: red, green, blue and alpha, premultiplied, row by row.
public struct PixelPicture: Equatable, Sendable {
    public let width: Int, height: Int
    public var pixels: [UInt8]

    /// Makes a picture; `pixels` has four bytes for each of them.
    public init(width: Int, height: Int, pixels: [UInt8]) {
        precondition(pixels.count == width * height * 4)
        self.width = width
        self.height = height
        self.pixels = pixels
    }

    /// Changes each pixel's color, taken straight.
    public mutating func apply(_ matrix: ColorMatrix) {
        guard matrix != .identity else { return }
        // Runs of one color, common behind a view, are worked out once.
        var last: (UInt8, UInt8, UInt8, UInt8) = (0, 0, 0, 0), made = Self.bytes(Self.changed(last, by: matrix))
        pixels.withUnsafeMutableBufferPointer { bytes in
            for at in stride(from: 0, to: bytes.count, by: 4) {
                let pixel = (bytes[at], bytes[at + 1], bytes[at + 2], bytes[at + 3])
                if pixel != last { last = pixel; made = Self.bytes(Self.changed(pixel, by: matrix)) }
                bytes[at] = made.0; bytes[at + 1] = made.1; bytes[at + 2] = made.2; bytes[at + 3] = made.3
            }
        }
    }

    private static func changed(_ pixel: (UInt8, UInt8, UInt8, UInt8), by matrix: ColorMatrix) -> PixelColor {
        let alpha = Double(pixel.3) / 255
        // A clear pixel has no color to change.
        guard alpha > 0 else { return PixelColor(0, 0, 0, 0) }
        let color = matrix.apply(PixelColor(Double(pixel.0) / 255 / alpha, Double(pixel.1) / 255 / alpha, Double(pixel.2) / 255 / alpha, alpha))
        return PixelColor(color.red * color.alpha, color.green * color.alpha, color.blue * color.alpha, color.alpha)
    }

    private static func bytes(_ color: PixelColor) -> (UInt8, UInt8, UInt8, UInt8) {
        func byte(_ value: Double) -> UInt8 { UInt8(min(max(value, 0), 1) * 255 + 0.5) }
        return (byte(color.red), byte(color.green), byte(color.blue), byte(color.alpha))
    }

    /// Blurs the picture with a Gaussian whose standard deviation is `radius` pixels. Past the edges the picture is
    /// clear, unless `keepsEdges`, where the weights of what is inside are made up to one, so that the edges keep
    /// their strength.
    public mutating func blur(radius: Double, keepsEdges: Bool) {
        guard radius > 0.1, width > 0, height > 0 else { return }
        // A wide blur has no detail left to lose: it is worked out on a smaller picture of averages.
        let step = max(Int(radius / 4), 1)
        let across = BlurAxis(count: width, step: step, radius: radius, keepsEdges: keepsEdges)
        let down = BlurAxis(count: height, step: step, radius: radius, keepsEdges: keepsEdges)
        var small = [Float](repeating: 0, count: across.cells * down.cells * 4)
        pixels.withUnsafeBufferPointer { bytes in
            small.withUnsafeMutableBufferPointer { sums in
                for y in 0..<height {
                    let row = y / step * across.cells * 4
                    for x in 0..<width {
                        let from = (y * width + x) * 4, to = row + x / step * 4
                        for part in 0..<4 { sums[to + part] += Float(bytes[from + part]) }
                    }
                }
            }
        }
        var middle = [Float](repeating: 0, count: small.count)
        across.run(small, into: &middle, lines: down.cells, stride: 4, lineStride: across.cells * 4)
        down.run(middle, into: &small, lines: across.cells, stride: across.cells * 4, lineStride: 4)
        let columns = across.places(), rows = down.places(), cells = across.cells
        small.withUnsafeBufferPointer { values in
            pixels.withUnsafeMutableBufferPointer { bytes in
                for y in 0..<height {
                    let (top, bottom, lower) = rows[y]
                    for x in 0..<width {
                        let (left, right, nearer) = columns[x]
                        let to = (y * width + x) * 4
                        for part in 0..<4 {
                            let a = values[(top * cells + left) * 4 + part], b = values[(top * cells + right) * 4 + part]
                            let c = values[(bottom * cells + left) * 4 + part], d = values[(bottom * cells + right) * 4 + part]
                            let upper = a + (b - a) * nearer, under = c + (d - c) * nearer
                            bytes[to + part] = UInt8(min(max(upper + (under - upper) * lower, 0), 255) + 0.5)
                        }
                    }
                }
            }
        }
    }

    /// The picture seen where `content` lies over this one with a vibrancy: opaque where there is content, and clear
    /// elsewhere. Both have one size.
    public func vibrant(_ content: PixelPicture, _ vibrancy: Vibrancy) -> PixelPicture {
        precondition(content.width == width && content.height == height)
        var made = [UInt8](repeating: 0, count: pixels.count)
        for at in stride(from: 0, to: pixels.count, by: 4) where content.pixels[at + 3] > 0 {
            func color(_ bytes: [UInt8]) -> PixelColor {
                PixelColor(Double(bytes[at]) / 255, Double(bytes[at + 1]) / 255, Double(bytes[at + 2]) / 255, Double(bytes[at + 3]) / 255)
            }
            var behind = color(pixels)
            let shown = behind.alpha
            // Where the backdrop is clear in part, the content shows by what there is of it.
            guard shown > 0 else { continue }
            behind = PixelColor(behind.red / shown, behind.green / shown, behind.blue / shown)
            var seen = vibrancy.over(behind, content: color(content.pixels))
            seen = PixelColor(seen.red * shown, seen.green * shown, seen.blue * shown, shown)
            (made[at], made[at + 1], made[at + 2], made[at + 3]) = Self.bytes(seen)
        }
        return PixelPicture(width: width, height: height, pixels: made)
    }
}

/// One direction of a blur: pixels gathered into cells of `step`, and the weights a cell is mixed with.
private struct BlurAxis {
    let count: Int, step: Int, cells: Int, keepsEdges: Bool
    let weights: [Float]

    init(count: Int, step: Int, radius: Double, keepsEdges: Bool) {
        self.count = count
        self.step = step
        self.keepsEdges = keepsEdges
        cells = (count + step - 1) / step
        let deviation = radius / Double(step), reach = Int((deviation * 3).rounded(.up))
        let shape = (-reach...reach).map { exp(-Double($0 * $0) / (2 * deviation * deviation)) }
        let total = shape.reduce(0, +)
        weights = shape.map { Float($0 / total) }
    }

    /// How many pixels a cell holds.
    private func size(_ cell: Int) -> Int { min((cell + 1) * step, count) - cell * step }

    /// Mixes the sums in the cells of each line into averages.
    func run(_ source: [Float], into target: inout [Float], lines: Int, stride: Int, lineStride: Int) {
        let reach = weights.count / 2
        // What the weights inside the picture come to at each cell.
        let shares = (0..<cells).map { cell -> Float in
            var inside: Float = 0
            for near in max(cell - reach, 0)...min(cell + reach, cells - 1) { inside += weights[near - cell + reach] * Float(size(near)) }
            return keepsEdges ? 1 / inside : 1 / Float(step)
        }
        source.withUnsafeBufferPointer { source in
            target.withUnsafeMutableBufferPointer { target in
                for line in 0..<lines {
                    let start = line * lineStride
                    for cell in 0..<cells {
                        var sums = SIMD4<Float>(repeating: 0)
                        for near in max(cell - reach, 0)...min(cell + reach, cells - 1) {
                            let at = start + near * stride
                            sums += SIMD4(source[at], source[at + 1], source[at + 2], source[at + 3]) * weights[near - cell + reach]
                        }
                        sums *= shares[cell]
                        let at = start + cell * stride
                        for part in 0..<4 { target[at + part] = sums[part] }
                    }
                }
            }
        }
    }

    /// For each pixel, the cells before and after its middle and how near it is to the second.
    func places() -> [(Int, Int, Float)] {
        (0..<count).map { pixel in
            let place = (Double(pixel) + 0.5) / Double(step) - 0.5
            let low = min(max(Int(place.rounded(.down)), 0), cells - 1)
            return (low, min(low + 1, cells - 1), Float(min(max(place - Double(low), 0), 1)))
        }
    }
}
