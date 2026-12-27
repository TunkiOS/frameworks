// The toolbar and its items, apart from Core Foundation and the calls into a
// program's handlers. HIToolbar.h says what they keep. GraphiteViews has the
// rules for an item's attributes and for a toolbar's displays.

import GraphiteCore
import GraphiteEvents
import GraphiteViews

/// A toolbar item.
public final class ToolbarItemModel {
    /// The HIToolbarItemRef's address.
    public let address: UInt
    /// Nil until the item is initialized.
    public private(set) var identifier: String?
    public var state = ToolbarItemState()
    public var label: String?
    public var shortHelp: String?
    public var longHelp: String?
    public var commandID: UInt32 = 0
    /// An IconRef, which nothing here owns.
    public var icon: UInt = 0
    /// A CGImageRef and a MenuRef the item keeps references to.
    public var image: UInt = 0
    public var menu: UInt = 0
    /// The toolbar the item is in.
    public internal(set) weak var toolbar: ToolbarModel?

    public init(address: UInt) { self.address = address }

    /// Gives a new item its identifier and attributes. False, and nothing
    /// done, for attributes there aren't or an item that has these already.
    public func initialize(identifier: String, attributes: UInt32) -> Bool {
        let attributes = ToolbarItemAttributes(rawValue: attributes)
        guard self.identifier == nil, attributes.isSubset(of: .all) else { return false }
        self.identifier = identifier
        state = ToolbarItemState(attributes: attributes)
        return true
    }
}

/// A toolbar, which windows can share.
public final class ToolbarModel {
    /// kHIToolbarAutoSavesConfig and kHIToolbarIsConfigurable.
    public static let validAttributes: UInt32 = 3

    /// The HIToolbarRef's address.
    public let address: UInt
    public let identifier: String
    public private(set) var attributes: UInt32
    public var display = ToolbarDisplay()
    /// The object asked for items, by its address; 0 for the toolbar itself.
    public var delegate: UInt = 0
    public private(set) var items: [ToolbarItemModel] = []
    /// Whether the toolbar still has to ask for its default items, as it does
    /// when it is first shown, unless it was given some before.
    public private(set) var needsDefaultItems = true

    /// Nil for attributes there aren't.
    public init?(address: UInt, identifier: String, attributes: UInt32) {
        guard attributes & ~Self.validAttributes == 0 else { return nil }
        self.address = address
        self.identifier = identifier
        self.attributes = attributes
    }

    /// Whether there are such attributes; they are changed if so.
    public func change(set: UInt32, clear: UInt32) -> Bool {
        guard (set | clear) & ~Self.validAttributes == 0 else { return false }
        attributes = (attributes | set) & ~clear
        return true
    }

    /// Whether an item can go in: it is in no toolbar, and is not a second one
    /// with its identifier unless it allows that.
    public func accepts(_ item: ToolbarItemModel) -> Bool {
        guard item.toolbar == nil, let identifier = item.identifier else { return false }
        return item.state.attributes.contains(.allowsDuplicates) || !items.contains { $0.identifier == identifier }
    }

    /// Puts an item at an index, or says it can't go there.
    public func insert(_ item: ToolbarItemModel, at index: Int) -> Bool {
        guard items.indices.contains(index) || index == items.count, accepts(item) else { return false }
        items.insert(item, at: index)
        item.toolbar = self
        needsDefaultItems = false
        return true
    }

    /// Takes out the item at an index, if there is one.
    public func removeItem(at index: Int) -> ToolbarItemModel? {
        guard items.indices.contains(index) else { return nil }
        let item = items.remove(at: index)
        item.toolbar = nil
        needsDefaultItems = false
        return item
    }

    /// Takes out every item, to be given others.
    public func removeItems() -> [ToolbarItemModel] {
        let all = items
        items = []
        for item in all { item.toolbar = nil }
        needsDefaultItems = false
        return all
    }

    /// The first item that is selected in a window.
    public func selectedItem(in window: UInt) -> ToolbarItemModel? {
        items.first { $0.state.attributes(in: window).contains(.selected) }
    }
}

/// The items the Toolbox makes itself.
public struct StandardToolbarItem: Equatable {
    public let attributes: ToolbarItemAttributes
    public let label: String
    public let commandID: UInt32

    /// Nil for an identifier that is the program's.
    public init?(identifier: String) {
        let prefix = "com.apple.hitoolbox.toolbar."
        guard identifier.hasPrefix(prefix) else { return nil }
        let command: GraphiteCore.FourCharCode?
        switch identifier.dropFirst(prefix.count) {
        case "separator": (attributes, label, command) = ([.isSeparator, .allowsDuplicates], "Separator", nil)
        case "space": (attributes, label, command) = (.allowsDuplicates, "Space", nil)
        case "flexiblespace": (attributes, label, command) = (.allowsDuplicates, "Flexible Space", nil)
        case "customize": (attributes, label, command) = ([], "Customize", "tcfg")
        case "print": (attributes, label, command) = ([], "Print", "prnt")
        case "fonts": (attributes, label, command) = ([], "Fonts", "shfp")
        default: return nil
        }
        commandID = command?.rawValue ?? 0
    }
}

/// What the user can do with a window's toolbar.
public enum ToolbarCommand: UInt32 {
    case show = 0x7462_7368    // 'tbsh'
    case hide = 0x7462_6864    // 'tbhd'
    case toggle = 0x7462_7467  // 'tbtg'
    /// Shows or hides every toolbar with the identifier of the window's.
    case toggleAll = 0x7462_7461 // 'tbta'
    case smaller = 0x7462_6D73 // 'tbms'
    case larger = 0x7462_6D6C  // 'tbml'

    /// What a click in the toolbar button does with some modifier keys down.
    public init(clickWithModifiers modifiers: UInt32) {
        let command = modifiers & 0x100 != 0, shift = modifiers & 0x200 != 0, option = modifiers & 0x800 != 0
        self = command ? (shift ? .larger : .smaller) : option ? .toggleAll : .toggle
    }
}

/// The program's toolbars and toolbar items.
public final class ToolbarRegistry {
    nonisolated(unsafe) public static let shared = ToolbarRegistry()

    private var toolbars: [UInt: ToolbarModel] = [:]
    private var items: [UInt: ToolbarItemModel] = [:]

    public init() {}

    public func add(_ toolbar: ToolbarModel) { toolbars[toolbar.address] = toolbar }
    public func add(_ item: ToolbarItemModel) { items[item.address] = item }
    public func toolbar(at address: UInt) -> ToolbarModel? { toolbars[address] }
    /// The item at an address, once it is initialized.
    public func item(at address: UInt) -> ToolbarItemModel? { items[address].flatMap { $0.identifier == nil ? nil : $0 } }
    /// The item at an address that has yet to be initialized.
    public func newItem(at address: UInt) -> ToolbarItemModel? { items[address].flatMap { $0.identifier == nil ? $0 : nil } }

    /// Forgets the object at an address, which is gone, and returns the
    /// addresses of what it kept references to.
    public func remove(_ address: UInt) -> [UInt] {
        if let toolbar = toolbars.removeValue(forKey: address) {
            return (toolbar.removeItems().map(\.address) + [toolbar.delegate]).filter { $0 != 0 }
        }
        guard let item = items.removeValue(forKey: address) else { return [] }
        if let index = item.toolbar?.items.firstIndex(where: { $0 === item }) { _ = item.toolbar?.removeItem(at: index) }
        return [item.image, item.menu].filter { $0 != 0 }
    }

    /// Forgets the attributes items have in a window that is gone.
    public func forget(window: UInt) {
        for item in items.values { item.state.forget(window: window) }
    }
}
