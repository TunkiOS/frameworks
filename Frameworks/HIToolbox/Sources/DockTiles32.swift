// The Dock's tiles in the 32-bit HIToolbox off Apple platforms, drawn with
// QuickDraw or Core Graphics. There is no Dock to show them, so a tile is a
// graphics world of its own and what is drawn goes away with it.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteWindows
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let memoryFullError: Int32 = -108
private let invalidWindow: Int32 = -5600

/// A CGContextRef or CGImageRef. Swift makes classes of the C names, which a function it exports to C can't take.
public typealias GraphicsReference = OpaquePointer

// Sources/Images32.c's.
@_silgen_name("HIToolboxCreateContextOfWorld")
private func makeContext(of world: CGrafPtr) -> GraphicsReference?
@_silgen_name("HIToolboxForgetContext")
private func forget(context: GraphicsReference?)
@_silgen_name("HIToolboxKeepImage")
private func keep(image: GraphicsReference?) -> GraphicsReference?
@_silgen_name("HIToolboxForgetImage")
private func forget(image: GraphicsReference?)

private enum DockTiles {
    /// The contexts drawing in tiles, by the tile's port.
    nonisolated(unsafe) static var contexts: [CGrafPtr: GraphicsReference] = [:]
    /// The image a program gave the application's tile, and the one over it.
    nonisolated(unsafe) static var image: GraphicsReference?
    nonisolated(unsafe) static var overlay: GraphicsReference?

    /// The context that draws in a tile, made the first time.
    static func context(of tile: CGrafPtr) -> GraphicsReference? {
        if let made = contexts[tile] { return made }
        contexts[tile] = makeContext(of: tile)
        return contexts[tile]
    }

    /// Frees a tile and the context that drew in it.
    static func dispose(_ tile: CGrafPtr) {
        if let context = contexts.removeValue(forKey: tile) { forget(context: context) }
        DisposeGWorld(tile)
    }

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
    if let tile = DockTiles.windows.removeValue(forKey: window) { DockTiles.dispose(tile) }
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
    DockTiles.dispose(port)
}

// MARK: Core Graphics

/// HIWindowCreateCollapsedDockTileContext: a context on the tile's pixels,
/// the same one until it is released, and the tile's size.
@c(HIWindowCreateCollapsedDockTileContext)
public func createCollapsedDockTileContext(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<GraphicsReference?>?,
                                           _ size: UnsafeMutablePointer<HISize>?) -> Int32 {
    var tile: CGrafPtr?
    let status = createQDContextForCollapsedWindowDockTile(window, &tile)
    guard status == noError, let tile else { return status }
    size?.pointee = HISize(width: ThemeFloat(DockTiles.side), height: ThemeFloat(DockTiles.side))
    guard let output else { return noError }
    output.pointee = DockTiles.context(of: tile)
    return output.pointee == nil ? memoryFullError : noError
}

/// HIWindowReleaseCollapsedDockTileContext: ends the tile's drawing.
@c(HIWindowReleaseCollapsedDockTileContext)
public func releaseCollapsedDockTileContext(_ window: OpaquePointer?, _ context: GraphicsReference?) -> Int32 {
    guard let found = windowModel(window) else { return invalidWindow }
    guard found.isCollapsed else { return windowWrongState }
    guard let context, let tile = DockTiles.windows[found.address], DockTiles.contexts[tile] == context else { return parameterError }
    forgetDockTile(ofWindow: found.address)
    return noError
}

/// The application's tile locked, with a context to draw in it.
private func beginApplicationContext() -> GraphicsReference? {
    guard let tile = beginQDContextForApplicationDockTile() else { return nil }
    guard let context = DockTiles.context(of: tile) else {
        endQDContextForApplicationDockTile(tile)
        return nil
    }
    return context
}

/// BeginCGContextForApplicationDockTile: NULL while the tile is already
/// being drawn. The tile is 128 by 128.
@c(BeginCGContextForApplicationDockTile)
public func beginCGContextForApplicationDockTile() -> GraphicsReference? { beginApplicationContext() }

/// HIApplicationCreateDockTileContext: the same, with the tile's size, whose
/// points are its pixels.
@c(HIApplicationCreateDockTileContext)
public func createApplicationDockTileContext(_ size: UnsafeMutablePointer<HISize>?) -> GraphicsReference? {
    guard let context = beginApplicationContext() else { return nil }
    size?.pointee = HISize(width: ThemeFloat(DockTiles.side), height: ThemeFloat(DockTiles.side))
    return context
}

/// EndCGContextForApplicationDockTile: ends the drawing either of them began.
@c(EndCGContextForApplicationDockTile)
public func endCGContextForApplicationDockTile(_ context: GraphicsReference?) {
    guard let context, let tile = DockTiles.application, DockTiles.contexts[tile] == context else { return }
    endQDContextForApplicationDockTile(tile)
}

private func replace(_ kept: inout GraphicsReference?, with image: GraphicsReference?) {
    let old = kept
    kept = keep(image: image)
    forget(image: old)
}

/// SetApplicationDockTileImage: the image is kept for the tile, in place of
/// any before it and with nothing over it.
@c(SetApplicationDockTileImage)
public func setApplicationDockTileImage(_ image: GraphicsReference?) -> Int32 {
    guard let image else { return parameterError }
    replace(&DockTiles.image, with: image)
    replace(&DockTiles.overlay, with: nil)
    return noError
}

/// OverlayApplicationDockTileImage: the image is kept to go over the tile's.
@c(OverlayApplicationDockTileImage)
public func overlayApplicationDockTileImage(_ image: GraphicsReference?) -> Int32 {
    guard let image else { return parameterError }
    replace(&DockTiles.overlay, with: image)
    return noError
}

/// RestoreApplicationDockTileImage: the tile is the application's icon again.
@c(RestoreApplicationDockTileImage)
public func restoreApplicationDockTileImage() -> Int32 {
    replace(&DockTiles.image, with: nil)
    replace(&DockTiles.overlay, with: nil)
    return noError
}
#endif
