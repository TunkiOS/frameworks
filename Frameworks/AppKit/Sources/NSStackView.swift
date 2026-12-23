#if os(macOS)
import AppKitPrivate
import Foundation

/// What a stack remembers about its arranged views.
private let useDefaultSpacing = CGFloat(Float.greatestFiniteMagnitude)

final class StackState {
    var arranged: [NSView] = []
    var gravity: [ObjectIdentifier: Int] = [:]
    var customSpacing: [ObjectIdentifier: CGFloat] = [:]
    var visibility: [ObjectIdentifier: Float] = [:]
    var hugging: [Float] = [249.99998, 249.99998]
    var clipping: [Float] = [1000, 1000]
}

@objc @implementation
extension NSStackView {
    @nonobjc private final let stackState = StackState()
    private var stackOrientation = NSUserInterfaceLayoutOrientation.horizontal
    private var stackAlignment = NSLayoutConstraint.Attribute.centerY
    private var stackInsets = NSEdgeInsets()
    private var stackDistribution = NSStackView.Distribution.gravityAreas
    private var stackSpacing: CGFloat = 8
    private var stackDetaches = true

    @objc weak var delegate: NSStackViewDelegate?

    /// Makes a stack view from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        applyArchivedStackState(coder)
    }

    @objc(initWithFrame:) override init(frame frameRect: NSRect) { super.init(frame: frameRect) }
    @objc override init() { super.init() }

    @objc var orientation: NSUserInterfaceLayoutOrientation {
        get { stackOrientation }
        set { stackOrientation = newValue; needsLayout = true }
    }
    @objc var alignment: NSLayoutConstraint.Attribute {
        get { stackAlignment }
        set { stackAlignment = newValue; needsLayout = true }
    }
    @objc var edgeInsets: NSEdgeInsets {
        get { stackInsets }
        set { stackInsets = newValue; needsLayout = true }
    }
    @objc var distribution: NSStackView.Distribution {
        get { stackDistribution }
        set { stackDistribution = newValue; needsLayout = true }
    }
    @objc var spacing: CGFloat {
        get { stackSpacing }
        set { stackSpacing = newValue; needsLayout = true }
    }
    @objc var detachesHiddenViews: Bool {
        get { stackDetaches }
        set { stackDetaches = newValue; needsLayout = true }
    }

    @objc(setCustomSpacing:afterView:) func setCustomSpacing(_ spacing: CGFloat, after view: NSView) {
        stackState.customSpacing[ObjectIdentifier(view)] = spacing >= useDefaultSpacing ? nil : spacing
        needsLayout = true
    }
    @objc(customSpacingAfterView:) func customSpacing(after view: NSView) -> CGFloat {
        stackState.customSpacing[ObjectIdentifier(view)] ?? useDefaultSpacing
    }

    @objc var arrangedSubviews: [NSView] { stackState.arranged }
    @objc var detachedViews: [NSView] { stackState.arranged.filter { ($0.isHidden && stackDetaches) || invisible($0) } }

    @objc(addArrangedSubview:) func addArrangedSubview(_ view: NSView) { insertArrangedSubview(view, at: stackState.arranged.count) }

    @objc(insertArrangedSubview:atIndex:) func insertArrangedSubview(_ view: NSView, at index: Int) {
        stackState.arranged.removeAll { $0 === view }
        stackState.arranged.insert(view, at: max(0, min(index, stackState.arranged.count)))
        if view.superview !== self { addSubview(view) }
        view.translatesAutoresizingMaskIntoConstraints = false
        needsLayout = true
    }

    @objc(removeArrangedSubview:) func removeArrangedSubview(_ view: NSView) {
        stackState.arranged.removeAll { $0 === view }
        needsLayout = true
    }

    @objc public override func willRemoveSubview(_ subview: NSView) {
        stackState.arranged.removeAll { $0 === subview }
        needsLayout = true
        super.willRemoveSubview(subview)
    }

    @objc(setVisibilityPriority:forView:) func setVisibilityPriority(_ priority: NSStackView.VisibilityPriority, for view: NSView) {
        let was = invisible(view)
        stackState.visibility[ObjectIdentifier(view)] = priority.rawValue
        if invisible(view) != was { view.isHidden = !was }
        needsLayout = true
    }
    @objc(visibilityPriorityForView:) func visibilityPriority(for view: NSView) -> NSStackView.VisibilityPriority {
        NSStackView.VisibilityPriority(stackState.visibility[ObjectIdentifier(view)] ?? 1000)
    }
    @objc(clippingResistancePriorityForOrientation:)
    func clippingResistancePriority(for orientation: NSLayoutConstraint.Orientation) -> NSLayoutConstraint.Priority {
        NSLayoutConstraint.Priority(stackState.clipping[orientation.rawValue == 0 ? 0 : 1])
    }
    @objc(setClippingResistancePriority:forOrientation:)
    func setClippingResistancePriority(_ priority: NSLayoutConstraint.Priority, for orientation: NSLayoutConstraint.Orientation) {
        stackState.clipping[orientation.rawValue == 0 ? 0 : 1] = priority.rawValue
    }
    @objc(huggingPriorityForOrientation:)
    func huggingPriority(for orientation: NSLayoutConstraint.Orientation) -> NSLayoutConstraint.Priority {
        NSLayoutConstraint.Priority(stackState.hugging[orientation.rawValue == 0 ? 0 : 1])
    }
    @objc(setHuggingPriority:forOrientation:)
    func setHuggingPriority(_ priority: NSLayoutConstraint.Priority, for orientation: NSLayoutConstraint.Orientation) {
        stackState.hugging[orientation.rawValue == 0 ? 0 : 1] = priority.rawValue
    }

    @objc public override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        needsLayout = true
    }

    // MARK: Arrangement

    /// A view's own size for the arrangement: its intrinsic size, or the size a required constraint of its own fixes, or what it fits.
    @nonobjc private final func item(_ view: NSView, spacingAfter: CGFloat?) -> StackItem {
        let intrinsic = view.intrinsicContentSize
        let fit = (view as? NSStackView).map { $0.fittingSize } ?? view.fittingSize
        var width = intrinsic.width >= 0 ? intrinsic.width : fit.width
        var height = intrinsic.height >= 0 ? intrinsic.height : fit.height
        var fixedWidth = false, fixedHeight = false
        for constraint in view.constraints where constraint.firstItem === view && constraint.secondItem == nil
            && constraint.relation == .equal && constraint.priority.rawValue >= 1000 {
            if constraint.firstAttribute == .width { width = max(0, constraint.constant); fixedWidth = true }
            if constraint.firstAttribute == .height { height = max(0, constraint.constant); fixedHeight = true }
        }
        let horizontal = stackOrientation == .horizontal
        let axis = horizontal ? 0 : 1
        var item = StackItem(length: Double(horizontal ? width : height), thickness: Double(horizontal ? height : width),
                             stretchesAlong: (horizontal ? intrinsic.width : intrinsic.height) < 0 && !(horizontal ? fixedWidth : fixedHeight),
                             fixedLength: horizontal ? fixedWidth : fixedHeight, hugging: view.layoutInfo.hugging[axis],
                             spacingAfter: spacingAfter.map(Double.init))
        item.compression = view.layoutInfo.compression[axis]
        if stackAlignment == .firstBaseline { item.baseline = Double(view.firstBaselineOffsetFromTop) }
        if stackAlignment == .lastBaseline { item.baseline = Double(view.lastBaselineOffsetFromBottom) }
        return item
    }

    @nonobjc private final func settings() -> StackSettings {
        var settings = StackSettings(horizontal: stackOrientation == .horizontal, alignment: stackAlignment.rawValue,
                                     spacing: Double(stackSpacing), distribution: stackDistribution.rawValue)
        (settings.top, settings.left, settings.bottom, settings.right) = (stackInsets.top, stackInsets.left, stackInsets.bottom, stackInsets.right)
        let scale = window?.backingScaleFactor ?? NSScreen.main?.backingScaleFactor ?? 1
        settings.pixel = 1 / Double(scale)
        return settings
    }

    /// QUIRK: a view whose visibility priority is "not visible" is detached
    /// and hidden; other priorities change nothing while the views fit.
    /// Observed in a row of three views on macOS 27.0.1; pinned by
    /// StackGapTests.
    @nonobjc private final func invisible(_ view: NSView) -> Bool { stackState.visibility[ObjectIdentifier(view)] == 0 }

    @nonobjc private final var shown: [NSView] { stackState.arranged.filter { !($0.isHidden && stackDetaches) && !invisible($0) } }

    @nonobjc private final func items(_ views: [NSView]) -> [StackItem] {
        views.map { item($0, spacingAfter: stackState.customSpacing[ObjectIdentifier($0)]) }
    }

    @objc public override var fittingSize: NSSize {
        let views = shown
        guard !views.isEmpty else { return super.fittingSize }
        let size = StackLayout.fittingSize(items(views), settings())
        return NSSize(width: size.width.rounded(), height: size.height.rounded())
    }

    @objc public override func layout() {
        let views = shown
        let frames = StackLayout.frames(items(views), settings(), width: bounds.width, height: bounds.height)
        for (view, frame) in zip(views, frames) {
            let y = isFlipped ? frame.y : bounds.height - frame.y - frame.height
            let rect = NSRect(x: frame.x, y: y, width: frame.width, height: frame.height)
            if view.frame != rect { view.frame = rect }
        }
        super.layout()
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeStackViewState(coder)
    }
}

@objc(NSStackViewGravityGroups) @implementation
extension NSStackView {
    @objc(addView:inGravity:) func addView(_ view: NSView, in gravity: NSStackView.Gravity) {
        let group = stackState.arranged.filter { stackState.gravity[ObjectIdentifier($0)] == gravity.rawValue }
        insertView(view, at: UInt(group.count), in: gravity)
    }

    @objc(insertView:atIndex:inGravity:) func insertView(_ view: NSView, at index: UInt, in gravity: NSStackView.Gravity) {
        stackState.gravity[ObjectIdentifier(view)] = gravity.rawValue
        stackState.arranged.removeAll { $0 === view }
        // The views are kept grouped by gravity, leading groups first.
        var position = 0
        var seen = 0
        for (offset, other) in stackState.arranged.enumerated() {
            let group = stackState.gravity[ObjectIdentifier(other)] ?? 1
            if group < gravity.rawValue { position = offset + 1 }
            else if group == gravity.rawValue { if seen < Int(index) { position = offset + 1 }; seen += 1 }
        }
        insertArrangedSubview(view, at: position)
    }

    @objc(removeView:) func removeView(_ view: NSView) {
        removeArrangedSubview(view)
        stackState.gravity[ObjectIdentifier(view)] = nil
        view.removeFromSuperview()
    }

    @objc(viewsInGravity:) func views(in gravity: NSStackView.Gravity) -> [NSView] {
        stackState.arranged.filter { (stackState.gravity[ObjectIdentifier($0)] ?? 1) == gravity.rawValue }
    }

    @objc(setViews:inGravity:) func setViews(_ views: [NSView], in gravity: NSStackView.Gravity) {
        for view in self.views(in: gravity) { removeView(view) }
        for view in views { addView(view, in: gravity) }
    }

    @objc var views: [NSView] { stackState.arranged }

    @objc var hasEqualSpacing: Bool {
        get { stackDistribution == .equalSpacing }
        set { distribution = newValue ? .equalSpacing : .gravityAreas }
    }
}
#endif
