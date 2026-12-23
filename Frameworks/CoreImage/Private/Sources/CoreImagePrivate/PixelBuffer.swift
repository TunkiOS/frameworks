/// One pixel: red, green, blue and alpha as floats, the color premultiplied by the alpha unless said otherwise.
public typealias PixelColor = SIMD4<Float>

/// Pixels of a rectangle, premultiplied, kept in rows from the top as bitmaps keep them.
public struct PixelBuffer {
    /// The pixels the buffer covers.
    public let rect: PixelRect
    /// The colors, row by row from the top row.
    public var data: [PixelColor]

    /// Makes a buffer of transparent pixels.
    public init(_ rect: PixelRect) {
        self.rect = rect
        data = Array(repeating: .zero, count: rect.count)
    }

    /// Makes a buffer of colors that are already there; the count must be the rectangle's.
    public init(_ rect: PixelRect, data: [PixelColor]) {
        precondition(data.count == rect.count, "a color for each pixel")
        self.rect = rect
        self.data = data
    }

    /// The index in `data` of the pixel at column `x`, row `y` of Core Image's space (rows count up).
    @inline(__always) public func index(_ x: Int, _ y: Int) -> Int { (rect.maxY - 1 - y) * rect.width + (x - rect.x) }

    /// The pixel at `x`, `y`; transparent outside the rectangle.
    @inline(__always) public func at(_ x: Int, _ y: Int) -> PixelColor {
        x >= rect.x && x < rect.maxX && y >= rect.y && y < rect.maxY ? data[index(x, y)] : .zero
    }

    /// Copies in the pixels where `other` overlaps this buffer.
    public mutating func copy(from other: PixelBuffer) {
        let overlap = rect.intersection(other.rect)
        guard !overlap.isEmpty else { return }
        for y in overlap.y..<overlap.maxY {
            let to = index(overlap.x, y), from = other.index(overlap.x, y)
            for offset in 0..<overlap.width { data[to + offset] = other.data[from + offset] }
        }
    }

    /// Each component within 0...1; NaN, which a filter's arithmetic can make, becomes 0.
    @inline(__always) public static func clamped(_ c: PixelColor) -> PixelColor {
        c.replacing(with: 0, where: c .< 0 .| c .!= c).replacing(with: 1, where: c .> 1)
    }
}
