// A stack view's arrangement as constraints: its arranged views end to
// end along its axis, spread as its distribution says, and placed across it
// as its alignment says. The constraints are solved with the rest of the
// layout (ConstraintLayout), so a stack sizes itself from its views and
// the views from the stack.

/// A stack, as its arrangement needs it.
public struct StackDescription {
    /// The stack's index among the model's views.
    public var stack: Int
    /// The arranged views' indices, in order, and which of them are hidden.
    public var arranged: [Int]
    public var hidden: Set<Int> = []
    /// Whether the views run down (true) or across (false).
    public var vertical = false
    /// `UIStackViewDistribution`: fill 0, fill equally 1, fill proportionally 2, equal spacing 3, equal centering 4.
    public var distribution = 0
    /// `UIStackViewAlignment`: fill 0, leading or top 1, first baseline 2, center 3, trailing or bottom 4, last baseline 5.
    public var alignment = 0
    /// The space after each arranged view, in the order of `arranged`.
    public var spacingAfter: [Double] = []
    /// The stack's own spacing, which a proportional fill counts whatever a view's own space is.
    public var spacing: Double?
    /// Whether the views keep within the stack's layout margins rather than its edges.
    public var marginsRelative = false
    /// Whether the space between views that run down is from the last baseline of one to the first of the next.
    public var baselineRelative = false
    /// The arranged views with a line of text, which baselines line up.
    public var withText: Set<Int> = []
    /// Each arranged view's own length along the axis, where it has one, for a proportional fill.
    public var intrinsicLengths: [Double?] = []

    public init(stack: Int, arranged: [Int]) {
        self.stack = stack
        self.arranged = arranged
    }
}

public enum StackArrangement {
    /// The space the system puts between views, for the system spacing value.
    public static let systemSpacing = 8.0

    /// The constraints that arrange a stack.
    ///
    /// QUIRK: with views of equal hugging, the first one takes the room left
    /// over; a proportional fill holds each view but the last to its share
    /// of the stack's length, its share being its intrinsic length over the
    /// sum of those lengths and the spaces, and the last takes what is left;
    /// a hidden view is empty and sits in the middle of the space around
    /// it. Observed with three views of intrinsic widths 20, 40 and 60 in a
    /// 200-point stack with 5-point spacing, for every distribution and
    /// alignment, on Mac Catalyst 27.0; pinned by the `stack…` tests in
    /// UIKitPrivateTests.
    public static func constraints(_ description: StackDescription) -> [ConstraintModel.Constraint] {
        typealias C = ConstraintModel.Constraint
        let stack = description.stack
        let horizontal = !description.vertical
        let (leading, trailing, length) = horizontal ? (5, 6, 7) : (3, 4, 8)
        let (near, far, middle, thickness) = horizontal ? (3, 4, 10, 8) : (5, 6, 9, 7)
        // Weaker than any priority, but stronger than the wish of views to stay where they are.
        let tie = 1.5
        var made: [C] = []

        func edge(_ attribute: Int) -> ConstraintModel.Anchor {
            guard description.marginsRelative else { return .view(stack, attribute) }
            let inside: [Int: Int] = [5: 17, 6: 18, 3: 15, 4: 16, 9: 19, 10: 20]
            return .view(stack, inside[attribute] ?? attribute)
        }
        func of(_ view: Int, _ attribute: Int) -> ConstraintModel.Anchor { .view(view, attribute) }
        func spacing(after view: Int) -> Double {
            guard let index = description.arranged.firstIndex(of: view), index < description.spacingAfter.count else { return 0 }
            return description.spacingAfter[index]
        }

        let visible = description.arranged.filter { !description.hidden.contains($0) }
        // Hidden views take no room: empty, in the middle of the space around them.
        for (index, view) in description.arranged.enumerated() where description.hidden.contains(view) {
            made.append(C(of(view, length), 0, nil, constant: 0))
            let before = description.arranged[..<index].last { !description.hidden.contains($0) }
            if let before {
                made.append(C(of(view, leading), 0, of(before, trailing), constant: (spacing(after: before) / 2).rounded()))
            } else {
                made.append(C(of(view, leading), 0, edge(visible.isEmpty ? trailing : leading)))
            }
            // QUIRK: across the axis it stands where its alignment puts it, at its own size, and does not make the stack
            // thicker; observed on Mac Catalyst 27.0 with views of 20, 35 and 10 points and the second hidden, pinned by
            // stackHiddenAcross and runStackRuleTests.
            switch description.alignment {
            case 1, 2: made.append(C(of(view, near), 0, edge(near)))
            case 3: made.append(C(of(view, middle), 0, edge(middle)))
            case 4, 5: made.append(C(of(view, far), 0, edge(far)))
            default:
                made.append(C(of(view, near), 0, edge(near)))
                // A stack with nothing on show is empty across too.
                if !visible.isEmpty { made.append(C(of(view, far), 0, edge(far))) }
            }
        }
        guard let first = visible.first, let last = visible.last else { return made }

        // Along the axis: end to end, from edge to edge.
        let loose = description.distribution >= 3
        made.append(C(of(first, leading), 0, edge(leading)))
        made.append(C(of(last, trailing), 0, edge(trailing)))
        let pairs = Array(zip(visible, visible.dropFirst()))
        // Where the space after a view starts and where it ends.
        // QUIRK: between baselines it is the spacing exactly, also where the views overlap for it, and the first view's top
        // and the last one's bottom still meet the stack's edges; observed with labels of 20, 30 and 12 points at spacings
        // of 0 to 50 on Mac Catalyst 27.0, pinned by stackBaselineSpacing and runBaselineTests.
        let (gapStart, gapEnd) = description.vertical && description.baselineRelative ? (11, 12) : (trailing, leading)
        for (before, after) in pairs {
            made.append(C(of(after, gapEnd), loose ? 1 : 0, of(before, gapStart), constant: spacing(after: before)))
        }
        switch description.distribution {
        case 0:
            // Ties go to the first view: the others weigh slightly against growing.
            for view in visible.dropFirst() { made.append(C(of(view, length), 0, nil, constant: 0, strength: tie)) }
        case 1:
            for view in visible.dropFirst() { made.append(C(of(view, length), 0, of(first, length))) }
        case 2:
            let lengths = visible.map { view -> Double in
                guard let index = description.arranged.firstIndex(of: view), index < description.intrinsicLengths.count else { return 0 }
                return max(description.intrinsicLengths[index] ?? 0, 0)
            }
            // QUIRK: the space a view has of its own counts as the stack's spacing; observed on Mac Catalyst 27.0 with a space
            // of 15 among 6, pinned by stackProportionsWithASpace and runStackRuleTests.
            let gaps = pairs.reduce(0.0) { $0 + (description.spacing ?? spacing(after: $1.0)) }
            let total = lengths.reduce(0, +) + gaps
            if total > 0 {
                // QUIRK: the last is held to its share too, less than the others, so that a stack whose views have spaces of their
                // own asks for the length where every share and space fits; observed on Mac Catalyst 27.0 with views of 30, 50
                // and 20 points, pinned by stackProportionsWithASpace and runStackRuleTests.
                for (index, (view, own)) in zip(visible, lengths).enumerated() {
                    made.append(C(of(view, length), 0, .difference(edge(leading), edge(trailing)), multiplier: own / total,
                                  priority: index == visible.count - 1 ? 998 : 999))
                }
            }
        case 3:
            if pairs.count > 1 {
                let firstGap = ConstraintModel.Anchor.difference(of(pairs[0].0, gapStart), of(pairs[0].1, gapEnd))
                for (before, after) in pairs.dropFirst() {
                    made.append(C(.difference(of(before, gapStart), of(after, gapEnd)), 0, firstGap, priority: 999))
                }
            }
        case 4:
            if pairs.count > 1 {
                let center = horizontal ? 9 : 10
                // QUIRK: views that resist being compressed at 150 or more are not for the sake of it; observed on Mac Catalyst
                // 27.0 with priorities of 20 to 999, pinned by stackCenteringGivesWay and runStackRuleTests.
                let step = ConstraintModel.Anchor.difference(of(pairs[0].0, center), of(pairs[0].1, center))
                for (before, after) in pairs.dropFirst() {
                    made.append(C(.difference(of(before, center), of(after, center)), 0, step, priority: 149.5))
                }
            }
        default:
            break
        }

        // Across it: as aligned, within the stack. A vertical stack aligns baselines as it aligns leading edges.
        var alignment = description.alignment
        if !horizontal, alignment == 2 || alignment == 5 { alignment = 1 }
        let aligned = visible.first(where: description.withText.contains) ?? first
        for view in visible {
            switch alignment {
            case 0:
                made.append(C(of(view, near), 0, edge(near)))
                made.append(C(of(view, far), 0, edge(far)))
            case 1:
                made.append(C(of(view, near), 0, edge(near)))
                made.append(C(of(view, far), -1, edge(far)))
            case 4:
                made.append(C(of(view, near), 1, edge(near)))
                made.append(C(of(view, far), 0, edge(far)))
            case 3:
                made.append(C(of(view, middle), 0, edge(middle)))
                made.append(C(of(view, near), 1, edge(near)))
                made.append(C(of(view, far), -1, edge(far)))
            default:
                // QUIRK: the baselines of the views with text meet, and a view without any keeps to the top of the first
                // of them (for last baselines, to the bottom). The row keeps to the bottom for first baselines and to the
                // top for last ones. The stack is as low as the first of them leaves it: a taller view reaches out of the
                // other side. Observed with labels of 12, 20 and 30 points and plain views, in every order, on Mac
                // Catalyst 27.0, pinned by stackBaselineAlignment and runBaselineTests.
                let (baseline, side, other) = alignment == 2 ? (12, near, far) : (11, far, near)
                if view != aligned {
                    let meets = description.withText.contains(view) ? baseline : side
                    made.append(C(of(view, meets), 0, of(aligned, meets)))
                } else {
                    made.append(C(of(view, side), alignment == 2 ? 1 : -1, edge(side)))
                }
                made.append(C(of(view, other), alignment == 2 ? -1 : 1, edge(other)))
                // Stronger than what keeps a view nothing places where it is.
                made.append(C(of(view, other), 0, edge(other), strength: 2))
            }
            switch alignment {
            case 0: break
            case 2, 5:
                made.append(C(.difference(edge(near), edge(far)), 0, nil, priority: 49))
            default:
                // The stack is no thicker than its thickest view needs, where nothing else decides.
                made.append(C(.difference(edge(near), edge(far)), 0, of(view, thickness), priority: 49))
            }
        }
        return made
    }
}
