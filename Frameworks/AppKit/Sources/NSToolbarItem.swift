#if os(macOS)
import Foundation
import ObjectiveC

private final class ToolbarItemState {
    var identifier = NSToolbarItem.Identifier("")
    weak var toolbar: NSToolbar?
    var label = ""
    var paletteLabel: String?
    var possibleLabels: Set<String> = []
    var toolTip: String?
    var tag = -1
    weak var target: AnyObject?
    var action: Selector?
    var enabled = true
    var image: NSImage?
    var title = ""
    var bordered = false
    var backgroundTintColor: NSColor?
    var style = 0
    var navigational = false
    var hidden = false
    var visibilityPriority = NSToolbarItem.VisibilityPriority.standard
    var autovalidates = true
    var menuFormRepresentation: NSMenuItem?
    var view: NSView?
    var minSize: NSSize?
    var maxSize: NSSize?
}

@objc @implementation
extension NSToolbarItem {
    @nonobjc private var item = ToolbarItemState()

    /// An item of an identifier, enabled and without a label.
    @objc(initWithItemIdentifier:) init(itemIdentifier: NSToolbarItem.Identifier) {
        super.init()
        item.identifier = itemIdentifier
    }

    /// Records the toolbar the item was put in.
    @nonobjc final func attach(to toolbar: NSToolbar?) {
        item.toolbar = toolbar
    }

    /// The item's identifier.
    @objc var itemIdentifier: NSToolbarItem.Identifier { item.identifier }

    /// The toolbar the item is in.
    @objc weak var toolbar: NSToolbar? { item.toolbar }

    /// The label; empty by default.
    @objc var label: String {
        get { item.label }
        set { item.label = newValue }
    }

    /// The palette label, the label until one is set.
    @objc var paletteLabel: String {
        get { item.paletteLabel ?? item.label }
        set { item.paletteLabel = newValue }
    }

    /// The labels the item may show.
    @objc var possibleLabels: Set<String> {
        get { item.possibleLabels }
        set { item.possibleLabels = newValue }
    }

    /// The help text.
    @objc var toolTip: String? {
        get { item.toolTip }
        set { item.toolTip = newValue }
    }

    /// The program's number for the item.
    /// QUIRK: -1 until set, as the system's was on macOS 27.0.1; pinned by ToolbarTests.
    @objc var tag: Int {
        get { item.tag }
        set { item.tag = newValue }
    }

    /// What the action goes to.
    @objc weak var target: AnyObject? {
        get { item.target }
        set { item.target = newValue }
    }

    /// The action.
    @objc var action: Selector? {
        get { item.action }
        set { item.action = newValue }
    }

    /// Enabled by default.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { item.enabled }
        @objc(setEnabled:) set { item.enabled = newValue }
    }

    /// The image.
    @objc var image: NSImage? {
        get { item.image }
        set { item.image = newValue }
    }

    /// The button's text; empty by default and apart from the label.
    @objc var title: String {
        get { item.title }
        set { item.title = newValue }
    }

    /// Without a border by default.
    @objc(bordered) var isBordered: Bool {
        @objc(isBordered) get { item.bordered }
        @objc(setBordered:) set { item.bordered = newValue }
    }

    /// The tint behind the item.
    @available(macOS 26.0, *)
    @objc var backgroundTintColor: NSColor? {
        get { item.backgroundTintColor }
        set { item.backgroundTintColor = newValue?.copy() as? NSColor }
    }

    /// Plain by default.
    @available(macOS 26.0, *)
    @objc var style: NSToolbarItem.Style {
        get { NSToolbarItem.Style(rawValue: item.style) ?? .plain }
        set { item.style = newValue.rawValue }
    }

    /// Whether the item navigates.
    @objc(navigational) var isNavigational: Bool {
        @objc(isNavigational) get { item.navigational }
        @objc(setNavigational:) set { item.navigational = newValue }
    }

    /// In a toolbar's items and not hidden, whether or not the toolbar is shown.
    /// QUIRK: hiding the toolbar leaves its items visible, as the system's did
    /// on macOS 27.0.1; pinned by ToolbarTests.
    @objc(visible) var isVisible: Bool {
        @objc(isVisible) get { !item.hidden && (item.toolbar?.items.contains { $0 === self } ?? false) }
    }

    /// Whether the item is hidden.
    @objc(hidden) var isHidden: Bool {
        @objc(isHidden) get { item.hidden }
        @objc(setHidden:) set { item.hidden = newValue }
    }

    /// Standard by default.
    @objc var visibilityPriority: NSToolbarItem.VisibilityPriority {
        get { item.visibilityPriority }
        set { item.visibilityPriority = newValue }
    }

    /// Asks the target, when it answers validateToolbarItem:, whether the
    /// item can be used; an item with a view is left alone.
    @objc func validate() {
        guard item.view == nil, let target = item.target as? NSObject else { return }
        let selector = NSSelectorFromString("validateToolbarItem:")
        guard target.responds(to: selector), let method = class_getMethodImplementation(type(of: target), selector) else {
            if let action = item.action { item.enabled = target.responds(to: action) }
            return
        }
        typealias Validate = @convention(c) (AnyObject, Selector, NSToolbarItem) -> Bool
        item.enabled = unsafeBitCast(method, to: Validate.self)(target, selector, self)
    }

    /// On by default.
    @objc var autovalidates: Bool {
        get { item.autovalidates }
        set { item.autovalidates = newValue }
    }

    /// The menu item shown when there is no room.
    @objc var menuFormRepresentation: NSMenuItem? {
        get { item.menuFormRepresentation }
        set { item.menuFormRepresentation = newValue }
    }

    /// A view shown in place of a button.
    @objc var view: NSView? {
        get { item.view }
        set { item.view = newValue }
    }

    /// The view's smallest size, else the standard 32 by 32.
    /// QUIRK: 32 by 32 when unset, as the system's was on macOS 27.0.1; pinned by ToolbarTests.
    @objc var minSize: NSSize {
        get { item.minSize ?? NSSize(width: 32, height: 32) }
        set { item.minSize = newValue }
    }

    /// The view's largest size, else the standard 32 by 32.
    @objc var maxSize: NSSize {
        get { item.maxSize ?? NSSize(width: 32, height: 32) }
        set { item.maxSize = newValue }
    }

    /// Duplicates are not allowed.
    @objc var allowsDuplicatesInToolbar: Bool { false }

    /// A menu form is usable when the item is.
    @objc(validateMenuItem:) func validateMenuItem(_ menuItem: NSMenuItem) -> Bool { item.enabled }

    /// An item of the same class, identifier and settings, in no toolbar.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let copy = type(of: self).init(itemIdentifier: item.identifier)
        copy.copySettings(from: self)
        return copy
    }

    /// Takes another item's settings.
    @nonobjc final func copySettings(from other: NSToolbarItem) {
        let source = other.item
        item.label = source.label
        item.paletteLabel = source.paletteLabel
        item.possibleLabels = source.possibleLabels
        item.toolTip = source.toolTip
        item.tag = source.tag
        item.target = source.target
        item.action = source.action
        item.enabled = source.enabled
        item.image = source.image
        item.title = source.title
        item.bordered = source.bordered
        item.backgroundTintColor = source.backgroundTintColor
        item.style = source.style
        item.navigational = source.navigational
        item.hidden = source.hidden
        item.visibilityPriority = source.visibilityPriority
        item.autovalidates = source.autovalidates
        item.menuFormRepresentation = source.menuFormRepresentation
        item.view = source.view
        item.minSize = source.minSize
        item.maxSize = source.maxSize
    }
}
#endif
