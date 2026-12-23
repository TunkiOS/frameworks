/// A value a motion effect adds to a key path: a number, or the numbers of
/// a geometry value, kept with the kind they came from.
public struct MotionValue: Equatable, Sendable {
    /// The kinds of value a motion effect works with.
    public enum Kind: Equatable, Sendable {
        case number, point, size, rect, vector, offset, affineTransform
    }

    /// What the numbers stand for.
    public var kind: Kind
    /// The numbers, in the order the kind lays them out.
    public var components: [Double]

    /// Makes a value.
    public init(kind: Kind, components: [Double]) {
        self.kind = kind
        self.components = components
    }

    /// The value between two of the same kind, a fraction of the way from
    /// the first; nil for values of different kinds.
    public static func interpolate(_ from: MotionValue, _ to: MotionValue, fraction: Double) -> MotionValue? {
        guard from.kind == to.kind, from.components.count == to.components.count else { return nil }
        return MotionValue(kind: from.kind, components: zip(from.components, to.components).map { $0 + ($1 - $0) * fraction })
    }

    /// The sum of two values of the same kind; nil for different kinds. An
    /// affine transform adds as the others do, number by number.
    public static func add(_ a: MotionValue, _ b: MotionValue) -> MotionValue? {
        guard a.kind == b.kind, a.components.count == b.components.count else { return nil }
        return MotionValue(kind: a.kind, components: zip(a.components, b.components).map(+))
    }
}

/// How far along an interpolating effect's range a viewer's offset is.
public enum MotionTilt {
    /// The fraction from the minimum (0) to the maximum (1) for an offset on
    /// the effect's axis, which runs from -1 to 1; offsets past the ends are
    /// held at them.
    public static func fraction(offset: Double) -> Double {
        guard offset.isFinite else { return 0.5 }
        return (Swift.min(Swift.max(offset, -1), 1) + 1) / 2
    }
}
