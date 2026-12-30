#if os(macOS)
import Foundation
import AppKitPrivate

// Split view controllers. The controller's view is a split view whose
// delegate it is; each item's pane is its controller's view, or, once the
// item has accessories, a view of ours holding the accessories above and
// below the content.

/// Holds a split view item's sizing and collapsing values, so that the item's stored layout stays fixed.
private final class SplitItemValues {
    var defaults = SplitItemDefaults()
}

/// The accessories of a split view item and the pane that holds them.
final class SplitItemAccessories {
    var top: [NSSplitViewItemAccessoryViewController] = []
    var bottom: [NSSplitViewItemAccessoryViewController] = []
    /// The pane holding the content between the accessories, made when the first accessory is added.
    var pane: SplitAccessoryPane?
}

// MARK: - Scroll edge effect styles

@objc @implementation
extension NSScrollEdgeEffectStyle {
    /// Which style this is: automatic 0, soft 1, hard 2.
    fileprivate var styleIndex = 0

    /// The automatic style.
    @objc(automaticStyle) class var automatic: NSScrollEdgeEffectStyle { scrollEdgeEffectStyles[0] }
    /// The soft style.
    @objc(softStyle) class var soft: NSScrollEdgeEffectStyle { scrollEdgeEffectStyles[1] }
    /// The hard style.
    @objc(hardStyle) class var hard: NSScrollEdgeEffectStyle { scrollEdgeEffectStyles[2] }
    /// Whether this is the soft style.
    @nonobjc final var isSoft: Bool { styleIndex == 1 }
}

/// The three shared styles, in order.
nonisolated(unsafe) private let scrollEdgeEffectStyles: [NSScrollEdgeEffectStyle] = (0..<3).map { index in
    let style = NSScrollEdgeEffectStyle()
    style.styleIndex = index
    return style
}

// MARK: - Accessories

@objc @implementation
extension NSSplitViewItemAccessoryViewController {
    /// The item showing the accessory; not retained.
    @nonobjc weak var splitItem: NSSplitViewItem?
    private var accessoryHidden = false
    private var appliesContentInsets = true
    private var edgeEffectStyle: NSScrollEdgeEffectStyle?
    /// The view's height as last measured, and as last given it.
    private var fittedHeight: CGFloat = 0
    @nonobjc private final var arrangedHeight: CGFloat?

    /// Whether the accessory is hidden; the pane lays out again.
    @objc(hidden) var isHidden: Bool {
        @objc(isHidden) get { accessoryHidden }
        set {
            guard newValue != accessoryHidden else { return }
            accessoryHidden = newValue
            splitItem?.accessories.pane?.layout()
        }
    }

    /// Whether the content's insets make room for the accessory.
    @objc var automaticallyAppliesContentInsets: Bool {
        get { appliesContentInsets }
        set { appliesContentInsets = newValue }
    }

    /// The fade under the accessory; automatic unless set.
    @objc var preferredScrollEdgeEffectStyle: NSScrollEdgeEffectStyle {
        get { edgeEffectStyle ?? .automatic }
        set { edgeEffectStyle = newValue }
    }

    /// The view; a new one is measured again, and the pane lays out.
    @objc public override var view: NSView {
        get { super.view }
        set {
            if newValue !== viewIfLoaded { arrangedHeight = nil }
            super.view = newValue
            splitItem?.accessories.pane?.needsLayout = true
        }
    }

    /// The preferred size, whose height the accessory takes; the pane lays out.
    @objc public override var preferredContentSize: NSSize {
        get { super.preferredContentSize }
        set {
            super.preferredContentSize = newValue
            splitItem?.accessories.pane?.layout()
        }
    }

    @objc public override func viewWillAppear() { super.viewWillAppear() }
    @objc public override func viewDidAppear() { super.viewDidAppear() }
    @objc public override func viewWillDisappear() { super.viewWillDisappear() }
    @objc public override func viewDidDisappear() { super.viewDidDisappear() }

    /// Changes are not animated: the controller itself.
    @objc func animator() -> Self { self }

    /// Leaving the parent takes the accessory out of its item.
    @objc(removeFromParentViewController) public override func removeFromParent() {
        splitItem?.removeAccessory(self)
        super.removeFromParent()
    }

    /// The height the view takes within what is left: none while hidden, else the preferred height or the fitting one.
    @nonobjc final func height(for view: NSView, within available: CGFloat) -> CGFloat {
        let fitting = view.fittingSize.height
        // A view without an intrinsic height reports its frame as its fitting
        // size; keep the height it was measured at if the pane hid or clipped it.
        if fitting != arrangedHeight { fittedHeight = fitting }
        let preferred = preferredContentSize.height
        let height = accessoryHidden ? 0 : max(0, min(available, preferred > 0 ? preferred : fittedHeight))
        arrangedHeight = height
        return height
    }
}

/// The pane of an item with accessories: the content between the accessories above and below it.
final class SplitAccessoryPane: NSView {
    weak var item: NSSplitViewItem?
    private var layingOut = false

    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        layout()
    }

    /// Stacks the top accessories down from the top and the bottom ones up from the bottom; the content fills the rest.
    override func layout() {
        guard !layingOut, let item else { return }
        layingOut = true
        defer { layingOut = false }
        let content = item.viewController.view
        let top = item.accessories.top.map { ($0, $0.view) }
        let bottom = item.accessories.bottom.map { ($0, $0.view) }
        let views = [content] + (top + bottom).map(\.1)
        for view in subviews where !views.contains(where: { $0 === view }) { view.removeFromSuperview() }
        for view in views where view.superview !== self { addSubview(view) }
        var upper = bounds.maxY
        var lower = bounds.minY
        for (atTop, accessories) in [(true, top), (false, bottom)] {
            for (controller, view) in accessories {
                let height = controller.height(for: view, within: upper - lower)
                if atTop { upper -= height }
                view.isHidden = controller.isHidden
                view.frame = NSRect(x: bounds.minX, y: atTop ? upper : lower, width: bounds.width, height: height)
                if !atTop { lower += height }
            }
        }
        content.frame = NSRect(x: bounds.minX, y: lower, width: bounds.width, height: upper - lower)
    }
}

// MARK: - Items

@objc @implementation
extension NSSplitViewItem {
    private var itemBehavior: NSSplitViewItem.Behavior = .default
    private var itemViewController = NSViewController(nibName: nil, bundle: nil)
    private var itemCollapsed = false
    /// The sizing and collapsing values.
    @nonobjc private final let values = SplitItemValues()
    private var itemCollapseBehavior: NSSplitViewItem.CollapseBehavior = .default
    private var itemAllowsFullHeightLayout = true
    private var itemTitlebarSeparatorStyle: NSTitlebarSeparatorStyle = .automatic
    private var adjustsSafeAreaInsets = false
    /// The accessories and their pane.
    @nonobjc final let accessories = SplitItemAccessories()
    /// The controller holding the item; not retained.
    @nonobjc weak var splitViewController: NSSplitViewController?

    /// Makes a plain pane.
    @objc override init() { super.init() }

    /// Reads a pane from an archive: its behavior with that behavior's values, then those the archive changes.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        if let behavior = coder.archivedInteger("NSSplitViewItemBehavior").flatMap(NSSplitViewItem.Behavior.init(rawValue:)) {
            itemBehavior = behavior
            values.defaults = SplitItemDefaults.behavior(behavior.rawValue)
        }
        if let controller = coder.decodeObject(forKey: "NSSplitViewItemViewController") as? NSViewController { itemViewController = controller }
        if let value = coder.archivedNumber("NSSplitViewItemHoldingPriority") { values.defaults.holdingPriority = Float(value) }
        if let value = coder.archivedNumber("NSSplitViewItemMinimumThickness") { values.defaults.minimumThickness = value }
        if let value = coder.archivedNumber("NSSplitViewItemMaximumThickness") { values.defaults.maximumThickness = value }
        if let value = coder.archivedBool("NSSplitViewItemCanCollapseFromDrag") { values.defaults.canCollapse = value }
        itemCollapsed = coder.decodeBool(forKey: "NSSplitViewItemHoldingCollapsed")
    }

    /// Writes what the pane changes of its behavior's values.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        let plain = SplitItemDefaults.behavior(itemBehavior.rawValue), own = values.defaults
        coder.encode(itemViewController, forKey: "NSSplitViewItemViewController")
        if itemBehavior != .default { coder.encode(itemBehavior.rawValue, forKey: "NSSplitViewItemBehavior") }
        if own.holdingPriority != plain.holdingPriority { coder.encode(own.holdingPriority, forKey: "NSSplitViewItemHoldingPriority") }
        if own.minimumThickness != plain.minimumThickness { coder.encode(own.minimumThickness, forKey: "NSSplitViewItemMinimumThickness") }
        if own.maximumThickness != plain.maximumThickness { coder.encode(own.maximumThickness, forKey: "NSSplitViewItemMaximumThickness") }
        if own.canCollapse != plain.canCollapse {
            coder.encode(own.canCollapse, forKey: "NSSplitViewItemCanCollapseFromDrag")
            coder.encode(own.canCollapse, forKey: "NSSplitViewItemCanCollapseFromDoubleClick")
        }
        if itemCollapsed { coder.encode(true, forKey: "NSSplitViewItemHoldingCollapsed") }
    }

    /// Gives a new pane its behavior, that behavior's values, and its controller; the factories use it.
    @objc(_compatSetBehavior:viewController:) func _compatSetBehavior(_ behavior: NSSplitViewItem.Behavior, viewController: NSViewController) {
        itemBehavior = behavior
        itemViewController = viewController
        values.defaults = SplitItemDefaults.behavior(behavior.rawValue)
    }

    /// Changes are not animated: the item itself.
    @objc func animator() -> Self { self }

    /// The kind of pane.
    @objc var behavior: NSSplitViewItem.Behavior { itemBehavior }
    /// The controller whose view fills the pane.
    @objc var viewController: NSViewController {
        get { itemViewController }
        set { itemViewController = newValue }
    }
    /// Whether the pane is collapsed; its view is hidden while it is, and the split view lays out again.
    @objc(collapsed) var isCollapsed: Bool {
        @objc(isCollapsed) get { itemCollapsed }
        set {
            guard newValue != itemCollapsed else { return }
            itemCollapsed = newValue
            (accessories.pane ?? itemViewController.viewIfLoaded)?.isHidden = newValue
            splitViewController?.loadedSplitView?.adjustSubviews()
        }
    }
    /// Whether the pane may collapse.
    @objc var canCollapse: Bool {
        get { values.defaults.canCollapse }
        set { values.defaults.canCollapse = newValue }
    }
    /// How collapsing resizes the window or the other panes.
    @objc var collapseBehavior: NSSplitViewItem.CollapseBehavior {
        get { itemCollapseBehavior }
        set { itemCollapseBehavior = newValue }
    }
    /// The least thickness; the split view lays out again.
    @objc var minimumThickness: CGFloat {
        get { CGFloat(values.defaults.minimumThickness) }
        set {
            values.defaults.minimumThickness = Double(newValue)
            splitViewController?.loadedSplitView?.adjustSubviews()
        }
    }
    /// The greatest thickness.
    @objc var maximumThickness: CGFloat {
        get { CGFloat(values.defaults.maximumThickness) }
        set { values.defaults.maximumThickness = Double(newValue) }
    }
    /// The share of the split view the pane prefers.
    @objc var preferredThicknessFraction: CGFloat {
        get { CGFloat(values.defaults.preferredThicknessFraction) }
        set { values.defaults.preferredThicknessFraction = Double(newValue) }
    }
    /// How strongly the pane keeps its thickness; the split view is told.
    @objc var holdingPriority: NSLayoutConstraint.Priority {
        get { NSLayoutConstraint.Priority(values.defaults.holdingPriority) }
        set {
            values.defaults.holdingPriority = newValue.rawValue
            splitViewController?.applyHoldingPriorities()
        }
    }
    /// The greatest thickness when sized automatically.
    @objc var automaticMaximumThickness: CGFloat {
        get { CGFloat(values.defaults.automaticMaximumThickness) }
        set { values.defaults.automaticMaximumThickness = Double(newValue) }
    }
    /// Whether a drag over the collapsed pane opens it.
    @objc(springLoaded) var isSpringLoaded: Bool {
        @objc(isSpringLoaded) get { values.defaults.isSpringLoaded }
        set { values.defaults.isSpringLoaded = newValue }
    }
    /// Whether the pane collapses when the window gets too small.
    @objc var canCollapseFromWindowResize: Bool {
        get { values.defaults.canCollapseFromWindowResize }
        set { values.defaults.canCollapseFromWindowResize = newValue }
    }
    /// Whether the pane reaches under the title bar.
    @objc var allowsFullHeightLayout: Bool {
        get { itemAllowsFullHeightLayout }
        set { itemAllowsFullHeightLayout = newValue }
    }
    /// The line between the title bar and the pane.
    @objc var titlebarSeparatorStyle: NSTitlebarSeparatorStyle {
        get { itemTitlebarSeparatorStyle }
        set { itemTitlebarSeparatorStyle = newValue }
    }
    /// Whether the safe area insets follow what overlaps the pane.
    @objc var automaticallyAdjustsSafeAreaInsets: Bool {
        get { adjustsSafeAreaInsets }
        set { adjustsSafeAreaInsets = newValue }
    }

    // MARK: Accessories

    /// The accessories above the content.
    @objc var topAlignedAccessoryViewControllers: [NSSplitViewItemAccessoryViewController] {
        get { accessories.top }
        set { setAccessories(newValue, atTop: true) }
    }
    /// The accessories below the content.
    @objc var bottomAlignedAccessoryViewControllers: [NSSplitViewItemAccessoryViewController] {
        get { accessories.bottom }
        set { setAccessories(newValue, atTop: false) }
    }

    @objc(addTopAlignedAccessoryViewController:) func addTopAlignedAccessoryViewController(_ childViewController: NSSplitViewItemAccessoryViewController) {
        insertAccessory(childViewController, at: accessories.top.count, atTop: true)
    }
    @objc(insertTopAlignedAccessoryViewController:atIndex:) func insertTopAlignedAccessoryViewController(_ childViewController: NSSplitViewItemAccessoryViewController, at index: Int) {
        insertAccessory(childViewController, at: index, atTop: true)
    }
    @objc(removeTopAlignedAccessoryViewControllerAtIndex:) func removeTopAlignedAccessoryViewController(at index: Int) {
        if accessories.top.indices.contains(index) { removeAccessory(accessories.top[index]) }
    }
    @objc(addBottomAlignedAccessoryViewController:) func addBottomAlignedAccessoryViewController(_ childViewController: NSSplitViewItemAccessoryViewController) {
        insertAccessory(childViewController, at: accessories.bottom.count, atTop: false)
    }
    @objc(insertBottomAlignedAccessoryViewController:atIndex:) func insertBottomAlignedAccessoryViewController(_ childViewController: NSSplitViewItemAccessoryViewController, at index: Int) {
        insertAccessory(childViewController, at: index, atTop: false)
    }
    @objc(removeBottomAlignedAccessoryViewControllerAtIndex:) func removeBottomAlignedAccessoryViewController(at index: Int) {
        if accessories.bottom.indices.contains(index) { removeAccessory(accessories.bottom[index]) }
    }

    /// Replaces the accessories on one side.
    @nonobjc private final func setAccessories(_ list: [NSSplitViewItemAccessoryViewController], atTop: Bool) {
        for accessory in atTop ? accessories.top : accessories.bottom { removeAccessory(accessory) }
        for accessory in list { insertAccessory(accessory, at: Int.max, atTop: atTop) }
    }

    /// Adds an accessory: its controller becomes a child of the pane's, and the pane is put in the split view again.
    @nonobjc private final func insertAccessory(_ accessory: NSSplitViewItemAccessoryViewController, at index: Int, atTop: Bool) {
        guard accessory.splitItem !== self else { return }
        itemViewController.addChild(accessory)
        accessory.splitItem = self
        if atTop {
            accessories.top.insert(accessory, at: clampedInsertionIndex(index, count: accessories.top.count))
        } else {
            accessories.bottom.insert(accessory, at: clampedInsertionIndex(index, count: accessories.bottom.count))
        }
        splitViewController?.addPane(self)
    }

    /// Takes an accessory out, with its view and from the pane's children.
    @nonobjc final func removeAccessory(_ accessory: NSSplitViewItemAccessoryViewController) {
        guard accessory.splitItem === self else { return }
        accessory.splitItem = nil
        accessories.top.removeAll { $0 === accessory }
        accessories.bottom.removeAll { $0 === accessory }
        accessory.viewIfLoaded?.removeFromSuperview()
        if accessory.parent != nil { accessory.removeFromParent() }
        accessories.pane?.layout()
    }

    /// The view standing for the item in the split view: the accessory pane, or the controller's view.
    @nonobjc final var pane: NSView? { accessories.pane ?? itemViewController.viewIfLoaded }

    /// The pane to put in the split view: the content, or, with accessories, a pane holding it that takes its place.
    @nonobjc final func preparePane(_ content: NSView, in splitView: NSSplitView) -> NSView {
        if let pane = accessories.pane { return pane }
        guard !accessories.top.isEmpty || !accessories.bottom.isEmpty else { return content }
        let wrapper = SplitAccessoryPane(frame: content.frame)
        wrapper.item = self
        accessories.pane = wrapper
        if content.superview === splitView {
            let index = splitView.arrangedSubviews.firstIndex { $0 === content } ?? splitView.arrangedSubviews.count
            splitView.removeArrangedSubview(content)
            content.removeFromSuperview()
            splitView.insertArrangedSubview(wrapper, at: index)
        }
        return wrapper
    }
}

// MARK: - The controller

@objc @implementation
extension NSSplitViewController {
    private var items: [NSSplitViewItem] = []
    private var inlineSidebarMinimum: CGFloat = NSSplitViewController.automaticDimension
    private var splitViewObject: NSSplitView?

    /// The split view, if it has been made.
    @nonobjc final var loadedSplitView: NSSplitView? { splitViewObject }

    /// The split view, made side by side the first time it is asked for.
    /// QUIRK: setting another split view once the view is loaded raises NSInternalInconsistencyException; observed on
    /// macOS 27.0.1, pinned by ClassAdditionTests.
    @objc var splitView: NSSplitView {
        get {
            if let splitViewObject { return splitViewObject }
            let view = NSSplitView(frame: .zero)
            view.isVertical = true
            install(view)
            return view
        }
        set {
            guard newValue !== splitViewObject else { return }
            if isViewLoaded {
                NSException(name: .internalInconsistencyException,
                            reason: "NSSplitViewController: The -splitView can only be assigned before the view is loaded").raise()
            }
            if newValue.arrangedSubviews.isEmpty, !newValue.isVertical { newValue.isVertical = true }
            install(newValue)
        }
    }

    /// Makes the split view the controller's: it becomes the delegate and takes the panes.
    private func install(_ view: NSSplitView) {
        splitViewObject = view
        view.autoresizingMask = [.width, .height]
        if view.delegate == nil { view.delegate = self }
        for item in items { addPane(item) }
        applyHoldingPriorities()
    }

    /// Loads the nib if there is one; otherwise the split view is the view.
    @objc public override func loadView() {
        if nibName != nil { super.loadView() }
        if !isViewLoaded { view = splitView }
    }

    /// Lays the panes out: they keep their sizes, at least as thick as their items need.
    @objc public override func viewDidLoad() {
        super.viewDidLoad()
        splitView.adjustSubviews()
    }

    // MARK: Items

    /// The panes; setting them replaces the old ones.
    @objc var splitViewItems: [NSSplitViewItem] {
        get { items }
        set {
            for item in items { removeSplitViewItem(item) }
            for item in newValue { addSplitViewItem(item) }
        }
    }

    /// Puts a pane last.
    @objc(addSplitViewItem:) func addSplitViewItem(_ splitViewItem: NSSplitViewItem) {
        insertSplitViewItem(splitViewItem, at: items.count)
    }

    /// Puts a pane at the index: its controller becomes a child, and its view a pane of the split view.
    @objc(insertSplitViewItem:atIndex:) func insertSplitViewItem(_ splitViewItem: NSSplitViewItem, at index: Int) {
        guard !items.contains(where: { $0 === splitViewItem }) else { return }
        let position = clampedInsertionIndex(index, count: items.count)
        items.insert(splitViewItem, at: position)
        splitViewItem.splitViewController = self
        insertChild(splitViewItem.viewController, at: position)
        if splitViewObject != nil { addPane(splitViewItem) }
        applyHoldingPriorities()
    }

    /// Takes a pane out, with its controller and view.
    @objc(removeSplitViewItem:) func removeSplitViewItem(_ splitViewItem: NSSplitViewItem) {
        guard let index = items.firstIndex(where: { $0 === splitViewItem }) else { return }
        items.remove(at: index)
        splitViewItem.splitViewController = nil
        if let pane = splitViewItem.pane {
            if pane.superview === splitViewObject { splitViewObject?.removeArrangedSubview(pane) }
            pane.removeFromSuperview()
        }
        splitViewItem.viewController.removeFromParent()
        applyHoldingPriorities()
        splitViewObject?.adjustSubviews()
    }

    /// The pane showing the controller's view.
    @objc(splitViewItemForViewController:) func splitViewItem(for viewController: NSViewController) -> NSSplitViewItem? {
        items.first { $0.viewController === viewController }
    }

    /// Puts an item's pane in the split view, in the item's place, at least as thick as the item needs.
    @nonobjc final func addPane(_ item: NSSplitViewItem) {
        guard let splitView = splitViewObject else { return }
        let pane = item.preparePane(item.viewController.view, in: splitView)
        let index = items.firstIndex { $0 === item } ?? items.count
        let before = items[..<index].compactMap(\.pane).filter { $0.superview === splitView }.count
        pane.autoresizingMask = [.width, .height]
        pane.translatesAutoresizingMaskIntoConstraints = true
        var frame = pane.frame
        let minimum = max(item.minimumThickness, 0)
        if splitView.isVertical { frame.size.width = max(frame.width, minimum) } else { frame.size.height = max(frame.height, minimum) }
        if frame.size == .zero { frame.size = NSSize(width: 240, height: 240) }
        pane.frame = frame
        pane.isHidden = item.isCollapsed
        if pane.superview !== splitView || !splitView.arrangedSubviews.contains(where: { $0 === pane }) {
            splitView.insertArrangedSubview(pane, at: before)
        }
        item.accessories.pane?.layout()
        splitView.adjustSubviews()
    }

    /// Tells the split view each pane's holding priority.
    @nonobjc final func applyHoldingPriorities() {
        guard let splitView = splitViewObject else { return }
        for (index, item) in items.enumerated() { splitView.setHoldingPriority(item.holdingPriority, forSubviewAt: index) }
    }

    /// The least thickness of an overlapping sidebar.
    @objc var minimumThicknessForInlineSidebars: CGFloat {
        get { inlineSidebarMinimum }
        set { inlineSidebarMinimum = newValue }
    }

    /// Collapses the sidebar (the first sidebar pane, or else the first pane that can collapse), or expands it.
    @objc(toggleSidebar:) func toggleSidebar(_ sender: Any?) {
        guard let index = SplitItemDefaults.sidebarIndex(behaviors: items.map(\.behavior.rawValue), canCollapse: items.map(\.canCollapse)) else { return }
        items[index].isCollapsed.toggle()
    }

    /// Collapses the inspector (the last inspector pane), or expands it.
    @objc(toggleInspector:) func toggleInspector(_ sender: Any?) {
        guard let index = SplitItemDefaults.inspectorIndex(behaviors: items.map(\.behavior.rawValue)) else { return }
        items[index].isCollapsed.toggle()
    }

    // MARK: The split view's delegate

    /// A pane may collapse when its item may.
    @objc(splitView:canCollapseSubview:) func splitView(_ splitView: NSSplitView, canCollapseSubview subview: NSView) -> Bool {
        items.first { $0.pane === subview }?.canCollapse ?? false
    }

    /// No divider is hidden.
    @objc(splitView:shouldHideDividerAtIndex:) func splitView(_ splitView: NSSplitView, shouldHideDividerAt dividerIndex: Int) -> Bool { false }

    /// QUIRK: toggling the sidebar or the inspector is valid only when there is a pane to toggle;
    /// every other action is valid (observed on macOS 27.0.1); pinned by ViewControllerAdditionTests.
    @objc(validateUserInterfaceItem:) func validateUserInterfaceItem(_ item: any NSValidatedUserInterfaceItem) -> Bool {
        switch item.action {
        case #selector(toggleSidebar(_:))?:
            return SplitItemDefaults.sidebarIndex(behaviors: items.map(\.behavior.rawValue), canCollapse: items.map(\.canCollapse)) != nil
        case #selector(toggleInspector(_:))?:
            return SplitItemDefaults.inspectorIndex(behaviors: items.map(\.behavior.rawValue)) != nil
        default:
            return true
        }
    }

    @objc(splitView:shouldCollapseSubview:forDoubleClickOnDividerAtIndex:)
    func splitView(_ splitView: NSSplitView, shouldCollapseSubview subview: NSView, forDoubleClickOnDividerAt dividerIndex: Int) -> Bool { false }

    @objc(splitView:effectiveRect:forDrawnRect:ofDividerAtIndex:)
    func splitView(_ splitView: NSSplitView, effectiveRect proposedEffectiveRect: NSRect, forDrawnRect drawnRect: NSRect, ofDividerAt dividerIndex: Int) -> NSRect {
        proposedEffectiveRect
    }

    @objc(splitView:additionalEffectiveRectOfDividerAtIndex:)
    func splitView(_ splitView: NSSplitView, additionalEffectiveRectOfDividerAt dividerIndex: Int) -> NSRect { .zero }
}
#endif
