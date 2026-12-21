#if os(macOS)
import Foundation

private let maximumIndentation = 15

@objc @implementation
extension NSMenuItem {
    private var itemTitle = "NSMenuItem"
    private var itemAction: Selector?
    private var itemKeyEquivalent = ""
    private var itemModifierMask: NSEvent.ModifierFlags = .command
    private var itemAllowsWhenHidden = false
    private var itemTag = 0
    private var itemState: NSControl.StateValue = .off
    private var itemEnabled = true
    private var itemHidden = false
    private var itemSeparator = false
    private var itemSectionHeader = false
    private var itemSubmenu: NSMenu?
    private var itemRepresentedObject: AnyObject?
    private var itemIndentation = 0
    private var itemToolTip: String?

    /// Makes an item titled "NSMenuItem" with no action and no key equivalent.
    /// QUIRK: a plain init gives the title "NSMenuItem", as the class name; observed by reading the title of NSMenuItem() on macOS 27.0.1, pinned by MenuTests.
    @objc override init() { super.init() }

    /// Makes an item with the title, action and key equivalent.
    @objc(initWithTitle:action:keyEquivalent:)
    init(title string: String, action selector: Selector?, keyEquivalent charCode: String) {
        super.init()
        itemTitle = string
        itemAction = selector
        itemKeyEquivalent = charCode
    }

    /// A separator: no title, never enabled.
    @objc(separatorItem) class func separator() -> NSMenuItem {
        let item = NSMenuItem(title: "", action: nil, keyEquivalent: "")
        item.itemSeparator = true
        item.itemEnabled = false
        return item
    }

    /// A heading with the title; unlike a separator it stays enabled.
    /// QUIRK: a section header reports isEnabled as true; observed on macOS 27.0.1, pinned by MenuTests.
    @objc(sectionHeaderWithTitle:) class func __sectionHeader(withTitle title: String) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        item.itemSectionHeader = true
        return item
    }

    /// The menu the item is in; set by the menu.
    @objc weak var menu: NSMenu?

    /// The title.
    @objc var title: String {
        get { itemTitle }
        set {
            guard newValue != itemTitle else { return }
            itemTitle = newValue
            menu?.itemChanged(self)
        }
    }

    /// The action sent when the item is chosen.
    @objc var action: Selector? {
        get { itemAction }
        set { itemAction = newValue }
    }

    /// The object the action goes to; weak.
    @objc weak var target: AnyObject?

    /// The key that chooses the item.
    @objc var keyEquivalent: String {
        get { itemKeyEquivalent }
        set {
            guard newValue != itemKeyEquivalent else { return }
            itemKeyEquivalent = newValue
            menu?.itemChanged(self)
        }
    }

    /// The modifiers of the key equivalent.
    @objc var keyEquivalentModifierMask: NSEvent.ModifierFlags {
        get { itemModifierMask }
        set {
            guard newValue != itemModifierMask else { return }
            itemModifierMask = newValue
            menu?.itemChanged(self)
        }
    }

    /// Whether the key equivalent works while the item is hidden.
    @objc var allowsKeyEquivalentWhenHidden: Bool {
        get { itemAllowsWhenHidden }
        set { itemAllowsWhenHidden = newValue }
    }

    /// The tag.
    @objc var tag: Int {
        get { itemTag }
        set { itemTag = newValue }
    }

    /// Check mark, dash or none.
    @objc var state: NSControl.StateValue {
        get { itemState }
        set {
            guard newValue != itemState else { return }
            itemState = newValue
            menu?.itemChanged(self)
        }
    }

    /// Whether the item can be chosen.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { itemEnabled }
        set {
            guard newValue != itemEnabled else { return }
            itemEnabled = newValue
            menu?.itemChanged(self)
        }
    }

    /// Whether the item is hidden.
    @objc(hidden) var isHidden: Bool {
        @objc(isHidden) get { itemHidden }
        set {
            guard newValue != itemHidden else { return }
            itemHidden = newValue
            menu?.itemChanged(self)
        }
    }

    /// Whether this item or the item that opens its menu, or one above that, is hidden.
    @objc(hiddenOrHasHiddenAncestor) var isHiddenOrHasHiddenAncestor: Bool {
        @objc(isHiddenOrHasHiddenAncestor) get { itemHidden || (parentItem?.isHiddenOrHasHiddenAncestor ?? false) }
    }

    /// Whether the item is a separator.
    @objc(separatorItem) var isSeparatorItem: Bool { @objc(isSeparatorItem) get { itemSeparator } }

    /// Whether the item is a section header.
    @objc(sectionHeader) var isSectionHeader: Bool { @objc(isSectionHeader) get { itemSectionHeader } }

    /// The menu the item opens. The menu's supermenu becomes the menu this item is in.
    @objc var submenu: NSMenu? {
        get { itemSubmenu }
        set {
            guard newValue !== itemSubmenu else { return }
            itemSubmenu?.supermenu = nil
            itemSubmenu = newValue
            newValue?.supermenu = menu
            menu?.itemChanged(self)
        }
    }

    /// Whether the item has a submenu.
    @objc var hasSubmenu: Bool { itemSubmenu != nil }

    /// The item of the supermenu that opens the menu this item is in.
    @objc(parentItem) var parentItem: NSMenuItem? {
        guard let supermenu = menu?.supermenu else { return nil }
        return supermenu.items.first { $0.submenu === menu }
    }

    /// The object the program ties to the item.
    @objc var representedObject: Any? {
        get { itemRepresentedObject }
        set { itemRepresentedObject = newValue as AnyObject? }
    }

    /// The indentation, clamped between 0 and 15.
    /// QUIRK: a level above 15 is kept as 15; observed on macOS 27.0.1, pinned by MenuTests. A negative level raises an exception there; it is kept as 0 here.
    @objc var indentationLevel: Int {
        get { itemIndentation }
        set {
            let level = min(max(newValue, 0), maximumIndentation)
            guard level != itemIndentation else { return }
            itemIndentation = level
            menu?.itemChanged(self)
        }
    }

    /// The tool tip.
    @objc var toolTip: String? {
        get { itemToolTip }
        set {
            guard newValue != itemToolTip else { return }
            itemToolTip = newValue
            menu?.itemChanged(self)
        }
    }

    /// A copy with the same values in no menu, and a copy of the submenu.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = NSMenuItem(title: itemTitle, action: itemAction, keyEquivalent: itemKeyEquivalent)
        copy.target = target
        copy.itemModifierMask = itemModifierMask
        copy.itemAllowsWhenHidden = itemAllowsWhenHidden
        copy.itemTag = itemTag
        copy.itemState = itemState
        copy.itemEnabled = itemEnabled
        copy.itemHidden = itemHidden
        copy.itemSeparator = itemSeparator
        copy.itemSectionHeader = itemSectionHeader
        copy.itemRepresentedObject = itemRepresentedObject
        copy.itemIndentation = itemIndentation
        copy.itemToolTip = itemToolTip
        if let submenu = itemSubmenu, let menuCopy = submenu.copy() as? NSMenu {
            copy.itemSubmenu = menuCopy
            menuCopy.supermenu = nil
        }
        return copy
    }

    /// Makes an item from an archive: its title, key equivalent and modifiers,
    /// action, target, tag, state, flags and submenu.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init()
        itemSeparator = coder.decodeBool(forKey: "NSIsSeparator")
        itemTitle = coder.decodeObject(forKey: "NSTitle") as? String ?? ""
        itemKeyEquivalent = coder.decodeObject(forKey: "NSKeyEquiv") as? String ?? ""
        if coder.containsValue(forKey: "NSKeyEquivModMask") {
            itemModifierMask = NSEvent.ModifierFlags(rawValue: UInt(truncatingIfNeeded: coder.decodeInteger(forKey: "NSKeyEquivModMask")))
        }
        itemEnabled = !coder.decodeBool(forKey: "NSIsDisabled") && !itemSeparator
        itemHidden = coder.decodeBool(forKey: "NSIsHidden")
        itemTag = coder.decodeInteger(forKey: "NSTag")
        itemState = NSControl.StateValue(rawValue: coder.decodeInteger(forKey: "NSState")) ?? .off
        itemAction = (coder.decodeObject(forKey: "NSAction") as? String).map { NSSelectorFromString($0) }
        target = coder.decodeObject(forKey: "NSTarget") as AnyObject?
        itemRepresentedObject = coder.decodeObject(forKey: "NSRepObject") as AnyObject?
        itemToolTip = coder.decodeObject(forKey: "NSToolTip") as? String
        if let submenu = coder.decodeObject(forKey: "NSSubmenu") as? NSMenu { self.submenu = submenu }
    }
}
#endif
