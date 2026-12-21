#if os(macOS)
import Foundation
import AppKitPrivate

/// The transition a tab view controller starts with.
/// QUIRK: a new tab view controller reports transition options of 0x1000, allowing user interaction while a transition runs. Observed
/// with NSTabViewController().transitionOptions on macOS 27.0.1; pinned by ControllerTests.
private let defaultTransitionOptions = NSViewController.TransitionOptions(rawValue: 0x1000)

@objc @implementation
extension NSTabViewController {
    private var items: [NSTabViewItem] = []
    private var selectedIndex = -1
    private var style: NSTabViewController.TabStyle = .segmentedControlOnTop
    private var transitions = defaultTransitionOptions
    private var propagatesTitle = true

    /// How the tabs are shown.
    @objc var tabStyle: NSTabViewController.TabStyle {
        get { style }
        set { style = newValue }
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

    /// The items; setting them replaces the old ones.
    @objc var tabViewItems: [NSTabViewItem] {
        get { items }
        set {
            for item in items { removeTabViewItem(item) }
            for item in newValue { addTabViewItem(item) }
        }
    }

    /// Puts an item last.
    @objc(addTabViewItem:) func addTabViewItem(_ tabViewItem: NSTabViewItem) { insertTabViewItem(tabViewItem, at: items.count) }

    /// Puts an item at the index; its controller becomes a child, and the first item is selected.
    @objc(insertTabViewItem:atIndex:) func insertTabViewItem(_ tabViewItem: NSTabViewItem, at index: Int) {
        guard !items.contains(where: { $0 === tabViewItem }) else { return }
        let position = clampedInsertionIndex(index, count: items.count)
        items.insert(tabViewItem, at: position)
        if let child = tabViewItem.viewController { insertChild(child, at: position) }
        if selectedIndex < 0 {
            selectedTabViewItemIndex = 0
        } else if position <= selectedIndex {
            selectedIndex += 1
        }
    }

    /// Takes an item out, and its controller from the children; the selection stays on the item it was on, or the one before.
    @objc(removeTabViewItem:) func removeTabViewItem(_ tabViewItem: NSTabViewItem) {
        guard let index = items.firstIndex(where: { $0 === tabViewItem }) else { return }
        let wasSelected = index == selectedIndex
        items.remove(at: index)
        tabViewItem.viewController?.viewIfLoaded?.removeFromSuperview()
        tabViewItem.viewController?.removeFromParent()
        if items.isEmpty {
            selectedIndex = -1
        } else if index < selectedIndex {
            selectedIndex -= 1
        } else if wasSelected {
            selectedIndex = -1
            selectedTabViewItemIndex = min(index, items.count - 1)
        }
    }

    /// The item for the controller.
    @objc(tabViewItemForViewController:) func tabViewItem(for viewController: NSViewController) -> NSTabViewItem? {
        items.first { $0.viewController === viewController }
    }

    /// The selected item's index, or -1.
    @objc var selectedTabViewItemIndex: Int {
        get { selectedIndex }
        set {
            guard items.indices.contains(newValue), newValue != selectedIndex else { return }
            selectedIndex = newValue
            showSelected()
        }
    }

    /// Shows the selected child's view alone, filling the view, and takes its title when allowed.
    private func showSelected() {
        guard items.indices.contains(selectedIndex), let child = items[selectedIndex].viewController else { return }
        if propagatesTitle, let title = child.title { self.title = title }
        guard let container = viewIfLoaded else { return }
        for item in items where item !== items[selectedIndex] { item.viewController?.viewIfLoaded?.removeFromSuperview() }
        let page = child.view
        page.frame = container.bounds
        page.autoresizingMask = [.width, .height]
        if page.superview !== container { container.addSubview(page) }
    }

    /// Shows the selected child once the view is loaded.
    @objc public override func viewDidLoad() {
        super.viewDidLoad()
        showSelected()
    }
}
#endif
