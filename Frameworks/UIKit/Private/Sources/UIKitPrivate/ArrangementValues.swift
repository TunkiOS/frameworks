/// The values of an arrangement view controller's split arrangement: the
/// sizes a place may take along one axis, and how a range of them settles on
/// one length. The arrangement API is new in iOS 27.1, which the reference
/// machine (Mac Catalyst 27.0) does not run, so this follows the
/// documentation: a size is chosen by the arrangement, asked for by the
/// place's content, a fraction of the container, or a number of points.
public struct SplitDimensionValue: Hashable, Sendable {
    /// What a size is measured against.
    public enum Kind: Int, Hashable, Sendable {
        /// The arrangement decides: an equal share of what is left.
        case automatic
        /// The size the place's content asks for.
        case intrinsic
        /// A fraction of the container's length.
        case fractional
        /// A length in points.
        case absolute
    }

    /// What the size is measured against.
    public var kind: Kind
    /// The fraction or the points; zero for the other kinds.
    public var amount: Double

    /// A size of a kind; the amount counts only for fractions and points.
    public init(kind: Kind, amount: Double = 0) {
        self.kind = kind
        self.amount = kind == .fractional || kind == .absolute ? amount : 0
    }

    /// The size the arrangement chooses.
    public static let automatic = SplitDimensionValue(kind: .automatic)
    /// The size the content asks for.
    public static let intrinsic = SplitDimensionValue(kind: .intrinsic)

    /// The length this stands for in a container, or nil when the arrangement
    /// decides (automatic, or intrinsic with no size from the content).
    public func length(in container: Double, intrinsic: Double?) -> Double? {
        switch kind {
        case .automatic: return nil
        case .intrinsic: return intrinsic
        case .fractional: return amount * container
        case .absolute: return amount
        }
    }
}

/// The smallest, preferred and largest sizes of a place, all automatic to
/// start with.
public struct SplitRangeValue: Hashable, Sendable {
    /// The smallest size.
    public var minimum: SplitDimensionValue = .automatic
    /// The size wanted.
    public var preferred: SplitDimensionValue = .automatic
    /// The largest size.
    public var maximum: SplitDimensionValue = .automatic

    /// A range that is automatic throughout.
    public init() {}

    /// The length of a place in a container: the preferred length, held
    /// between the smallest and the largest that have one; nil when the
    /// preferred length is left to the arrangement.
    public func length(in container: Double, intrinsic: Double?) -> Double? {
        guard var length = preferred.length(in: container, intrinsic: intrinsic) else { return nil }
        if let most = maximum.length(in: container, intrinsic: intrinsic) { length = Swift.min(length, most) }
        if let least = minimum.length(in: container, intrinsic: intrinsic) { length = Swift.max(length, least) }
        return length
    }
}

/// The two places of an arrangement view controller, with the numbers the
/// Objective-C placement uses; none is zero.
public enum ArrangementPlace: Int, Hashable, Sendable, CaseIterable {
    /// The main place.
    case primary = 1
    /// The second place, beside or over the main one.
    case secondary = 2
}
