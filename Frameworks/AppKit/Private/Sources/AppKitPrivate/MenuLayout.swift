// A menu's rows as they are shown: their heights and places from the top,
// the width they need, the row under a point, and how far a menu taller than
// its room is scrolled. Hidden items are left out by whoever makes the rows.

/// One shown row of a menu.
public struct MenuRow: Equatable {
    public var title: String
    public var isSeparator: Bool
    public var isEnabled: Bool
    public var hasSubmenu: Bool
    public var indentation: Int
    /// The key equivalent as shown, or empty.
    public var keyText: String

    public init(title: String, isSeparator: Bool = false, isEnabled: Bool = true, hasSubmenu: Bool = false, indentation: Int = 0,
                keyText: String = "") {
        (self.title, self.isSeparator, self.isEnabled, self.hasSubmenu) = (title, isSeparator, isEnabled, hasSubmenu)
        (self.indentation, self.keyText) = (indentation, keyText)
    }

    /// Whether the row can be highlighted and chosen.
    public var isChoosable: Bool { !isSeparator && isEnabled }
}

/// The modifier flags of `NSEvent.ModifierFlags` that key equivalents use.
public enum KeyModifier {
    public static let capsLock: UInt = 1 << 16
    public static let shift: UInt = 1 << 17
    public static let control: UInt = 1 << 18
    public static let option: UInt = 1 << 19
    public static let command: UInt = 1 << 20
    public static let numericPad: UInt = 1 << 21
    public static let help: UInt = 1 << 22
    public static let function: UInt = 1 << 23
}

public struct MenuLayout {
    /// The height of a separator's row.
    public static let separatorHeight = 11.0
    /// The space above the first row and below the last.
    public static let inset = 5.0
    /// The least height of an item's row.
    /// QUIRK: rows are 24 points high with the menu font, and grow with a larger font by its line height plus 5. Observed through NSMenu.size on macOS 27.0.1 (34 for one item, 58 for two, 39 for one item in a 20 point font); pinned by MenuLayoutTests.
    public static let minimumRowHeight = 24.0
    /// The width of an empty menu.
    public static let emptyWidth = 16.0
    /// The room around the titles: the state column before them and the margin after.
    public static let titleMargins = 32.0
    /// The room a key equivalent takes past its own width.
    public static let keyMargin = 24.0
    /// The room a submenu's arrow takes.
    public static let arrowWidth = 31.0
    /// How far each indentation level moves a title.
    public static let indentationStep = 12.0

    public var rows: [MenuRow]
    public var rowHeight: Double
    /// The highlighted row, if any.
    public var highlighted: Int?
    /// How far the rows are scrolled up, for a menu taller than its room.
    public var scroll = 0.0

    /// The rows, with item rows sized for a font of the line height.
    public init(rows: [MenuRow], lineHeight: Double = 0) {
        self.rows = rows
        rowHeight = max(MenuLayout.minimumRowHeight, (lineHeight.rounded(.up)) + 5)
    }

    public func height(of row: MenuRow) -> Double { row.isSeparator ? MenuLayout.separatorHeight : rowHeight }

    /// The rows' top edges, from the menu's top, unscrolled.
    public func rowTops() -> [Double] {
        var y = MenuLayout.inset
        return rows.map { row in
            defer { y += height(of: row) }
            return y
        }
    }

    /// The height of every row with the insets.
    public var contentHeight: Double { rows.reduce(2 * MenuLayout.inset) { $0 + height(of: $1) } }

    /// The row under a point measured down from the menu's top, if it is one that can be chosen.
    public func row(atY y: Double) -> Int? {
        let y = y + scroll
        for (index, top) in rowTops().enumerated() where y >= top && y < top + height(of: rows[index]) {
            return rows[index].isChoosable ? index : nil
        }
        return nil
    }

    /// The width the rows need: titles with their indentation, the state column and margin, and the key
    /// equivalents or submenu arrows. `measure` gives a text's width in the menu's font.
    /// QUIRK: an empty menu is 16 wide; otherwise the widest title plus 32, plus the widest key equivalent and 24
    /// or 31 for a submenu's arrow, rounded up. Observed through NSMenu.size on macOS 27.0.1; pinned by MenuLayoutTests.
    public func neededWidth(measure: (String) -> Double) -> Double {
        var titles = 0.0, trailing = 0.0
        for row in rows where !row.isSeparator {
            titles = max(titles, measure(row.title) + Double(row.indentation) * MenuLayout.indentationStep)
            if !row.keyText.isEmpty { trailing = max(trailing, measure(row.keyText) + MenuLayout.keyMargin) }
            if row.hasSubmenu { trailing = max(trailing, MenuLayout.arrowWidth) }
        }
        guard rows.contains(where: { !$0.isSeparator }) else { return MenuLayout.emptyWidth }
        return (MenuLayout.titleMargins + titles + trailing).rounded(.up)
    }

    /// Scrolls so that a row shows in a view of the height.
    public mutating func reveal(_ index: Int, viewHeight: Double) {
        let tops = rowTops()
        guard tops.indices.contains(index) else { return }
        let top = tops[index], bottom = top + height(of: rows[index])
        if top - scroll < MenuLayout.inset { scroll = max(0, top - MenuLayout.inset) }
        if bottom - scroll > viewHeight - MenuLayout.inset { scroll = min(contentHeight - viewHeight, bottom - viewHeight + MenuLayout.inset) }
    }

    /// Scrolls by an amount, as far as the rows go.
    public mutating func scroll(by delta: Double, viewHeight: Double) {
        scroll = max(0, min(max(0, contentHeight - viewHeight), scroll + delta))
    }

    /// The text a key equivalent shows: its modifiers' symbols, then the key. An uppercase letter is typed with shift.
    public static func keyEquivalentText(_ key: String, modifiers: UInt) -> String {
        guard !key.isEmpty else { return "" }
        var text = ""
        if modifiers & KeyModifier.control != 0 { text += "⌃" }
        if modifiers & KeyModifier.option != 0 { text += "⌥" }
        if modifiers & KeyModifier.shift != 0 || (key.count == 1 && key.uppercased() == key && key.lowercased() != key) { text += "⇧" }
        if modifiers & KeyModifier.command != 0 { text += "⌘" }
        let names: [String: String] = ["\r": "↩", "\u{1b}": "⎋", "\t": "⇥", "\u{8}": "⌫", "\u{7f}": "⌫", " ": "Space",
                                       "\u{F700}": "↑", "\u{F701}": "↓", "\u{F702}": "←", "\u{F703}": "→"]
        return text + (names[key] ?? key.uppercased())
    }
}

/// Whether a key press is an item's key equivalent.
public enum KeyEquivalentMatch {
    /// The modifiers that have to match exactly; the others (shift, caps lock, numeric pad, function, help) do not count.
    /// QUIRK: shift is not compared, in either direction: an item "s" with the command key matches a key press of s with
    /// command and shift, and an item "s" with command and shift matches s with command alone. Observed by calling
    /// performKeyEquivalent: on a menu with events of each combination on macOS 27.0.1; pinned by MenuTests.
    public static let compared: UInt = KeyModifier.control | KeyModifier.option | KeyModifier.command

    /// Whether the item's key and modifiers match the event's key (its characters ignoring modifiers) and modifiers.
    public static func matches(itemKey: String, itemModifiers: UInt, eventKey: String, eventModifiers: UInt) -> Bool {
        guard !itemKey.isEmpty, itemKey == eventKey else { return false }
        return itemModifiers & compared == eventModifiers & compared
    }
}
