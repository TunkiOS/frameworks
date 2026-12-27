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

    /// The radius as an archive keeps it: the name of its kind and a length.
    ///
    /// QUIRK: a capsule is kept as a fixed radius of the largest number;
    /// observed by archiving configurations on Mac Catalyst 27.0, pinned by
    /// `cornerRadiiAsArchived`.
    public var archived: (kind: String, length: Double) {
        switch self {
        case .fixed(let radius): return (Self.fixedKind, radius)
        case .containerConcentric(let minimum): return (Self.concentricKind, minimum)
        case .capsule: return (Self.fixedKind, .greatestFiniteMagnitude)
        }
    }

    /// The radius an archive keeps, or nil for a kind no radius has.
    public init?(archivedKind kind: String, length: Double) {
        switch kind {
        case Self.fixedKind: self = length == .greatestFiniteMagnitude ? .capsule : .fixed(radius: length)
        case Self.concentricKind: self = .containerConcentric(minimumRadius: length)
        default: return nil
        }
    }

    public static let fixedKind = "fixed"
    public static let concentricKind = "containerConcentric"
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

    /// The four corners' radii in points.
    public struct Radii: Equatable, Sendable {
        public var topLeft: Double, topRight: Double, bottomLeft: Double, bottomRight: Double
        public init(topLeft: Double, topRight: Double, bottomLeft: Double, bottomRight: Double) {
            self.topLeft = topLeft
            self.topRight = topRight
            self.bottomLeft = bottomLeft
            self.bottomRight = bottomRight
        }
    }

    /// The container of a view: its corners' radii, and how far its sides are from the view's.
    public struct Container: Sendable {
        public var radii: Radii
        public var left: Double, top: Double, right: Double, bottom: Double
        public init(radii: Radii, left: Double, top: Double, right: Double, bottom: Double) {
            self.radii = radii
            self.left = left
            self.top = top
            self.right = right
            self.bottom = bottom
        }
    }

    /// The radii of a view of a size, in its container if it has one.
    ///
    /// QUIRK: a corner not given is square; none is rounder than half the shorter side; a concentric corner is the
    /// container's less the farther of its two distances to it, and at least the minimum; corners kept uniform have the
    /// largest of theirs. Observed by reading the radii of views' layers on Mac Catalyst 27.0, pinned by
    /// CornerSpecsTests and runEffectDrawingTests.
    public func radii(width: Double, height: Double, in container: Container?) -> Radii {
        let half = min(width, height) / 2
        func length(_ spec: CornerRadiusSpec?, _ corner: KeyPath<Radii, Double>, _ across: KeyPath<Container, Double>, _ along: KeyPath<Container, Double>) -> Double {
            switch spec {
            case nil: return 0
            case .capsule: return half
            case .fixed(let radius): return min(radius, half)
            case .containerConcentric(let minimum):
                guard let container else { return min(minimum, half) }
                let distance = max(container[keyPath: across], container[keyPath: along], 0)
                return min(max(minimum, container.radii[keyPath: corner] - distance), half)
            }
        }
        var lengths = [length(topLeft, \.topLeft, \.left, \.top), length(topRight, \.topRight, \.right, \.top),
                       length(bottomLeft, \.bottomLeft, \.left, \.bottom), length(bottomRight, \.bottomRight, \.right, \.bottom)]
        for group in uniformGroups {
            let members = lengths.indices.filter { group & 1 << UInt($0) != 0 }
            guard let largest = members.map({ lengths[$0] }).max() else { continue }
            for member in members { lengths[member] = largest }
        }
        return Radii(topLeft: lengths[0], topRight: lengths[1], bottomLeft: lengths[2], bottomRight: lengths[3])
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
