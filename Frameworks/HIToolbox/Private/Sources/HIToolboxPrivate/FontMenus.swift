// The standard font menu: an item for each font family, and a submenu of
// styles for the families that have several, when a program asks for those.
import GraphiteCore
import GraphiteMenus

/// The font an item of a font menu stands for.
public struct FontChoice: Equatable, Sendable {
    public var family: Int16
    /// The style's bits, as QuickDraw's: 1 is bold, 2 italic.
    public var style: Int16

    public init(family: Int16, style: Int16 = 0) {
        self.family = family
        self.style = style
    }
}

/// An installed font family, as a font menu shows it.
public struct FontMenuFamily: Equatable, Sendable {
    public var number: Int16
    /// Its name, in Mac Roman.
    public var name: [UInt8]
    /// The styles it has fonts for.
    public var styles: [Int16]

    public init(number: Int16, name: [UInt8], styles: [Int16] = [0]) {
        self.number = number
        self.name = name
        self.styles = styles
    }

    /// The families a menu shows: those with a name that isn't hidden, as a
    /// resource's is by a period or a percent sign, in the names' order.
    public static func shown(_ families: [FontMenuFamily]) -> [FontMenuFamily] {
        func key(_ family: FontMenuFamily) -> String { MacRoman.decode(family.name).lowercased() }
        return families.filter { $0.name.first.map { $0 != UInt8(ascii: ".") && $0 != UInt8(ascii: "%") } ?? false }
            .map { (key: key($0), family: $0) }
            .sorted { $0.key < $1.key }
            .map(\.family)
    }

    /// A style's name in a submenu: "Plain", or its bits' names in order.
    public static func name(ofStyle style: Int16) -> String {
        let names = ["Bold", "Italic", "Underline", "Outline", "Shadow", "Condensed", "Extended"]
        let set = names.enumerated().filter { style & (1 << Int16($0.offset)) != 0 }.map(\.element)
        return set.isEmpty ? "Plain" : set.joined(separator: " ")
    }
}

/// A submenu of a family's styles, for C to make a menu of.
public struct FontSubmenu: Equatable, Sendable {
    public var menuID: Int16
    public var family: FontMenuFamily
}

/// What CreateStandardFontMenu was asked, which UpdateStandardFontMenu does
/// again.
public struct StandardFontMenu: Equatable, Sendable {
    /// The Font Manager's generation when the items were made.
    public var generation: UInt32
    /// The item the fonts were put after.
    public var after: Int
    /// The first submenu's ID; nil for a menu with no submenus.
    public var firstSubmenuID: Int16?
    /// The submenus there are.
    public var submenuIDs: [Int16] = []
}

extension MenuModel {

    /// Puts an item for each family after an item number. With an ID to start
    /// from, a family of several styles gets a submenu, each ID one more than
    /// the last; answers the submenus to make. IDs that run out give no more.
    public func insertFonts(_ families: [FontMenuFamily], after: Int, firstSubmenuID: Int16?, generation: UInt32) -> [FontSubmenu] {
        let shown = FontMenuFamily.shown(families)
        var items: [MenuItem] = [], submenus: [FontSubmenu] = []
        var next = firstSubmenuID
        for family in shown {
            var item = MenuModel.plainItem(family.name)
            if family.styles.count > 1, let menuID = next {
                item.submenuID = menuID
                submenus.append(FontSubmenu(menuID: menuID, family: family))
                next = menuID == .max ? nil : menuID + 1
            }
            items.append(item)
        }
        let first = insert(items, after: after)
        for (offset, family) in shown.enumerated() { setChoice(FontChoice(family: family.number), of: first + offset) }
        standardFonts = StandardFontMenu(generation: generation, after: first - 1, firstSubmenuID: firstSubmenuID,
                                         submenuIDs: submenus.map(\.menuID))
        return submenus
    }

    /// Puts an item for each of a family's styles in a submenu.
    public func insertStyles(of family: FontMenuFamily) {
        let first = insert(family.styles.map { MenuModel.plainItem(Array(FontMenuFamily.name(ofStyle: $0).utf8)) }, after: count)
        for (offset, style) in family.styles.enumerated() {
            setChoice(FontChoice(family: family.number, style: style), of: first + offset)
            self[first + offset].style = MenuItemStyle(rawValue: UInt8(truncatingIfNeeded: style))
        }
    }

    /// The numbers of the items that stand for fonts, wherever the program's
    /// own items have moved them.
    public var fontItems: [Int] { references.indices.filter { references[$0].fontChoice != nil }.map { $0 + 1 } }

    /// The font an item stands for, if it was made for one.
    public func fontChoice(of item: Int) -> FontChoice? { contains(item) ? references(of: item).fontChoice : nil }

    /// Checks the items of one family, and no other font's.
    public func checkFont(_ family: Int16?) {
        for item in fontItems { self[item].mark = family != nil && fontChoice(of: item)?.family == family ? .checkmark : .none }
    }

    private func setChoice(_ choice: FontChoice, of item: Int) {
        var kept = references(of: item)
        kept.fontChoice = choice
        setReferences(kept, of: item)
    }
}
