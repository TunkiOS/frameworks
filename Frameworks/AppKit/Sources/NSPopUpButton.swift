#if os(macOS)
import Foundation

// A pop-up button keeps everything in its cell. With no menus shown here, a
// click tells observers the menu is about to show and then chooses the
// chosen item again, which sends the action.

@objc @implementation
extension NSPopUpButton {
    /// Makes a pop-up button with a pop-up cell.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) { super.init(frame: frameRect) }

    /// Makes a pop-up button with an empty frame.
    @objc override init() { super.init() }

    /// Makes a pop-up button from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Makes a pop-up or pull-down button.
    @objc(initWithFrame:pullsDown:) convenience init(frame buttonFrame: NSRect, pullsDown flag: Bool) {
        self.init(frame: buttonFrame)
        popUpCell?.pullsDown = flag
    }

    /// A pop-up button with the menu, its first item chosen.
    @objc(popUpButtonWithMenu:target:action:) class func popUpButton(menu: NSMenu, target: Any?, action: Selector?) -> Self {
        let button = (self as NSObject.Type).init() as! Self
        button.menu = menu
        button.target = target as AnyObject?
        button.action = action
        return button
    }

    /// A pull-down button showing the title over the menu's commands.
    @objc(pullDownButtonWithTitle:menu:) class func pullDownButton(title: String, menu: NSMenu) -> Self {
        makePullDown(title: title, image: nil, menu: menu)
    }

    /// A pull-down button showing the image over the menu's commands.
    @objc(pullDownButtonWithImage:menu:) class func pullDownButton(image: NSImage, menu: NSMenu) -> Self {
        makePullDown(title: "", image: image, menu: menu)
    }

    /// A pull-down button showing the title and image over the menu's commands.
    @objc(pullDownButtonWithTitle:image:menu:) class func pullDownButton(title: String, image: NSImage, menu: NSMenu) -> Self {
        makePullDown(title: title, image: image, menu: menu)
    }

    /// A pull-down whose shown item is its own, so every item of the menu is a command.
    @nonobjc private static func makePullDown(title: String, image: NSImage?, menu: NSMenu) -> Self {
        let button = (self as NSObject.Type).init() as! Self
        button.pullsDown = true
        button.menu = menu
        let shown = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        shown.image = image
        button.popUpCell?.usesItemFromMenu = false
        button.popUpCell?.menuItem = shown
        return button
    }

    /// The cell, if it is a pop-up cell.
    @nonobjc private final var popUpCell: NSPopUpButtonCell? { cell as? NSPopUpButtonCell }

    // MARK: Settings

    /// The menu.
    @objc public override var menu: NSMenu? {
        get { popUpCell?.menu }
        set {
            popUpCell?.menu = newValue
            needsDisplay = true
        }
    }
    /// Whether the button pulls down.
    @objc var pullsDown: Bool {
        get { popUpCell?.pullsDown ?? false }
        set {
            popUpCell?.pullsDown = newValue
            needsDisplay = true
        }
    }
    /// Whether the menu enables its items itself.
    @objc var autoenablesItems: Bool {
        get { popUpCell?.autoenablesItems ?? true }
        set { popUpCell?.autoenablesItems = newValue }
    }
    /// The edge the menu prefers.
    @objc var preferredEdge: NSRectEdge {
        get { popUpCell?.preferredEdge ?? .minY }
        set { popUpCell?.preferredEdge = newValue }
    }
    /// Whether the button shows the chosen item.
    @objc var usesItemFromMenu: Bool {
        get { popUpCell?.usesItemFromMenu ?? true }
        set { popUpCell?.usesItemFromMenu = newValue }
    }
    /// Whether choosing changes the items' state.
    @objc var altersStateOfSelectedItem: Bool {
        get { popUpCell?.altersStateOfSelectedItem ?? true }
        set { popUpCell?.altersStateOfSelectedItem = newValue }
    }

    // MARK: Items

    /// Adds an item.
    @objc(addItemWithTitle:) func addItem(withTitle title: String) {
        popUpCell?.addItem(withTitle: title)
        needsDisplay = true
    }
    /// Adds items.
    @objc(addItemsWithTitles:) func addItems(withTitles itemTitles: [String]) {
        popUpCell?.addItems(withTitles: itemTitles)
        needsDisplay = true
    }
    /// Inserts an item.
    @objc(insertItemWithTitle:atIndex:) func insertItem(withTitle title: String, at index: Int) {
        popUpCell?.insertItem(withTitle: title, at: index)
        needsDisplay = true
    }
    /// Removes the item with the title.
    @objc(removeItemWithTitle:) func removeItem(withTitle title: String) {
        popUpCell?.removeItem(withTitle: title)
        needsDisplay = true
    }
    /// Removes the item at the index.
    @objc(removeItemAtIndex:) func removeItem(at index: Int) {
        popUpCell?.removeItem(at: index)
        needsDisplay = true
    }
    /// Removes every item.
    @objc func removeAllItems() {
        popUpCell?.removeAllItems()
        needsDisplay = true
    }

    /// The items.
    @objc var itemArray: [NSMenuItem] { popUpCell?.itemArray ?? [] }
    /// The number of items.
    @objc var numberOfItems: Int { popUpCell?.numberOfItems ?? 0 }
    /// The index of the item.
    @objc(indexOfItem:) func index(of item: NSMenuItem) -> Int { popUpCell?.index(of: item) ?? -1 }
    /// The index of the first item with the title.
    @objc(indexOfItemWithTitle:) func indexOfItem(withTitle title: String) -> Int { popUpCell?.indexOfItem(withTitle: title) ?? -1 }
    /// The index of the first item with the tag.
    @objc(indexOfItemWithTag:) func indexOfItem(withTag tag: Int) -> Int { popUpCell?.indexOfItem(withTag: tag) ?? -1 }
    /// The index of the first item standing for the object.
    @objc(indexOfItemWithRepresentedObject:) func indexOfItem(withRepresentedObject obj: Any?) -> Int {
        popUpCell?.indexOfItem(withRepresentedObject: obj) ?? -1
    }
    /// The index of the first item with the target and action.
    @objc(indexOfItemWithTarget:andAction:) func indexOfItem(withTarget target: Any?, andAction actionSelector: Selector?) -> Int {
        popUpCell?.indexOfItem(withTarget: target, andAction: actionSelector) ?? -1
    }
    /// The item at the index.
    @objc(itemAtIndex:) func item(at index: Int) -> NSMenuItem? { popUpCell?.item(at: index) }
    /// The first item with the title.
    @objc(itemWithTitle:) func item(withTitle title: String) -> NSMenuItem? { popUpCell?.item(withTitle: title) }
    /// The last item.
    @objc var lastItem: NSMenuItem? { popUpCell?.lastItem }
    /// The title of the item at the index.
    @objc(itemTitleAtIndex:) func itemTitle(at index: Int) -> String { popUpCell?.itemTitle(at: index) ?? "" }
    /// The titles.
    @objc var itemTitles: [String] { popUpCell?.itemTitles ?? [] }

    // MARK: Choice

    /// Chooses the item.
    @objc(selectItem:) func select(_ item: NSMenuItem?) {
        popUpCell?.select(item)
        needsDisplay = true
    }
    /// Chooses the item at the index.
    @objc(selectItemAtIndex:) func selectItem(at index: Int) {
        popUpCell?.selectItem(at: index)
        needsDisplay = true
    }
    /// Chooses the item with the title.
    @objc(selectItemWithTitle:) func selectItem(withTitle title: String) {
        popUpCell?.selectItem(withTitle: title)
        needsDisplay = true
    }
    /// Chooses the item with the tag.
    @objc(selectItemWithTag:) func selectItem(withTag tag: Int) -> Bool {
        defer { needsDisplay = true }
        return popUpCell?.selectItem(withTag: tag) ?? false
    }
    /// The chosen item.
    @objc var selectedItem: NSMenuItem? { popUpCell?.selectedItem }
    /// The chosen index.
    @objc var indexOfSelectedItem: Int { popUpCell?.indexOfSelectedItem ?? -1 }
    /// The chosen item's title.
    @objc var titleOfSelectedItem: String? { popUpCell?.titleOfSelectedItem }
    /// The chosen item's tag, or -1.
    @objc public override func selectedTag() -> Int { popUpCell?.selectedItem?.tag ?? -1 }
    /// Shows the chosen item again.
    @objc func synchronizeTitleAndSelectedItem() {
        popUpCell?.synchronizeTitleAndSelectedItem()
        needsDisplay = true
    }

    /// The shown title. Setting it renames a pull-down's first item, or chooses a pop-up's item of that title, added if there is none.
    @objc public override var title: String {
        get { (popUpCell as NSButtonCell?)?.title ?? "" }
        set {
            (popUpCell as NSButtonCell?)?.title = newValue
            needsDisplay = true
        }
    }

    /// Tells observers the menu is about to show, then chooses the chosen item again, as there is no menu to choose another from.
    @objc(performClick:) public override func performClick(_ sender: Any?) {
        guard isEnabled, let popUpCell else { return }
        popUpCell.attachPopUp(withFrame: bounds, in: self)
        NotificationCenter.default.post(name: Notification.Name("NSPopUpButtonWillPopUpNotification"), object: self)
        if let item = popUpCell.selectedItem { popUpCell.choose(item) }
    }
}
#endif
