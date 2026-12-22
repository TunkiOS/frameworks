#if os(macOS)
import Foundation

private let maximumIndentation = 15

private enum MenuItemState {
    nonisolated(unsafe) static var usesUserKeyEquivalents = true
}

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
    private var itemIdentifier: NSUserInterfaceItemIdentifier?
    private var itemAttributedTitle: NSAttributedString?
    private var itemSubtitle: String?
    private var itemLocalizesKey = true
    private var itemMirrorsKey = true
    private var itemImage: NSImage?
    private var itemImageVisibility = NSMenuItem.ImageVisibility(rawValue: 0)!
    private var itemOnImage: NSImage?
    private var itemOffImage: NSImage?
    private var itemMixedImage: NSImage?
    private var itemAlternate = false
    private var itemView: NSView?
    private var itemBadge: NSMenuItemBadge?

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

    /// Makes an item from an archive, with the keys a nib writes.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init()
        itemSeparator = coder.decodeBool(forKey: "NSIsSeparator")
        itemTitle = coder.decodeObject(of: NSString.self, forKey: "NSTitle") as String? ?? ""
        itemIdentifier = (coder.decodeObject(of: NSString.self, forKey: "NSMenuItemIdentifier") as String?).map { NSUserInterfaceItemIdentifier(rawValue: $0) }
        itemKeyEquivalent = coder.decodeObject(of: NSString.self, forKey: "NSKeyEquiv") as String? ?? ""
        if coder.containsValue(forKey: "NSKeyEquivModMask") {
            itemModifierMask = NSEvent.ModifierFlags(rawValue: UInt(truncatingIfNeeded: coder.decodeInteger(forKey: "NSKeyEquivModMask")))
        }
        itemEnabled = !coder.decodeBool(forKey: "NSIsDisabled") && !itemSeparator
        itemHidden = coder.decodeBool(forKey: "NSIsHidden")
        itemTag = coder.decodeInteger(forKey: "NSTag")
        itemState = NSControl.StateValue(rawValue: coder.decodeInteger(forKey: "NSState")) ?? .off
        itemAction = (coder.decodeObject(of: NSString.self, forKey: "NSAction") as String?).map(NSSelectorFromString)
        target = coder.decodeObject(forKey: "NSTarget") as AnyObject?
        itemRepresentedObject = coder.decodeObject(forKey: "NSRepObject") as AnyObject?
        itemImage = coder.decodeObject(of: NSImage.self, forKey: "NSImage")
        itemToolTip = coder.decodeObject(of: NSString.self, forKey: "NSToolTip") as String?
        itemIndentation = min(max(coder.decodeInteger(forKey: "NSIndent"), 0), maximumIndentation)
        itemOnImage = coder.decodeObject(of: NSImage.self, forKey: "NSOnImage")
        itemMixedImage = coder.decodeObject(of: NSImage.self, forKey: "NSMixedImage")
        if let submenu = coder.decodeObject(of: NSMenu.self, forKey: "NSSubmenu") { itemSubmenu = submenu }
    }

    /// Writes the item with the keys a nib uses.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        if let menu { coder.encodeConditionalObject(menu, forKey: "NSMenu") }
        if itemSeparator { coder.encode(true, forKey: "NSIsSeparator") }
        if !itemEnabled && !itemSeparator { coder.encode(true, forKey: "NSIsDisabled") }
        if itemHidden { coder.encode(true, forKey: "NSIsHidden") }
        coder.encode(itemTitle as NSString, forKey: "NSTitle")
        if let itemIdentifier { coder.encode(itemIdentifier.rawValue as NSString, forKey: "NSMenuItemIdentifier") }
        coder.encode(itemKeyEquivalent as NSString, forKey: "NSKeyEquiv")
        coder.encode(Int(bitPattern: itemModifierMask.rawValue), forKey: "NSKeyEquivModMask")
        coder.encode(Int(Int32.max), forKey: "NSMnemonicLoc")
        if let itemOnImage { coder.encode(itemOnImage, forKey: "NSOnImage") }
        if let itemMixedImage { coder.encode(itemMixedImage, forKey: "NSMixedImage") }
        if let itemImage { coder.encode(itemImage, forKey: "NSImage") }
        if let itemAction { coder.encode(NSStringFromSelector(itemAction) as NSString, forKey: "NSAction") }
        if let target { coder.encodeConditionalObject(target, forKey: "NSTarget") }
        if itemTag != 0 { coder.encode(itemTag, forKey: "NSTag") }
        if itemState != .off { coder.encode(itemState.rawValue, forKey: "NSState") }
        if let itemRepresentedObject { coder.encode(itemRepresentedObject, forKey: "NSRepObject") }
        if let itemToolTip { coder.encode(itemToolTip as NSString, forKey: "NSToolTip") }
        if itemIndentation != 0 { coder.encode(itemIndentation, forKey: "NSIndent") }
        if let itemSubmenu { coder.encode(itemSubmenu, forKey: "NSSubmenu") }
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

    /// The menu the item is in; set by the menu. Read and set through `menu` (UnretainedReferences.m).
    @objc(_compatItemMenu) private weak var menuRef: NSMenu?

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
        @objc(isHiddenOrHasHiddenAncestor) get { itemHidden || (parent?.isHiddenOrHasHiddenAncestor ?? false) }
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

    /// The item of the supermenu that opens the menu this item is in; read through `parentItem` (UnretainedReferences.m).
    @objc(_compatItemParent) private var parentItemLookup: NSMenuItem? {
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

    /// Whether user key equivalents replace the items' own.
    @objc class var usesUserKeyEquivalents: Bool {
        get { MenuItemState.usesUserKeyEquivalents }
        set { MenuItemState.usesUserKeyEquivalents = newValue }
    }

    /// Empty: the user's key equivalents are not read.
    @objc var userKeyEquivalent: String { "" }

    /// The identifier.
    @objc var identifier: NSUserInterfaceItemIdentifier? {
        get { itemIdentifier }
        set { itemIdentifier = newValue }
    }

    /// The title with attributes.
    @objc var attributedTitle: NSAttributedString? {
        get { itemAttributedTitle }
        set {
            itemAttributedTitle = newValue?.copy() as? NSAttributedString
            menu?.itemChanged(self)
        }
    }

    /// The second line.
    @objc var subtitle: String? {
        get { itemSubtitle }
        set {
            itemSubtitle = newValue
            menu?.itemChanged(self)
        }
    }

    /// Whether the key equivalent follows the keyboard layout.
    @objc var allowsAutomaticKeyEquivalentLocalization: Bool {
        get { itemLocalizesKey }
        set { itemLocalizesKey = newValue }
    }

    /// Whether the key equivalent is mirrored right to left.
    @objc var allowsAutomaticKeyEquivalentMirroring: Bool {
        get { itemMirrorsKey }
        set { itemMirrorsKey = newValue }
    }

    /// The image.
    @objc var image: NSImage? {
        get { itemImage }
        set {
            itemImage = newValue
            menu?.itemChanged(self)
        }
    }

    /// The badge beside the title, or nil.
    /// QUIRK: though declared copy, the badge given is kept itself; observed on macOS 27.0.1 through NSMenuItem.badge, pinned by ListControlTests.
    @objc var badge: NSMenuItemBadge? {
        get { itemBadge }
        set {
            itemBadge = newValue
            menu?.itemChanged(self)
        }
    }

    /// Sets the title from the string, each single ampersand taken out and each double one made single.
    /// QUIRK: the ampersand marks no mnemonic; it is only taken out of the title. Observed on macOS 27.0.1 through NSMenuItem.setTitleWithMnemonic(_:), pinned by ListControlTests.
    @objc(setTitleWithMnemonic:) func setTitleWithMnemonic(_ stringWithAmpersand: String) {
        var title = ""
        var pending = false
        for character in stringWithAmpersand {
            if character == "&", !pending {
                pending = true
                continue
            }
            pending = false
            title.append(character)
        }
        self.title = title
    }

    /// New items for the system's writing tools: one item whose submenu holds the tools in groups, each tool sending showWritingTools: with its tag.
    /// QUIRK: each call makes new items; observed on macOS 27.0.1 through NSMenuItem.writingToolsItems, pinned by ListControlTests.
    @objc class var writingToolsItems: [NSMenuItem] {
        let submenu = NSMenu(title: "")
        for group in WritingToolsMenu.groups {
            if submenu.numberOfItems > 0 { submenu.addItem(.separator()) }
            for (title, tag) in group {
                let item = NSMenuItem(title: title, action: WritingToolsMenu.action, keyEquivalent: "")
                item.tag = tag
                submenu.addItem(item)
            }
        }
        let item = NSMenuItem(title: "Writing Tools", action: #selector(NSMenu.submenuAction(_:)), keyEquivalent: "")
        item.submenu = submenu
        return [item]
    }

    /// Whether the image shows.
    @objc var preferredImageVisibility: NSMenuItem.ImageVisibility {
        get { itemImageVisibility }
        set { itemImageVisibility = newValue }
    }

    /// The on state's image; nil until one is set.
    @objc var onStateImage: NSImage! {
        get { itemOnImage }
        set { itemOnImage = newValue }
    }

    /// The off state's image.
    @objc var offStateImage: NSImage? {
        get { itemOffImage }
        set { itemOffImage = newValue }
    }

    /// The mixed state's image; nil until one is set.
    @objc var mixedStateImage: NSImage! {
        get { itemMixedImage }
        set { itemMixedImage = newValue }
    }

    /// Whether the item is an alternate of the one before.
    @objc(alternate) var isAlternate: Bool {
        @objc(isAlternate) get { itemAlternate }
        set { itemAlternate = newValue }
    }

    /// The view shown in place of the title.
    @objc var view: NSView? {
        get { itemView }
        set { itemView = newValue }
    }

    /// Whether a tracked menu has the item highlighted.
    @objc(highlighted) var isHighlighted: Bool { @objc(isHighlighted) get { menu?.highlightedItem === self } }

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
        copy.itemIdentifier = itemIdentifier
        copy.itemAttributedTitle = itemAttributedTitle
        copy.itemSubtitle = itemSubtitle
        copy.itemImage = itemImage
        copy.itemOnImage = itemOnImage
        copy.itemOffImage = itemOffImage
        copy.itemMixedImage = itemMixedImage
        copy.itemAlternate = itemAlternate
        if let submenu = itemSubmenu, let menuCopy = submenu.copy() as? NSMenu {
            copy.itemSubmenu = menuCopy
            menuCopy.supermenu = nil
        }
        return copy
    }
}
/// The tools the writing tools submenu lists, in their groups, with the tags their items carry.
private enum WritingToolsMenu {
    /// The action every tool sends.
    static let action = Selector(("showWritingTools:"))
    /// The groups, separated in the submenu.
    static let groups: [[(String, Int)]] = [
        [("Show Writing Tools", 0)],
        [("Proofread", 1), ("Rewrite", 2)],
        [("Make Friendly", 11), ("Make Professional", 12), ("Make Concise", 13)],
        [("Summarize", 21), ("Create Key Points", 22), ("Make List", 23), ("Make Table", 24)],
        [("Compose\u{2026}", 201)],
    ]
}
#endif
