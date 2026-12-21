// The main menu as a menu bar reads it: the application menu first, titled
// with the application's name, then the other menus as the application built
// them, each item with what the bar shows of it. A platform backend that
// draws a menu bar reads this and sends back the item the user chose.

/// One item of the menu bar's tree.
public struct MenuBarEntry: Equatable {
    public var title: String
    public var isSeparator: Bool
    public var isHidden: Bool
    public var isEnabled: Bool
    /// `NSControl.StateValue`: on 1, off 0, mixed -1.
    public var state: Int
    public var keyEquivalent: String
    public var keyEquivalentModifierMask: UInt
    /// The entries of the item's submenu, if it has one.
    public var submenu: [MenuBarEntry]?

    public init(title: String, isSeparator: Bool = false, isHidden: Bool = false, isEnabled: Bool = true, state: Int = 0,
                keyEquivalent: String = "", keyEquivalentModifierMask: UInt = KeyModifier.command, submenu: [MenuBarEntry]? = nil) {
        (self.title, self.isSeparator, self.isHidden, self.isEnabled, self.state) = (title, isSeparator, isHidden, isEnabled, state)
        (self.keyEquivalent, self.keyEquivalentModifierMask, self.submenu) = (keyEquivalent, keyEquivalentModifierMask, submenu)
    }
}

public enum MenuBarModel {
    /// How deep the tree is followed: a menu inside itself goes no deeper.
    public static let maximumDepth = 16

    /// The application's name, which titles its application menu: the first of the bundle's name, display name
    /// and executable that is there, or "Application".
    public static func applicationName(_ value: (String) -> String?) -> String {
        for key in ["CFBundleName", "CFBundleDisplayName", "CFBundleExecutable"] {
            if let name = value(key), !name.isEmpty { return name }
        }
        return "Application"
    }

    /// The title the bar shows for a top-level item: its own, else its submenu's; the application menu's is the
    /// application's name when it has neither.
    public static func barTitle(itemTitle: String, submenuTitle: String?, index: Int, applicationName: String) -> String {
        let title = itemTitle.isEmpty ? (submenuTitle ?? "") : itemTitle
        return index == 0 && title.isEmpty ? applicationName : title
    }

    /// The item at a path of indexes through the tree, if there is one.
    public static func entry(at path: [Int], in entries: [MenuBarEntry]) -> MenuBarEntry? {
        guard let first = path.first, entries.indices.contains(first) else { return nil }
        let entry = entries[first]
        return path.count == 1 ? entry : entry.submenu.flatMap { self.entry(at: Array(path.dropFirst()), in: $0) }
    }
}
