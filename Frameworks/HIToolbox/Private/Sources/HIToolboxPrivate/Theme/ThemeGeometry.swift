// The pieces the theme's measurements are made of: rectangles, the rule
// that derives one rectangle from another, and shapes made of rectangles.

/// A rectangle by its edges, in the theme's coordinates (y grows down).
public struct ThemeRect: Hashable, Sendable {
    public var minX: Double
    public var minY: Double
    public var maxX: Double
    public var maxY: Double

    public init(minX: Double, minY: Double, maxX: Double, maxY: Double) {
        self.minX = minX
        self.minY = minY
        self.maxX = maxX
        self.maxY = maxY
    }

    public init(x: Double, y: Double, width: Double, height: Double) {
        self.init(minX: x, minY: y, maxX: x + width, maxY: y + height)
    }

    public static let zero = ThemeRect(minX: 0, minY: 0, maxX: 0, maxY: 0)

    public var width: Double { maxX - minX }
    public var height: Double { maxY - minY }
    public var isEmpty: Bool { width <= 0 || height <= 0 }

    /// Grown by `dx` on the left and right and `dy` above and below.
    public func outset(_ dx: Double, _ dy: Double) -> ThemeRect {
        ThemeRect(minX: minX - dx, minY: minY - dy, maxX: maxX + dx, maxY: maxY + dy)
    }

    public func contains(x: Double, y: Double) -> Bool {
        x >= minX && x < maxX && y >= minY && y < maxY
    }

    /// The same rectangle with x and y swapped.
    var transposed: ThemeRect { ThemeRect(minX: minY, minY: minX, maxX: maxY, maxY: maxX) }
}

/// Rounds to the nearest whole number, halves up.
func nearest(_ value: Double) -> Double { (value + 0.5).rounded(.down) }

/// One edge of a rectangle the theme derives from another: a constant,
/// plus parts of the source's two edges along the same axis, plus a part of
/// a title's width. When a weight is a half, the edge is centered and lands
/// on a whole pixel.
public struct ThemeEdge: Hashable, Sendable {
    public var constant: Double
    public var low: Double
    public var high: Double
    public var title: Double

    public init(_ constant: Double, low: Double = 0, high: Double = 0, title: Double = 0) {
        self.constant = constant
        self.low = low
        self.high = high
        self.title = title
    }

    /// From the source's near edge.
    public static func near(_ offset: Double) -> ThemeEdge { ThemeEdge(offset, low: 1) }
    /// From the source's far edge.
    public static func far(_ offset: Double) -> ThemeEdge { ThemeEdge(offset, high: 1) }
    /// From the source's middle.
    public static func middle(_ offset: Double) -> ThemeEdge { ThemeEdge(offset, low: 0.5, high: 0.5) }

    func value(low lowEdge: Double, high highEdge: Double, title width: Double) -> Double {
        let value = constant + low * lowEdge + high * highEdge + title * width
        return low == 0.5 || high == 0.5 || title == 0.5 ? nearest(value) : value
    }
}

/// How a rectangle follows another: one rule for each of its edges.
public struct ThemeEdges: Hashable, Sendable {
    public var minX: ThemeEdge
    public var minY: ThemeEdge
    public var maxX: ThemeEdge
    public var maxY: ThemeEdge

    public init(_ minX: ThemeEdge, _ minY: ThemeEdge, _ maxX: ThemeEdge, _ maxY: ThemeEdge) {
        self.minX = minX
        self.minY = minY
        self.maxX = maxX
        self.maxY = maxY
    }

    /// The source itself, grown by the given amounts on each side.
    public static func outset(left: Double = 0, top: Double = 0, right: Double = 0, bottom: Double = 0) -> ThemeEdges {
        ThemeEdges(.near(-left), .near(-top), .far(right), .far(bottom))
    }

    public static let same = outset()

    public func apply(to rect: ThemeRect, titleWidth: Double = 0) -> ThemeRect {
        ThemeRect(minX: minX.value(low: rect.minX, high: rect.maxX, title: titleWidth),
                  minY: minY.value(low: rect.minY, high: rect.maxY, title: titleWidth),
                  maxX: maxX.value(low: rect.minX, high: rect.maxX, title: titleWidth),
                  maxY: maxY.value(low: rect.minY, high: rect.maxY, title: titleWidth))
    }
}
