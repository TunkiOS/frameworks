// A menu as a platform layer's desktop service takes it: a tree of items that
// each carry a number, which the platform reports back when the person
// chooses the item. The number stands for the item's path of indexes through
// the application's menus, which is how AppKit finds it again.

/// One item of a menu as the platform takes it.
public struct PlatformMenuNode: Equatable, Sendable {
    /// The number the platform reports when the item is chosen; zero for an item that cannot be chosen.
    public var tag: UInt32
    public var title: String
    /// The key, or nil for none.
    public var keyEquivalent: String?
    /// The platform's modifier bits for the key.
    public var modifiers: UInt32
    public var isEnabled: Bool
    public var isChecked: Bool
    public var isSeparator: Bool
    public var children: [PlatformMenuNode]

    public init(tag: UInt32, title: String, keyEquivalent: String?, modifiers: UInt32, isEnabled: Bool, isChecked: Bool,
                isSeparator: Bool, children: [PlatformMenuNode]) {
        (self.tag, self.title, self.keyEquivalent, self.modifiers) = (tag, title, keyEquivalent, modifiers)
        (self.isEnabled, self.isChecked, self.isSeparator, self.children) = (isEnabled, isChecked, isSeparator, children)
    }
}

/// A menu made into the platform's form, with the paths its numbers stand for.
public struct PlatformMenu: Equatable, Sendable {
    public var items: [PlatformMenuNode]
    /// The path of indexes (counting hidden items) of the item each number names.
    public var paths: [UInt32: [Int]]

    /// Makes the platform's form of the entries. Hidden items are left out; separators and items with a submenu
    /// get no number.
    public init(entries: [MenuBarEntry]) {
        var next: UInt32 = 1
        var paths: [UInt32: [Int]] = [:]
        func convert(_ entries: [MenuBarEntry], prefix: [Int]) -> [PlatformMenuNode] {
            entries.enumerated().compactMap { index, entry in
                guard !entry.isHidden else { return nil }
                let path = prefix + [index]
                let children = entry.submenu.map { convert($0, prefix: path) } ?? []
                var tag: UInt32 = 0
                if !entry.isSeparator, entry.submenu == nil {
                    tag = next
                    next += 1
                    paths[tag] = path
                }
                return PlatformMenuNode(tag: tag, title: entry.title, keyEquivalent: entry.keyEquivalent.isEmpty ? nil : entry.keyEquivalent,
                                        modifiers: PlatformModifiers.platformBits(entry.keyEquivalentModifierMask),
                                        isEnabled: entry.isEnabled, isChecked: entry.state == 1, isSeparator: entry.isSeparator, children: children)
            }
        }
        items = convert(entries, prefix: [])
        self.paths = paths
    }
}
