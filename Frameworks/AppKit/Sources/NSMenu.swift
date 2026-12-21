#if os(macOS)
import Foundation

private func menuNotification(_ name: String) -> Notification.Name { Notification.Name("NSMenu" + name + "Notification") }

/// The modifier keys that a key equivalent has to match exactly; the others (shift, caps lock, numeric pad, function, help) do not count.
/// QUIRK: shift is not compared in the match, in either direction: an item "s" with the command key matches a key press of s with command and shift, and an item "s" with command and shift matches s with command alone. Observed by calling performKeyEquivalent: on a menu with events of each combination on macOS 27.0.1; pinned by MenuTests.
private let matchedModifiers: NSEvent.ModifierFlags = [.control, .option, .command]

@objc @implementation
extension NSMenu {
    private var menuTitle = ""
    private var menuItems: [NSMenuItem] = []
    private var menuAutoenables = true
    private var menuShowsStateColumn = true
    private var menuMinimumWidth: CGFloat = 0

    /// The menu whose item opens this one. Held without a retain.
    @objc unowned(unsafe) var supermenu: NSMenu?
    /// The delegate; not retained.
    @objc weak var delegate: (any NSMenuDelegate)?

    /// Makes a menu with an empty title.
    @objc override init() { super.init() }

    /// Makes a menu with the title.
    @objc(initWithTitle:) init(title: String) {
        super.init()
        menuTitle = title
    }

    /// The title.
    @objc var title: String {
        get { menuTitle }
        set { menuTitle = newValue }
    }

    // MARK: Items

    /// Puts the item last.
    @objc(addItem:) func addItem(_ newItem: NSMenuItem) { insertItem(newItem, at: menuItems.count) }

    /// Puts the item in; an item that is in a menu already is not moved.
    /// QUIRK: a Mac raises an exception for an item already in a menu, and for an index out of range; here the first is ignored and the index is clamped.
    @objc(insertItem:atIndex:) func insertItem(_ newItem: NSMenuItem, at index: Int) {
        guard newItem.menu == nil else { return }
        let position = min(max(index, 0), menuItems.count)
        menuItems.insert(newItem, at: position)
        newItem.menu = self
        newItem.submenu?.supermenu = self
        post("DidAddItem", index: position)
    }

    /// Makes an item and puts it last.
    @objc(addItemWithTitle:action:keyEquivalent:)
    func addItem(withTitle string: String, action selector: Selector?, keyEquivalent charCode: String) -> NSMenuItem {
        insertItem(withTitle: string, action: selector, keyEquivalent: charCode, at: menuItems.count)
    }

    /// Makes an item and puts it at the index.
    @objc(insertItemWithTitle:action:keyEquivalent:atIndex:)
    func insertItem(withTitle string: String, action selector: Selector?, keyEquivalent charCode: String, at index: Int) -> NSMenuItem {
        let item = NSMenuItem(title: string, action: selector, keyEquivalent: charCode)
        insertItem(item, at: index)
        return item
    }

    /// Takes the item out.
    @objc(removeItem:) func removeItem(_ item: NSMenuItem) {
        guard let index = menuItems.firstIndex(where: { $0 === item }) else { return }
        menuItems.remove(at: index)
        item.menu = nil
        item.submenu?.supermenu = nil
        post("DidRemoveItem", index: index)
    }

    /// Takes out the item at the index, if there is one.
    @objc(removeItemAtIndex:) func removeItem(at index: Int) {
        guard menuItems.indices.contains(index) else { return }
        removeItem(menuItems[index])
    }

    /// Takes out every item.
    @objc func removeAllItems() {
        for item in menuItems.reversed() { removeItem(item) }
    }

    /// Makes the menu the item's submenu.
    @objc(setSubmenu:forItem:) func setSubmenu(_ menu: NSMenu?, for item: NSMenuItem) { item.submenu = menu }

    /// The items; setting them replaces the old ones.
    @objc(itemArray) var items: [NSMenuItem] {
        get { menuItems }
        set {
            removeAllItems()
            for item in newValue { addItem(item) }
        }
    }

    /// How many items there are.
    @objc var numberOfItems: Int { menuItems.count }

    /// The item at the index.
    @objc(itemAtIndex:) func item(at index: Int) -> NSMenuItem? { menuItems.indices.contains(index) ? menuItems[index] : nil }
    /// The first item with the title.
    @objc(itemWithTitle:) func item(withTitle title: String) -> NSMenuItem? { menuItems.first { $0.title == title } }
    /// The first item with the tag.
    @objc(itemWithTag:) func item(withTag tag: Int) -> NSMenuItem? { menuItems.first { $0.tag == tag } }
    /// The index of the item.
    @objc(indexOfItem:) func index(of item: NSMenuItem) -> Int { menuItems.firstIndex { $0 === item } ?? -1 }
    /// The index of the first item with the title.
    @objc(indexOfItemWithTitle:) func indexOfItem(withTitle title: String) -> Int { menuItems.firstIndex { $0.title == title } ?? -1 }
    /// The index of the first item with the tag.
    @objc(indexOfItemWithTag:) func indexOfItem(withTag tag: Int) -> Int { menuItems.firstIndex { $0.tag == tag } ?? -1 }
    /// The index of the first item whose represented object is equal to the object.
    @objc(indexOfItemWithRepresentedObject:) func indexOfItem(withRepresentedObject object: Any?) -> Int {
        guard let wanted = object as AnyObject? else { return -1 }
        return menuItems.firstIndex { ($0.representedObject as AnyObject?)?.isEqual(wanted) ?? false } ?? -1
    }
    /// The index of the item that opens the submenu.
    @objc(indexOfItemWithSubmenu:) func indexOfItem(withSubmenu submenu: NSMenu?) -> Int {
        guard let submenu else { return -1 }
        return menuItems.firstIndex { $0.submenu === submenu } ?? -1
    }
    /// The index of the first item with the target and, if one is given, the action.
    @objc(indexOfItemWithTarget:andAction:) func indexOfItem(withTarget target: Any?, andAction actionSelector: Selector?) -> Int {
        menuItems.firstIndex { $0.target === (target as AnyObject?) && (actionSelector == nil || $0.action == actionSelector) } ?? -1
    }

    /// Whether the menu enables its items itself.
    @objc var autoenablesItems: Bool {
        get { menuAutoenables }
        set { menuAutoenables = newValue }
    }
    /// Whether space is left for check marks.
    @objc var showsStateColumn: Bool {
        get { menuShowsStateColumn }
        set { menuShowsStateColumn = newValue }
    }
    /// The least width.
    @objc var minimumWidth: CGFloat {
        get { menuMinimumWidth }
        set { menuMinimumWidth = max(0, newValue) }
    }

    // MARK: Validation and choosing

    /// Enables each item by asking its target, in this menu and then in the submenus.
    @objc func update() {
        if menuAutoenables {
            for item in menuItems where !item.isSeparatorItem && !item.isSectionHeader { validate(item) }
        }
        for item in menuItems { item.submenu?.update() }
    }

    private func validate(_ item: NSMenuItem) {
        guard let action = item.action else {
            item.isEnabled = item.hasSubmenu
            return
        }
        let found: AnyObject? = item.target ?? NSApplication.shared.target(forAction: action, to: nil, from: item) as AnyObject?
        guard let target = found as? NSObject, target.responds(to: action) else {
            item.isEnabled = false
            return
        }
        for validator in [Selector(("validateMenuItem:")), Selector(("validateUserInterfaceItem:"))] where target.responds(to: validator) {
            item.isEnabled = ask(target, validator, item)
            return
        }
        item.isEnabled = true
    }

    /// Sends a validation message and reads its answer as a BOOL.
    private func ask(_ target: NSObject, _ selector: Selector, _ item: NSMenuItem) -> Bool {
        typealias Function = @convention(c) (NSObject, Selector, NSMenuItem) -> ObjCBool
        let function = unsafeBitCast(target.method(for: selector), to: Function.self)
        return function(target, selector, item).boolValue
    }

    /// Finds the item for a key-down event and chooses it. The delegate gets the first say; otherwise the items are brought up to date and searched, submenus included.
    /// QUIRK: a hidden item, or one under a hidden item, is still found by its key equivalent, whether or not allowsKeyEquivalentWhenHidden is set; and a disabled item that is found makes the answer yes without sending anything. Observed on macOS 27.0.1 by calling performKeyEquivalent: on a menu with such items; pinned by MenuTests.
    @objc(performKeyEquivalent:) func performKeyEquivalent(with event: NSEvent) -> Bool {
        guard event.type == .keyDown else { return false }
        if let delegate {
            let hasKeyEquivalent = Selector(("menuHasKeyEquivalent:forEvent:target:action:"))
            if (delegate as AnyObject).responds(to: hasKeyEquivalent) {
                var target: AnyObject?
                var action: Selector?
                if delegate.menuHasKeyEquivalent?(self, for: event, target: &target, action: &action) == true {
                    if let action { _ = NSApplication.shared.sendAction(action, to: target, from: nil) }
                    return true
                }
            } else {
                delegate.menuNeedsUpdate?(self)
            }
        }
        update()
        guard let item = findItem(for: event) else { return false }
        choose(item)
        return true
    }

    private func findItem(for event: NSEvent) -> NSMenuItem? {
        let key = event.charactersIgnoringModifiers ?? ""
        guard !key.isEmpty else { return nil }
        let modifiers = event.modifierFlags.intersection(matchedModifiers)
        for item in menuItems {
            if item.keyEquivalent == key, item.keyEquivalentModifierMask.intersection(matchedModifiers) == modifiers { return item }
            if let found = item.submenu?.findItem(for: event) { return found }
        }
        return nil
    }

    /// Sends the item's action, between the will-send and did-send notifications, if the item is enabled and has an action.
    private func choose(_ item: NSMenuItem) {
        guard item.isEnabled, let action = item.action else { return }
        let info: [AnyHashable: Any] = ["MenuItem": item]
        NotificationCenter.default.post(name: menuNotification("WillSendAction"), object: self, userInfo: info)
        _ = NSApplication.shared.sendAction(action, to: item.target, from: item)
        NotificationCenter.default.post(name: menuNotification("DidSendAction"), object: self, userInfo: info)
    }

    /// Chooses the item at the index.
    @objc(performActionForItemAtIndex:) func performActionForItem(at index: Int) {
        guard menuItems.indices.contains(index) else { return }
        choose(menuItems[index])
    }

    /// Tells observers that the item changed.
    @objc(itemChanged:) func itemChanged(_ item: NSMenuItem) {
        guard let index = menuItems.firstIndex(where: { $0 === item }) else { return }
        post("DidChangeItem", index: index)
    }

    private func post(_ name: String, index: Int) {
        NotificationCenter.default.post(name: menuNotification(name), object: self, userInfo: ["NSMenuItemIndex": index])
    }

    /// A menu with the same settings and copies of the items.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = NSMenu(title: menuTitle)
        copy.menuAutoenables = menuAutoenables
        copy.menuShowsStateColumn = menuShowsStateColumn
        copy.menuMinimumWidth = menuMinimumWidth
        copy.delegate = delegate
        for item in menuItems {
            if let itemCopy = item.copy() as? NSMenuItem { copy.addItem(itemCopy) }
        }
        return copy
    }

    /// Makes a menu from an archive: "NSTitle" and "NSMenuItems". A menu named
    /// "_NSMainMenu" becomes the application's main menu.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init()
        menuTitle = coder.decodeObject(forKey: "NSTitle") as? String ?? ""
        for case let item as NSMenuItem in coder.decodeObject(forKey: "NSMenuItems") as? [Any] ?? [] where item.menu == nil { addItem(item) }
        if coder.decodeObject(forKey: "NSName") as? String == "_NSMainMenu" { NSApplication.shared.mainMenu = self }
    }
}
#endif
