#if os(macOS)
import Foundation
import AppKitPrivate

/// Holds a split view item's sizing and collapsing values, so that the item's stored layout stays fixed.
private final class SplitItemValues {
    var defaults = SplitItemDefaults()
}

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
    /// The controller holding the item; not retained.
    @nonobjc weak var splitViewController: NSSplitViewController?

    /// Gives a new pane its behavior, that behavior's values, and its controller; the factories use it.
    @objc(_compatSetBehavior:viewController:) func _compatSetBehavior(_ behavior: NSSplitViewItem.Behavior, viewController: NSViewController) {
        itemBehavior = behavior
        itemViewController = viewController
        values.defaults = SplitItemDefaults.behavior(behavior.rawValue)
    }

    /// The kind of pane.
    @objc var behavior: NSSplitViewItem.Behavior { itemBehavior }
    /// The controller whose view fills the pane.
    @objc var viewController: NSViewController {
        get { itemViewController }
        set { itemViewController = newValue }
    }
    /// Whether the pane is collapsed; its view is hidden while it is.
    @objc(collapsed) var isCollapsed: Bool {
        @objc(isCollapsed) get { itemCollapsed }
        set {
            itemCollapsed = newValue
            itemViewController.viewIfLoaded?.isHidden = newValue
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
    /// The least thickness.
    @objc var minimumThickness: CGFloat {
        get { CGFloat(values.defaults.minimumThickness) }
        set { values.defaults.minimumThickness = Double(newValue) }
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
    /// How strongly the pane keeps its thickness.
    @objc var holdingPriority: NSLayoutConstraint.Priority {
        get { NSLayoutConstraint.Priority(values.defaults.holdingPriority) }
        set { values.defaults.holdingPriority = newValue.rawValue }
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
}

@objc @implementation
extension NSSplitViewController {
    private var items: [NSSplitViewItem] = []
    private var inlineSidebarMinimum: CGFloat = NSSplitViewControllerAutomaticDimension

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

    /// Puts a pane at the index: its controller becomes a child, and its view a subview once the view is loaded.
    @objc(insertSplitViewItem:atIndex:) func insertSplitViewItem(_ splitViewItem: NSSplitViewItem, at index: Int) {
        guard !items.contains(where: { $0 === splitViewItem }) else { return }
        let position = clampedInsertionIndex(index, count: items.count)
        items.insert(splitViewItem, at: position)
        splitViewItem.splitViewController = self
        insertChild(splitViewItem.viewController, at: position)
        if isViewLoaded { arrangePanes() }
    }

    /// Takes a pane out, with its controller and view.
    @objc(removeSplitViewItem:) func removeSplitViewItem(_ splitViewItem: NSSplitViewItem) {
        guard let index = items.firstIndex(where: { $0 === splitViewItem }) else { return }
        items.remove(at: index)
        splitViewItem.splitViewController = nil
        splitViewItem.viewController.viewIfLoaded?.removeFromSuperview()
        splitViewItem.viewController.removeFromParent()
    }

    /// The pane showing the controller's view.
    @objc(splitViewItemForViewController:) func splitViewItem(for viewController: NSViewController) -> NSSplitViewItem? {
        items.first { $0.viewController === viewController }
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

    /// Makes the panes' views the view's subviews, in order, the collapsed ones hidden.
    private func arrangePanes() {
        let container = view
        for item in items {
            let pane = item.viewController.view
            pane.isHidden = item.isCollapsed
            if pane.superview !== container { container.addSubview(pane) }
        }
    }

    /// Adds the panes' views once the view is loaded.
    @objc public override func viewDidLoad() {
        super.viewDidLoad()
        arrangePanes()
    }
}
#endif
