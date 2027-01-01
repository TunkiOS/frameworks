// Shapes described against the bounds of what they are applied to, and the
// rectangles and corner radii they come to for some bounds.

/// Edge insets: positive values move an edge in.
public struct ShapeInsets: Equatable, Sendable {
    public var top, left, bottom, right: Double

    public init(top: Double, left: Double, bottom: Double, right: Double) {
        (self.top, self.left, self.bottom, self.right) = (top, left, bottom, right)
    }

    public static let zero = ShapeInsets(top: 0, left: 0, bottom: 0, right: 0)

    /// The smallest of the four.
    public var smallest: Double { min(top, left, bottom, right) }

    /// The rectangle with its edges moved. Edges that pass one another leave a rectangle of less than no width or height.
    public func apply(to rect: LayoutRect) -> LayoutRect {
        LayoutRect(x: rect.x + left, y: rect.y + top,
                   width: rect.width - left - right, height: rect.height - top - bottom)
    }
}

/// What a shape is.
public enum ShapeKind: Equatable, Sendable {
    /// A rectangle filling the bounds, with corners of the radius (the
    /// corner mask is UIRectCorner's bits).
    case rect(cornerRadius: Double, curve: Int, corners: UInt)
    /// A rectangle filling the bounds with half circles at its short ends.
    case capsule
    /// The largest circle centered in the bounds.
    case circle
    /// A rectangle that does not follow the bounds.
    case fixedRect(LayoutRect, cornerRadius: Double, curve: Int, corners: UInt)
    /// A path, whose bounds are given, that does not follow the bounds.
    case path(bounds: LayoutRect)

    /// The names of the corner curves, by number.
    private static let curves = ["automatic", "circular", "continuous"]

    private static func name(ofCurve curve: Int) -> String { curves.indices.contains(curve) ? curves[curve] : "\(curve)" }

    /// The shape as descriptions name it. A path is named by its bounds here, since the path itself is not known.
    public var text: String {
        func corners(_ name: String, _ radius: Double, _ curve: Int, _ mask: UInt) -> String {
            "\(name)(cornerRadius: \(radius), cornerCurve: \(ShapeKind.name(ofCurve: curve)), maskedCorners: UIRectCorner(rawValue: \(mask)))"
        }
        switch self {
        case .rect(0, 0, ShapeGeometry.allCorners): return "rect"
        case .rect(let radius, let curve, let mask): return corners("rect", radius, curve, mask)
        case .capsule: return "capsule"
        case .circle: return "circle"
        case .fixedRect(_, let radius, let curve, let mask): return corners("fixedRect", radius, curve, mask)
        case .path(let bounds): return "path(\(bounds.x), \(bounds.y), \(bounds.width), \(bounds.height))"
        }
    }

    /// What a resolved shape's description says of its corners: the curve and the mask, where they were chosen.
    public var resolvedCornerText: String {
        switch self {
        case .rect(_, let curve, let mask), .fixedRect(_, _, let curve, let mask):
            let chosen = mask != ShapeGeometry.allCorners && mask != UInt.max
            return (curve == 0 ? "" : ", cornerCurve: \(ShapeKind.name(ofCurve: curve))")
                + (chosen ? ", maskedCorners: UIRectCorner(rawValue: \(mask))" : "")
        default: return ""
        }
    }
}

/// A shape made concrete: the rectangle it fills and its corners.
public struct ResolvedShapeGeometry: Equatable, Sendable {
    public var rect: LayoutRect
    public var cornerRadius: Double
    public var corners: UInt

    public init(rect: LayoutRect, cornerRadius: Double, corners: UInt) {
        (self.rect, self.cornerRadius, self.corners) = (rect, cornerRadius, corners)
    }

    /// The same shape with its edges moved in, or out by negative insets: the corners shrink or grow by the smallest
    /// inset. They shrink to a square corner, and a square corner stays square.
    public func inset(by insets: ShapeInsets) -> ResolvedShapeGeometry {
        ResolvedShapeGeometry(rect: insets.apply(to: rect), cornerRadius: cornerRadius == 0 ? 0 : max(0, cornerRadius - insets.smallest), corners: corners)
    }

    /// The corner radius that can be drawn: no more than half the shorter side.
    public var drawnCornerRadius: Double { min(cornerRadius, min(abs(rect.width), abs(rect.height)) / 2) }
}

/// A shape and the insets applied to it, each to what the ones before it left.
public struct ShapeGeometry: Equatable, Sendable {
    public static let allCorners: UInt = 0xF

    public var kind: ShapeKind
    public var insets: [ShapeInsets]

    public init(kind: ShapeKind, insets: [ShapeInsets] = []) {
        self.kind = kind
        self.insets = insets
    }

    /// The same shape with its edges moved once more.
    public func inset(by more: ShapeInsets) -> ShapeGeometry {
        ShapeGeometry(kind: kind, insets: insets + [more])
    }

    /// What the shape comes to for content of the bounds: what the kind comes to, with the insets applied one by one.
    public func resolve(in bounds: LayoutRect) -> ResolvedShapeGeometry {
        insets.reduce(resolvedKind(in: bounds)) { $0.inset(by: $1) }
    }

    private func resolvedKind(in bounds: LayoutRect) -> ResolvedShapeGeometry {
        let side = min(bounds.width, bounds.height)
        switch kind {
        case let .rect(radius, _, corners):
            return ResolvedShapeGeometry(rect: bounds, cornerRadius: radius, corners: corners)
        case .capsule:
            return ResolvedShapeGeometry(rect: bounds, cornerRadius: side / 2, corners: Self.allCorners)
        case .circle:
            let rect = LayoutRect(x: bounds.x + (bounds.width - side) / 2, y: bounds.y + (bounds.height - side) / 2, width: side, height: side)
            return ResolvedShapeGeometry(rect: rect, cornerRadius: side / 2, corners: Self.allCorners)
        case let .fixedRect(rect, radius, _, corners):
            return ResolvedShapeGeometry(rect: rect, cornerRadius: radius, corners: corners)
        case let .path(rect):
            return ResolvedShapeGeometry(rect: rect, cornerRadius: 0, corners: 0)
        }
    }
}
