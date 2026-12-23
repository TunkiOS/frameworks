import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// Rectangle arithmetic the way Core Image uses it: an image without edges
/// has an infinite extent, and an image with nothing in it has a null one.
public enum ImageGeometry {
    /// The extent of an image without edges, such as a flat color.
    public static let infinite = CGRect(x: -CGFloat.greatestFiniteMagnitude / 2, y: -CGFloat.greatestFiniteMagnitude / 2,
                                        width: .greatestFiniteMagnitude, height: .greatestFiniteMagnitude)

    /// Whether the rectangle is the infinite one, or so large that it might as well be.
    public static func isInfinite(_ rect: CGRect) -> Bool {
        rect.width >= CGFloat.greatestFiniteMagnitude / 4 || rect.height >= CGFloat.greatestFiniteMagnitude / 4
    }

    /// Whether the rectangle covers no area; a null rectangle does not.
    public static func isEmpty(_ rect: CGRect) -> Bool { !(rect.width > 0 && rect.height > 0) }

    /// The smallest rectangle holding both; an empty one adds nothing.
    public static func union(_ a: CGRect, _ b: CGRect) -> CGRect {
        if isInfinite(a) || isInfinite(b) { return infinite }
        if isEmpty(a) { return b }
        if isEmpty(b) { return a }
        let x = min(a.minX, b.minX), y = min(a.minY, b.minY)
        return CGRect(x: x, y: y, width: max(a.maxX, b.maxX) - x, height: max(a.maxY, b.maxY) - y)
    }

    /// The area both cover; the infinite rectangle leaves the other alone.
    public static func intersection(_ a: CGRect, _ b: CGRect) -> CGRect {
        if isInfinite(a) { return b }
        if isInfinite(b) { return a }
        return a.intersection(b)
    }

    /// The rectangle grown by `amount` on every side; empty and infinite ones stay as they are.
    public static func outset(_ rect: CGRect, by amount: CGFloat) -> CGRect {
        isInfinite(rect) || isEmpty(rect)
            ? rect
            : CGRect(x: rect.minX - amount, y: rect.minY - amount, width: rect.width + 2 * amount, height: rect.height + 2 * amount)
    }

    /// The smallest rectangle of whole pixels holding the rectangle; empty and infinite ones stay as they are.
    public static func integral(_ rect: CGRect) -> CGRect {
        guard !isInfinite(rect), !isEmpty(rect) else { return rect }
        let pixels = PixelRect(covering: rect)
        return pixels.isEmpty ? rect : pixels.cgRect
    }

    /// The bounding box, in whole pixels, of the rectangle after a transform; infinite stays infinite.
    public static func transform(_ rect: CGRect, by transform: CGAffineTransform) -> CGRect {
        isInfinite(rect) || isEmpty(rect) ? rect : integral(rect.applying(transform))
    }
}

/// A rectangle of whole pixels, with the origin at the lower left as Core Image counts them.
public struct PixelRect: Equatable {
    /// The column of the left edge.
    public var x = 0
    /// The row of the bottom edge.
    public var y = 0
    /// The number of columns.
    public var width = 0
    /// The number of rows.
    public var height = 0

    /// Makes the empty rectangle at the origin.
    public init() {}

    /// Makes a rectangle from its corner and size.
    public init(x: Int, y: Int, width: Int, height: Int) {
        (self.x, self.y, self.width, self.height) = (x, y, width, height)
    }

    /// Makes the rectangle of the pixels `rect` touches; empty for an empty, null or infinite one.
    public init(covering rect: CGRect) {
        guard !ImageGeometry.isInfinite(rect), !ImageGeometry.isEmpty(rect),
              abs(Double(rect.minX)) < 1e8, abs(Double(rect.minY)) < 1e8, Double(rect.width) < 1e8, Double(rect.height) < 1e8
        else { return }
        // A rectangle that is off whole pixels by rounding error keeps its size.
        let minX = Int(floor(Double(rect.minX) + 1e-3)), minY = Int(floor(Double(rect.minY) + 1e-3))
        let maxX = Int(ceil(Double(rect.maxX) - 1e-3)), maxY = Int(ceil(Double(rect.maxY) - 1e-3))
        (x, y, width, height) = (minX, minY, maxX - minX, maxY - minY)
    }

    /// Whether the rectangle holds no pixels.
    public var isEmpty: Bool { width <= 0 || height <= 0 }
    /// The column just past the right edge.
    public var maxX: Int { x + width }
    /// The row just past the top edge.
    public var maxY: Int { y + height }
    /// The number of pixels; zero when empty.
    public var count: Int { isEmpty ? 0 : width * height }
    /// The rectangle as a `CGRect`.
    public var cgRect: CGRect { CGRect(x: CGFloat(x), y: CGFloat(y), width: CGFloat(width), height: CGFloat(height)) }

    /// The pixels in both rectangles.
    public func intersection(_ other: PixelRect) -> PixelRect {
        let minX = max(x, other.x), minY = max(y, other.y)
        return PixelRect(x: minX, y: minY, width: max(0, min(maxX, other.maxX) - minX), height: max(0, min(maxY, other.maxY) - minY))
    }

    /// The rectangle grown by `amount` pixels on every side.
    public func outset(_ amount: Int) -> PixelRect {
        PixelRect(x: x - amount, y: y - amount, width: width + 2 * amount, height: height + 2 * amount)
    }
}
