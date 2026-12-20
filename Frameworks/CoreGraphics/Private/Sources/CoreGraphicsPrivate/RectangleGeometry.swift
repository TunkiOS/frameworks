/// A Core Graphics rectangle with signed extents and distinguished null and infinite values.
public struct RectangleGeometry<Scalar: BinaryFloatingPoint & Sendable>: Equatable, Sendable {
    /// The origin's x coordinate.
    public var x: Scalar
    /// The origin's y coordinate.
    public var y: Scalar
    /// The horizontal extent.
    public var width: Scalar
    /// The vertical extent.
    public var height: Scalar

    /// Creates a rectangle without normalizing its extents.
    public init(x: Scalar, y: Scalar, width: Scalar, height: Scalar) {
        self.x = x; self.y = y; self.width = width; self.height = height
    }

    /// An empty rectangle at the origin.
    public static var zero: Self { Self(x: 0, y: 0, width: 0, height: 0) }
    /// The distinguished nonexistent rectangle.
    public static var null: Self { Self(x: .infinity, y: .infinity, width: 0, height: 0) }
    /// The distinguished rectangle covering the representable coordinate plane.
    public static var infinite: Self {
        Self(x: -.greatestFiniteMagnitude / 2, y: -.greatestFiniteMagnitude / 2,
             width: .greatestFiniteMagnitude, height: .greatestFiniteMagnitude)
    }

    /// Whether either origin coordinate signifies a null rectangle.
    public var isNull: Bool { x == .infinity || y == .infinity }
    /// Whether either dimension is zero or the rectangle is null.
    public var isEmpty: Bool { isNull || width == 0 || height == 0 }
    /// Whether this is the distinguished infinite rectangle.
    public var isInfinite: Bool { self == .infinite }

    /// The normalized minimum x coordinate.
    public var minX: Scalar { isNull ? .infinity : min(x, x + width) }
    /// The normalized minimum y coordinate.
    public var minY: Scalar { isNull ? .infinity : min(y, y + height) }
    /// The normalized maximum x coordinate.
    public var maxX: Scalar { minX + abs(width) }
    /// The normalized maximum y coordinate.
    public var maxY: Scalar { minY + abs(height) }

    /// A rectangle covering the same region with nonnegative extents.
    public var standardized: Self {
        if isNull { return .null }
        return Self(x: width < 0 ? x + width : x, y: height < 0 ? y + height : y,
                    width: abs(width), height: abs(height))
    }

    /// Checks equality of the standardized rectangles.
    public func equals(_ other: Self) -> Bool { standardized == other.standardized }

    /// Tests a point against the half-open rectangle bounds.
    public func contains(x: Scalar, y: Scalar) -> Bool {
        !isEmpty && x >= minX && x < maxX && y >= minY && y < maxY
    }

    /// Tests containment of the other rectangle.
    public func contains(_ other: Self) -> Bool { union(other).equals(self) }

    /// Returns the smallest rectangle containing both inputs, including empty rectangles.
    public func union(_ other: Self) -> Self {
        if isNull { return other.standardized }
        if other.isNull { return standardized }
        if isInfinite || other.isInfinite { return .infinite }
        let left = min(minX, other.minX), bottom = min(minY, other.minY)
        return Self(x: left, y: bottom, width: max(maxX, other.maxX) - left,
                    height: max(maxY, other.maxY) - bottom)
    }

    /// Returns the overlap, preserving a zero extent when edges touch.
    public func intersection(_ other: Self) -> Self {
        if isNull || other.isNull { return .null }
        if isInfinite { return other.standardized }
        if other.isInfinite { return standardized }
        let left = max(minX, other.minX), bottom = max(minY, other.minY)
        let width = min(maxX, other.maxX) - left, height = min(maxY, other.maxY) - bottom
        guard width >= 0, height >= 0 else { return .null }
        return Self(x: left, y: bottom, width: width, height: height)
    }

    /// Tests for a positive-area overlap.
    public func intersects(_ other: Self) -> Bool { !intersection(other).isEmpty }

    /// Translates the rectangle.
    public func offset(dx: Scalar, dy: Scalar) -> Self {
        guard !isNull, !isInfinite else { return standardized }
        let r = standardized
        return Self(x: r.x + dx, y: r.y + dy, width: r.width, height: r.height)
    }

    /// Moves each side inward, preserving empty results and rejecting negative extents.
    public func inset(dx: Scalar, dy: Scalar) -> Self {
        guard !isNull, !isInfinite else { return standardized }
        let r = standardized
        let width = r.width - 2 * dx, height = r.height - 2 * dy
        guard width >= 0, height >= 0 else { return .null }
        return Self(x: r.x + dx, y: r.y + dy, width: width, height: height)
    }

    /// The smallest integral-edged rectangle containing the original.
    public var integral: Self {
        guard !isNull, !isInfinite else { return standardized }
        let left = minX.rounded(.down), bottom = minY.rounded(.down)
        return Self(x: left, y: bottom, width: maxX.rounded(.up) - left, height: maxY.rounded(.up) - bottom)
    }

    /// Splits the rect into a slice of nonnegative extent and its remainder.
    public func divided(amount: Scalar, edge: UInt32) -> (slice: Self, remainder: Self) {
        guard !isNull else { return (.null, .null) }
        var slice = standardized, rest = standardized
        let horizontal = edge == 0 || edge == 2
        let cut = min(max(amount, 0), horizontal ? slice.width : slice.height)
        switch edge {
        case 0:
            slice.width = cut; rest.x += cut; rest.width -= cut
        case 1:
            slice.height = cut; rest.y += cut; rest.height -= cut
        case 2:
            slice.x += slice.width - cut; slice.width = cut; rest.width -= cut
        default:
            slice.y += slice.height - cut; slice.height = cut; rest.height -= cut
        }
        return (slice, rest)
    }
}
