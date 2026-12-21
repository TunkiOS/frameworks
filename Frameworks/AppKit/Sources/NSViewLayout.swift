#if os(macOS)
import AppKitPrivate
import Foundation

/// What a view keeps for Auto Layout.
final class ViewLayoutInfo {
    var constraints: [NSLayoutConstraint] = []
    var guides: [NSLayoutGuide] = []
    var anchors: [Int: AnyObject] = [:]
    var hugging: [Float] = [250, 250]
    var compression: [Float] = [750, 750]
    var horizontalActive = true
    var verticalActive = true
    var needsUpdateConstraints = true
}

@objc(NSViewLayout) @implementation
extension NSView {
    @nonobjc private func anchor<T: AnyObject>(_ attribute: Int, _ make: () -> T) -> T {
        if let cached = layoutInfo.anchors[attribute] as? T { return cached }
        let made = make()
        layoutInfo.anchors[attribute] = made
        return made
    }

    @objc var leadingAnchor: NSLayoutXAxisAnchor { anchor(5) { NSLayoutXAxisAnchor(item: self, attribute: 5) } }
    @objc var trailingAnchor: NSLayoutXAxisAnchor { anchor(6) { NSLayoutXAxisAnchor(item: self, attribute: 6) } }
    @objc var leftAnchor: NSLayoutXAxisAnchor { anchor(1) { NSLayoutXAxisAnchor(item: self, attribute: 1) } }
    @objc var rightAnchor: NSLayoutXAxisAnchor { anchor(2) { NSLayoutXAxisAnchor(item: self, attribute: 2) } }
    @objc var topAnchor: NSLayoutYAxisAnchor { anchor(3) { NSLayoutYAxisAnchor(item: self, attribute: 3) } }
    @objc var bottomAnchor: NSLayoutYAxisAnchor { anchor(4) { NSLayoutYAxisAnchor(item: self, attribute: 4) } }
    @objc var widthAnchor: NSLayoutDimension { anchor(7) { NSLayoutDimension(item: self, attribute: 7) } }
    @objc var heightAnchor: NSLayoutDimension { anchor(8) { NSLayoutDimension(item: self, attribute: 8) } }
    @objc var centerXAnchor: NSLayoutXAxisAnchor { anchor(9) { NSLayoutXAxisAnchor(item: self, attribute: 9) } }
    @objc var centerYAnchor: NSLayoutYAxisAnchor { anchor(10) { NSLayoutYAxisAnchor(item: self, attribute: 10) } }
    @objc var firstBaselineAnchor: NSLayoutYAxisAnchor { anchor(12) { NSLayoutYAxisAnchor(item: self, attribute: 12) } }
    @objc var lastBaselineAnchor: NSLayoutYAxisAnchor { anchor(11) { NSLayoutYAxisAnchor(item: self, attribute: 11) } }

    // MARK: Constraints

    @objc var constraints: [NSLayoutConstraint] { layoutInfo.constraints }

    @objc(addConstraint:) func addConstraint(_ constraint: NSLayoutConstraint) {
        guard !layoutInfo.constraints.contains(where: { $0 === constraint }) else { return }
        layoutInfo.constraints.append(constraint)
        constraint.isActive = true
        markLayoutNeeded()
    }

    @objc(addConstraints:) func addConstraints(_ constraints: [NSLayoutConstraint]) { for constraint in constraints { addConstraint(constraint) } }

    @objc(removeConstraint:) func removeConstraint(_ constraint: NSLayoutConstraint) {
        guard let index = layoutInfo.constraints.firstIndex(where: { $0 === constraint }) else { return }
        layoutInfo.constraints.remove(at: index)
        constraint.isActive = false
        markLayoutNeeded()
    }

    @objc(removeConstraints:) func removeConstraints(_ constraints: [NSLayoutConstraint]) { for constraint in constraints { removeConstraint(constraint) } }

    @objc func updateConstraintsForSubtreeIfNeeded() {
        if layoutInfo.needsUpdateConstraints { updateConstraints() }
        for subview in subviews { subview.updateConstraintsForSubtreeIfNeeded() }
    }

    @objc func updateConstraints() { layoutInfo.needsUpdateConstraints = false }

    @objc var needsUpdateConstraints: Bool {
        get { layoutInfo.needsUpdateConstraints }
        set {
            layoutInfo.needsUpdateConstraints = newValue
            if newValue { markLayoutNeeded() }
        }
    }

    @objc class var requiresConstraintBasedLayout: Bool { false }

    @nonobjc final func markLayoutNeeded() {
        var view: NSView? = self
        while let current = view {
            current.needsLayout = true
            view = current.superview
        }
    }

    // MARK: Alignment and intrinsic size

    @objc(alignmentRectForFrame:) func alignmentRect(forFrame frame: NSRect) -> NSRect {
        let insets = alignmentRectInsets
        return NSRect(x: frame.minX + insets.left, y: frame.minY + insets.top, width: frame.width - insets.left - insets.right,
                      height: frame.height - insets.top - insets.bottom)
    }

    @objc(frameForAlignmentRect:) func frame(forAlignmentRect alignmentRect: NSRect) -> NSRect {
        let insets = alignmentRectInsets
        return NSRect(x: alignmentRect.minX - insets.left, y: alignmentRect.minY - insets.top,
                      width: alignmentRect.width + insets.left + insets.right, height: alignmentRect.height + insets.top + insets.bottom)
    }

    @objc var alignmentRectInsets: NSEdgeInsets { NSEdgeInsets() }
    @objc var firstBaselineOffsetFromTop: CGFloat { 0 }
    @objc var lastBaselineOffsetFromBottom: CGFloat { baselineOffsetFromBottom }
    @objc var baselineOffsetFromBottom: CGFloat { 0 }
    @objc var intrinsicContentSize: NSSize { NSSize(width: -1, height: -1) }

    @objc func invalidateIntrinsicContentSize() { markLayoutNeeded() }

    @objc(contentHuggingPriorityForOrientation:)
    func contentHuggingPriority(for orientation: NSLayoutConstraint.Orientation) -> NSLayoutConstraint.Priority {
        NSLayoutConstraint.Priority(layoutInfo.hugging[orientation.rawValue == 0 ? 0 : 1])
    }

    @objc(setContentHuggingPriority:forOrientation:)
    func setContentHuggingPriority(_ priority: NSLayoutConstraint.Priority, for orientation: NSLayoutConstraint.Orientation) {
        layoutInfo.hugging[orientation.rawValue == 0 ? 0 : 1] = priority.rawValue
        markLayoutNeeded()
    }

    @objc(contentCompressionResistancePriorityForOrientation:)
    func contentCompressionResistancePriority(for orientation: NSLayoutConstraint.Orientation) -> NSLayoutConstraint.Priority {
        NSLayoutConstraint.Priority(layoutInfo.compression[orientation.rawValue == 0 ? 0 : 1])
    }

    @objc(setContentCompressionResistancePriority:forOrientation:)
    func setContentCompressionResistancePriority(_ priority: NSLayoutConstraint.Priority, for orientation: NSLayoutConstraint.Orientation) {
        layoutInfo.compression[orientation.rawValue == 0 ? 0 : 1] = priority.rawValue
        markLayoutNeeded()
    }

    @objc(horizontalContentSizeConstraintActive) var isHorizontalContentSizeConstraintActive: Bool {
        @objc(isHorizontalContentSizeConstraintActive) get { layoutInfo.horizontalActive }
        @objc(setHorizontalContentSizeConstraintActive:) set { layoutInfo.horizontalActive = newValue; markLayoutNeeded() }
    }

    @objc(verticalContentSizeConstraintActive) var isVerticalContentSizeConstraintActive: Bool {
        @objc(isVerticalContentSizeConstraintActive) get { layoutInfo.verticalActive }
        @objc(setVerticalContentSizeConstraintActive:) set { layoutInfo.verticalActive = newValue; markLayoutNeeded() }
    }

    @objc var fittingSize: NSSize { LayoutEngine.fittingSize(self) }

    @objc(constraintsAffectingLayoutForOrientation:)
    func constraintsAffectingLayout(for orientation: NSLayoutConstraint.Orientation) -> [NSLayoutConstraint] {
        var found: [NSLayoutConstraint] = []
        var holder: NSView? = self
        let horizontal: Set<Int> = [1, 2, 5, 6, 7, 9]
        while let view = holder {
            for constraint in view.constraints {
                let sides = referencedItems(constraint.firstItem, constraint.firstNumberValue)
                    + referencedItems(constraint.secondItem, constraint.secondNumberValue)
                guard sides.contains(where: { $0 === self || (layoutView(of: $0) === self) }) else { continue }
                let isHorizontal = horizontal.contains(constraint.firstNumberValue)
                if isHorizontal == (orientation.rawValue == 0) { found.append(constraint) }
            }
            holder = view.superview
        }
        return found
    }

    @objc var hasAmbiguousLayout: Bool { false }
    @objc func exerciseAmbiguityInLayout() {}

    @objc(addLayoutGuide:) func addLayoutGuide(_ guide: NSLayoutGuide) {
        guard !layoutInfo.guides.contains(where: { $0 === guide }) else { return }
        guide.owningView?.removeLayoutGuide(guide)
        layoutInfo.guides.append(guide)
        guide.owningView = self
        markLayoutNeeded()
    }

    @objc(removeLayoutGuide:) func removeLayoutGuide(_ guide: NSLayoutGuide) {
        guard let index = layoutInfo.guides.firstIndex(where: { $0 === guide }) else { return }
        layoutInfo.guides.remove(at: index)
        guide.owningView = nil
        markLayoutNeeded()
    }

    @objc var layoutGuides: [NSLayoutGuide] { layoutInfo.guides }
}

/// Lays out a view tree with the constraints in it. Every view's frame is a
/// set of four variables in the top view's coordinates (y downward). Views
/// that translate their autoresizing masks keep their frames, adjusted as the
/// mask would for a changed superview; views placed by constraints weakly
/// prefer their current frames; intrinsic sizes count at each view's hugging
/// and compression resistance priorities.
enum LayoutEngine {
    nonisolated(unsafe) private static var solving = false
    nonisolated(unsafe) private static var passing = false

    /// Starts a layout pass; true for the outermost, which is the one that solves.
    static func enterPass() -> Bool {
        defer { passing = true }
        return !passing
    }

    static func leavePass() { passing = false }

    private final class Box {
        let view: NSView
        let guide: NSLayoutGuide?
        let parent: Box?
        let rect: CGRect
        let left = LayoutVariable(), top = LayoutVariable(), width = LayoutVariable(), height = LayoutVariable()

        init(_ view: NSView, guide: NSLayoutGuide? = nil, parent: Box?, rect: CGRect) {
            (self.view, self.guide, self.parent, self.rect) = (view, guide, parent, rect)
        }

        var l: LayoutExpression { LayoutExpression(left) }
        var t: LayoutExpression { LayoutExpression(top) }
        var w: LayoutExpression { LayoutExpression(width) }
        var h: LayoutExpression { LayoutExpression(height) }

        func attribute(_ attribute: Int) -> LayoutExpression? {
            switch attribute {
            case 1, 5: return l
            case 2, 6: return l + w
            case 3: return t
            case 4: return t + h
            case 12: return guide == nil ? t + LayoutScalar(view.firstBaselineOffsetFromTop) : nil
            case 11: return guide == nil ? t + h + -LayoutScalar(view.lastBaselineOffsetFromBottom) : nil
            case 7: return w
            case 8: return h
            case 9: return l + w * 0.5
            case 10: return t + h * 0.5
            default: return nil
            }
        }
    }

    private static func boxes(_ top: NSView) -> [Box] {
        var boxes: [Box] = []
        func visit(_ view: NSView, _ parent: Box?, _ rect: CGRect) {
            let box = Box(view, parent: parent, rect: rect)
            boxes.append(box)
            let flipped = view.isFlipped
            let origin = view.bounds.origin
            for guide in view.layoutGuides {
                boxes.append(Box(view, guide: guide, parent: box, rect: CGRect(x: rect.minX, y: rect.minY, width: 0, height: 0)))
            }
            for subview in view.subviews {
                let frame = subview.frame
                let x = rect.minX + frame.minX - origin.x
                let down = flipped ? frame.minY - origin.y : view.frame.height - frame.maxY + origin.y
                visit(subview, box, CGRect(x: x, y: rect.minY + down, width: frame.width, height: frame.height))
            }
        }
        visit(top, nil, CGRect(origin: .zero, size: top.frame.size))
        return boxes
    }

    /// Whether a stack view places the view, which then keeps the frame the stack gives it.
    private static func arrangedByStack(_ view: NSView) -> Bool {
        (view.superview as? NSStackView)?.arrangedSubviews.contains { $0 === view } ?? false
    }

    private static func weight(_ priority: Float) -> Double { LayoutSolver.strength(priority) }

    private static func solve(_ top: NSView, fitting: Bool) -> [Box]? {
        let boxes = boxes(top)
        var byObject: [ObjectIdentifier: Box] = [:]
        for box in boxes { byObject[ObjectIdentifier(box.guide ?? box.view)] = box }
        var constraints: [NSLayoutConstraint] = []
        var constrained: Set<ObjectIdentifier> = []
        for box in boxes {
            for constraint in box.view.constraints {
                constraints.append(constraint)
                let sides = referencedItems(constraint.firstItem, constraint.firstNumberValue)
                    + referencedItems(constraint.secondItem, constraint.secondNumberValue)
                for item in sides {
                    constrained.insert(ObjectIdentifier(item))
                    if let owner = layoutView(of: item) { constrained.insert(ObjectIdentifier(owner)) }
                }
            }
        }
        guard fitting || boxes.dropFirst().contains(where: { !$0.view.translatesAutoresizingMaskIntoConstraints && constrained.contains(ObjectIdentifier($0.view)) })
        else { return nil }

        let solver = LayoutSolver()
        func add(_ expression: LayoutExpression, _ relation: LayoutSolver.Relation, _ strength: Double) {
            solver.add(expression, relation, strength: strength)
        }
        let root = boxes[0]
        add(root.l, .equal, LayoutSolver.required)
        add(root.t, .equal, LayoutSolver.required)
        if fitting {
            add(root.w, .greaterOrEqual, LayoutSolver.required)
            add(root.h, .greaterOrEqual, LayoutSolver.required)
            add(root.w, .equal, weight(50))
            add(root.h, .equal, weight(50))
        } else {
            add(root.w + -LayoutScalar(root.rect.width), .equal, LayoutSolver.required)
            add(root.h + -LayoutScalar(root.rect.height), .equal, LayoutSolver.required)
        }

        for box in boxes.dropFirst() {
            guard let parent = box.parent else { continue }
            let view = box.view
            // A guide is placed by constraints; where none decides it is empty at its owner's origin.
            if box.guide != nil {
                add(box.l - parent.l, .equal, 1)
                add(box.t - parent.t, .equal, 1)
                add(box.w, .equal, 1)
                add(box.h, .equal, 1)
                continue
            }
            if view.translatesAutoresizingMaskIntoConstraints || !constrained.contains(ObjectIdentifier(view)) || arrangedByStack(view) {
                // The autoresizing mask as constraints: a change in the
                // superview's size is shared among the flexible parts by
                // their lengths, as resizing shares it.
                let mask = view.translatesAutoresizingMaskIntoConstraints ? view.autoresizingMask.rawValue : 0
                let flipped = parent.view.isFlipped
                func axis(_ low: LayoutExpression, _ size: LayoutExpression, _ parentLow: LayoutExpression, _ parentSize: LayoutExpression,
                          offset: CGFloat, length: CGFloat, parentLength: CGFloat, flexible: (low: Bool, size: Bool, high: Bool)) {
                    let parts = [(flexible.low, offset), (flexible.size, length), (flexible.high, parentLength - offset - length)]
                    let count = parts.filter { $0.0 }.count
                    let total = parts.filter { $0.0 }.reduce(0) { $0 + max(0, $1.1) }
                    func share(_ index: Int) -> CGFloat {
                        guard parts[index].0 else { return 0 }
                        return total > 0 ? max(0, parts[index].1) / total : 1 / CGFloat(count)
                    }
                    let delta = parentSize + -LayoutScalar(parentLength)
                    add(low - parentLow - delta * LayoutScalar(share(0)) + -LayoutScalar(offset), .equal, LayoutSolver.required)
                    add(size - delta * LayoutScalar(share(1)) + -LayoutScalar(length), .equal, LayoutSolver.required)
                }
                axis(box.l, box.w, parent.l, parent.w, offset: box.rect.minX - parent.rect.minX, length: box.rect.width,
                     parentLength: parent.rect.width, flexible: (mask & 1 != 0, mask & 2 != 0, mask & 4 != 0))
                axis(box.t, box.h, parent.t, parent.h, offset: box.rect.minY - parent.rect.minY, length: box.rect.height,
                     parentLength: parent.rect.height,
                     flexible: (mask & (flipped ? 8 : 32) != 0, mask & 16 != 0, mask & (flipped ? 32 : 8) != 0))
                continue
            }
            add(box.w, .greaterOrEqual, LayoutSolver.required)
            add(box.h, .greaterOrEqual, LayoutSolver.required)
            var intrinsic = view.intrinsicContentSize
            if let stack = view as? NSStackView, !stack.arrangedSubviews.isEmpty { intrinsic = stack.fittingSize }
            if intrinsic.width >= 0, view.isHorizontalContentSizeConstraintActive {
                add(box.w + -LayoutScalar(intrinsic.width), .greaterOrEqual, weight(view.layoutInfo.compression[0]))
                add(box.w + -LayoutScalar(intrinsic.width), .lessOrEqual, weight(view.layoutInfo.hugging[0]))
            }
            if intrinsic.height >= 0, view.isVerticalContentSizeConstraintActive {
                add(box.h + -LayoutScalar(intrinsic.height), .greaterOrEqual, weight(view.layoutInfo.compression[1]))
                add(box.h + -LayoutScalar(intrinsic.height), .lessOrEqual, weight(view.layoutInfo.hugging[1]))
            }
        }

        func expression(_ item: Any?, _ attribute: Int) -> LayoutExpression? {
            guard let item else { return attribute == 0 ? LayoutExpression() : nil }
            if attribute == dimensionDifferenceAttribute, let pair = item as? [AnyObject], pair.count == 2,
               let first = pair[0] as? NSLayoutAnchor<AnyObject>, let second = pair[1] as? NSLayoutAnchor<AnyObject>,
               let minuend = expression(first.item, first.attributeNumber), let subtrahend = expression(second.item, second.attributeNumber) {
                return minuend - subtrahend
            }
            guard let object = item as? AnyObject else { return nil }
            let key: AnyObject? = object is NSLayoutGuide ? object : layoutView(of: object)
            guard let key, let target = byObject[ObjectIdentifier(key)] else { return nil }
            return target.attribute(attribute)
        }
        for constraint in constraints {
            guard let first = expression(constraint.firstItem, constraint.firstNumberValue) else { continue }
            guard let second = constraint.secondItem == nil ? LayoutExpression() : expression(constraint.secondItem, constraint.secondNumberValue)
            else { continue }
            let relation: LayoutSolver.Relation = constraint.relation == .lessThanOrEqual ? .lessOrEqual
                : constraint.relation == .greaterThanOrEqual ? .greaterOrEqual : .equal
            add(first - (second * LayoutScalar(constraint.multiplier) + LayoutScalar(constraint.constant)), relation, weight(constraint.priorityNumber))
        }
        // Where nothing else decides, frames stay as they are.
        for box in boxes.dropFirst() where box.guide == nil && !box.view.translatesAutoresizingMaskIntoConstraints {
            add(box.l + -LayoutScalar(box.rect.minX), .equal, 1)
            add(box.t + -LayoutScalar(box.rect.minY), .equal, 1)
            add(box.w + -LayoutScalar(box.rect.width), .equal, 1)
            add(box.h + -LayoutScalar(box.rect.height), .equal, 1)
        }
        solver.updateVariables()
        return boxes
    }

    /// Lays out the whole tree `view` is in, if any view in it is placed by constraints.
    static func apply(_ view: NSView) {
        guard !solving else { return }
        var top = view
        while let superview = top.superview { top = superview }
        solving = true
        defer { solving = false }
        guard let boxes = solve(top, fitting: false) else { return }
        for box in boxes.dropFirst() {
            guard let parent = box.parent else { continue }
            let superview = parent.view
            let scale = superview.window?.backingScaleFactor ?? NSScreen.main?.backingScaleFactor ?? 1
            func pixel(_ value: CGFloat) -> CGFloat { (value * scale).rounded() / scale }
            let x = box.left.value - parent.left.value + superview.bounds.origin.x
            let down = box.top.value - parent.top.value
            let height = box.height.value
            let y = superview.isFlipped ? down + superview.bounds.origin.y : parent.height.value - down - height + superview.bounds.origin.y
            let frame = CGRect(x: pixel(x), y: pixel(y), width: max(0, pixel(box.width.value)), height: max(0, pixel(height)))
            if let guide = box.guide {
                guide.solvedFrame = frame
            } else if !box.view.translatesAutoresizingMaskIntoConstraints, frame != box.view.frame {
                box.view.frame = frame
            }
        }
    }

    /// The size a view needs: its intrinsic size, or the smallest its subviews' constraints allow.
    static func fittingSize(_ view: NSView) -> NSSize {
        let intrinsic = view.intrinsicContentSize
        if intrinsic.width > 0, intrinsic.height > 0, view.isHorizontalContentSizeConstraintActive, view.isVerticalContentSizeConstraintActive {
            return intrinsic
        }
        guard !solving, view.subviews.contains(where: { !$0.translatesAutoresizingMaskIntoConstraints }) else { return view.frame.size }
        solving = true
        defer { solving = false }
        guard let boxes = solve(view, fitting: true) else { return view.frame.size }
        return CGSize(width: boxes[0].width.value.rounded(), height: boxes[0].height.value.rounded())
    }
}
#endif
