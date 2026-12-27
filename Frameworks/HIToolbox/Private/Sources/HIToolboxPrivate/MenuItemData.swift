// Which parts of a menu item CopyMenuItemData and SetMenuItemData work on,
// by the flags of a MenuItemDataRec.

import GraphiteCore
import GraphiteMenus

public struct MenuItemDataFlags: OptionSet, Hashable, Sendable {
    public let rawValue: UInt64

    public init(rawValue: UInt64) { self.rawValue = rawValue }
    private init(bit: UInt64) { rawValue = 1 << bit }

    public static let text = MenuItemDataFlags(bit: 0)
    public static let mark = MenuItemDataFlags(bit: 1)
    public static let commandKey = MenuItemDataFlags(bit: 2)
    public static let keyGlyph = MenuItemDataFlags(bit: 3)
    public static let keyModifiers = MenuItemDataFlags(bit: 4)
    public static let style = MenuItemDataFlags(bit: 5)
    public static let enabled = MenuItemDataFlags(bit: 6)
    public static let iconEnabled = MenuItemDataFlags(bit: 7)
    public static let iconID = MenuItemDataFlags(bit: 8)
    public static let iconHandle = MenuItemDataFlags(bit: 9)
    public static let commandID = MenuItemDataFlags(bit: 10)
    public static let textEncoding = MenuItemDataFlags(bit: 11)
    public static let submenuID = MenuItemDataFlags(bit: 12)
    public static let submenu = MenuItemDataFlags(bit: 13)
    public static let fontID = MenuItemDataFlags(bit: 14)
    public static let refCon = MenuItemDataFlags(bit: 15)
    public static let attributes = MenuItemDataFlags(bit: 16)
    public static let cfString = MenuItemDataFlags(bit: 17)
    public static let properties = MenuItemDataFlags(bit: 18)
    public static let indent = MenuItemDataFlags(bit: 19)
    public static let virtualKey = MenuItemDataFlags(bit: 20)
    public static let attributedText = MenuItemDataFlags(bit: 21)
    public static let font = MenuItemDataFlags(bit: 22)

    /// What a menu has itself, asked of item 0.
    public static let ofMenu: MenuItemDataFlags = [.text, .enabled, .refCon, .attributes, .cfString, .properties, .font]
    /// What an item has.
    public static let ofItem = MenuItemDataFlags(rawValue: 1 << 23 - 1)
}

public extension MenuModel {

    /// The flags of the data there is among what was asked for, for an item
    /// or with 0 the menu. Of the two forms of its text only the one it was
    /// set with is there, if both were asked for.
    func available(_ asked: MenuItemDataFlags, item: Int) -> MenuItemDataFlags {
        var found = asked.intersection(item == 0 ? .ofMenu : .ofItem)
        if found.isSuperset(of: [.text, .cfString]) {
            let isUnicode = item == 0 ? menu.unicodeTitle != nil : self[item].unicodeText != nil
            found.remove(isUnicode ? .text : .cfString)
        }
        guard item != 0 else {
            if font == 0 { found.remove(.font) }
            return found
        }
        let references = references(of: item)
        if references.font == 0 { found.remove(.font) }
        if references.attributedText == 0 { found.remove(.attributedText) }
        if self[item].icon == 0 { found.remove(.iconID) }
        if references.iconHandle == 0 { found.remove(.iconHandle) }
        if references.submenu == 0, self[item].submenuID == 0 { found.subtract([.submenuID, .submenu]) }
        if !self[item].attributes.contains(.useVirtualKey) { found.remove(.virtualKey) }
        return found
    }

    /// The properties of an item, or with 0 of the menu.
    func properties(of item: Int) -> [MenuPropertyKey: MenuProperty] { item == 0 ? ownProperties : self[item].properties }

    /// Adds properties, in place of those with the same creator and tag. Their
    /// attributes stay.
    func add(_ new: [MenuPropertyKey: [UInt8]], to item: Int) {
        var all = properties(of: item)
        for (key, data) in new { all[key] = MenuProperty(data: data, attributes: all[key]?.attributes ?? 0) }
        if item == 0 { ownProperties = all } else { self[item].properties = all }
    }
}
