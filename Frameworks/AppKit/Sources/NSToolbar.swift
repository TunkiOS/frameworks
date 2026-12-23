#if os(macOS)
import Foundation
import ObjectiveC

/// The key a window's toolbar is kept under.
nonisolated(unsafe) private var windowToolbarKey: UInt8 = 0

/// The configuration dictionary's keys.
private enum ConfigurationKey {
    static let displayMode = "TB Display Mode"
    static let iconSizeMode = "TB Icon Size Mode"
    static let sizeMode = "TB Size Mode"
    static let isShown = "TB Is Shown"
    static let itemIdentifiers = "TB Item Identifiers"
}

private final class ToolbarState {
    var identifier = ""
    var items: [NSToolbarItem] = []
    var loaded = false
    weak var delegate: NSToolbarDelegate?
    var visible = false
    var displayMode = NSToolbar.DisplayMode.iconAndLabel
    var sizeMode = NSToolbar.SizeMode.regular
    var selectedItemIdentifier: NSToolbarItem.Identifier?
    var allowsUserCustomization = false
    var allowsDisplayModeCustomization = true
    var allowsExtensionItems = false
    var autosavesConfiguration = false
    var centeredItemIdentifiers: Set<NSToolbarItem.Identifier> = []
    var showsBaselineSeparator = false
    var fullScreenAccessoryView: NSView?
    /// The items a nib made for the toolbar, by identifier, and those shown at first.
    var archived: [String: NSToolbarItem] = [:]
    var archivedDefaults: [NSToolbarItem] = []
}

@objc @implementation
extension NSToolbar {
    @nonobjc private var toolbar = ToolbarState()

    /// A toolbar with an identifier.
    @objc(initWithIdentifier:) init(identifier: NSToolbar.Identifier) {
        super.init()
        toolbar.identifier = identifier
    }

    /// A toolbar with an empty identifier.
    @objc override convenience init() {
        self.init(identifier: "")
    }

    /// The toolbar's identifier.
    @objc var identifier: NSToolbar.Identifier { toolbar.identifier }

    /// Makes the items; its notification methods are called as an observer.
    @objc weak var delegate: NSToolbarDelegate? {
        get { toolbar.delegate }
        set {
            let center = NotificationCenter.default
            if let old = toolbar.delegate { center.removeObserver(old, name: nil, object: self) }
            toolbar.delegate = newValue
            guard let delegate = newValue as? NSObject else { return }
            for (selector, name) in [("toolbarWillAddItem:", NSToolbar.willAddItemNotification),
                                     ("toolbarDidRemoveItem:", NSToolbar.didRemoveItemNotification)]
            where delegate.responds(to: NSSelectorFromString(selector)) {
                center.addObserver(delegate, selector: NSSelectorFromString(selector), name: name, object: self)
            }
        }
    }

    // MARK: Items

    /// The delegate's default items, the first time the toolbar is shown.
    @nonobjc private final func loadDefaultItems() {
        guard !toolbar.loaded else { return }
        toolbar.loaded = true
        for item in toolbar.archivedDefaults { add(item, at: toolbar.items.count) }
        guard toolbar.archivedDefaults.isEmpty else { return }
        let identifiers = toolbar.delegate?.toolbarDefaultItemIdentifiers?(self) ?? []
        for identifier in identifiers {
            if let item = makeItem(identifier) { add(item, at: toolbar.items.count) }
        }
    }

    /// Keeps the items a nib made for the toolbar.
    @nonobjc final func keepArchivedItems(_ items: [String: NSToolbarItem], shown: [NSToolbarItem]) {
        toolbar.archived = items
        toolbar.archivedDefaults = shown
    }

    /// The items a nib made for the toolbar, and those shown at first.
    @nonobjc final var archivedItems: (made: [String: NSToolbarItem], shown: [NSToolbarItem]) { (toolbar.archived, toolbar.archivedDefaults) }

    /// A nib's item, a standard item for the system's identifiers, else the delegate's.
    @nonobjc private final func makeItem(_ identifier: NSToolbarItem.Identifier) -> NSToolbarItem? {
        if let item = toolbar.archived[identifier.rawValue], !toolbar.items.contains(where: { $0 === item }) { return item }
        if let item = NibToolbar.space(identifier.rawValue) { return item }
        if Self.standardIdentifiers.contains(identifier.rawValue) {
            let item = NSToolbarItem(itemIdentifier: identifier)
            return item
        }
        return toolbar.delegate?.toolbar?(self, itemForItemIdentifier: identifier, willBeInsertedIntoToolbar: true)
    }

    /// The identifiers the toolbar makes items for itself.
    @nonobjc private static let standardIdentifiers: Set<String> = [
        "NSToolbarSpaceItem", "NSToolbarFlexibleSpaceItem", "NSToolbarSeparatorItem", "NSToolbarShowColorsItem",
        "NSToolbarShowFontsItem", "NSToolbarPrintItem", "NSToolbarToggleSidebarItem", "NSToolbarToggleInspectorItem",
        "NSToolbarCloudSharingItem", "NSToolbarSidebarTrackingSeparatorItemIdentifier",
        "NSToolbarInspectorTrackingSeparatorItemIdentifier", "NSToolbarCustomizeToolbarItem", "NSToolbarWritingToolsItem",
    ]

    /// Puts an item in, after telling observers it will be.
    @nonobjc private final func add(_ item: NSToolbarItem, at index: Int) {
        let index = max(0, min(index, toolbar.items.count))
        NotificationCenter.default.post(name: NSToolbar.willAddItemNotification, object: self,
                                        userInfo: [NSToolbarUserInfoKey.itemKey.rawValue: item, NSToolbarUserInfoKey.newIndexKey.rawValue: index])
        item.attach(to: self)
        toolbar.items.insert(item, at: index)
    }

    /// Takes an item out and tells observers.
    @nonobjc private final func remove(at index: Int) {
        // QUIRK: a removed item still names its toolbar, as the system's
        // did on macOS 27.0.1; pinned by ToolbarTests.
        let item = toolbar.items.remove(at: index)
        NotificationCenter.default.post(name: NSToolbar.didRemoveItemNotification, object: self,
                                        userInfo: [NSToolbarUserInfoKey.itemKey.rawValue: item])
    }

    /// Makes the item of the identifier and puts it at the index.
    /// QUIRK: an index past the end raises, as the system's did on macOS 27.0.1; pinned by ToolbarTests.
    @objc(insertItemWithItemIdentifier:atIndex:) func insertItem(withItemIdentifier itemIdentifier: NSToolbarItem.Identifier, at index: Int) {
        guard index >= 0, index <= toolbar.items.count else {
            NSException(name: .internalInconsistencyException, reason: "toolbar index \(index) is out of range", userInfo: nil).raise()
            return
        }
        guard let item = makeItem(itemIdentifier) else { return }
        add(item, at: index)
    }

    /// Removes the item at the index.
    @objc(removeItemAtIndex:) func removeItem(at index: Int) {
        guard toolbar.items.indices.contains(index) else { return }
        remove(at: index)
    }

    /// Removes the first item of the identifier.
    @objc(removeItemWithItemIdentifier:) func removeItem(identifier itemIdentifier: NSToolbarItem.Identifier) {
        guard let index = toolbar.items.firstIndex(where: { $0.itemIdentifier == itemIdentifier }) else { return }
        remove(at: index)
    }

    /// The items, in order.
    @objc var items: [NSToolbarItem] { toolbar.items }

    /// The items not hidden.
    @objc var visibleItems: [NSToolbarItem]? { toolbar.items.filter { !$0.isHidden } }

    /// The identifiers of the items; setting them keeps the items already
    /// there and makes the others.
    @objc var itemIdentifiers: [NSToolbarItem.Identifier] {
        get { toolbar.items.map(\.itemIdentifier) }
        set {
            toolbar.loaded = true
            for index in toolbar.items.indices.reversed() where !newValue.contains(toolbar.items[index].itemIdentifier) {
                remove(at: index)
            }
            var kept = toolbar.items
            var arranged: [NSToolbarItem] = []
            for identifier in newValue {
                if let index = kept.firstIndex(where: { $0.itemIdentifier == identifier }) {
                    arranged.append(kept.remove(at: index))
                } else if let item = makeItem(identifier) {
                    NotificationCenter.default.post(name: NSToolbar.willAddItemNotification, object: self,
                                                    userInfo: [NSToolbarUserInfoKey.itemKey.rawValue: item, NSToolbarUserInfoKey.newIndexKey.rawValue: arranged.count])
                    item.attach(to: self)
                    arranged.append(item)
                }
            }
            toolbar.items = arranged
        }
    }

    // MARK: Settings

    /// Whether the toolbar is shown.
    @objc(visible) var isVisible: Bool {
        @objc(isVisible) get { toolbar.visible }
        @objc(setVisible:) set { toolbar.visible = newValue }
    }

    /// Put in a window: shown, with its default items loaded the first time.
    @nonobjc final func attached() {
        toolbar.visible = true
        loadDefaultItems()
    }

    /// There is no customization sheet; nothing is shown.
    @objc(runCustomizationPalette:) func runCustomizationPalette(_ sender: Any?) {}

    /// Never: there is no customization sheet.
    @objc var customizationPaletteIsRunning: Bool { false }

    /// Icons and labels by default.
    @objc var displayMode: NSToolbar.DisplayMode {
        get { toolbar.displayMode }
        set { toolbar.displayMode = newValue }
    }

    /// The selected item's identifier.
    @objc var selectedItemIdentifier: NSToolbarItem.Identifier? {
        get { toolbar.selectedItemIdentifier }
        set { toolbar.selectedItemIdentifier = newValue }
    }

    /// Off by default.
    @objc var allowsUserCustomization: Bool {
        get { toolbar.allowsUserCustomization }
        set { toolbar.allowsUserCustomization = newValue }
    }

    /// On by default.
    @objc var allowsDisplayModeCustomization: Bool {
        get { toolbar.allowsDisplayModeCustomization }
        set { toolbar.allowsDisplayModeCustomization = newValue }
    }

    /// The identifiers of the items kept in the middle.
    @objc var centeredItemIdentifiers: Set<NSToolbarItem.Identifier> {
        get { toolbar.centeredItemIdentifiers }
        set { toolbar.centeredItemIdentifiers = newValue }
    }

    /// Off by default.
    @objc var autosavesConfiguration: Bool {
        get { toolbar.autosavesConfiguration }
        set { toolbar.autosavesConfiguration = newValue }
    }

    /// Validates each shown item that validates itself.
    @objc func validateVisibleItems() {
        guard toolbar.visible else { return }
        for item in toolbar.items where !item.isHidden && item.autovalidates { item.validate() }
    }

    /// Off by default.
    @objc var allowsExtensionItems: Bool {
        get { toolbar.allowsExtensionItems }
        set { toolbar.allowsExtensionItems = newValue }
    }

    /// Regular by default.
    @objc var sizeMode: NSToolbar.SizeMode {
        get { toolbar.sizeMode }
        set { toolbar.sizeMode = newValue }
    }

}

@objc(NSDeprecated) @implementation
extension NSToolbar {

    /// The one centered item's identifier, among the centered ones.
    @objc var centeredItemIdentifier: NSToolbarItem.Identifier? {
        get { toolbar.centeredItemIdentifiers.first }
        set { toolbar.centeredItemIdentifiers = newValue.map { [$0] } ?? [] }
    }

    /// Off by default; kept only as a setting.
    @objc var showsBaselineSeparator: Bool {
        get { toolbar.showsBaselineSeparator }
        set { toolbar.showsBaselineSeparator = newValue }
    }

    /// The display and size modes, whether the toolbar is shown, and the
    /// identifiers of its items once it has them.
    @objc(configurationDictionary) var configuration: [String: Any] {
        var configuration: [String: Any] = [
            ConfigurationKey.displayMode: NSNumber(value: toolbar.displayMode.rawValue),
            ConfigurationKey.iconSizeMode: NSNumber(value: toolbar.sizeMode.rawValue),
            ConfigurationKey.sizeMode: NSNumber(value: toolbar.sizeMode.rawValue),
            ConfigurationKey.isShown: NSNumber(value: toolbar.visible || !toolbar.loaded),
        ]
        if toolbar.loaded { configuration[ConfigurationKey.itemIdentifiers] = toolbar.items.map(\.itemIdentifier.rawValue) }
        return configuration
    }

    /// Takes the settings a configuration dictionary holds.
    @objc(setConfigurationFromDictionary:) func setConfiguration(_ configDict: [String: Any]) {
        if let mode = (configDict[ConfigurationKey.displayMode] as? NSNumber).flatMap({ NSToolbar.DisplayMode(rawValue: $0.uintValue) }) {
            toolbar.displayMode = mode
        }
        let size = configDict[ConfigurationKey.sizeMode] ?? configDict[ConfigurationKey.iconSizeMode]
        if let mode = (size as? NSNumber).flatMap({ NSToolbar.SizeMode(rawValue: $0.uintValue) }) { toolbar.sizeMode = mode }
        if let shown = configDict[ConfigurationKey.isShown] as? NSNumber { toolbar.visible = shown.boolValue }
        if let identifiers = configDict[ConfigurationKey.itemIdentifiers] as? [String] {
            itemIdentifiers = identifiers.map { NSToolbarItem.Identifier($0) }
        }
    }

    /// The view kept to show below the toolbar in full screen.
    @objc var fullScreenAccessoryView: NSView? {
        get { toolbar.fullScreenAccessoryView }
        set { toolbar.fullScreenAccessoryView = newValue }
    }

    /// Always 0; a height set is not kept.
    /// QUIRK: both heights read 0 after being set; observed on macOS 27.0.1, pinned by DeprecatedServicesTests.
    @objc var fullScreenAccessoryViewMinHeight: CGFloat {
        get { 0 }
        set {}
    }

    /// Always 0; a height set is not kept.
    @objc var fullScreenAccessoryViewMaxHeight: CGFloat {
        get { 0 }
        set {}
    }
}

@objc(NSToolbarSupport) @implementation
extension NSWindow {
    /// The window's toolbar, shown and loaded when it is set.
    @objc var toolbar: NSToolbar? {
        get { objc_getAssociatedObject(self, &windowToolbarKey) as? NSToolbar }
        set {
            objc_setAssociatedObject(self, &windowToolbarKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            newValue?.attached()
        }
    }

    /// Shows or hides the toolbar.
    @objc(toggleToolbarShown:) func toggleToolbarShown(_ sender: Any?) {
        guard let toolbar else { return }
        toolbar.isVisible.toggle()
    }

    /// Asks the toolbar for its customization sheet.
    @objc(runToolbarCustomizationPalette:) func runToolbarCustomizationPalette(_ sender: Any?) {
        toolbar?.runCustomizationPalette(sender)
    }
}
#endif
