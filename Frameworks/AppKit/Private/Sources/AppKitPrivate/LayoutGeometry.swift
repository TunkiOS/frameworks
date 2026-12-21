import Foundation

/// A rectangle for layout arithmetic, in points, with its origin at its
/// lowest coordinates.
public struct LayoutRect: Equatable, Hashable {
    /// The left edge.
    public var x: Double
    /// The edge at the lowest y.
    public var y: Double
    /// The width.
    public var width: Double
    /// The height.
    public var height: Double

    /// Makes a rectangle.
    public init(x: Double, y: Double, width: Double, height: Double) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }

    /// The empty rectangle at the origin.
    public static let zero = LayoutRect(x: 0, y: 0, width: 0, height: 0)

    /// The left edge.
    public var minX: Double { x }
    /// The lowest y.
    public var minY: Double { y }
    /// The right edge.
    public var maxX: Double { x + width }
    /// The highest y.
    public var maxY: Double { y + height }
    /// The middle across.
    public var midX: Double { x + width / 2 }
    /// The middle up and down.
    public var midY: Double { y + height / 2 }
    /// The width and height.
    public var size: LayoutSize { LayoutSize(width: width, height: height) }

    /// Whether the point is inside, counting the low edges and not the high ones.
    public func contains(x px: Double, y py: Double) -> Bool {
        px >= x && px < x + width && py >= y && py < y + height
    }

    /// The rectangle moved in by the amounts on each side, never smaller than empty.
    public func insetBy(dx: Double, dy: Double) -> LayoutRect {
        LayoutRect(x: x + dx, y: y + dy, width: max(0, width - 2 * dx), height: max(0, height - 2 * dy))
    }
}

/// A width and height for layout arithmetic.
public struct LayoutSize: Equatable, Hashable {
    /// The width.
    public var width: Double
    /// The height.
    public var height: Double

    /// Makes a size.
    public init(width: Double, height: Double) {
        self.width = width
        self.height = height
    }

    /// No size.
    public static let zero = LayoutSize(width: 0, height: 0)
}
