#if os(macOS)
import Foundation
import AppKitPrivate

private func menuNotification(_ name: String) -> Notification.Name { Notification.Name("NSMenu" + name + "Notification") }

/// What the menus share: whether the menu bar shows, and the menu being tracked.
private enum MenuState {
    nonisolated(unsafe) static var menuBarVisible = true
    nonisolated(unsafe) static var tracking: MenuTrackingSession?
}

/// The height of the menu bar.
/// QUIRK: the main menu reports a menu bar 30 points high and every other menu 0. Observed with NSMenu.menuBarHeight on macOS 27.0.1; pinned by MenuTests.
private let menuBarHeightValue: CGFloat = 30

@objc @implementation
extension NSMenu {
    /// Menus are not made in a zone of their own.
    @objc class func menuZone() -> NSZone! { nil }

    private var menuTitle = ""
    private var menuItems: [NSMenuItem] = []
    private var menuAutoenables = true
    private var menuShowsStateColumn = true
    private var menuMinimumWidth: CGFloat = 0
    private var menuFont: NSFont?
    private var menuChangedMessages = true
    private var menuAllowsPlugIns = true
    private var menuLayoutDirection: NSUserInterfaceLayoutDirection = .leftToRight
    /// The name a nib gives the menus the application keeps track of ("_NSMainMenu").
    private var menuName: String?
    private var menuInsertsWritingTools = true
    private var menuPresentation = NSMenu.PresentationStyle.regular
    private var menuSelectionMode = NSMenu.SelectionMode.automatic
    private var menuSelectionHandler: ((NSMenu) -> Void)?
    private var menuUpdatingDepth = 0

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

    /// Makes a menu from an archive; a menu a nib names as the main, services, help or windows menu becomes the application's.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init()
        menuTitle = coder.decodeObject(of: NSString.self, forKey: "NSTitle") as String? ?? ""
        let items = coder.decodeObject(of: [NSArray.self, NSMenuItem.self], forKey: "NSMenuItems") as? [NSMenuItem] ?? []
        for item in items where item.menu == nil {
            menuItems.append(item)
            item.menu = self
            item.submenu?.supermenu = self
        }
        menuName = coder.decodeObject(of: NSString.self, forKey: "NSName") as String?
        switch menuName {
        case "_NSMainMenu": NSApplication.shared.mainMenu = self
        case "_NSServicesMenu": NSApplication.shared.servicesMenu = self
        case "_NSHelpMenu": NSApplication.shared.helpMenu = self
        case "_NSWindowsMenu": NSApplication.shared.windowsMenu = self
        default: break
        }
    }

    /// Writes the title, items and name.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(menuTitle as NSString, forKey: "NSTitle")
        coder.encode(menuItems as NSArray, forKey: "NSMenuItems")
        if let menuName { coder.encode(menuName as NSString, forKey: "NSName") }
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

    /// An item enables as its target validates it: an item that opens a submenu is enabled whatever its action, one
    /// with no action is not, and one with an action is enabled when its target (or what the action would reach
    /// without one) implements the action and, asked with -validateMenuItem: or -validateUserInterfaceItem:, agrees.
    private func validate(_ item: NSMenuItem) {
        if item.hasSubmenu {
            item.isEnabled = true
            return
        }
        guard let action = item.action else {
            item.isEnabled = false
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
        guard event.type == .keyDown, MenuState.tracking == nil else { return false }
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

    /// The first item, searching submenus where they are, whose key equivalent the event is.
    private func findItem(for event: NSEvent) -> NSMenuItem? {
        let key = event.charactersIgnoringModifiers ?? ""
        let modifiers = UInt(event.modifierFlags.rawValue)
        for item in menuItems where !item.isSeparatorItem {
            if KeyEquivalentMatch.matches(itemKey: item.keyEquivalent, itemModifiers: UInt(item.keyEquivalentModifierMask.rawValue),
                                          eventKey: key, eventModifiers: modifiers) { return item }
            if let found = item.submenu?.findItem(for: event) { return found }
        }
        return nil
    }

    /// Sends the item's action, between the will-send and did-send notifications, if the item is enabled and has an action.
    fileprivate func choose(_ item: NSMenuItem) {
        guard item.isEnabled, let action = item.action else { return }
        let info: [AnyHashable: Any] = ["MenuItem": item]
        NotificationCenter.default.post(name: menuNotification("WillSendAction"), object: self, userInfo: info)
        _ = NSApplication.shared.sendAction(action, to: item.target, from: item)
        NotificationCenter.default.post(name: menuNotification("DidSendAction"), object: self, userInfo: info)
    }

    /// Chooses the item at the index. In a menu that selects one item or any items, choosing it changes the items' states first, and the selection handler runs.
    /// QUIRK: a palette menu's items have no action, yet choosing one switches it and runs the handler; observed on macOS 27.0.1 through NSMenu.performActionForItem(at:), pinned by ListControlTests.
    @objc(performActionForItemAtIndex:) func performActionForItem(at index: Int) {
        guard menuItems.indices.contains(index) else { return }
        let item = menuItems[index]
        switch menuSelectionMode {
        case .selectOne:
            for other in menuItems where other !== item && other.state != .off { other.state = .off }
            item.state = .on
        case .selectAny:
            item.state = item.state == .on ? .off : .on
        default:
            break
        }
        if menuSelectionMode != .automatic, let handler = menuSelectionHandler { handler(self) }
        choose(item)
    }

    /// Tells observers that the item changed.
    @objc(itemChanged:) func itemChanged(_ item: NSMenuItem) {
        guard let index = menuItems.firstIndex(where: { $0 === item }) else { return }
        post("DidChangeItem", index: index)
    }

    /// Whether changes tell observers.
    @objc var menuChangedMessagesEnabled: Bool {
        get { menuChangedMessages }
        set { menuChangedMessages = newValue }
    }

    private func post(_ name: String, index: Int) {
        guard menuChangedMessages else { return }
        NotificationCenter.default.post(name: menuNotification(name), object: self, userInfo: ["NSMenuItemIndex": index])
    }

    /// Does nothing: the action of items that open submenus.
    @objc(submenuAction:) func submenuAction(_ sender: Any?) {}

    // MARK: Palettes and selection

    /// Whether the system's writing tools items are added when the menu shows.
    @objc var automaticallyInsertsWritingToolsItems: Bool {
        get { menuInsertsWritingTools }
        set { menuInsertsWritingTools = newValue }
    }

    /// A palette menu with an item for each color.
    @objc(paletteMenuWithColors:titles:selectionHandler:) class func __paletteMenu(with colors: [NSColor], titles itemTitles: [String], selectionHandler onSelectionChange: ((NSMenu) -> Void)?) -> Self {
        makePalette(colors: colors, titles: itemTitles, image: nil, handler: onSelectionChange) as! Self
    }
    /// A palette menu whose items show the template image.
    @objc(paletteMenuWithColors:titles:templateImage:selectionHandler:) class func __paletteMenu(with colors: [NSColor], titles itemTitles: [String], templateImage image: NSImage, selectionHandler onSelectionChange: ((NSMenu) -> Void)?) -> Self {
        makePalette(colors: colors, titles: itemTitles, image: image, handler: onSelectionChange) as! Self
    }

    /// How the items are laid out.
    @objc var presentationStyle: NSMenu.PresentationStyle {
        get { menuPresentation }
        set { menuPresentation = newValue }
    }
    /// How choosing items changes their states.
    @objc var selectionMode: NSMenu.SelectionMode {
        get { menuSelectionMode }
        set { menuSelectionMode = newValue }
    }
    /// The items that are on, separators left out.
    /// QUIRK: setting it turns off every item not given and switches each given one, so an item that was already on goes off; separators and hidden items count like any other, and the selection mode makes no difference, and the handler does not run. Observed on macOS 27.0.1 through NSMenu.selectedItems; pinned by ListControlTests.
    @objc var selectedItems: [NSMenuItem] {
        get { menuItems.filter { $0.state == .on } }
        set {
            for item in menuItems {
                let given = newValue.contains { $0 === item }
                let state: NSControl.StateValue = given ? (item.state == .on ? .off : .on) : .off
                if item.state != state { item.state = state }
            }
        }
    }
    /// Every item property, while the delegate brings the menu up to date.
    /// QUIRK: asked outside menuNeedsUpdate:, it raises NSGenericException; observed on macOS 27.0.1 through NSMenu.propertiesToUpdate, pinned by ListControlTests.
    @objc var propertiesToUpdate: NSMenu.Properties {
        if menuUpdatingDepth == 0 {
            NSException(name: .genericException, reason: "propertiesToUpdate can only be asked from within menuNeedsUpdate:").raise()
        }
        return NSMenu.Properties(rawValue: 0x3f)
    }

    // MARK: Older calls

    // The calls deprecated before 10.9 are written in NSMenuLegacy.m, as Swift cannot see them.

    /// There is no help to show.
    @objc(helpRequested:) func helpRequested(_ eventPtr: NSEvent) {}
    /// Menus are not torn off.
    @objc(tornOff) var isTornOff: Bool { @objc(isTornOff) get { false } }

    /// A menu with the same settings and copies of the items.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = NSMenu(title: menuTitle)
        copy.menuAutoenables = menuAutoenables
        copy.menuShowsStateColumn = menuShowsStateColumn
        copy.menuMinimumWidth = menuMinimumWidth
        copy.menuFont = menuFont
        copy.delegate = delegate
        for item in menuItems {
            if let itemCopy = item.copy() as? NSMenuItem { copy.addItem(itemCopy) }
        }
        return copy
    }

    // MARK: Showing

    /// The items' font.
    @objc var font: NSFont! {
        get { menuFont ?? NSFont.menuFont(ofSize: 0) }
        set { menuFont = newValue }
    }

    /// The size of the visible items' rows.
    @objc var size: NSSize {
        let font = self.font!
        let layout = MenuTrackingSession.layout(of: self, font: font)
        let width = max(layout.neededWidth(measure: { MenuTrackingSession.width(of: $0, font: font) }), Double(menuMinimumWidth))
        return NSSize(width: width, height: layout.contentHeight)
    }

    /// Nothing to do: the size is measured each time.
    @objc func sizeToFit() {}

    /// The menu bar's height for the main menu, 0 for others.
    @objc var menuBarHeight: CGFloat { NSApplication.shared.mainMenu === self && MenuState.menuBarVisible ? menuBarHeightValue : 0 }

    /// Shows or hides the menu bar.
    @objc(setMenuBarVisible:) class func setMenuBarVisible(_ visible: Bool) { MenuState.menuBarVisible = visible }
    /// Whether the menu bar shows.
    @objc class func menuBarVisible() -> Bool { MenuState.menuBarVisible }

    /// Whether other applications may add items to a context menu.
    @objc var allowsContextMenuPlugIns: Bool {
        get { menuAllowsPlugIns }
        set { menuAllowsPlugIns = newValue }
    }

    /// The direction the items run in.
    @objc var userInterfaceLayoutDirection: NSUserInterfaceLayoutDirection {
        get { menuLayoutDirection }
        set { menuLayoutDirection = newValue }
    }

    // MARK: Tracking

    /// Opens the menu with the item over the location and tracks it; whether an item was chosen.
    @objc(popUpMenuPositioningItem:atLocation:inView:)
    func popUp(positioning item: NSMenuItem?, at location: NSPoint, in view: NSView?) -> Bool {
        MenuTrackingSession.popUp(self, positioning: item, at: location, in: view, font: nil) != nil
    }

    /// Opens a context menu at the event's place in the view.
    @objc(popUpContextMenu:withEvent:forView:) class func popUpContextMenu(_ menu: NSMenu, with event: NSEvent, for view: NSView) {
        popUpContextMenu(menu, with: event, for: view, with: nil)
    }

    /// Opens a context menu at the event's place in the view, in a font.
    @objc(popUpContextMenu:withEvent:forView:withFont:) class func popUpContextMenu(_ menu: NSMenu, with event: NSEvent, for view: NSView, with font: NSFont?) {
        let point = view.convert(event.locationInWindow, from: nil)
        MenuTrackingSession.popUp(menu, positioning: nil, at: point, in: view, font: font)
    }

    /// Ends tracking without a choice.
    @objc func cancelTracking() { MenuState.tracking?.cancel(self) }
    /// Ends tracking without a choice.
    @objc func cancelTrackingWithoutAnimation() { cancelTracking() }

    /// The highlighted item while the menu is tracked.
    @objc var highlightedItem: NSMenuItem? { MenuState.tracking?.highlightedItem(of: self) }

    // MARK: For a platform backend

    /// The main menu as a menu bar reads it.
    @objc class func _compatMenuBarEntries() -> [[String: Any]] {
        guard let main = NSApplication.shared.mainMenu else { return [] }
        let name = MenuBarModel.applicationName { Bundle.main.object(forInfoDictionaryKey: $0) as? String }
        return main.menuItems.enumerated().map { index, item in
            var entry = item.barEntry(depth: 0)
            entry["title"] = MenuBarModel.barTitle(itemTitle: item.title, submenuTitle: item.submenu?.title, index: index, applicationName: name)
            return entry
        }
    }

    /// The delegate of the menu at the path fills it and its items are validated.
    @objc(_compatPrepareMenuBarMenuAtPath:) class func _compatPrepareMenuBarMenu(at path: [NSNumber]) {
        guard let main = NSApplication.shared.mainMenu else { return }
        guard !path.isEmpty else { return main.prepareToOpen() }
        main.item(atPath: path.map(\.intValue))?.submenu?.prepareToOpen()
    }

    /// Chooses the item at the path, if it is still enabled once validated.
    @objc(_compatChooseMenuBarItemAtPath:) class func _compatChooseMenuBarItem(at path: [NSNumber]) -> Bool {
        guard let item = NSApplication.shared.mainMenu?.item(atPath: path.map(\.intValue)), !item.hasSubmenu, !item.isSeparatorItem,
              let owner = item.menu else { return false }
        owner.prepareToOpen()
        guard item.isEnabled, item.action != nil else { return false }
        owner.choose(item)
        return true
    }

    /// The item at a path of indexes through the submenus.
    private func item(atPath path: [Int]) -> NSMenuItem? {
        guard let first = path.first, let item = item(at: first) else { return nil }
        return path.count == 1 ? item : item.submenu?.item(atPath: Array(path.dropFirst()))
    }

    /// Brings the menu up to date before it shows: the delegate gives the number of items and fills them, or updates
    /// them itself, and the items enable as their targets validate them.
    fileprivate func prepareToOpen() {
        if let delegate {
            if let count = delegate.numberOfItems?(in: self), count >= 0 {
                while menuItems.count > count { removeItem(at: menuItems.count - 1) }
                while menuItems.count < count { addItem(NSMenuItem(title: "", action: nil, keyEquivalent: "")) }
                for (index, item) in menuItems.enumerated() {
                    guard delegate.menu?(self, update: item, at: index, shouldCancel: false) ?? true else { break }
                }
            }
            menuUpdatingDepth += 1
            delegate.menuNeedsUpdate?(self)
            menuUpdatingDepth -= 1
        }
        update()
    }
}

extension NSMenu {
    /// A palette of an item for each color, titled in order (untitled past the end of the titles), whose items may each be on; the image, if any, is each item's.
    @nonobjc class func makePalette(colors: [NSColor], titles: [String], image: NSImage?, handler: ((NSMenu) -> Void)?) -> NSMenu {
        let menu = (self as NSObject.Type).init() as! NSMenu
        for (index, _) in colors.enumerated() {
            let item = NSMenuItem(title: index < titles.count ? titles[index] : "", action: nil, keyEquivalent: "")
            item.image = image
            menu.addItem(item)
        }
        menu.presentationStyle = .palette
        menu.selectionMode = .selectAny
        menu.menuSelectionHandler = handler
        return menu
    }
}

extension NSMenuItem {
    /// The item as a menu bar reads it, with its submenu's items.
    fileprivate func barEntry(depth: Int) -> [String: Any] {
        var entry: [String: Any] = [
            "title": title, "separator": isSeparatorItem, "hidden": isHidden, "enabled": isEnabled, "state": state.rawValue,
            "keyEquivalent": keyEquivalent, "keyEquivalentModifierMask": keyEquivalentModifierMask.rawValue,
        ]
        if let submenu, depth + 1 < MenuBarModel.maximumDepth {
            entry["submenu"] = submenu.items.map { $0.barEntry(depth: depth + 1) }
        }
        return entry
    }
}

/// A menu opened and tracked through the application's events until an item is chosen or the menus are dismissed;
/// the chosen item's action is sent once tracking ends. Places are in screen coordinates.
final class MenuTrackingSession {
    private let tracker: MenuTracker
    /// The menus open, the top one first, and the items each shows.
    private var menus: [NSMenu] = []
    private var shown: [[NSMenuItem]] = []
    private let font: NSFont?
    private var cancelled = false
    private var wake: NSEvent?

    /// The rows of a menu's visible items.
    static func layout(of menu: NSMenu, font: NSFont) -> MenuLayout {
        let rows = visibleItems(of: menu).map { item in
            MenuRow(title: item.title, isSeparator: item.isSeparatorItem, isEnabled: item.isEnabled && !item.isSectionHeader,
                    hasSubmenu: item.hasSubmenu, indentation: item.indentationLevel,
                    keyText: MenuLayout.keyEquivalentText(item.keyEquivalent, modifiers: UInt(item.keyEquivalentModifierMask.rawValue)))
        }
        return MenuLayout(rows: rows, lineHeight: Double(font.ascender - font.descender + font.leading))
    }

    static func visibleItems(of menu: NSMenu) -> [NSMenuItem] { menu.items.filter { !$0.isHidden } }

    static func width(of text: String, font: NSFont) -> Double { Double((text as NSString).size(withAttributes: [.font: font]).width) }

    private init(tracker: MenuTracker, menu: NSMenu, font: NSFont?) {
        self.tracker = tracker
        self.font = font
        menus = [menu]
        shown = [MenuTrackingSession.visibleItems(of: menu)]
    }

    /// Shows the menu with the item's row at the location in the view (or its top left there), tracks it, and
    /// returns the item chosen, after sending its action.
    @discardableResult
    static func popUp(_ menu: NSMenu, positioning item: NSMenuItem?, at location: NSPoint, in view: NSView?, font: NSFont?) -> NSMenuItem? {
        guard MenuState.tracking == nil else { return nil }
        menu.prepareToOpen()
        let font = font ?? menu.font!
        let layout = layout(of: menu, font: font)
        guard !layout.rows.isEmpty else { return nil }
        let items = visibleItems(of: menu)
        var point = location
        if let view {
            point = view.convert(location, to: nil)
            if let window = view.window { point = window.convertPoint(toScreen: point) }
        }
        let screen = view?.window?.screen ?? NSScreen.main
        var room = screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 100_000, height: 100_000)
        if let confined = menu.delegate?.confinementRect?(for: menu, on: screen), !confined.isEmpty { room = confined }
        if room.isEmpty { room = NSRect(x: 0, y: 0, width: 100_000, height: 100_000) }
        let positioned = item.flatMap { wanted in items.firstIndex { $0 === wanted } }
        let tracker = MenuTracker(layout: layout, at: (Double(point.x), Double(point.y)), positioned: positioned,
                                  positionedEnabled: item?.isEnabled == true, minimumWidth: Double(menu.minimumWidth),
                                  bounds: PlacementRect(x: Double(room.minX), y: Double(room.minY), width: Double(room.width), height: Double(room.height)),
                                  measure: { width(of: $0, font: font) }, time: ProcessInfo.processInfo.systemUptime)
        let session = MenuTrackingSession(tracker: tracker, menu: menu, font: font)
        tracker.submenuLayout = { [unowned session] depth, row in session.open(depth, row) }
        tracker.didClose = { [unowned session] depth in session.closed(depth) }
        MenuState.tracking = session
        menu.delegate?.menuWillOpen?(menu)
        let chosen = session.run()
        MenuState.tracking = nil
        for depth in session.menus.indices.reversed() { session.closed(depth) }
        if let chosen { chosen.menu?.choose(chosen) }
        return chosen
    }

    /// Opens a row's submenu: its delegate fills it and its items are validated.
    private func open(_ depth: Int, _ row: Int) -> (layout: MenuLayout, width: Double)? {
        guard shown.indices.contains(depth), shown[depth].indices.contains(row), let submenu = shown[depth][row].submenu else { return nil }
        submenu.prepareToOpen()
        let font = self.font ?? submenu.font!
        let layout = MenuTrackingSession.layout(of: submenu, font: font)
        guard !layout.rows.isEmpty else { return nil }
        submenu.delegate?.menuWillOpen?(submenu)
        menus.append(submenu)
        shown.append(MenuTrackingSession.visibleItems(of: submenu))
        let width = max(layout.neededWidth(measure: { MenuTrackingSession.width(of: $0, font: font) }), Double(submenu.minimumWidth))
        return (layout, width)
    }

    /// A menu closed: its delegate hears of it.
    private func closed(_ depth: Int) {
        guard menus.indices.contains(depth) else { return }
        let menu = menus[depth]
        menus.removeSubrange(depth...)
        shown.removeSubrange(depth...)
        menu.delegate?.menuDidClose?(menu)
    }

    /// The highlighted item of a menu that is open.
    func highlightedItem(of menu: NSMenu) -> NSMenuItem? {
        guard let depth = menus.firstIndex(where: { $0 === menu }), tracker.levels.indices.contains(depth),
              let row = tracker.levels[depth].layout.highlighted, shown[depth].indices.contains(row) else { return nil }
        return shown[depth][row]
    }

    /// Ends tracking if the menu is open; an event wakes the loop.
    func cancel(_ menu: NSMenu) {
        guard menus.contains(where: { $0 === menu }) else { return }
        cancelled = true
        if let event = NSEvent.otherEvent(with: .applicationDefined, location: .zero, modifierFlags: [], timestamp: 0, windowNumber: 0, context: nil,
                                          subtype: 0, data1: 0, data2: 0) {
            wake = event
            NSApplication.shared.postEvent(event, atStart: false)
        }
    }

    /// The modal loop: events go to the open menus until an item is chosen or the menus are dismissed.
    private func run() -> NSMenuItem? {
        let app = NSApplication.shared
        while !cancelled {
            guard let event = app.nextEvent(matching: .any, until: .distantFuture, inMode: RunLoop.Mode("NSEventTrackingRunLoopMode"), dequeue: true) else { continue }
            if event === wake { continue }
            let before = tracker.levels.map(\.layout.highlighted)
            let outcome = tracker.handle(translate(event), time: ProcessInfo.processInfo.systemUptime)
            tellHighlights(before)
            if case .chosen(let depth, let row)? = outcome {
                guard shown.indices.contains(depth), shown[depth].indices.contains(row) else { return nil }
                return shown[depth][row]
            }
            if outcome == .cancelled { return nil }
        }
        return nil
    }

    /// The delegates of menus whose highlight moved hear of the item now highlighted.
    private func tellHighlights(_ before: [Int?]) {
        for (depth, level) in tracker.levels.enumerated() where depth >= before.count || before[depth] != level.layout.highlighted {
            guard menus.indices.contains(depth) else { continue }
            let item = level.layout.highlighted.flatMap { shown[depth].indices.contains($0) ? shown[depth][$0] : nil }
            menus[depth].delegate?.menu?(menus[depth], willHighlight: item)
        }
    }

    /// An application event as the tracker takes it, its place on the screen.
    private func translate(_ event: NSEvent) -> MenuTrackingEvent {
        var location = event.locationInWindow
        if let window = event.window { location = window.convertPoint(toScreen: location) }
        let (x, y) = (Double(location.x), Double(location.y))
        switch event.type {
        case .mouseMoved, .leftMouseDragged, .rightMouseDragged, .otherMouseDragged: return .moved(x: x, y: y)
        case .leftMouseDown, .rightMouseDown, .otherMouseDown: return .mouseDown(x: x, y: y)
        case .leftMouseUp, .rightMouseUp, .otherMouseUp: return .mouseUp(x: x, y: y)
        case .scrollWheel: return .scroll(x: x, y: y, deltaY: Double(event.scrollingDeltaY))
        case .keyDown:
            return .key(code: event.keyCode, characters: event.characters ?? "", command: event.modifierFlags.contains(.command))
        default: return .outside(isMouseDown: false)
        }
    }
}
#endif
