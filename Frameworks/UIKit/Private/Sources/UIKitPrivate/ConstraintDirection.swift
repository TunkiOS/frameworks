import Foundation

// Leading and trailing in a constraint held by a view whose content runs from right to left. The solver knows left and
// right only, and counts leading as left: a constraint is turned into the one that means the same there.

extension ConstraintModel.Anchor {
    /// The anchor with leading and trailing exchanged, and whether it had either of them. The distances a stack view keeps
    /// are as long in either direction, so their ends change places; one that a program makes names no leading or trailing
    /// edge (`distance(from:to:spanRunsRightToLeft:windowEdge:)`).
    var turned: (anchor: ConstraintModel.Anchor, isDirectional: Bool) {
        func turn(_ attribute: Int) -> Int? { [5: 6, 6: 5, 17: 18, 18: 17][attribute] }
        switch self {
        case .view(let index, let attribute): return turn(attribute).map { (.view(index, $0), true) } ?? (self, false)
        case .guide(let index, let attribute): return turn(attribute).map { (.guide(index, $0), true) } ?? (self, false)
        case .content(let index, let attribute): return turn(attribute).map { (.content(index, $0), true) } ?? (self, false)
        case .difference(let from, let to):
            let (start, end) = (from.turned, to.turned)
            guard start.isDirectional || end.isDirectional else { return (self, false) }
            return (.difference(end.anchor, start.anchor), true)
        case .mirrored: return (self, false)
        }
    }

    /// Whether the anchor measures a length, not a place.
    var isLength: Bool {
        switch self {
        case .difference, .view(_, 7), .view(_, 8), .guide(_, 7), .guide(_, 8), .content(_, 7), .content(_, 8): return true
        default: return false
        }
    }

    /// One end of a distance a program measures, and the direction of the view it is of (for a guide, its owner's).
    public struct End {
        public var anchor: ConstraintModel.Anchor
        public var runsRightToLeft: Bool
        public init(_ anchor: ConstraintModel.Anchor, runsRightToLeft: Bool) { (self.anchor, self.runsRightToLeft) = (anchor, runsRightToLeft) }
    }

    /// The distance from one horizontal place to another, as `anchorWithOffset(to:)` means it.
    ///
    /// QUIRK: the direction of the view that holds the constraint does not count. Each end is the edge that leading or trailing
    /// is in its own view; a span whose nearest common view runs from right to left measures its leading and trailing edges
    /// toward the left; and a center is measured that way only where its view's direction is not the span's, so that two
    /// centers of views of different directions are on either side of the window's left edge.
    /// Left and right edges are measured toward the right. Observed with distances as the first item, the second and both,
    /// among views and guides of nine combinations of directions, on Mac Catalyst 27.0, pinned by ConstraintDirectionTests
    /// and runMirroredDistanceTests.
    /// `windowEdge` is where the window's left edge is in the root view.
    public static func distance(from start: End, to end: End, spanRunsRightToLeft: Bool, windowEdge: Double) -> ConstraintModel.Anchor {
        func placed(_ end: End) -> ConstraintModel.Anchor {
            let (other, isDirectional) = end.anchor.turned
            let place = isDirectional && end.runsRightToLeft ? other : end.anchor
            let turns: Bool
            switch end.anchor {
            case .view(_, 9), .guide(_, 9), .content(_, 9): turns = end.runsRightToLeft != spanRunsRightToLeft
            default: turns = isDirectional && spanRunsRightToLeft
            }
            return turns ? .mirrored(place.physical, at: windowEdge) : place.physical
        }
        return .difference(placed(start), placed(end))
    }

    /// The anchor with leading and trailing named left and right.
    private var physical: ConstraintModel.Anchor {
        func named(_ attribute: Int) -> Int { [5: 1, 6: 2, 17: 13, 18: 14][attribute] ?? attribute }
        switch self {
        case .view(let index, let attribute): return .view(index, named(attribute))
        case .guide(let index, let attribute): return .guide(index, named(attribute))
        case .content(let index, let attribute): return .content(index, named(attribute))
        case .difference, .mirrored: return self
        }
    }
}

extension ConstraintModel.Constraint {
    /// The constraint as it counts in a view whose content runs from right to left.
    ///
    /// QUIRK: one that names a leading or trailing edge has its constant taken to the left, and its relation with it, but
    /// not its multiplier, which still counts from the left: a leading edge at half the trailing one
    /// of a view 400 points wide, and 10 more, is a right edge at -10. One that names neither, such as between two centers,
    /// keeps its constant, and so does a length. Observed by laying out 20 constraints in a view of either direction on Mac Catalyst 27.0, pinned
    /// by `ConstraintDirectionTests` and runMirroredConstraintTests.
    public var turnedRightToLeft: ConstraintModel.Constraint {
        let (one, other) = (first.turned, second?.turned)
        guard one.isDirectional || other?.isDirectional == true else { return self }
        var made = self
        made.first = one.anchor
        made.second = other?.anchor
        // A length is as long in either direction.
        if !first.isLength {
            made.constant = -constant
            made.relation = -relation
        }
        return made
    }
}
