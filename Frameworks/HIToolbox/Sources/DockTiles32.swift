// The Dock's tiles in the 32-bit HIToolbox off Apple platforms, drawn with
// QuickDraw. There is no Dock to show them, so a tile is a graphics world of
// its own and what is drawn goes away with it.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteWindows
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let memoryFullError: Int32 = -108
private let invalidWindow: Int32 = -5600

private enum DockTiles {
    /// A tile's width and height, the largest a Dock shows.
    static let side: Int16 = 128
    /// The collapsed windows' tiles being drawn, by the window's address.
    nonisolated(unsafe) static var windows: [UInt: CGrafPtr] = [:]
    /// The application's, while it is being drawn.
    nonisolated(unsafe) static var application: CGrafPtr?

    /// A new tile, 32 bits deep and white.
    static func make() -> CGrafPtr? {
        var bounds = HIToolboxHeaders.Rect(top: 0, left: 0, bottom: side, right: side)
        var world: GWorldPtr?
        guard NewGWorld(&world, 32, &bounds, nil, nil, 0) == 0, let world else { return nil }
        var saved: GrafPtr?
        GetPort(&saved)
        SetPort(world)
        EraseRect(&bounds)
        SetPort(saved)
        return world
    }
}

/// Frees the tile of a window that is going away.
func forgetDockTile(ofWindow window: UInt) {
    if let tile = DockTiles.windows.removeValue(forKey: window) { DisposeGWorld(tile) }
}

/// CreateQDContextForCollapsedWindowDockTile: the same port until it is
/// released.
@c(CreateQDContextForCollapsedWindowDockTile)
public func createQDContextForCollapsedWindowDockTile(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<CGrafPtr?>?) -> Int32 {
    guard let found = windowModel(window) else { return invalidWindow }
    guard let output else { return parameterError }
    guard found.isCollapsed else { return windowWrongState }
    guard let tile = DockTiles.windows[found.address] ?? DockTiles.make() else { return memoryFullError }
    DockTiles.windows[found.address] = tile
    output.pointee = tile
    return noError
}

@c(ReleaseQDContextForCollapsedWindowDockTile)
public func releaseQDContextForCollapsedWindowDockTile(_ window: OpaquePointer?, _ port: CGrafPtr?) -> Int32 {
    guard let found = windowModel(window) else { return invalidWindow }
    guard found.isCollapsed else { return windowWrongState }
    guard let port, DockTiles.windows[found.address] == port else { return parameterError }
    forgetDockTile(ofWindow: found.address)
    return noError
}

/// BeginQDContextForApplicationDockTile: NULL while the tile is already
/// being drawn, which locks it.
@c(BeginQDContextForApplicationDockTile)
public func beginQDContextForApplicationDockTile() -> CGrafPtr? {
    guard DockTiles.application == nil else { return nil }
    DockTiles.application = DockTiles.make()
    return DockTiles.application
}

@c(EndQDContextForApplicationDockTile)
public func endQDContextForApplicationDockTile(_ port: CGrafPtr?) {
    guard let port, DockTiles.application == port else { return }
    DockTiles.application = nil
    DisposeGWorld(port)
}
#endif
