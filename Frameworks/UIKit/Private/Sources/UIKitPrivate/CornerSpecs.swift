/// The radius of one corner of a view: a length, the container's corner less
/// the distance to it, or half the shorter side.
public enum CornerRadiusSpec: Hashable, Sendable {
    case fixed(radius: Double)
    case containerConcentric(minimumRadius: Double)
    case capsule

    /// How descriptions name the radius: `fixed(radius: 10.0)`.
    public var text: String {
        switch self {
        case .fixed(let radius): return "fixed(radius: \(radius))"
        case .containerConcentric(let minimum): return "containerConcentric(minimumRadius: \(minimum))"
        case .capsule: return "capsule"
        }
    }
}

/// The corners of a view: each one's radius, or nil where none is given, and
/// the groups of corners that are kept the same.
public struct CornerSpecs: Hashable, Sendable {
    public var topLeft: CornerRadiusSpec?
    public var topRight: CornerRadiusSpec?
    public var bottomLeft: CornerRadiusSpec?
    public var bottomRight: CornerRadiusSpec?
    /// The groups kept uniform, as `UIRectCorner` masks.
    public var uniformGroups: [UInt]

    public static let topLeftCorner: UInt = 1, topRightCorner: UInt = 2, bottomLeftCorner: UInt = 4, bottomRightCorner: UInt = 8
    public static let allCorners = UInt.max
    public static let top = topLeftCorner | topRightCorner, bottom = bottomLeftCorner | bottomRightCorner
    public static let left = topLeftCorner | bottomLeftCorner, right = topRightCorner | bottomRightCorner

    public init(topLeft: CornerRadiusSpec?, topRight: CornerRadiusSpec?, bottomLeft: CornerRadiusSpec?, bottomRight: CornerRadiusSpec?, uniformGroups: [UInt] = []) {
        self.topLeft = topLeft
        self.topRight = topRight
        self.bottomLeft = bottomLeft
        self.bottomRight = bottomRight
        self.uniformGroups = uniformGroups
    }

    /// No corner given.
    public static let unspecified = CornerSpecs(topLeft: nil, topRight: nil, bottomLeft: nil, bottomRight: nil)

    /// Every corner with the radius, each free to differ once resolved.
    public static func all(_ radius: CornerRadiusSpec) -> CornerSpecs {
        CornerSpecs(topLeft: radius, topRight: radius, bottomLeft: radius, bottomRight: radius)
    }

    /// Every corner with the radius, kept the same.
    public static func uniform(_ radius: CornerRadiusSpec) -> CornerSpecs {
        CornerSpecs(topLeft: radius, topRight: radius, bottomLeft: radius, bottomRight: radius, uniformGroups: [allCorners])
    }

    /// A capsule, or, with a largest radius, every corner at that radius.
    ///
    /// QUIRK: with a largest radius the system makes every corner a fixed
    /// radius of that length, equal to `corners(radius:)` of it; observed by
    /// comparing and printing configurations on Mac Catalyst 27.0, pinned by
    /// `capsuleWithMaximumIsFixed`.
    public static func capsule(maximumRadius: Double?) -> CornerSpecs {
        all(maximumRadius.map { .fixed(radius: $0) } ?? .capsule)
    }

    /// The top corners kept the same, and the bottom ones.
    public static func edges(top: CornerRadiusSpec, bottom: CornerRadiusSpec) -> CornerSpecs {
        CornerSpecs(topLeft: top, topRight: top, bottomLeft: bottom, bottomRight: bottom, uniformGroups: [Self.top, Self.bottom])
    }

    /// The left corners kept the same, and the right ones.
    public static func edges(left: CornerRadiusSpec, right: CornerRadiusSpec) -> CornerSpecs {
        CornerSpecs(topLeft: left, topRight: right, bottomLeft: left, bottomRight: right, uniformGroups: [Self.left, Self.right])
    }

    /// One edge's two corners kept the same, the other two as given.
    public static func edge(_ edge: UInt, _ radius: CornerRadiusSpec, _ first: CornerRadiusSpec?, _ second: CornerRadiusSpec?) -> CornerSpecs {
        switch edge {
        case top: return CornerSpecs(topLeft: radius, topRight: radius, bottomLeft: first, bottomRight: second, uniformGroups: [top])
        case bottom: return CornerSpecs(topLeft: first, topRight: second, bottomLeft: radius, bottomRight: radius, uniformGroups: [bottom])
        case left: return CornerSpecs(topLeft: radius, topRight: first, bottomLeft: radius, bottomRight: second, uniformGroups: [left])
        default: return CornerSpecs(topLeft: first, topRight: radius, bottomLeft: second, bottomRight: radius, uniformGroups: [right])
        }
    }

    private var named: [(String, CornerRadiusSpec?)] {
        [("topLeftRadius", topLeft), ("topRightRadius", topRight), ("bottomLeftRadius", bottomLeft), ("bottomRightRadius", bottomRight)]
    }

    /// The Swift description: `UICornerConfiguration(topLeftRadius: .fixed(radius: 8.0), …)`,
    /// with `.unspecified` for a corner not given.
    public var swiftDescription: String {
        "UICornerConfiguration(" + named.map { "\($0.0): .\($0.1?.text ?? "unspecified")" }.joined(separator: ", ") + ")"
    }

    /// The fields of the Objective-C description: `topLeftRadius = fixed(radius: 8.0); …`.
    public var objectFields: String {
        named.map { "\($0.0) = \($0.1?.text ?? "unspecified")" }.joined(separator: "; ")
    }
}
