import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

// Auto Layout over a tree of views, without the views: the framework
// describes the tree (frames, which views constraints place, intrinsic
// sizes and their priorities, margins, guides) and its constraints, and
// gets back the frames the solver finds. Every view and guide is four
// variables, its frame in the root view's bounds coordinates (y downward);
// a view's attributes are those of its alignment rectangle, which its
// alignment insets leave of the frame. Attribute numbers are `NSLayoutAttribute`'s: left 1,
// right 2, top 3, bottom 4, leading 5, trailing 6, width 7, height 8,
// center x 9, center y 10, last baseline 11, first baseline 12, then the
// margin forms: left 13, right 14, top 15, bottom 16, leading 17,
// trailing 18, center x 19, center y 20.

/// Distances in from each side of a rectangle.
public struct LayoutInsets: Equatable, Sendable {
    public var top: Double, left: Double, bottom: Double, right: Double
    public init(top: Double = 0, left: Double = 0, bottom: Double = 0, right: Double = 0) {
        (self.top, self.left, self.bottom, self.right) = (top, left, bottom, right)
    }
    public static let zero = LayoutInsets()
}

/// A view tree and the constraints on it.
public struct ConstraintModel {
    /// One view. The first view of the model is the root, which has no parent.
    public struct View {
        /// The index of the superview in the model, nil for the root.
        public var parent: Int?
        /// The frame in the superview's bounds coordinates, and the view's own bounds origin.
        public var frame: CGRect
        public var boundsOrigin: CGPoint = CGPoint(x: 0, y: 0)
        /// Whether constraints place the view; otherwise its autoresizing mask does.
        public var placedByConstraints = false
        /// `UIViewAutoresizing` bits, for a view constraints do not place.
        public var autoresizing: UInt = 0
        /// The content's own size on each axis, or nil where it has none.
        public var intrinsicWidth: Double?
        public var intrinsicHeight: Double?
        /// Priorities of not growing past, and not shrinking below, the intrinsic size: horizontal, then vertical.
        public var hugging: (Float, Float) = (250, 250)
        public var compression: (Float, Float) = (750, 750)
        /// The layout margins, sides resolved for the layout direction.
        public var margins = LayoutInsets(top: 8, left: 8, bottom: 8, right: 8)
        /// What the alignment rectangle leaves out of the frame. The intrinsic size, the margins, the baselines and every
        /// attribute are measured in that rectangle.
        public var alignment = LayoutInsets.zero
        /// Where the first baseline is below the top, and the last above the bottom.
        public var firstBaseline: Double = 0
        public var lastBaseline: Double = 0
        /// Whether the solver should leave the view where it is when nothing else decides.
        public var staysWhereItIs = true

        public init(parent: Int?, frame: CGRect) {
            self.parent = parent
            self.frame = frame
        }
    }

    /// A rectangle that constraints use in place of a view.
    public struct Guide {
        /// The index of the view that owns it.
        public var owner: Int
        /// For a guide that follows its owner (safe area, margins), its insets from the owner's bounds; nil for one
        /// that constraints place.
        public var insets: LayoutInsets?
        /// For a guide that constraints place, whether its origin is held at the origin of its owner's content (the
        /// point the owner's bounds origin is measured from) rather than drawn weakly to the owner's corner.
        public var atContentOrigin: Bool
        public init(owner: Int, insets: LayoutInsets?, atContentOrigin: Bool = false) {
            self.owner = owner
            self.insets = insets
            self.atContentOrigin = atContentOrigin
        }
    }

    /// What one side of a constraint measures.
    public indirect enum Anchor {
        case view(Int, Int)
        case guide(Int, Int)
        /// A scroll view as the views in it see it, by the guide that stands for its content: its edges are the content's,
        /// its center and its size those of what it shows when it is not scrolled.
        case content(Int, Int)
        /// The second anchor's value minus the first's: a distance between two edges.
        case difference(Anchor, Anchor)
        /// A place mirrored at a line across the root view: as far to the left of it as the anchor is to the right.
        case mirrored(Anchor, at: Double)
    }

    /// `first relation second * multiplier + constant`, at a priority.
    public struct Constraint {
        public var first: Anchor
        /// -1 at most, 0 equal, 1 at least.
        public var relation: Int
        public var second: Anchor?
        public var multiplier: Double
        public var constant: Double
        public var priority: Float
        /// A weight that overrides the priority's, for the framework's own tie-breaking constraints.
        public var strength: Double?
        /// The index of the view that holds it, which decides where a multiplier other than 1 counts from.
        public var holder: Int?

        public init(_ first: Anchor, _ relation: Int = 0, _ second: Anchor? = nil, multiplier: Double = 1, constant: Double = 0,
                    priority: Float = 1000, strength: Double? = nil) {
            (self.first, self.relation, self.second, self.multiplier, self.constant, self.priority, self.strength) =
                (first, relation, second, multiplier, constant, priority, strength)
        }
    }

    public var views: [View] = []
    public var guides: [Guide] = []
    public var constraints: [Constraint] = []

    public init() {}
}

/// What the root's size does in a solution.
public enum ConstraintTarget {
    /// It keeps its size.
    case fixed
    /// It is free, held to a size on each axis at a priority (1000 or more makes it required), and never negative.
    case fitting(width: Double, widthPriority: Float, height: Double, heightPriority: Float)
}

/// Frames found by solving a model.
public struct ConstraintSolution {
    /// Each view's frame in its superview's bounds coordinates; the root's is at the origin.
    public var frames: [CGRect]
    /// Each guide's frame in its owner's bounds coordinates.
    public var guideFrames: [CGRect]
    /// The root's size.
    public var rootSize: CGSize
}

public enum ConstraintLayout {
    /// A priority's weight in the solver.
    public static func strength(_ priority: Float) -> Double { LayoutSolver.strength(priority) }

    private struct Box {
        let left = LayoutVariable(), top = LayoutVariable(), width = LayoutVariable(), height = LayoutVariable()
        var l: LayoutExpression { LayoutExpression(left) }
        var t: LayoutExpression { LayoutExpression(top) }
        var w: LayoutExpression { LayoutExpression(width) }
        var h: LayoutExpression { LayoutExpression(height) }
    }

    /// Where each view is now, in the root's coordinates.
    private static func placements(_ model: ConstraintModel) -> [CGRect] {
        var placed = [CGRect](repeating: CGRect(x: 0, y: 0, width: 0, height: 0), count: model.views.count)
        for (index, view) in model.views.enumerated() {
            guard let parent = view.parent else {
                placed[index] = CGRect(origin: CGPoint(x: 0, y: 0), size: view.frame.size)
                continue
            }
            let origin = placed[parent].origin, inner = model.views[parent].boundsOrigin
            placed[index] = CGRect(x: origin.x + view.frame.minX - inner.x, y: origin.y + view.frame.minY - inner.y,
                                   width: view.frame.width, height: view.frame.height)
        }
        return placed
    }

    /// Solves the model. Views come parents first; the first is the root.
    public static func solve(_ model: ConstraintModel, target: ConstraintTarget = .fixed) -> ConstraintSolution {
        let solver = LayoutSolver()
        let required = LayoutSolver.required
        func add(_ expression: LayoutExpression, _ relation: LayoutSolver.Relation, _ strength: Double) {
            solver.add(expression, relation, strength: strength)
        }
        let boxes = model.views.map { _ in Box() }
        let guideBoxes = model.guides.map { _ in Box() }
        let placed = placements(model)
        guard let rootView = model.views.first else { return ConstraintSolution(frames: [], guideFrames: [], rootSize: CGSize(width: 0, height: 0)) }
        let root = boxes[0]

        // The root first, so that a required size it is held to wins over a later one that disagrees.
        add(root.l, .equal, required)
        add(root.t, .equal, required)
        switch target {
        case .fixed:
            add(root.w + -LayoutScalar(rootView.frame.width), .equal, required)
            add(root.h + -LayoutScalar(rootView.frame.height), .equal, required)
        case .fitting(let width, let widthPriority, let height, let heightPriority):
            add(root.w + -LayoutScalar(width), .equal, strength(widthPriority))
            add(root.h + -LayoutScalar(height), .equal, strength(heightPriority))
            add(root.w, .greaterOrEqual, required)
            add(root.h, .greaterOrEqual, required)
        }

        for (index, view) in model.views.enumerated().dropFirst() {
            guard let parentIndex = view.parent else { continue }
            let box = boxes[index], parent = boxes[parentIndex]
            if !view.placedByConstraints {
                // The autoresizing mask as constraints: a change in the
                // superview's size is shared among the flexible parts in
                // proportion to their lengths, as resizing shares it.
                let frame = placed[index], parentFrame = placed[parentIndex]
                func axis(_ low: LayoutExpression, _ size: LayoutExpression, _ parentLow: LayoutExpression, _ parentSize: LayoutExpression,
                          offset: Double, length: Double, parentLength: Double, flexible: (Bool, Bool, Bool)) {
                    let parts = [(flexible.0, offset), (flexible.1, length), (flexible.2, parentLength - offset - length)]
                    let count = parts.filter { $0.0 }.count
                    let total = parts.filter { $0.0 }.reduce(0) { $0 + max(0, $1.1) }
                    func share(_ part: Int) -> Double {
                        guard parts[part].0 else { return 0 }
                        return total > 0 ? max(0, parts[part].1) / total : 1 / Double(count)
                    }
                    let delta = parentSize + -LayoutScalar(parentLength)
                    add(low - parentLow - delta * LayoutScalar(share(0)) + -LayoutScalar(offset), .equal, required)
                    add(size - delta * LayoutScalar(share(1)) + -LayoutScalar(length), .equal, required)
                }
                let mask = view.autoresizing
                axis(box.l, box.w, parent.l, parent.w, offset: frame.minX - parentFrame.minX, length: frame.width,
                     parentLength: parentFrame.width, flexible: (mask & 1 != 0, mask & 2 != 0, mask & 4 != 0))
                axis(box.t, box.h, parent.t, parent.h, offset: frame.minY - parentFrame.minY, length: frame.height,
                     parentLength: parentFrame.height, flexible: (mask & 8 != 0, mask & 16 != 0, mask & 32 != 0))
                continue
            }
            add(box.w, .greaterOrEqual, required)
            add(box.h, .greaterOrEqual, required)
            let aligned = (width: view.alignment.left + view.alignment.right, height: view.alignment.top + view.alignment.bottom)
            if let width = view.intrinsicWidth.map({ $0 + aligned.width }) {
                add(box.w + -LayoutScalar(width), .greaterOrEqual, strength(view.compression.0))
                add(box.w + -LayoutScalar(width), .lessOrEqual, strength(view.hugging.0))
            }
            if let height = view.intrinsicHeight.map({ $0 + aligned.height }) {
                add(box.h + -LayoutScalar(height), .greaterOrEqual, strength(view.compression.1))
                add(box.h + -LayoutScalar(height), .lessOrEqual, strength(view.hugging.1))
            }
        }

        for (index, guide) in model.guides.enumerated() {
            let box = guideBoxes[index], owner = boxes[guide.owner]
            if let insets = guide.insets {
                add(box.l - owner.l + -LayoutScalar(insets.left), .equal, required)
                add(box.t - owner.t + -LayoutScalar(insets.top), .equal, required)
                add(box.w - owner.w + LayoutScalar(insets.left + insets.right), .equal, required)
                add(box.h - owner.h + LayoutScalar(insets.top + insets.bottom), .equal, required)
            } else {
                // A guide constraints leave open is empty, at its owner's origin.
                add(box.w, .greaterOrEqual, required)
                add(box.h, .greaterOrEqual, required)
                if guide.atContentOrigin {
                    let inner = model.views[guide.owner].boundsOrigin
                    add(box.l - owner.l + LayoutScalar(inner.x), .equal, required)
                    add(box.t - owner.t + LayoutScalar(inner.y), .equal, required)
                } else {
                    add(box.l - owner.l, .equal, 1)
                    add(box.t - owner.t, .equal, 1)
                }
                add(box.w, .equal, 1)
                add(box.h, .equal, 1)
            }
        }

        func expression(_ anchor: ConstraintModel.Anchor) -> LayoutExpression? {
            switch anchor {
            case .view(let index, let attribute):
                guard model.views.indices.contains(index) else { return nil }
                let view = model.views[index]
                return attributeExpression(boxes[index], attribute, alignment: view.alignment, margins: view.margins,
                                           baselines: (view.firstBaseline, view.lastBaseline))
            case .guide(let index, let attribute):
                guard model.guides.indices.contains(index) else { return nil }
                return attributeExpression(guideBoxes[index], attribute, alignment: .zero, margins: .zero, baselines: nil)
            case .content(let index, let attribute):
                guard model.guides.indices.contains(index) else { return nil }
                let guide = guideBoxes[index], owner = boxes[model.guides[index].owner], margins = model.views[model.guides[index].owner].margins
                switch attribute {
                case 7: return owner.w
                case 8: return owner.h
                case 9: return guide.l + owner.w * 0.5
                case 10: return guide.t + owner.h * 0.5
                default: return attributeExpression(guide, attribute, alignment: .zero, margins: margins, baselines: nil)
                }
            case .difference(let from, let to):
                guard let start = expression(from), let end = expression(to) else { return nil }
                return end - start
            case .mirrored(let place, let line): return expression(place).map { LayoutExpression() - $0 + LayoutScalar(2 * line) }
            }
        }
        // Where a multiplied place counts from, along either line.
        // QUIRK: it is the view that the second item stands in, whose place is then added as it is, or the item itself where
        // that holds the constraint; observed on Mac Catalyst 27.0 with a superview, a sibling and views further off, pinned by
        // ConstraintDirectionTests and runMirroredConstraintTests.
        func origin(of anchor: ConstraintModel.Anchor, holder: Int?) -> LayoutExpression {
            let base: Int, attribute: Int
            switch anchor {
            case .view(let index, let named): (base, attribute) = (index == holder ? index : model.views[index].parent ?? index, named)
            case .guide(let index, let named): (base, attribute) = (model.guides[index].owner, named)
            case .content(let index, let named):
                let owner = model.guides[index].owner
                (base, attribute) = (owner == holder ? owner : model.views[owner].parent ?? owner, named)
            case .difference, .mirrored: return LayoutExpression()
            }
            // The content of a scroll view is where it would be without having been scrolled, for the multiplier too.
            var inner = model.views[base].boundsOrigin
            if case .content(let index, _) = anchor {
                let scrolled = model.views[model.guides[index].owner].boundsOrigin
                inner = CGPoint(x: (base == model.guides[index].owner ? 0 : inner.x) + scrolled.x, y: (base == model.guides[index].owner ? 0 : inner.y) + scrolled.y)
            }
            switch attribute {
            case 1, 2, 5, 6, 9, 13, 14, 17, 18, 19: return boxes[base].l + -LayoutScalar(inner.x)
            case 3, 4, 10, 11, 12, 15, 16, 20: return boxes[base].t + -LayoutScalar(inner.y)
            default: return LayoutExpression()
            }
        }
        for constraint in model.constraints {
            guard let first = expression(constraint.first) else { continue }
            var second = LayoutExpression()
            if let anchor = constraint.second {
                guard let other = expression(anchor) else { continue }
                second = other * LayoutScalar(constraint.multiplier)
                if constraint.multiplier != 1, constraint.holder != nil {
                    second = second + origin(of: anchor, holder: constraint.holder) * LayoutScalar(1 - constraint.multiplier)
                }
            }
            let relation: LayoutSolver.Relation = constraint.relation < 0 ? .lessOrEqual : constraint.relation > 0 ? .greaterOrEqual : .equal
            add(first - (second + LayoutScalar(constraint.constant)), relation, constraint.strength ?? strength(constraint.priority))
        }

        // Where nothing else decides, views placed by constraints stay where they are.
        for (index, view) in model.views.enumerated().dropFirst() where view.placedByConstraints && view.staysWhereItIs {
            let box = boxes[index], frame = placed[index]
            add(box.l + -LayoutScalar(frame.minX), .equal, 1)
            add(box.t + -LayoutScalar(frame.minY), .equal, 1)
            add(box.w + -LayoutScalar(frame.width), .equal, 1)
            add(box.h + -LayoutScalar(frame.height), .equal, 1)
        }
        solver.updateVariables()

        func rect(_ box: Box) -> CGRect {
            CGRect(x: Double(box.left.value), y: Double(box.top.value), width: max(0, Double(box.width.value)),
                   height: max(0, Double(box.height.value)))
        }
        var frames: [CGRect] = []
        for (index, view) in model.views.enumerated() {
            let solved = rect(boxes[index])
            guard let parentIndex = view.parent else {
                frames.append(CGRect(origin: CGPoint(x: 0, y: 0), size: solved.size))
                continue
            }
            let parent = rect(boxes[parentIndex]), inner = model.views[parentIndex].boundsOrigin
            frames.append(CGRect(x: solved.minX - parent.minX + inner.x, y: solved.minY - parent.minY + inner.y,
                                 width: solved.width, height: solved.height))
        }
        let guideFrames = model.guides.enumerated().map { index, guide -> CGRect in
            let solved = rect(guideBoxes[index]), owner = rect(boxes[guide.owner]), inner = model.views[guide.owner].boundsOrigin
            return CGRect(x: solved.minX - owner.minX + inner.x, y: solved.minY - owner.minY + inner.y, width: solved.width, height: solved.height)
        }
        return ConstraintSolution(frames: frames, guideFrames: guideFrames, rootSize: rect(root).size)
    }

    /// An attribute of the part of a rectangle inside its alignment insets, as an expression in its variables; nil for
    /// one it does not have.
    private static func attributeExpression(_ box: Box, _ attribute: Int, alignment: LayoutInsets, margins: LayoutInsets,
                                            baselines: (first: Double, last: Double)?) -> LayoutExpression? {
        let a = alignment
        let (l, t) = (box.l + LayoutScalar(a.left), box.t + LayoutScalar(a.top))
        let (w, h) = (box.w + -LayoutScalar(a.left + a.right), box.h + -LayoutScalar(a.top + a.bottom))
        let m = margins
        switch attribute {
        case 1, 5: return l
        case 2, 6: return l + w
        case 3: return t
        case 4: return t + h
        case 7: return w
        case 8: return h
        case 9: return l + w * 0.5
        case 10: return t + h * 0.5
        case 11:
            guard let baselines else { return nil }
            return t + h + -LayoutScalar(baselines.last)
        case 12:
            guard let baselines else { return nil }
            return t + LayoutScalar(baselines.first)
        case 13, 17: return l + LayoutScalar(m.left)
        case 14, 18: return l + w + -LayoutScalar(m.right)
        case 15: return t + LayoutScalar(m.top)
        case 16: return t + h + -LayoutScalar(m.bottom)
        case 19: return l + w * 0.5 + LayoutScalar((m.left - m.right) / 2)
        case 20: return t + h * 0.5 + LayoutScalar((m.top - m.bottom) / 2)
        default: return nil
        }
    }

    /// Whether an attribute runs across the screen (left to right) rather than down it.
    public static func isHorizontal(_ attribute: Int) -> Bool {
        [1, 2, 5, 6, 7, 9, 13, 14, 17, 18, 19].contains(attribute)
    }

    /// Rounds a frame's origin and size, each on its own, to the pixel grid of a scale.
    public static func pixelAligned(_ rect: CGRect, scale: Double) -> CGRect {
        let s = max(scale, 1)
        func round(_ value: CGFloat) -> Double { (Double(value) * s).rounded() / s }
        return CGRect(x: round(rect.minX), y: round(rect.minY), width: max(0, round(rect.width)), height: max(0, round(rect.height)))
    }
}
