// The standard Window menu: its fixed commands, and the items for the
// windows that ask to be in it, brought up to date before the menu is shown
// or searched.

import GraphiteCore
import GraphiteMenus
import GraphiteWindows

/// The commands of the standard Window menu and of the keys that go through
/// the windows, which the standard application handler carries out.
public enum WindowCommand: UInt32, CaseIterable, Sendable {
    case minimize = 0x6D69_6E69        // 'mini'
    case minimizeAll = 0x6D69_6E61     // 'mina'
    case zoom = 0x7A6F_6F6D            // 'zoom'
    case arrangeInFront = 0x6672_6E74  // 'frnt'
    case bringAllToFront = 0x6266_7274 // 'bfrt'
    case rotateForward = 0x726F_7477   // 'rotw'
    case rotateBackward = 0x726F_7462  // 'rotb'
    case select = 0x7377_696E          // 'swin'

    /// The commands of the items the list of windows lies between.
    static let listStart: FourCharCode = "wldv", listEnd: FourCharCode = "wlst"
}

/// A window as the menu lists it.
public struct WindowMenuEntry: Equatable, Sendable {
    public var window: UInt
    public var title: PascalString
    public var isActive: Bool
    public var isCollapsed: Bool

    public init(window: UInt, title: PascalString, isActive: Bool = false, isCollapsed: Bool = false) {
        self.window = window
        self.title = title
        self.isActive = isActive
        self.isCollapsed = isCollapsed
    }

    /// kHIWindowMenuCreator and kHIWindowMenuWindowTag, whose value on the
    /// item is the window.
    static let property = MenuPropertyKey(creator: "wind", tag: "wind")

    /// A check mark for the active window, and a diamond for one in the Dock.
    var item: MenuItem {
        var item = MenuItem(text: title, commandID: FourCharCode(rawValue: WindowCommand.select.rawValue),
                            mark: isActive ? .checkmark : isCollapsed ? .diamond : .none)
        item.properties[Self.property] = MenuProperty(data: withUnsafeBytes(of: window) { Array($0) })
        return item
    }
}

public extension MenuModel {

    /// CreateStandardWindowMenu's items, with no window listed yet. The
    /// words, and Command-M, are the ones the Human Interface Guidelines
    /// give the Window menu.
    func fillAsWindowMenu(includesRotate: Bool) {
        func item(_ text: PascalString, _ command: WindowCommand, key: UInt8 = 0) -> MenuItem {
            MenuItem(text: text, commandID: FourCharCode(rawValue: command.rawValue), key: key)
        }
        var items = [item("Minimize", .minimize, key: UInt8(ascii: "M")), item("Zoom", .zoom)]
        if includesRotate { items.append(item("Cycle Through Windows", .rotateForward)) }
        items += [MenuItem(text: "-", isSeparator: true), item("Bring All to Front", .bringAllToFront)]
        items.append(MenuItem(text: "-", commandID: WindowCommand.listStart, isSeparator: true))
        items.append(MenuItem(text: "-", commandID: WindowCommand.listEnd, isSeparator: true))
        for index in items.indices.suffix(2) { items[index].attributes.insert(.hidden) }
        insert(items, after: count)
        isWindowMenu = true
    }

    /// Lists windows between the two items kept for that, wherever the
    /// program's own items have put them; the first shows as a line while
    /// there are any. Minimize and Zoom are enabled for a window that can be.
    func update(windows: [WindowMenuEntry], canMinimize: Bool, canZoom: Bool) {
        func first(_ command: FourCharCode) -> Int? { (0 ..< count).map { $0 + 1 }.first { self[$0].commandID == command } }
        func enable(_ command: WindowCommand, _ enabled: Bool) {
            if let item = first(FourCharCode(rawValue: command.rawValue)) { setEnabled(enabled, item: item) }
        }
        enable(.minimize, canMinimize)
        enable(.zoom, canZoom)
        guard let start = first(WindowCommand.listStart), let end = first(WindowCommand.listEnd), start < end else { return }
        // Only the windows' own items go; a program's among them stay.
        for item in (start ..< end).reversed() where self[item].properties[WindowMenuEntry.property] != nil {
            remove(from: item, count: 1)
        }
        insert(windows.map(\.item), after: start)
        if windows.isEmpty { self[start].attributes.insert(.hidden) } else { self[start].attributes.remove(.hidden) }
    }

    /// The window an item of the list stands for.
    func listedWindow(of item: Int) -> UInt? {
        guard contains(item), let data = self[item].properties[WindowMenuEntry.property]?.data,
              data.count == MemoryLayout<UInt>.size else { return nil }
        return data.withUnsafeBytes { $0.loadUnaligned(as: UInt.self) }
    }
}

public extension WindowList {

    /// The windows shown, or in the Dock, that ask to be in the Window menu,
    /// by title. An alternate title comes before the window's own.
    func menuEntries(alternateTitle: (WindowModel) -> PascalString?) -> [WindowMenuEntry] {
        ordered.filter { $0.window.attributes.contains(.inWindowMenu) && $0.window.isVisible }
            .map { WindowMenuEntry(window: $0.address, title: alternateTitle($0) ?? $0.window.title,
                                   isActive: $0 === activeNonFloatingWindow, isCollapsed: $0.isCollapsed) }
            .sorted { ($0.title.bytes, $0.window) < ($1.title.bytes, $1.window) }
    }

    /// The window that comes to the front when the user goes through the
    /// shown windows that aren't floating: the one behind the active one, or
    /// the last of them. Nil for fewer than two.
    func rotated(forward: Bool) -> WindowModel? {
        let shown = ordered.filter { $0.window.isVisible && !$0.window.windowClass.isFloating && !$0.isCollapsed }
        guard shown.count > 1 else { return nil }
        return forward ? shown[1] : shown.last
    }

    /// Going forward sends the front window behind the others, so that every
    /// window has its turn; going backward brings the last forward.
    func rotate(forward: Bool) -> WindowModel? {
        guard let next = rotated(forward: forward) else { return nil }
        let front = ordered.first { $0.window.isVisible && !$0.window.windowClass.isFloating && !$0.isCollapsed }
        let last = rotated(forward: false)
        next.window.select()
        if forward, let front, let last, front !== last { front.window.sendBehind(last.window) }
        return next
    }
}

private func < (left: ([UInt8], UInt), right: ([UInt8], UInt)) -> Bool {
    left.0 == right.0 ? left.1 < right.1 : left.0.lexicographicallyPrecedes(right.0)
}
