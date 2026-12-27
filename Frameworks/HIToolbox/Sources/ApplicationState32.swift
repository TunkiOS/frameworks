// What the 32-bit HIToolbox keeps of the application and of windows for the
// Dock and the system, off Apple platforms, where there is no Dock: menus and
// settings are kept and answered.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import GraphiteMenus
import GraphiteWindows
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let memoryFullError: Int32 = -108

private func with(_ window: OpaquePointer?, _ body: (WindowModel) -> Int32) -> Int32 {
    guard let found = windowModel(window) else { return WindowStatus.invalidWindow }
    return body(found)
}

/// HIApplicationGetCurrent: the object GetApplicationEventTarget's target
/// belongs to, which the caller doesn't own.
@c(HIApplicationGetCurrent)
public func applicationGetCurrent() -> OpaquePointer? { objectFromEventTarget(applicationEventTarget()) }

// MARK: The Dock's menus

nonisolated(unsafe) private var applicationDockTileMenu: UInt = 0

/// Puts a menu in place of another, keeping a reference to it.
private func replace(_ kept: inout UInt, with menu: OpaquePointer?) -> Int32 {
    guard menu == nil || menuModel(menu) != nil else { return MenuStatus.menuInvalid }
    let old = kept
    kept = UInt(bitPattern: menu)
    retain(kept)
    release(old)
    return noError
}

@c(SetApplicationDockTileMenu)
public func setApplicationDockTileMenu(_ menu: OpaquePointer?) -> Int32 { replace(&applicationDockTileMenu, with: menu) }

@c(GetApplicationDockTileMenu)
public func getApplicationDockTileMenu() -> OpaquePointer? { OpaquePointer(bitPattern: applicationDockTileMenu) }

@c(SetWindowDockTileMenu)
public func setWindowDockTileMenu(_ window: OpaquePointer?, _ menu: OpaquePointer?) -> Int32 {
    with(window) { replace(&$0.settings.dockTileMenu, with: menu) }
}

@c(GetWindowDockTileMenu)
public func getWindowDockTileMenu(_ window: OpaquePointer?) -> OpaquePointer? {
    windowModel(window).flatMap { OpaquePointer(bitPattern: $0.settings.dockTileMenu) }
}

/// UpdateCollapsedWindowDockTile: only a collapsed window has a tile.
@c(UpdateCollapsedWindowDockTile)
public func updateCollapsedWindowDockTile(_ window: OpaquePointer?) -> Int32 {
    with(window) { $0.isCollapsed ? noError : windowWrongState }
}

// MARK: Windows

/// HIWindowGetThemeBackground: the brush SetThemeWindowBackground was given.
@c(HIWindowGetThemeBackground)
public func hiWindowGetThemeBackground(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<Int16>?) -> Int32 {
    with(window) { found in
        guard let output else { return parameterError }
        // themeNoAppropriateBrushErr.
        guard let brush = found.settings.themeBrush else { return -30568 }
        output.pointee = brush
        return noError
    }
}

/// HIApplicationGetFocus: the window with the keyboard focus, or the frontmost
/// modal one when that is asked about and there is one.
@c(HIApplicationGetFocus)
public func hiApplicationGetFocus(_ considersModal: UInt8) -> OpaquePointer? {
    if considersModal != 0, let modal = ApplicationRun.shared.modalWindows.last { return OpaquePointer(bitPattern: modal) }
    return getUserFocusWindow()
}

// MARK: Menus

/// HIMenuCopyParents: NULL for a menu that is no menu's submenu.
@c(HIMenuCopyParents)
public func hiMenuCopyParents(_ menu: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let found = menuModel(menu) else { return MenuStatus.menuInvalid }
    guard let output else { return parameterError }
    output.pointee = nil
    var parents = MenuList.shared.parents(of: found).map { UnsafeRawPointer(bitPattern: $0.address) }
    guard !parents.isEmpty else { return noError }
    guard let array = CFArrayCreate(nil, &parents, parents.count, [kCFTypeArrayCallBacks]) else { return memoryFullError }
    output.pointee = UnsafeRawPointer(Unmanaged.passRetained(array).toOpaque())
    return noError
}

// MARK: The system

/// HIGetScaleFactor: the screen is at 72 dots an inch.
@c(HIGetScaleFactor)
public func hiGetScaleFactor() -> ThemeFloat { 1 }

/// GetApplicationScript: smRoman, the script of the text drawn here.
@c(GetApplicationScript)
public func getApplicationScript() -> Int16 { 0 }

/// KeyScript: does nothing, since there is one keyboard script.
@c(KeyScript)
public func keyScript(_ code: Int16) {}
#endif
