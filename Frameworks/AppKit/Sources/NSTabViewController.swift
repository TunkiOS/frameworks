#if os(macOS)
import Foundation
import AppKitPrivate

/// The transition a tab view controller starts with.
/// QUIRK: a new tab view controller reports transition options of 0x1000, allowing user interaction while a transition runs. Observed
/// with NSTabViewController().transitionOptions on macOS 27.0.1; pinned by ControllerTests.
private let defaultTransitionOptions = NSViewController.TransitionOptions(rawValue: 0x1000)

// The controller's items are the pages of a tab view, which is its view and
// whose delegate it is: choosing a tab selects that child. The selected
// child's title becomes the controller's, and a window showing the
// controller takes the selected page's size. Every style but "unspecified"
// shows the tabs across the top.

@objc @implementation
extension NSTabViewController {
    private var tabViewObject: NSTabView?
    private var style: NSTabViewController.TabStyle = .segmentedControlOnTop
    private var transitions = defaultTransitionOptions
    private var propagatesTitle = true
    /// While an item is added, its selection does not resize the window.
    private var settingUp = false

    /// The tab view, made the first time it is asked for.
    @objc var tabView: NSTabView {
        get {
            if let tabViewObject { return tabViewObject }
            let view = NSTabView(frame: .zero)
            install(view)
            return view
        }
        set {
            guard newValue !== tabViewObject else { return }
            let items = tabViewObject?.tabViewItems ?? []
            install(newValue)
            for item in items where !newValue.tabViewItems.contains(where: { $0 === item }) { newValue.addTabViewItem(item) }
            if isViewLoaded { view = newValue }
        }
    }

    /// Makes the tab view the controller's, its tabs shown as the style says.
    private func install(_ view: NSTabView) {
        tabViewObject = view
        view.tabViewType = style == .unspecified ? .noTabsNoBorder : .topTabsBezelBorder
        if view.delegate == nil { view.delegate = self }
    }

    /// Loads the nib if there is one; otherwise the tab view, sized to the selected page, is the view.
    @objc public override func loadView() {
        if nibName != nil { super.loadView() }
        if !isViewLoaded {
            tabView.setFrameSize(fittedSize())
            view = tabView
        }
    }

    /// How the tabs are shown.
    @objc var tabStyle: NSTabViewController.TabStyle {
        get { style }
        set {
            style = newValue
            tabView.tabViewType = newValue == .unspecified ? .noTabsNoBorder : .topTabsBezelBorder
            if isViewLoaded { resizeToSelected() }
        }
    }
    /// How changing the selection is animated.
    @objc var transitionOptions: NSViewController.TransitionOptions {
        get { transitions }
        set { transitions = newValue }
    }
    /// Whether the selected child's title becomes the controller's.
    @objc var canPropagateSelectedChildViewControllerTitle: Bool {
        get { propagatesTitle }
        set { propagatesTitle = newValue }
    }

    // MARK: Items

    /// The items; setting them replaces the old ones.
    @objc var tabViewItems: [NSTabViewItem] {
        get { tabView.tabViewItems }
        set {
            for item in tabView.tabViewItems { removeTabViewItem(item) }
            for item in newValue { addTabViewItem(item) }
        }
    }

    /// Puts an item last.
    @objc(addTabViewItem:) func addTabViewItem(_ tabViewItem: NSTabViewItem) { insertTabViewItem(tabViewItem, at: tabView.numberOfTabViewItems) }

    /// Puts an item at the index; its controller becomes a child, and the first item is selected.
    @objc(insertTabViewItem:atIndex:) func insertTabViewItem(_ tabViewItem: NSTabViewItem, at index: Int) {
        guard !tabView.tabViewItems.contains(where: { $0 === tabViewItem }) else { return }
        let position = clampedInsertionIndex(index, count: tabView.numberOfTabViewItems)
        if let child = tabViewItem.viewController { insertChild(child, at: position) }
        settingUp = true
        tabView.insertTabViewItem(tabViewItem, at: position)
        settingUp = false
    }

    /// Takes an item out, and its controller from the children; the tab view selects the item at its place, or the one before.
    @objc(removeTabViewItem:) func removeTabViewItem(_ tabViewItem: NSTabViewItem) {
        guard tabView.tabViewItems.contains(where: { $0 === tabViewItem }) else { return }
        tabView.removeTabViewItem(tabViewItem)
        tabViewItem.viewController?.removeFromParent()
    }

    /// The item for the controller.
    @objc(tabViewItemForViewController:) func tabViewItem(for viewController: NSViewController) -> NSTabViewItem? {
        tabView.tabViewItems.first { $0.viewController === viewController }
    }

    /// The selected item's index, or -1.
    @objc var selectedTabViewItemIndex: Int {
        get {
            guard let selected = tabView.selectedTabViewItem else { return -1 }
            return tabView.indexOfTabViewItem(selected)
        }
        set { tabView.selectTabViewItem(at: newValue) }
    }

    /// Called once the view, the tab view, is loaded.
    @objc public override func viewDidLoad() {
        super.viewDidLoad()
    }

    // MARK: The tab view's delegate

    /// Any item may be selected.
    @objc(tabView:shouldSelectTabViewItem:) func tabView(_ tabView: NSTabView, shouldSelect tabViewItem: NSTabViewItem?) -> Bool { true }

    /// Nothing is done before a selection.
    @objc(tabView:willSelectTabViewItem:) func tabView(_ tabView: NSTabView, willSelect tabViewItem: NSTabViewItem?) {}

    /// The selected child's title becomes the controller's, and a window showing the controller takes the page's size.
    @objc(tabView:didSelectTabViewItem:) func tabView(_ tabView: NSTabView, didSelect tabViewItem: NSTabViewItem?) {
        if propagatesTitle, let title = tabViewItem?.viewController?.title { self.title = title }
        if !settingUp { resizeToSelected() }
    }

    // MARK: Size

    /// The selected page's size with the tabs around it: its controller's preferred size, else its frame.
    private func fittedSize() -> NSSize {
        guard let item = tabView.selectedTabViewItem, let page = item.view else { return NSSize(width: 480, height: 270) }
        let preferred = item.viewController?.preferredContentSize ?? .zero
        var size = preferred != .zero ? preferred : page.frame.size
        if size.width <= 0 || size.height <= 0 { size = NSSize(width: 480, height: 270) }
        // The tabs and border take what lies around the content rectangle.
        let insets = tabView.tabLayout.insets
        size.width += CGFloat(insets.left + insets.right)
        size.height += CGFloat(insets.top + insets.bottom)
        return NSSize(width: max(size.width, 200), height: max(size.height, 100))
    }

    /// The window showing the controller takes the fitted size, keeping its top left; otherwise the tab view does.
    private func resizeToSelected() {
        guard isViewLoaded else { return }
        let size = fittedSize()
        if let window = tabView.window, window.contentViewController === self {
            let frame = window.frame
            window.setContentSize(size)
            window.setFrameTopLeftPoint(NSPoint(x: frame.minX, y: frame.maxY))
        } else {
            tabView.setFrameSize(size)
        }
    }

    // MARK: The toolbar's delegate

    /// The tabs' identifiers, for a toolbar showing them: that of a controller with the toolbar
    /// style, which is its window's or has the controller as its delegate.
    /// QUIRK: another toolbar gets none, and a tab item without a string identifier is named by its
    /// address (observed on macOS 27.0.1); pinned by ViewControllerAdditionTests.
    private func tabIdentifiers(for toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
        guard style == .toolbar, isViewLoaded,
              toolbar === viewIfLoaded?.window?.toolbar || toolbar.delegate === self else { return [] }
        return tabViewItems.map(toolbarIdentifier(of:))
    }

    private func toolbarIdentifier(of item: NSTabViewItem) -> NSToolbarItem.Identifier {
        if let name = item.identifier as? String { return NSToolbarItem.Identifier(name) }
        return NSToolbarItem.Identifier(String(format: "%p", unsafeBitCast(item, to: Int.self)))
    }

    /// An item labelled as the tab, that selects it.
    @objc(toolbar:itemForItemIdentifier:willBeInsertedIntoToolbar:)
    func toolbar(_ toolbar: NSToolbar, itemForItemIdentifier itemIdentifier: NSToolbarItem.Identifier, willBeInsertedIntoToolbar flag: Bool) -> NSToolbarItem? {
        guard tabIdentifiers(for: toolbar).contains(itemIdentifier),
              let index = tabViewItems.firstIndex(where: { toolbarIdentifier(of: $0) == itemIdentifier }) else { return nil }
        let tab = tabViewItems[index]
        let item = NSToolbarItem(itemIdentifier: itemIdentifier)
        item.label = tab.label
        item.paletteLabel = tab.label
        item.image = tab.image
        item.target = ToolbarTabSelector.shared
        item.action = #selector(ToolbarTabSelector.select(_:))
        ToolbarTabSelector.shared.controllers.setObject(self, forKey: item)
        return item
    }

    @objc(toolbarDefaultItemIdentifiers:) func toolbarDefaultItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
        tabIdentifiers(for: toolbar)
    }

    @objc(toolbarAllowedItemIdentifiers:) func toolbarAllowedItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
        tabIdentifiers(for: toolbar)
    }

    @objc(toolbarSelectableItemIdentifiers:) func toolbarSelectableItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
        tabIdentifiers(for: toolbar)
    }

    /// Selects the tab whose toolbar item was chosen.
    @nonobjc final func selectTab(for item: NSToolbarItem) {
        if let index = tabViewItems.firstIndex(where: { toolbarIdentifier(of: $0) == item.itemIdentifier }) { selectedTabViewItemIndex = index }
    }
}

/// The target of the toolbar items of tab view controllers: it selects the item's tab in its controller.
private final class ToolbarTabSelector: NSObject {
    nonisolated(unsafe) static let shared = ToolbarTabSelector()
    /// Each item's controller, held weakly both ways.
    let controllers = NSMapTable<NSToolbarItem, NSTabViewController>.weakToWeakObjects()

    @objc func select(_ sender: Any?) {
        guard let item = sender as? NSToolbarItem, let controller = controllers.object(forKey: item) else { return }
        controller.selectTab(for: item)
    }
}
#endif
