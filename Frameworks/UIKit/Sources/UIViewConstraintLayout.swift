import UIKitPrivate
import Foundation
import CoreGraphics
import ObjectiveC

// Auto Layout for views: the constraints a view holds, its anchors, guides,
// margins, safe area, intrinsic size and priorities, and the engine that turns
// a view tree's constraints into frames with UIKitPrivate's solver.

/// What a view keeps for Auto Layout, in an object of its own.
final class ViewLayoutRecord {
    var constraints: [NSLayoutConstraint] = []
    var guides: [UILayoutGuide] = []
    var anchors: [Int: AnyObject] = [:]
    var hugging: (Float, Float) = (250, 250)
    var compression: (Float, Float) = (750, 750)
    var translates = true
    var needsUpdateConstraints = true
    var margins = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
    /// The margins as they were set for the direction of the content, which decides the sides; nil for margins set by side.
    var directionalMargins: NSDirectionalEdgeInsets?
    /// Whether the margins were set, even to what they were.
    var marginsAreSet = false
    /// The margins a controller's view was last told of.
    var reportedMargins: UIEdgeInsets?
    /// The edges at which the margins are no smaller than the part of the superview's the view overlaps.
    var preservedMarginEdges: UIRectEdge = []
    var preservesSuperviewMargins: Bool {
        get { !preservedMarginEdges.isEmpty }
        set { preservedMarginEdges = newValue ? .all : [] }
    }
    var insetsMarginsFromSafeArea = true
    /// The safe area a window or a controller gives the view, in place of the one it takes from its superview.
    var safeAreaGiven: UIEdgeInsets?
    /// What the bars of a container controller cover of the view, on top of the safe area it takes from its superview.
    var barInsets = UIEdgeInsets.zero
    /// The safe area last reported to the view, to tell when it changes.
    var reportedSafeArea = UIEdgeInsets.zero
    var safeAreaGuide: UILayoutGuide?
    var marginsGuide: UILayoutGuide?
    var readableGuide: UILayoutGuide?
    /// The width constraints last gave a view whose text wraps, which its intrinsic size goes by.
    var wrapWidth: CGFloat?
}

private nonisolated(unsafe) var layoutRecordKey: UInt8 = 0

extension UIView {
    /// The view's Auto Layout record, made when first asked for.
    @nonobjc var layoutRecord: ViewLayoutRecord {
        if let record = objc_getAssociatedObject(self, &layoutRecordKey) as? ViewLayoutRecord { return record }
        let record = ViewLayoutRecord()
        objc_setAssociatedObject(self, &layoutRecordKey, record, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return record
    }

    /// Whether the view has a layout record yet; a view without one has no constraints, guides or custom insets.
    @nonobjc var hasLayoutRecord: Bool { objc_getAssociatedObject(self, &layoutRecordKey) != nil }
}

extension UIView {
    /// The intrinsic size the layout goes by. A text field's is kept from one layout to the next, until it is invalidated.
    /// QUIRK: a field whose clear button, side views or secure entry change keeps the size it was laid out at, although
    /// its intrinsic size is another, until something invalidates that size; observed by laying out a constrained field
    /// again after each of its setters on Mac Catalyst 27.0, pinned by TextLayoutMetricsTests.
    @nonobjc var layoutContentSize: CGSize {
        guard let field = (self as? UITextField)?.field else { return intrinsicContentSize }
        if let kept = field.layoutSize { return kept }
        let size = intrinsicContentSize
        field.layoutSize = size
        return size
    }
}

// MARK: Margins and the safe area

@objc(UIViewLayoutMargins) @implementation
extension UIView {
    /// The margins layout uses, which a program reads back with what the safe area and the superview add to those it set.
    /// QUIRK: margins set to themselves keep what was added; observed on Mac Catalyst 27.0, pinned by runBaselineTests.
    @objc var layoutMargins: UIEdgeInsets {
        get { effectiveMargins }
        set {
            let first = !layoutRecord.marginsAreSet && record.owner is UIViewController, before = ownMargins
            layoutRecord.marginsAreSet = true
            layoutRecord.directionalMargins = nil
            layoutRecord.margins = newValue
            if first || !insetsEqual(before, newValue) { marginsChanged() }
        }
    }

    /// The margins by the direction of the content.
    /// QUIRK: those set here change sides when the direction changes, and those set by side stay; observed on Mac Catalyst
    /// 27.0, pinned by runMirroredMarginTests.
    @objc var directionalLayoutMargins: NSDirectionalEdgeInsets {
        get {
            let margins = layoutMargins, mirrored = runsRightToLeft
            return NSDirectionalEdgeInsets(top: margins.top, leading: mirrored ? margins.right : margins.left,
                                           bottom: margins.bottom, trailing: mirrored ? margins.left : margins.right)
        }
        set {
            let first = !layoutRecord.marginsAreSet && record.owner is UIViewController, before = ownMargins
            layoutRecord.marginsAreSet = true
            layoutRecord.directionalMargins = newValue
            layoutRecord.margins = ownMargins
            if first || !insetsEqual(before, ownMargins) { marginsChanged() }
        }
    }

    @objc var preservesSuperviewLayoutMargins: Bool {
        get { layoutRecord.preservesSuperviewMargins }
        set {
            guard layoutRecord.preservesSuperviewMargins != newValue else { return }
            layoutRecord.preservesSuperviewMargins = newValue
            tellOfMargins()
        }
    }

    @objc var insetsLayoutMarginsFromSafeArea: Bool {
        get { layoutRecord.insetsMarginsFromSafeArea }
        set {
            guard layoutRecord.insetsMarginsFromSafeArea != newValue else { return }
            layoutRecord.insetsMarginsFromSafeArea = newValue
            marginsChanged()
        }
    }

    @objc func layoutMarginsDidChange() {}

    @objc var safeAreaInsets: UIEdgeInsets {
        var insets: UIEdgeInsets
        if hasLayoutRecord, let given = layoutRecord.safeAreaGiven {
            insets = given
        } else if let superview {
            let frame = frameAsSeen(in: superview)
            let inherited = ViewInsets.inherited(layoutInsets(superview.safeAreaInsets),
                                                 superviewBounds: (Double(superview.bounds.minX), Double(superview.bounds.minY),
                                                                   Double(superview.bounds.width), Double(superview.bounds.height)),
                                                 frame: (Double(frame.minX), Double(frame.minY), Double(frame.width), Double(frame.height)))
            insets = insetsOf(inherited)
        } else {
            insets = .zero
        }
        func add(_ extra: UIEdgeInsets) {
            insets = UIEdgeInsets(top: insets.top + extra.top, left: insets.left + extra.left,
                                  bottom: insets.bottom + extra.bottom, right: insets.right + extra.right)
        }
        if hasLayoutRecord { add(layoutRecord.barInsets) }
        if let controller = record.owner as? UIViewController { add(controller.additionalSafeAreaInsets) }
        return insets
    }

    @objc func safeAreaInsetsDidChange() {}

    @objc var layoutMarginsGuide: UILayoutGuide {
        if let guide = layoutRecord.marginsGuide { return guide }
        let guide = specialGuide(.margins, "UIViewLayoutMarginsGuide")
        layoutRecord.marginsGuide = guide
        return guide
    }

    @objc var readableContentGuide: UILayoutGuide {
        if let guide = layoutRecord.readableGuide { return guide }
        let guide = specialGuide(.readable, "UIViewReadableContentGuide")
        layoutRecord.readableGuide = guide
        return guide
    }

    @objc var safeAreaLayoutGuide: UILayoutGuide {
        if let guide = layoutRecord.safeAreaGuide { return guide }
        let guide = specialGuide(.safeArea, "UIViewSafeAreaLayoutGuide")
        layoutRecord.safeAreaGuide = guide
        return guide
    }
}

extension UIView {
    /// A guide its owner places, added to the view's guides.
    @nonobjc private func specialGuide(_ role: LayoutGuideRole, _ identifier: String) -> UILayoutGuide {
        let guide = UILayoutGuide()
        guide.identifier = identifier
        guide.role = role
        addLayoutGuide(guide)
        guide.solvedFrame = guideRect(role)
        return guide
    }

    /// The view's frame with the sides where they are seen: a list that runs from right to left counts its frames from the right,
    /// while its margins and its safe area are at the sides of the screen.
    @nonobjc private func frameAsSeen(in superview: UIView) -> CGRect {
        guard (superview as? UICollectionView)?.collection.countsFromRight == true else { return frame }
        return CGRect(x: superview.bounds.minX + superview.bounds.maxX - frame.maxX, y: frame.minY, width: frame.width, height: frame.height)
    }

    /// The margins the view was given, without what the safe area and the superview add.
    @nonobjc var ownMargins: UIEdgeInsets {
        guard hasLayoutRecord else { return UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8) }
        guard let given = layoutRecord.directionalMargins else { return layoutRecord.margins }
        return insetsOf(ViewInsets.resolve(top: given.top, leading: given.leading, bottom: given.bottom, trailing: given.trailing,
                                           rightToLeft: runsRightToLeft))
    }

    /// The margins layout uses: the view's own, measured from the safe area if it says so, and no smaller than
    /// the part of its superview's it overlaps if it preserves them.
    @nonobjc var effectiveMargins: UIEdgeInsets {
        let readable = (self as? UITableView)?.readableSideMargin
        guard hasLayoutRecord || readable != nil || record.owner is UIViewController else { return UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8) }
        let record = layoutRecord
        var inherited: LayoutInsets?
        if record.preservesSuperviewMargins, let superview {
            var margins = superview.effectiveMargins
            let edges = record.preservedMarginEdges
            if !edges.contains(.top) { margins.top = 0 }
            if !edges.contains(.left) { margins.left = 0 }
            if !edges.contains(.bottom) { margins.bottom = 0 }
            if !edges.contains(.right) { margins.right = 0 }
            let frame = frameAsSeen(in: superview)
            inherited = ViewInsets.inherited(layoutInsets(margins),
                                             superviewBounds: (Double(superview.bounds.minX), Double(superview.bounds.minY),
                                                               Double(superview.bounds.width), Double(superview.bounds.height)),
                                             frame: (Double(frame.minX), Double(frame.minY), Double(frame.width), Double(frame.height)))
        }
        var own = ownOrLeastMargins
        if let readable { (own.left, own.right) = (readable, readable) }
        let effective = ViewInsets.effectiveMargins(own: layoutInsets(own), safeArea: layoutInsets(safeAreaInsets),
                                                    insetFromSafeArea: record.insetsMarginsFromSafeArea, superviewMargins: inherited)
        return insetsOf(effective)
    }

    /// The view's own margins, and for a controller's view no less than the system's least at the sides.
    ///
    /// QUIRK: the margins of a controller's view are nothing until they are set, not 8 points, and the least ones count
    /// with the safe area added; observed on Mac Catalyst 27.0, pinned by runControllerMarginTests.
    @nonobjc private var ownOrLeastMargins: UIEdgeInsets {
        let set = hasLayoutRecord && layoutRecord.marginsAreSet, own = ownMargins
        guard let controller = record.owner as? UIViewController else { return own }
        var margins = set ? own : .zero
        guard controller.viewRespectsSystemMinimumLayoutMargins else { return margins }
        let least = controller.systemMinimumLayoutMargins, reversed = effectiveUserInterfaceLayoutDirection == .rightToLeft
        margins.left = max(margins.left, reversed ? least.trailing : least.leading)
        margins.right = max(margins.right, reversed ? least.leading : least.trailing)
        return margins
    }

    /// Tells a controller's view, and its controller, or a view that preserves its superview's margins, of margins that are not
    /// what they were last told.
    @nonobjc func marginsMayHaveChanged() {
        guard record.owner is UIViewController || hasLayoutRecord && layoutRecord.preservesSuperviewMargins else { return }
        tellOfMargins()
    }

    /// Tells the view of its margins if it was told others, or none that are not those of a new view.
    ///
    /// QUIRK: a view hears of the margins it has from its superview as those change, as it moves and as it comes into a window, after
    /// the superview and once; observed on Mac Catalyst 27.0, pinned by runGuideTests.
    @nonobjc private func tellOfMargins() {
        let new: CGFloat = record.owner is UIViewController ? 0 : 8
        let told = layoutRecord.reportedMargins ?? UIEdgeInsets(top: new, left: new, bottom: new, right: new)
        guard !insetsEqual(effectiveMargins, told) else { return }
        marginsChanged()
    }

    /// The rectangle of a guide its owner places, in the view's bounds coordinates.
    @nonobjc func guideRect(_ role: LayoutGuideRole) -> CGRect {
        let insets: UIEdgeInsets
        switch role {
        case .custom, .content: return .zero
        case .bounds: insets = .zero
        case .bar(let edge, let extent): insets = barInsets(edge, extent)
        case .aspectFit(let ratio): insets = aspectFitInsets(ratio)
        case .safeArea: insets = aligned(safeAreaInsets)
        case .margins: insets = aligned(effectiveMargins)
        case .readable: insets = aligned(readableInsets)
        }
        return CGRect(x: bounds.minX + insets.left, y: bounds.minY + insets.top,
                      width: max(0, bounds.width - insets.left - insets.right), height: max(0, bounds.height - insets.top - insets.bottom))
    }

    /// The insets a placed guide keeps from its owner's bounds.
    @nonobjc func guideInsets(_ role: LayoutGuideRole) -> UIEdgeInsets? {
        switch role {
        case .custom, .content: return nil
        case .bounds: return .zero
        case .bar(let edge, let extent): return barInsets(edge, extent)
        case .aspectFit(let ratio): return aspectFitInsets(ratio)
        case .safeArea: return aligned(safeAreaInsets)
        case .margins: return aligned(effectiveMargins)
        case .readable: return aligned(readableInsets)
        }
    }

    /// Insets measured from the alignment rectangle, as insets from the bounds.
    /// QUIRK: the safe area's and the margins' guides are in the alignment rectangle; observed with a view that has
    /// alignment insets on Mac Catalyst 27.0, pinned by runBaselineTests.
    @nonobjc private func aligned(_ insets: UIEdgeInsets) -> UIEdgeInsets {
        let alignment = alignmentRectInsets
        return UIEdgeInsets(top: insets.top + alignment.top, left: insets.left + alignment.left,
                            bottom: insets.bottom + alignment.bottom, right: insets.right + alignment.right)
    }

    /// The insets of a guide that keeps a width to height ratio in the safe area.
    @nonobjc private func aspectFitInsets(_ ratio: CGFloat) -> UIEdgeInsets {
        let fitted = AspectFit.frame(in: bounds, insets: layoutInsets(safeAreaInsets), ratio: ratio, scale: UIScreen.main.scale)
        return UIEdgeInsets(top: fitted.minY - bounds.minY, left: fitted.minX - bounds.minX,
                            bottom: bounds.maxY - fitted.maxY, right: bounds.maxX - fitted.maxX)
    }

    @nonobjc func marginsChanged() {
        layoutRecord.reportedMargins = effectiveMargins
        layoutMarginsDidChange()
        (record.owner as? UIViewController)?.viewLayoutMarginsDidChange()
        constraintsChanged(near: self)
        // The rows of a table go by its margins, and the sections of a collection view may, without constraints.
        if self is UITableView || self is UICollectionView { setNeedsLayout() }
        // The accessories of a row are at the table's margins.
        (self as? UITableView)?.visibleCells.forEach { $0.setNeedsLayout() }
        for subview in subviews { subview.marginsMayHaveChanged() }
    }

    /// Sets what a container controller's bars cover of the view, which its safe area leaves out.
    @nonobjc func setBarInsets(_ insets: UIEdgeInsets) {
        guard !insetsEqual(hasLayoutRecord ? layoutRecord.barInsets : .zero, insets) else { return }
        layoutRecord.barInsets = insets
        reportSafeAreaChanges()
        constraintsChanged(near: self)
    }

    /// Reports the safe area of a view in a window that moved, and of those under it unless it only moved and kept its
    /// own: a new size, or a new superview, may change theirs alone. While a superview gives its subviews new sizes and
    /// places they wait, and are told with it.
    @nonobjc func safeAreaMayHaveMoved(whole: Bool) {
        guard ViewRecord.resizing == 0, window != nil else { return }
        marginsMayHaveChanged()
        if !whole, insetsEqual(safeAreaInsets, hasLayoutRecord ? layoutRecord.reportedSafeArea : .zero) { return }
        reportSafeAreaChanges()
    }

    /// Tells the view and the views under it whose safe area changed; their margins, and what a scroll view adds to
    /// its content's inset, follow.
    @nonobjc func reportSafeAreaChanges() {
        let current = safeAreaInsets
        (self as? UIScrollView)?.updateAdjustedInset()
        if hasLayoutRecord || !insetsEqual(current, .zero) {
            let record = layoutRecord
            if !insetsEqual(record.reportedSafeArea, current) {
                record.reportedSafeArea = current
                let controller = self.record.owner as? UIViewController
                // QUIRK: a controller's view hears of its margins first; observed on Mac Catalyst 27.0, pinned by
                // runControllerMarginTests.
                if record.insetsMarginsFromSafeArea { marginsMayHaveChanged() }
                safeAreaInsetsDidChange()
                controller?.viewSafeAreaInsetsDidChange()
                if record.insetsMarginsFromSafeArea, controller == nil {
                    record.reportedMargins = effectiveMargins
                    layoutMarginsDidChange()
                }
                setNeedsLayout()
            }
        }
        for subview in subviews {
            subview.reportSafeAreaChanges()
            subview.marginsMayHaveChanged()
        }
    }
}

/// Whether two sets of insets are the same.
func insetsEqual(_ a: UIEdgeInsets, _ b: UIEdgeInsets) -> Bool {
    a.top == b.top && a.left == b.left && a.bottom == b.bottom && a.right == b.right
}

func layoutInsets(_ insets: UIEdgeInsets) -> LayoutInsets {
    LayoutInsets(top: Double(insets.top), left: Double(insets.left), bottom: Double(insets.bottom), right: Double(insets.right))
}

func insetsOf(_ insets: LayoutInsets) -> UIEdgeInsets {
    UIEdgeInsets(top: CGFloat(insets.top), left: CGFloat(insets.left), bottom: CGFloat(insets.bottom), right: CGFloat(insets.right))
}

// MARK: Constraints

@objc(UIConstraintBasedLayoutInstallingConstraints) @implementation
extension UIView {
    @objc var constraints: [NSLayoutConstraint] { hasLayoutRecord ? layoutRecord.constraints : [] }

    @objc(addConstraint:) func addConstraint(_ constraint: NSLayoutConstraint) {
        guard !layoutRecord.constraints.contains(where: { $0 === constraint }) else { return }
        if let other = constraint.installedOn, other !== self { other.removeConstraint(constraint) }
        layoutRecord.constraints.append(constraint)
        constraint.setInstalled(on: self)
        ConstraintEngine.inUse = true
        constraintChanged(constraint, on: self)
    }

    @objc(addConstraints:) func addConstraints(_ constraints: [NSLayoutConstraint]) {
        for constraint in constraints { addConstraint(constraint) }
    }

    @objc(removeConstraint:) func removeConstraint(_ constraint: NSLayoutConstraint) {
        guard hasLayoutRecord, let index = layoutRecord.constraints.firstIndex(where: { $0 === constraint }) else { return }
        layoutRecord.constraints.remove(at: index)
        constraint.setInstalled(on: nil)
        constraintChanged(constraint, on: self)
    }

    @objc(removeConstraints:) func removeConstraints(_ constraints: [NSLayoutConstraint]) {
        for constraint in constraints { removeConstraint(constraint) }
    }
}

@objc(UIConstraintBasedLayoutCoreMethods) @implementation
extension UIView {
    @objc func updateConstraintsIfNeeded() {
        for subview in subviews { subview.updateConstraintsIfNeeded() }
        guard layoutRecord.needsUpdateConstraints else { return }
        TraitReads.run(.constraints, for: self) {
            if let controller = record.owner as? UIViewController {
                controller.updateViewConstraints()
            } else {
                updateConstraints()
            }
        }
        layoutRecord.needsUpdateConstraints = false
    }

    @objc func updateConstraints() { layoutRecord.needsUpdateConstraints = false }

    @objc func needsUpdateConstraints() -> Bool { layoutRecord.needsUpdateConstraints }

    /// QUIRK: marks the view for layout without calling `setNeedsLayout`, which a subclass that
    /// overrides it does not see; observed on Mac Catalyst 27.0, pinned by runViewOverlayTests.
    @objc func setNeedsUpdateConstraints() {
        layoutRecord.needsUpdateConstraints = true
        record.needsLayout = true
    }
}

@objc(UIConstraintBasedCompatibility) @implementation
extension UIView {
    @objc var translatesAutoresizingMaskIntoConstraints: Bool {
        get { hasLayoutRecord ? layoutRecord.translates : true }
        set {
            guard translatesAutoresizingMaskIntoConstraints != newValue else { return }
            layoutRecord.translates = newValue
            constraintsChanged(near: superview ?? self)
        }
    }

    @objc class var requiresConstraintBasedLayout: Bool { false }
}

@objc(UIConstraintBasedLayoutLayering) @implementation
extension UIView {
    @objc(alignmentRectForFrame:) func alignmentRect(forFrame frame: CGRect) -> CGRect {
        let insets = alignmentRectInsets
        return CGRect(x: frame.minX + insets.left, y: frame.minY + insets.top,
                      width: frame.width - insets.left - insets.right, height: frame.height - insets.top - insets.bottom)
    }

    @objc(frameForAlignmentRect:) func frame(forAlignmentRect alignmentRect: CGRect) -> CGRect {
        let insets = alignmentRectInsets
        return CGRect(x: alignmentRect.minX - insets.left, y: alignmentRect.minY - insets.top,
                      width: alignmentRect.width + insets.left + insets.right, height: alignmentRect.height + insets.top + insets.bottom)
    }

    @objc var alignmentRectInsets: UIEdgeInsets { .zero }
    @objc(viewForBaselineLayout) func forBaselineLayout() -> UIView { self }
    @objc(viewForFirstBaselineLayout) var forFirstBaselineLayout: UIView { self }
    @objc(viewForLastBaselineLayout) var forLastBaselineLayout: UIView { self }
    @objc var intrinsicContentSize: CGSize { CGSize(width: UIView.noIntrinsicMetric, height: UIView.noIntrinsicMetric) }

    @objc func invalidateIntrinsicContentSize() {
        (self as? UITextField)?.field.layoutSize = nil
        constraintsChanged(near: superview ?? self)
    }

    @objc(contentHuggingPriorityForAxis:) func contentHuggingPriority(for axis: NSLayoutConstraint.Axis) -> UILayoutPriority {
        guard hasLayoutRecord else { return UILayoutPriority(250) }
        return UILayoutPriority(axis == .horizontal ? layoutRecord.hugging.0 : layoutRecord.hugging.1)
    }

    @objc(setContentHuggingPriority:forAxis:) func setContentHuggingPriority(_ priority: UILayoutPriority, for axis: NSLayoutConstraint.Axis) {
        if axis == .horizontal { layoutRecord.hugging.0 = priority.rawValue } else { layoutRecord.hugging.1 = priority.rawValue }
        (self as? UITextField)?.field.layoutSize = nil
        constraintsChanged(near: superview ?? self)
    }

    @objc(contentCompressionResistancePriorityForAxis:)
    func contentCompressionResistancePriority(for axis: NSLayoutConstraint.Axis) -> UILayoutPriority {
        guard hasLayoutRecord else { return UILayoutPriority(750) }
        return UILayoutPriority(axis == .horizontal ? layoutRecord.compression.0 : layoutRecord.compression.1)
    }

    @objc(setContentCompressionResistancePriority:forAxis:)
    func setContentCompressionResistancePriority(_ priority: UILayoutPriority, for axis: NSLayoutConstraint.Axis) {
        if axis == .horizontal { layoutRecord.compression.0 = priority.rawValue } else { layoutRecord.compression.1 = priority.rawValue }
        (self as? UITextField)?.field.layoutSize = nil
        constraintsChanged(near: superview ?? self)
    }
}

@objc(UIConstraintBasedLayoutFittingSize) @implementation
extension UIView {
    @objc(systemLayoutSizeFittingSize:) func systemLayoutSizeFitting(_ targetSize: CGSize) -> CGSize {
        ConstraintEngine.fittingSize(self, target: targetSize, horizontal: 50, vertical: 50)
    }

    @objc(systemLayoutSizeFittingSize:withHorizontalFittingPriority:verticalFittingPriority:)
    func systemLayoutSizeFitting(_ targetSize: CGSize, withHorizontalFittingPriority horizontalFittingPriority: UILayoutPriority,
                                 verticalFittingPriority: UILayoutPriority) -> CGSize {
        ConstraintEngine.fittingSize(self, target: targetSize, horizontal: horizontalFittingPriority.rawValue,
                                     vertical: verticalFittingPriority.rawValue)
    }
}

@objc(UILayoutGuideSupport) @implementation
extension UIView {
    @objc var layoutGuides: [UILayoutGuide] { hasLayoutRecord ? layoutRecord.guides : [] }

    @objc(addLayoutGuide:) func addLayoutGuide(_ layoutGuide: UILayoutGuide) {
        guard !layoutRecord.guides.contains(where: { $0 === layoutGuide }) else { return }
        layoutGuide.owningView?.removeLayoutGuide(layoutGuide)
        layoutRecord.guides.append(layoutGuide)
        layoutGuide.owningView = self
        constraintsChanged(near: self)
    }

    @objc(removeLayoutGuide:) func removeLayoutGuide(_ layoutGuide: UILayoutGuide) {
        guard hasLayoutRecord, let index = layoutRecord.guides.firstIndex(where: { $0 === layoutGuide }) else { return }
        layoutRecord.guides.remove(at: index)
        layoutGuide.owningView = nil
        // The constraints that name the guide go with it.
        var holder: UIView? = self
        while let view = holder {
            for constraint in view.constraints {
                let sides = referencedItems(constraint.firstSideItem, constraint.firstNumberValue)
                    + referencedItems(constraint.secondSideItem, constraint.secondNumberValue)
                if sides.contains(where: { $0 === layoutGuide }) { view.removeConstraint(constraint) }
            }
            holder = view.superview
        }
        constraintsChanged(near: self)
    }
}

@objc(UIViewLayoutConstraintCreation) @implementation
extension UIView {
    @nonobjc private final func anchor<T: AnyObject>(_ attribute: Int) -> T {
        if let cached = layoutRecord.anchors[attribute] as? T { return cached }
        let made = makeAnchor(self, attribute) as AnyObject
        layoutRecord.anchors[attribute] = made
        return made as! T
    }

    @objc var leadingAnchor: NSLayoutXAxisAnchor { anchor(5) }
    @objc var trailingAnchor: NSLayoutXAxisAnchor { anchor(6) }
    @objc var leftAnchor: NSLayoutXAxisAnchor { anchor(1) }
    @objc var rightAnchor: NSLayoutXAxisAnchor { anchor(2) }
    @objc var topAnchor: NSLayoutYAxisAnchor { anchor(3) }
    @objc var bottomAnchor: NSLayoutYAxisAnchor { anchor(4) }
    @objc var widthAnchor: NSLayoutDimension { anchor(7) }
    @objc var heightAnchor: NSLayoutDimension { anchor(8) }
    @objc var centerXAnchor: NSLayoutXAxisAnchor { anchor(9) }
    @objc var centerYAnchor: NSLayoutYAxisAnchor { anchor(10) }
    @objc var firstBaselineAnchor: NSLayoutYAxisAnchor { anchor(12) }
    @objc var lastBaselineAnchor: NSLayoutYAxisAnchor { anchor(11) }
}

@objc(UIConstraintBasedLayoutDebugging) @implementation
extension UIView {
    @objc(constraintsAffectingLayoutForAxis:)
    func constraintsAffectingLayout(for axis: NSLayoutConstraint.Axis) -> [NSLayoutConstraint] {
        constraintsNaming(self, horizontal: axis == .horizontal, from: self)
    }

    @objc var hasAmbiguousLayout: Bool { false }

    @objc func exerciseAmbiguityInLayout() {}
}

@objc(UIKitCompatConstraintLayout) @implementation
extension UIView {
    @objc(_compatSetSafeAreaInsets:) func _compatSetSafeAreaInsets(_ insets: UIEdgeInsets) {
        layoutRecord.safeAreaGiven = insets
        reportSafeAreaChanges()
        constraintsChanged(near: self)
    }
}

/// Marks for layout what a constraint that came or went may move: the superviews of its items, its holder, and all above.
@MainActor
func constraintChanged(_ constraint: NSLayoutConstraint, on holder: UIView) {
    constraintsChanged(near: holder)
    for item in [constraint.firstSideItem, constraint.secondSideItem] {
        let view = (item as? UIView)?.superview ?? (item as? UILayoutGuide)?.owningView
        if let view, view !== holder, view.isDescendant(of: holder) { constraintsChanged(near: view) }
    }
}

/// Marks the views around a change for layout: the view and every view above it.
@MainActor
func constraintsChanged(near view: UIView?) {
    var current = view
    while let each = current {
        each.setNeedsLayout()
        current = each.superview
    }
}

// MARK: The engine

/// Builds a constraint model from a view tree, solves it, and puts views and guides where the solution says.
@MainActor
enum ConstraintEngine {
    /// A model of a tree, with the objects behind its indices.
    struct Built {
        var model = ConstraintModel()
        var views: [UIView] = []
        var guides: [UILayoutGuide] = []
        /// Whether any constraint, stack or view placed by constraints is in the tree.
        var usesConstraints = false
        /// The content guides that a constraint gives a size: one that names more than their leading or top edge.
        var sizedGuides: Set<Int> = []
        /// The guide that stands for a scroll view's content, by the view's index: its content guide, or one of the model's own.
        var contentGuides: [Int: Int] = [:]
        /// The views whose baselines the constraints use, with the size their baselines were taken at.
        var baselines: [Int: CGSize] = [:]
        /// The views whose text wraps at the width they get, with the one it wrapped at before.
        var wrapping: [Int: CGFloat?] = [:]
    }

    /// The left, top and leading attributes, which place a guide without sizing it.
    static let originAttributes: Set<Int> = [1, 3, 5]

    nonisolated(unsafe) private static var solving = false
    /// Whether any constraint was ever installed or any stack arranged views; until then layout has nothing to solve.
    nonisolated(unsafe) static var inUse = false

    /// Builds the model of the tree under `root`.
    static func build(_ root: UIView) -> Built {
        var built = Built()
        var viewIndex: [ObjectIdentifier: Int] = [:]
        var guideIndex: [ObjectIdentifier: Int] = [:]
        var constraints: [(constraint: NSLayoutConstraint, holder: UIView)] = []
        var stacks: [UIStackView] = []

        func visit(_ view: UIView, parent: Int?) {
            let index = built.views.count
            viewIndex[ObjectIdentifier(view)] = index
            built.views.append(view)
            var entry = ConstraintModel.View(parent: parent, frame: parent == nil ? CGRect(origin: .zero, size: view.bounds.size) : view.frame)
            // QUIRK: only a scroll view's bounds origin counts, and a view in any other stands where it would with none;
            // observed with a superview scrolled by 20 points on Mac Catalyst 27.0, pinned by runScrolledConstraintTests.
            if view is UIScrollView { entry.boundsOrigin = view.bounds.origin }
            entry.alignment = layoutInsets(view.alignmentRectInsets)
            if parent != nil {
                entry.placedByConstraints = !view.translatesAutoresizingMaskIntoConstraints
                if entry.placedByConstraints { built.usesConstraints = true }
                entry.autoresizing = view.superview?.autoresizesSubviews == false ? 0 : UInt(view.autoresizingMask.rawValue)
            }
            if entry.placedByConstraints, view.wrapsAtLayoutWidth {
                built.wrapping[index] = view.wrapWidth
                view.wrapWidth = nil
            }
            let intrinsic = view.layoutContentSize
            entry.intrinsicWidth = intrinsic.width >= 0 ? Double(intrinsic.width) : nil
            entry.intrinsicHeight = intrinsic.height >= 0 ? Double(intrinsic.height) : nil
            if view.hasLayoutRecord {
                entry.hugging = view.layoutRecord.hugging
                entry.compression = view.layoutRecord.compression
                entry.margins = layoutInsets(view.effectiveMargins)
                constraints += view.layoutRecord.constraints.map { ($0, view) }
                if !view.layoutRecord.constraints.isEmpty { built.usesConstraints = true }
                for guide in view.layoutRecord.guides {
                    guideIndex[ObjectIdentifier(guide)] = built.model.guides.count
                    if guide.role == .content { built.contentGuides[index] = built.model.guides.count }
                    built.guides.append(guide)
                    built.model.guides.append(ConstraintModel.Guide(owner: index, insets: view.guideInsets(guide.role).map(layoutInsets),
                                                                    atContentOrigin: guide.role == .content))
                }
            } else {
                entry.margins = layoutInsets(view.effectiveMargins)
            }
            if let stack = view as? UIStackView, !stack.arrangedSubviews.isEmpty {
                stacks.append(stack)
                built.usesConstraints = true
            }
            built.model.views.append(entry)
            for subview in view.subviews { visit(subview, parent: index) }
        }
        visit(root, parent: nil)

        var directions: [ObjectIdentifier: Bool] = [:]
        func runsRightToLeft(_ view: UIView) -> Bool {
            if let known = directions[ObjectIdentifier(view)] { return known }
            let found = view.runsRightToLeft
            directions[ObjectIdentifier(view)] = found
            return found
        }
        /// The view an end of a distance is of: its own, or its guide's owner.
        func view(of end: NSLayoutAnchor<AnyObject>) -> UIView? {
            let item = end._compatItem as AnyObject?
            return item as? UIView ?? (item as? UILayoutGuide)?.owningView
        }
        func nearestCommonView(_ one: UIView, _ other: UIView) -> UIView? {
            var view: UIView? = one
            while let next = view, !other.isDescendant(of: next) { view = next.superview }
            return view
        }
        /// Where the left edge of the window, or of the outermost view without one, is in the root view.
        lazy var windowEdge = -Double(root.convert(root.bounds.origin, to: nil).x)

        func anchor(_ item: AnyObject?, _ attribute: Int) -> ConstraintModel.Anchor? {
            guard let item else { return nil }
            if attribute == anchorDifferenceAttribute {
                guard let pair = (item as? [AnyObject])?.map(layoutAnchor), pair.count == 2,
                      let from = anchor(pair[0]._compatItem as AnyObject?, pair[0]._compatAttribute),
                      let to = anchor(pair[1]._compatItem as AnyObject?, pair[1]._compatAttribute) else { return nil }
                guard ConstraintLayout.isHorizontal(pair[0]._compatAttribute), let start = view(of: pair[0]), let end = view(of: pair[1]),
                      let span = nearestCommonView(start, end) else { return .difference(from, to) }
                return .distance(from: .init(from, runsRightToLeft: runsRightToLeft(start)), to: .init(to, runsRightToLeft: runsRightToLeft(end)),
                                 spanRunsRightToLeft: runsRightToLeft(span), windowEdge: windowEdge)
            }
            if let guide = item as? UILayoutGuide {
                return guideIndex[ObjectIdentifier(guide)].map { .guide($0, attribute) }
            }
            return viewIndex[ObjectIdentifier(item)].map { .view($0, attribute) }
        }
        /// The anchor of a scroll view that a constraint ties to something in it: to its content, whose size the constraints
        /// then give, and not to what it shows, as documented.
        /// QUIRK: the center, which Apple's documentation leaves out, is that of the view not scrolled, and a guide of the scroll
        /// view's own is not in it. Observed with 68 layouts on Mac Catalyst 27.0, pinned by runScrolledConstraintTests.
        func content(_ anchor: ConstraintModel.Anchor?, seenFrom other: AnyObject?) -> ConstraintModel.Anchor? {
            guard case .view(let index, let attribute)? = anchor, let scrollView = built.views[index] as? UIScrollView, !(11...12).contains(attribute),
                  let other = other as? UIView ?? (other as? UILayoutGuide)?.owningView, other !== scrollView, other.isDescendant(of: scrollView)
            else { return anchor }
            let guide = built.contentGuides[index] ?? built.model.guides.count
            if built.contentGuides[index] == nil {
                built.contentGuides[index] = guide
                built.guides.append(UILayoutGuide())
                built.model.guides.append(ConstraintModel.Guide(owner: index, insets: nil, atContentOrigin: true))
            }
            if !originAttributes.contains(attribute), !(7...10).contains(attribute) { built.sizedGuides.insert(guide) }
            return .content(guide, attribute)
        }
        // The direction of the view that holds a constraint says which way leading is.
        for (constraint, holder) in constraints {
            for (item, attribute) in [(constraint.firstSideItem, constraint.firstNumberValue), (constraint.secondSideItem, constraint.secondNumberValue)] {
                if let guide = item as? UILayoutGuide, guide.role == .content, !originAttributes.contains(attribute),
                   let index = guideIndex[ObjectIdentifier(guide)] {
                    built.sizedGuides.insert(index)
                }
            }
            guard var first = anchor(constraint.firstSideItem, constraint.firstNumberValue) else { continue }
            var second: ConstraintModel.Anchor?
            if constraint.secondSideItem != nil {
                guard let other = anchor(constraint.secondSideItem, constraint.secondNumberValue) else { continue }
                second = content(other, seenFrom: constraint.firstSideItem)
                first = content(first, seenFrom: constraint.secondSideItem) ?? first
            }
            var made = ConstraintModel.Constraint(
                first, constraint.relation.rawValue, second, multiplier: Double(constraint.multiplier), constant: Double(constraint.constant),
                priority: constraint.priorityNumber)
            // A holder outside what is laid out is an ancestor of it all.
            made.holder = viewIndex[ObjectIdentifier(holder)] ?? -1
            built.model.constraints.append(runsRightToLeft(holder) ? made.turnedRightToLeft : made)
        }
        for stack in stacks {
            guard let index = viewIndex[ObjectIdentifier(stack)] else { continue }
            let arranged = stack.arrangedSubviews.compactMap { viewIndex[ObjectIdentifier($0)] }
            guard arranged.count == stack.arrangedSubviews.count else { continue }
            let made = StackArrangement.constraints(stack.arrangement(stackIndex: index, arranged: arranged))
            built.model.constraints += runsRightToLeft(stack) ? made.map(\.turnedRightToLeft) : made
        }

        // A baseline is that of the view another names for it, which is where the line of text is.
        var sources: [Int: Int] = [:]
        func lined(_ anchor: ConstraintModel.Anchor) -> ConstraintModel.Anchor {
            switch anchor {
            case .view(let index, let attribute) where attribute == 11 || attribute == 12:
                let key = index * 2 + attribute - 11
                let source = sources[key] ?? viewIndex[ObjectIdentifier(built.views[index].baselineSource(first: attribute == 12))] ?? index
                sources[key] = source
                if built.baselines[source] == nil {
                    let view = built.views[source], own = view.bounds.size, wanted = view.layoutContentSize
                    take(baselinesOf: source, at: CGSize(width: own.width > 0 ? own.width : max(wanted.width, 0),
                                                         height: own.height > 0 ? own.height : max(wanted.height, 0)), in: &built)
                }
                return .view(source, attribute)
            case .difference(let from, let to): return .difference(lined(from), lined(to))
            case .mirrored(let place, let line): return .mirrored(lined(place), at: line)
            default: return anchor
            }
        }
        for index in built.model.constraints.indices {
            built.model.constraints[index].first = lined(built.model.constraints[index].first)
            built.model.constraints[index].second = built.model.constraints[index].second.map(lined)
        }
        return built
    }

    /// Gives the model the baselines a view has at a size, measured in its alignment rectangle.
    private static func take(baselinesOf index: Int, at size: CGSize, in built: inout Built) {
        built.baselines[index] = size
        guard let lines = built.views[index].textBaselines(in: size) else { return }
        let alignment = built.model.views[index].alignment
        built.model.views[index].firstBaseline = Double(lines.first) - alignment.top
        built.model.views[index].lastBaseline = Double(lines.last) - alignment.bottom
    }

    /// Wraps the text of views in the width a first solution gives them, and says whether any is of another size then.
    ///
    /// QUIRK: the width of that first solution, in which each text is on one line, is the one the text wraps at: a label that
    /// only has to end before its superview does is then as wide as the longest of its lines. Observed with 57 layouts on
    /// Mac Catalyst 27.0, pinned by runWrappedTextLayoutTests.
    private static func wrap(_ built: inout Built, by solution: ConstraintSolution) -> Bool {
        var changed = false
        for index in built.wrapping.keys {
            let view = built.views[index]
            let width = ConstraintLayout.pixelAligned(solution.frames[index], scale: Double(UIScreen.main.scale)).width
            guard width > 0 else { continue }
            view.wrapWidth = width
            guard let whole = built.model.views[index].intrinsicWidth, whole > Double(width) + 0.01 else { continue }
            let size = view.layoutContentSize
            built.model.views[index].intrinsicWidth = size.width >= 0 ? Double(size.width) : nil
            built.model.views[index].intrinsicHeight = size.height >= 0 ? Double(size.height) : nil
            changed = true
        }
        return changed
    }

    /// Solves the model, and again while views come out at other sizes than those their baselines were taken at.
    private static func solve(_ built: inout Built, target: ConstraintTarget = .fixed) -> ConstraintSolution {
        var solution = ConstraintLayout.solve(built.model, target: target)
        if wrap(&built, by: solution) { solution = ConstraintLayout.solve(built.model, target: target) }
        for _ in 0..<3 {
            let moved = built.baselines.filter { index, size in
                let solved = solution.frames[index].size
                return abs(solved.width - size.width) > 0.01 || abs(solved.height - size.height) > 0.01
            }
            guard !moved.isEmpty else { break }
            let before = built.model.views
            for index in moved.keys { take(baselinesOf: index, at: solution.frames[index].size, in: &built) }
            guard moved.keys.contains(where: { before[$0].firstBaseline != built.model.views[$0].firstBaseline
                                                || before[$0].lastBaseline != built.model.views[$0].lastBaseline }) else { break }
            solution = ConstraintLayout.solve(built.model, target: target)
        }
        return solution
    }

    /// Lays out the subviews and guides of `view` by the constraints of the tree it is in.
    static func layoutSubviews(of view: UIView) {
        if view.hasLayoutRecord {
            for guide in view.layoutRecord.guides where !guide.role.isPlacedByConstraints { guide.solvedFrame = view.guideRect(guide.role) }
        }
        guard inUse, !solving else { return }
        let root = view.topmost
        solving = true
        defer { solving = false }
        root.updateConstraintsIfNeeded()
        var built = build(root)
        guard built.usesConstraints || !built.model.guides.isEmpty else { return }
        let solution = built.usesConstraints ? solve(&built) : nil
        let scale = Double(UIScreen.main.scale)
        if let solution {
            for (index, guide) in built.guides.enumerated() where guide.owningView === view && guide.role.isPlacedByConstraints {
                guide.solvedFrame = ConstraintLayout.pixelAligned(solution.guideFrames[index], scale: scale)
            }
            // QUIRK: a scroll view's content size follows its content once a constraint sizes it, and not while constraints only
            // place its leading and top edges; observed by constraining the content guide's width alone and its edges alone on
            // Mac Catalyst 27.0, pinned by Tests/ScrollViewAdditionsTests.swift. A table or a collection view keeps its own.
            if let scrollView = view as? UIScrollView, !(view is UITableView || view is UICollectionView),
               let index = built.contentGuides.first(where: { built.views[$0.key] === view })?.value, built.sizedGuides.contains(index) {
                let size = ConstraintLayout.pixelAligned(solution.guideFrames[index], scale: scale).size
                if scrollView.contentSize != size { scrollView.contentSize = size }
            }
        }
        guard let solution else { return }
        for (index, subview) in built.views.enumerated() where subview.superview === view && !subview.translatesAutoresizingMaskIntoConstraints {
            let frame = ConstraintLayout.pixelAligned(solution.frames[index], scale: scale)
            if frame != subview.frame { subview.frame = frame }
        }
        for subview in view.subviews { subview.reportSafeAreaChanges() }
    }

    /// The size the constraints give a view, pulled towards a target at a priority on each axis.
    static func fittingSize(_ view: UIView, target: CGSize, horizontal: Float, vertical: Float) -> CGSize {
        guard !solving else { return view.bounds.size }
        solving = true
        defer { solving = false }
        view.updateConstraintsIfNeeded()
        var built = build(view)
        let intrinsic = view.layoutContentSize
        let ownSize = intrinsic.width >= 0 || intrinsic.height >= 0
        guard built.usesConstraints || ownSize else { return view.bounds.size }
        if !built.usesConstraints, view.wrapsAtLayoutWidth { return view.wrappedFittingSize(target, fillsWidth: horizontal >= 1000) }
        // The view's own intrinsic size counts as it would in a superview.
        let hugging = view.hasLayoutRecord ? view.layoutRecord.hugging : (250, 250)
        let compression = view.hasLayoutRecord ? view.layoutRecord.compression : (750, 750)
        if intrinsic.width >= 0 {
            built.model.constraints.append(.init(.view(0, 7), 1, nil, constant: Double(intrinsic.width), priority: compression.0))
            built.model.constraints.append(.init(.view(0, 7), -1, nil, constant: Double(intrinsic.width), priority: hugging.0))
        }
        if intrinsic.height >= 0 {
            built.model.constraints.append(.init(.view(0, 8), 1, nil, constant: Double(intrinsic.height), priority: compression.1))
            built.model.constraints.append(.init(.view(0, 8), -1, nil, constant: Double(intrinsic.height), priority: hugging.1))
        }
        defer { for (index, width) in built.wrapping { built.views[index].wrapWidth = width } }
        let solution = solve(&built, target: .fitting(width: Double(target.width), widthPriority: horizontal,
                                                      height: Double(target.height), heightPriority: vertical))
        let scale = Double(UIScreen.main.scale)
        let size = ConstraintLayout.pixelAligned(CGRect(origin: .zero, size: solution.rootSize), scale: scale).size
        return size
    }
}
