// Points, sizes and rectangles for view layout, in points, independent of
// any graphics library: the framework converts its own to and from these.

/// A point.
public struct ViewPoint: Equatable {
    public var x: Double, y: Double
    public init(x: Double, y: Double) { (self.x, self.y) = (x, y) }
    public static let zero = ViewPoint(x: 0, y: 0)
}

/// A width and height.
public struct ViewSize: Equatable {
    public var width: Double, height: Double
    public init(width: Double, height: Double) { (self.width, self.height) = (width, height) }
    public static let zero = ViewSize(width: 0, height: 0)
}

/// A rectangle by its origin and size.
public struct ViewRect: Equatable {
    public var origin: ViewPoint
    public var size: ViewSize

    public init(x: Double, y: Double, width: Double, height: Double) {
        origin = ViewPoint(x: x, y: y)
        size = ViewSize(width: width, height: height)
    }

    public init(origin: ViewPoint, size: ViewSize) { (self.origin, self.size) = (origin, size) }

    public static let zero = ViewRect(x: 0, y: 0, width: 0, height: 0)

    public var width: Double { size.width }
    public var height: Double { size.height }
    public var minX: Double { origin.x }
    public var minY: Double { origin.y }
    public var maxX: Double { origin.x + size.width }
    public var maxY: Double { origin.y + size.height }
    public var midX: Double { origin.x + size.width / 2 }
    public var midY: Double { origin.y + size.height / 2 }

    /// Whether the point is inside, the low edges included and the high ones not.
    public func contains(_ point: ViewPoint) -> Bool {
        point.x >= minX && point.x < maxX && point.y >= minY && point.y < maxY
    }

    /// The rectangle grown (negative) or shrunk (positive) by the distances on each side.
    public func insetBy(dx: Double, dy: Double) -> ViewRect {
        ViewRect(x: minX + dx, y: minY + dy, width: width - 2 * dx, height: height - 2 * dy)
    }
}

/// Space around a rectangle's edges.
public struct EdgeInsets: Equatable {
    public var top: Double, left: Double, bottom: Double, right: Double
    public init(top: Double = 0, left: Double = 0, bottom: Double = 0, right: Double = 0) {
        (self.top, self.left, self.bottom, self.right) = (top, left, bottom, right)
    }
}
