import Foundation
import GraphiteCore
import GraphiteMenus
import GraphiteText

// The Menu Manager's model, apart from C: a menu as Carbon keeps it, over
// GraphiteMenus' menu, and the menu list with its bar. Items are numbered
// from 1, as Carbon numbers them; item 0 stands for the menu itself where
// Carbon lets it. What only C has — handles, Core Foundation objects, other
// menus' addresses — is kept as addresses, for the C interface to
// interpret.

/// The Menu Manager's result codes.
public enum MenuStatus {
    public static let parameter: Int32 = -50
    public static let propertyInvalid: Int32 = -5603
    public static let propertyNotFound: Int32 = -5604
    public static let menuNotFound: Int32 = -5620
    public static let usesSystemDefinition: Int32 = -5621
    public static let itemNotFound: Int32 = -5622
    public static let menuInvalid: Int32 = -5623
}

/// The character GetItemCmd answers for an item with a submenu (hMenuCmd).
public let submenuCommandCharacter: UInt16 = 0x1B

/// What C keeps for an item that Graphite cannot: addresses.
public struct MenuItemReferences: Equatable, Sendable {
    /// SetMenuItemIconHandle's handle and its kind.
    public var iconHandle: UInt = 0
    public var iconType: UInt8 = 0
    /// SetMenuItemHierarchicalMenu's menu, retained while it is attached.
    public var submenu: UInt = 0
    /// HIMenuSetFont's font and HIMenuSetAttributedItemText's text, retained.
    public var font: UInt = 0
    public var attributedText: UInt = 0
    /// HIMenuSetItemViewClass's class name and initialize event, retained.
    public var viewClass: UInt = 0
    public var viewEvent: UInt = 0
    /// The views made of that class, retained, by the menu type they are for.
    public var views: [UInt16: UInt] = [:]
    /// HMSetMenuItemHelpContent's help tag.
    public var help = HelpTag()
    /// The font the item of a font menu stands for.
    public var fontChoice: FontChoice?

    public init() {}

    /// The objects a copy of the item keeps too: all but its views.
    public var shared: [UInt] { [submenu, font, attributedText, viewClass, viewEvent].filter { $0 != 0 } }

    /// All the objects the item keeps.
    public var retained: [UInt] { shared + views.values }

    /// What a copy of the item keeps.
    public var copy: MenuItemReferences {
        var copy = self
        copy.views = [:]
        return copy
    }
}

/// A menu as Carbon keeps it: GraphiteMenus' menu, and the rest.
public final class MenuModel {
    /// The MenuRef's address.
    public let address: UInt
    public let menu: Menu
    /// Kept beside each of the menu's items, in the same order.
    public private(set) var references: [MenuItemReferences] = []
    /// The title's help tag, and the procedure that supplies the items'
    /// content late (HMInstallMenuItemContentCallback), 0 for none.
    public var titleHelp = HelpTag()
    public var itemHelpCallback: UInt = 0
    /// The menu's own reference constant and properties, as item 0's in
    /// SetMenuItemData.
    public var refCon: UInt = 0
    public var ownProperties: [MenuPropertyKey: MenuProperty] = [:]
    /// Whether CreateStandardWindowMenu made it, so that it lists windows.
    public var isWindowMenu = false
    /// What CreateStandardFontMenu put in the menu, if it did.
    public var standardFonts: StandardFontMenu?
    /// SetMenuTitleIcon's icon and its kind.
    public var titleIcon: (type: UInt32, icon: UInt) = (0, 0)
    /// HIMenuSetFont's font for the whole menu, retained.
    public var font: UInt = 0
    /// HIMenuSetSelection's item, which stays selected in the open menu, or
    /// in the menu when it next opens, until the mouse moves; 0 for none.
    public var selection = 0
    /// SetMenuDefinition's definition: its kind and procedure, (0, 0) for
    /// the system's.
    public var definition: (type: UInt32, procedure: UInt) = (0, 0)
    /// What InvalidateMenuSize and InvalidateMenuItems marked, until
    /// CalcMenuSize and UpdateInvalidMenuItems.
    public var isSizeInvalid = true
    public private(set) var invalidItems = IndexSet()

    public init(address: UInt, menuID: Int16, title: PascalString = PascalString(), attributes: MenuAttributes = []) {
        self.address = address
        menu = Menu(menuID: menuID, title: title, attributes: attributes)
    }

    /// The model of a Graphite menu there is already.
    public init(address: UInt, menu: Menu) {
        self.address = address
        self.menu = menu
        references = menu.items.map { _ in MenuItemReferences() }
    }

    /// CountMenuItems.
    public var count: Int { menu.count }

    /// Whether an item number names an item.
    public func contains(_ item: Int) -> Bool { item >= 1 && item <= menu.count }

    /// The item a number names.
    public subscript(item: Int) -> MenuItem {
        get { menu[item - 1] }
        set {
            menu[item - 1] = newValue
            invalidItems.insert(item)
        }
    }

    public func references(of item: Int) -> MenuItemReferences { references[item - 1] }

    public func setReferences(_ value: MenuItemReferences, of item: Int) { references[item - 1] = value }

    // MARK: Items

    /// Puts items after an item number (0 for the top), in order, and
    /// answers the number of the first.
    @discardableResult
    public func insert(_ items: [MenuItem], after: Int) -> Int {
        let at = min(max(0, after), menu.count)
        for (offset, item) in items.enumerated() {
            menu.insert(item, at: at + offset)
            references.insert(MenuItemReferences(), at: at + offset)
        }
        isSizeInvalid = true
        return at + 1
    }

    /// AppendMenu and InsertMenuItem: items read from the classic's
    /// metacharacter string.
    @discardableResult
    public func insert(classic data: [UInt8], after: Int) -> Int {
        insert(MenuModel.classicItems(data), after: after)
    }

    /// The items an AppendMenu string makes: one for each part between
    /// semicolons or returns, the classic's metacharacters read.
    public static func classicItems(_ data: [UInt8]) -> [MenuItem] {
        guard !data.isEmpty else { return [] }
        return data.split(omittingEmptySubsequences: false) { $0 == UInt8(ascii: ";") || $0 == 0x0D }
            .map { MenuItem(classic: Substring(MacRoman.decode($0))) }
    }

    /// AppendResMenu's items: one for each resource's name, taken as it is.
    /// A resource with no name, or whose name starts with a period or a percent
    /// sign, has none.
    public static func resourceItems(_ names: [[UInt8]]) -> [MenuItem] {
        names.filter { $0.first.map { $0 != UInt8(ascii: ".") && $0 != UInt8(ascii: "%") } ?? false }.map(plainItem)
    }

    /// The IDs of the menus an 'MBAR' resource lists, in order; nil for bytes
    /// that end too soon.
    public static func menuBarIDs(_ data: [UInt8]) -> [Int16]? {
        func word(_ index: Int) -> UInt16 { UInt16(data[2 * index]) << 8 | UInt16(data[2 * index + 1]) }
        guard data.count >= 2, data.count >= 2 + 2 * Int(word(0)) else { return nil }
        return (0 ..< Int(word(0))).map { Int16(bitPattern: word($0 + 1)) }
    }

    /// AppendMenuItemText and the calls that take an item's text as it is:
    /// no metacharacters.
    public static func plainItem(_ text: [UInt8]) -> MenuItem {
        var item = MenuItem(text: PascalString(bytes: Array(text.prefix(255))))
        item.attributes.insert(.ignoreMeta)
        return item
    }

    /// DeleteMenuItems: the items from a number on, as many as there are.
    /// Answers the references of the items taken out, for C to release.
    @discardableResult
    public func remove(from first: Int, count: Int) -> [MenuItemReferences] {
        guard contains(first), count > 0 else { return [] }
        let end = min(menu.count, first - 1 + count)
        let range = (first - 1)..<end
        let removed = Array(references[range])
        menu.remove(in: range)
        references.removeSubrange(range)
        isSizeInvalid = true
        return removed
    }

    // MARK: Enabling

    /// EnableMenuItem and DisableMenuItem; item 0 is the menu's title.
    public func setEnabled(_ enabled: Bool, item: Int) {
        if item == 0 {
            menu.isEnabled = enabled
        } else if contains(item) {
            self[item].isEnabled = enabled
        }
    }

    /// IsMenuItemEnabled; item 0 is the menu itself, enabled as its title is.
    public func isEnabled(item: Int) -> Bool {
        if item == 0 { return menu.isEnabled }
        return contains(item) && menu[item - 1].isEnabled
    }

    /// MenuHasEnabledItems: any item enabled, the menu's title aside.
    public var hasEnabledItems: Bool { menu.items.contains { $0.isEnabled } }

    /// EnableAllMenuItems and DisableAllMenuItems: every item and the title.
    public func setAllEnabled(_ enabled: Bool) {
        menu.isEnabled = enabled
        for item in 1...max(1, menu.count) where contains(item) { self[item].isEnabled = enabled }
    }

    // MARK: Keys

    /// GetItemCmd's character: the submenu character for an item with a
    /// submenu, else its keyboard equivalent.
    public func commandCharacter(of item: Int) -> UInt16 {
        let found = self[item]
        if found.submenuID != 0 || references[item - 1].submenu != 0 { return submenuCommandCharacter }
        return found.attributes.contains(.useVirtualKey) ? 0 : UInt16(found.key)
    }

    /// SetItemCmd: the submenu character keeps the item's submenu ID as its
    /// mark did, as the classic did; any other is the keyboard equivalent.
    public func setCommandCharacter(_ character: UInt16, of item: Int) {
        var found = self[item]
        if character == submenuCommandCharacter {
            found.submenuID = Int16(bitPattern: found.mark.rawValue)
            found.mark = .none
            found.key = 0
        } else {
            found.key = UInt8(truncatingIfNeeded: character)
            found.attributes.remove(.useVirtualKey)
        }
        self[item] = found
    }

    /// Whether an item answers a key held with modifiers: its equivalent,
    /// letters compared without case, the modifiers alike.
    func answers(_ item: MenuItem, key: UInt16, virtual: Bool, modifiers: MenuKeyModifiers) -> Bool {
        guard item.isEnabled, item.submenuID == 0 else { return false }
        if item.attributes.contains(.hidden) && !item.attributes.contains(.includeInCmdKeyMatching) { return false }
        guard item.modifiers.subtracting(.noCommand) == modifiers.subtracting(.noCommand),
              !item.modifiers.contains(.noCommand) else { return false }
        if virtual || item.attributes.contains(.useVirtualKey) {
            return virtual && item.attributes.contains(.useVirtualKey) && item.virtualKey == key
        }
        guard item.key != 0 else { return false }
        return MenuModel.folded(UInt16(item.key)) == MenuModel.folded(key)
    }

    /// A letter in upper case, as the Menu Manager compares keys.
    static func folded(_ key: UInt16) -> UInt16 {
        key >= 0x61 && key <= 0x7A ? key - 0x20 : key
    }

    // MARK: Invalidation

    /// InvalidateMenuItems.
    public func invalidate(from first: Int, count: Int) {
        guard count > 0 else { return }
        for item in first..<(first + count) where contains(item) { invalidItems.insert(item) }
    }

    /// UpdateInvalidMenuItems.
    public func clearInvalidItems() { invalidItems.removeAll() }

    // MARK: Size

    /// CalcMenuSize: the standard definition's size of the items, the mark
    /// column left out if the menu says so.
    public func calculateSize() {
        let definition = StandardMenuDefinition()
        let visible = menu.items.filter { !$0.attributes.contains(.hidden) }
        menu.width = definition.menuWidth(of: visible, attributes: menu.attributes, measuring: MenuModel.textWidth)
        menu.height = definition.menuHeight(of: visible)
        isSizeInvalid = false
    }
}

extension MenuModel {
    /// How wide a text is in the system font, as menus are drawn in it.
    static func textWidth(_ text: PascalString) -> Int16 {
        let font = SystemFont.shared
        let width = MacRoman.decode(text.bytes).unicodeScalars.reduce(0.0) {
            $0 + (font.glyphMetrics(for: $1, size: SystemFont.nativeSize)?.advance ?? 0)
        }
        return Int16(clamping: Int(width.rounded(.up)))
    }
}

/// The menus a program has, the menu list among them, and the bar.
public final class MenuList {
    public static let shared = MenuList()

    public let bar = MenuBar()
    private let lock = NSRecursiveLock()
    private var models: [UInt: MenuModel] = [:]

    /// SetRootMenu's menu, nil for the menu bar's own.
    public var rootMenu: UInt = 0
    /// HiliteMenu's menu, and LMGetTheMenu's answer.
    public var hilitedMenuID: Int16 = 0
    /// MenuSelect's and MenuKey's last choice, for MenuChoice.
    public var lastChoice: MenuSelection = .none
    /// SetMenuFlashCount.
    public var flashCount: Int16 = 3
    /// Whether a menu is being tracked, and CancelMenuTracking has asked for
    /// that to end.
    public internal(set) var isTracking = false
    public private(set) var isTrackingCancelled = false
    /// InvalMenuBar until DrawMenuBar.
    public var isBarInvalid = false

    /// Told the menus that came into the list and those that left it: the
    /// list owns a reference to each menu in it, which C keeps count of.
    public var ownershipHandler: (_ inserted: [UInt], _ removed: [UInt]) -> Void = { _, _ in }

    /// The menu bar's height on Mac OS X.
    public static let barHeight: Int16 = 22

    public init() {}

    // MARK: Menus

    public func add(_ model: MenuModel) {
        lock.lock()
        models[model.address] = model
        lock.unlock()
    }

    /// The menu at an address, if it is one.
    public func model(at address: UInt) -> MenuModel? {
        lock.lock()
        defer { lock.unlock() }
        return models[address]
    }

    /// The menus CreateStandardWindowMenu made.
    public var windowMenus: [MenuModel] {
        lock.lock()
        defer { lock.unlock() }
        return models.values.filter(\.isWindowMenu)
    }

    /// The menu whose Graphite menu this is.
    public func model(of menu: Menu) -> MenuModel? {
        lock.lock()
        defer { lock.unlock() }
        return models.values.first { $0.menu === menu }
    }

    /// The menu's object went away: it leaves the menu list, and stops
    /// being the root menu. Answers its model, for C to release what its
    /// items hold.
    @discardableResult
    public func forget(_ address: UInt) -> MenuModel? {
        lock.lock()
        let model = models.removeValue(forKey: address)
        lock.unlock()
        guard let model else { return nil }
        if bar.listed.contains(where: { $0 === model.menu }) { bar.remove(menuID: model.menu.menuID) }
        if rootMenu == address { rootMenu = 0 }
        return model
    }

    // MARK: Tracking

    func beginTracking() {
        isTracking = true
        isTrackingCancelled = false
    }

    func endTracking() {
        isTracking = false
        isTrackingCancelled = false
    }

    /// CancelMenuTracking: the menus being tracked, if any are, close with
    /// nothing chosen.
    public func cancelTracking() { isTrackingCancelled = isTracking }

    /// The menu and the number of the item one of whose views is at an
    /// address, if there is one.
    public func item(withView address: UInt) -> (menu: MenuModel, item: Int)? {
        lock.lock()
        defer { lock.unlock() }
        for model in models.values {
            if let index = model.references.firstIndex(where: { $0.views.values.contains(address) }) { return (model, index + 1) }
        }
        return nil
    }

    // MARK: The menu list

    /// Changes the list, then tells of the menus that came and left.
    private func changeList(_ change: () -> Void) {
        let before = listedMenus.map(\.address)
        change()
        let after = listedMenus.map(\.address)
        let inserted = after.filter { !before.contains($0) }, removed = before.filter { !after.contains($0) }
        if !inserted.isEmpty || !removed.isEmpty { ownershipHandler(inserted, removed) }
    }

    /// InsertMenu: before the menu of an ID in the bar, after them all for
    /// 0 or an ID not there, or among the submenus for hierMenu (-1). A menu
    /// already in the list stays where it is.
    public func insert(_ model: MenuModel, beforeID: Int16) {
        guard !bar.listed.contains(where: { $0 === model.menu }) else { return }
        let isKnown = beforeID == -1 || bar.menus.contains { $0.menuID == beforeID }
        changeList { bar.insert(model.menu, beforeID: isKnown ? beforeID : 0) }
        isBarInvalid = true
    }

    /// DeleteMenu.
    public func delete(menuID: Int16) {
        if hilitedMenuID == menuID { hilitedMenuID = 0 }
        isBarInvalid = true
        changeList { bar.remove(menuID: menuID) }
    }

    /// ClearMenuBar: the bar's menus and the submenus all leave the list.
    public func clear() {
        hilitedMenuID = 0
        isBarInvalid = true
        changeList { bar.clear() }
    }

    /// GetMenuHandle: a menu in the list, in the bar or among the submenus.
    public func listed(menuID: Int16) -> MenuModel? {
        bar.menu(id: menuID).flatMap(model(of:))
    }

    /// The menus in the bar, left to right.
    public var barMenus: [MenuModel] { bar.menus.compactMap(model(of:)) }

    /// The menus in the list: the bar's and the submenus.
    public var listedMenus: [MenuModel] { bar.listed.compactMap(model(of:)) }

    /// A menu's submenu at an item: the one attached, else the listed menu
    /// of the item's submenu ID.
    public func submenu(of model: MenuModel, item: Int) -> MenuModel? {
        guard model.contains(item) else { return nil }
        let attached = model.references(of: item).submenu
        if attached != 0 { return self.model(at: attached) }
        let identifier = model[item].submenuID
        return identifier == 0 ? nil : listed(menuID: identifier)
    }

    /// HIMenuCopyParents: the menus that have a menu as an item's submenu, in
    /// the order they were made in.
    public func parents(of menu: MenuModel) -> [MenuModel] {
        lock.lock()
        let all = models.values.sorted { $0.address < $1.address }
        lock.unlock()
        return all.filter { parent in (1 ..< parent.count + 1).contains { submenu(of: parent, item: $0) === menu } }
    }

    /// The menus a search starts from: the menu given, or the root menu's
    /// for none, the bar's menus if there is no root menu.
    public func searchRoots(_ start: MenuModel?) -> [MenuModel] {
        if let start { return [start] }
        if rootMenu != 0, let root = model(at: rootMenu) { return [root] }
        return barMenus
    }

    // MARK: Commands

    /// Every item of a command ID, from a menu down through its submenus,
    /// in order; each menu is searched once.
    public func items(withCommandID commandID: UInt32, from start: MenuModel?) -> [(menu: MenuModel, item: Int)] {
        guard commandID != 0 else { return [] }
        var found: [(MenuModel, Int)] = []
        var seen = Set<UInt>()
        func visit(_ model: MenuModel) {
            guard seen.insert(model.address).inserted else { return }
            for item in stride(from: 1, through: model.count, by: 1) {
                if model[item].commandID.rawValue == commandID { found.append((model, item)) }
                if let submenu = submenu(of: model, item: item) { visit(submenu) }
            }
        }
        for root in searchRoots(start) { visit(root) }
        return found
    }

    // MARK: Keys

    /// MenuKey and IsMenuKeyEvent: the first item, in the bar's order and
    /// through submenus, whose equivalent is the key with the modifiers.
    public func find(key: UInt16, virtual: Bool = false, modifiers: MenuKeyModifiers,
                     from start: MenuModel? = nil) -> (menu: MenuModel, item: Int)? {
        var seen = Set<UInt>()
        func visit(_ model: MenuModel) -> (MenuModel, Int)? {
            guard seen.insert(model.address).inserted, model.menu.isEnabled else { return nil }
            for item in stride(from: 1, through: model.count, by: 1) {
                if model.answers(model[item], key: key, virtual: virtual, modifiers: modifiers) { return (model, item) }
                if let submenu = submenu(of: model, item: item), let found = visit(submenu) { return found }
            }
            return nil
        }
        for root in searchRoots(start) {
            if let found = visit(root) { return found }
        }
        return nil
    }

    /// MenuKey's answer: the menu ID in the high word and the item number in
    /// the low one, 0 for no item. The menu found is hilited, as MenuKey
    /// leaves it for the program to unhilite.
    public func menuKey(_ character: UInt16) -> Int32 {
        guard let (model, item) = find(key: character, modifiers: .none) else {
            lastChoice = .none
            return 0
        }
        let choice = MenuSelection(menuID: model.menu.menuID, itemIndex: Int16(item))
        lastChoice = choice
        hilitedMenuID = choice.menuID
        return MenuList.packed(choice)
    }

    public static func packed(_ choice: MenuSelection) -> Int32 {
        Int32(choice.menuID) << 16 | Int32(UInt16(bitPattern: choice.itemIndex))
    }
}
