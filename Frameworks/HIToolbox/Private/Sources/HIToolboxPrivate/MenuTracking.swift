import Foundation

// What GetMenuTrackingData reports: the menus open while the user tracks
// them, the innermost last. Whoever draws and tracks menus opens and closes
// them here; with no menus at all, nothing is ever open.

/// One open menu as tracking sees it.
public struct MenuTrackingState: Equatable, Sendable {
    /// The MenuRef's address.
    public var menu: UInt
    /// The item chosen so far, 0 for none.
    public var itemSelected: UInt16
    /// The item under the mouse, 0 for none.
    public var itemUnderMouse: UInt16
    /// The item's rectangle on the screen: top, left, bottom, right.
    public var itemRect: (top: Int16, left: Int16, bottom: Int16, right: Int16)
    /// The top and bottom of the whole menu on the screen, which may lie
    /// past the screen's edges when it scrolls.
    public var virtualTop: Int32
    public var virtualBottom: Int32

    public init(menu: UInt, itemSelected: UInt16 = 0, itemUnderMouse: UInt16 = 0,
                itemRect: (top: Int16, left: Int16, bottom: Int16, right: Int16) = (0, 0, 0, 0),
                virtualTop: Int32 = 0, virtualBottom: Int32 = 0) {
        self.menu = menu
        self.itemSelected = itemSelected
        self.itemUnderMouse = itemUnderMouse
        self.itemRect = itemRect
        self.virtualTop = virtualTop
        self.virtualBottom = virtualBottom
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.menu == rhs.menu && lhs.itemSelected == rhs.itemSelected && lhs.itemUnderMouse == rhs.itemUnderMouse
            && lhs.itemRect == rhs.itemRect && lhs.virtualTop == rhs.virtualTop && lhs.virtualBottom == rhs.virtualBottom
    }
}

public final class MenuTracking: @unchecked Sendable {
    /// menuNotFoundErr: the menu is not open.
    public static let menuNotFound: Int32 = -5620
    /// menuInvalidErr: not a menu.
    public static let menuInvalid: Int32 = -5623

    public static let shared = MenuTracking()

    private let lock = NSLock()
    private var open: [MenuTrackingState] = []
    private var validator: (UInt) -> Bool = { _ in false }

    public init() {}

    /// Lets the owner of menus say which addresses are menus.
    public func setMenuValidator(_ validator: @escaping (UInt) -> Bool) {
        lock.lock()
        self.validator = validator
        lock.unlock()
    }

    /// A menu has opened, or its state has changed while open.
    public func update(_ state: MenuTrackingState) {
        lock.lock()
        defer { lock.unlock() }
        if let index = open.firstIndex(where: { $0.menu == state.menu }) {
            open[index] = state
        } else {
            open.append(state)
        }
    }

    /// A menu has closed.
    public func close(_ menu: UInt) {
        lock.lock()
        open.removeAll { $0.menu == menu }
        lock.unlock()
    }

    /// GetMenuTrackingData: the state of a menu, or with none, of the
    /// innermost open one.
    public func state(of menu: UInt?) -> Result<MenuTrackingState, ToolboxStatus> {
        lock.lock()
        defer { lock.unlock() }
        guard let menu else { return open.last.map { .success($0) } ?? .failure(ToolboxStatus(Self.menuNotFound)) }
        if let state = open.first(where: { $0.menu == menu }) { return .success(state) }
        return .failure(ToolboxStatus(validator(menu) ? Self.menuNotFound : Self.menuInvalid))
    }
}
