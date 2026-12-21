#if os(macOS)
import AppKitPrivate
import CoreGraphics
import Foundation
import ObjectiveC

/// The key tiles are kept under on their owners.
nonisolated(unsafe) private var dockTileKey: UInt8 = 0

/// The side of a Dock tile, in points.
private let dockTileSide: CGFloat = 128

private final class DockTileState {
    weak var owner: AnyObject?
    var isApplicationTile = false
    var contentView: NSView?
    var showsApplicationBadge = false
    var badgeLabel: String?
}

@objc @implementation
extension NSDockTile {
    @nonobjc private var tile = DockTileState()

    /// A tile for an owner. The application's tile tells the dock service of
    /// its changes; a window's only keeps them.
    /// QUIRK: a window's tile shows the application's badge and the
    /// application's does not, as the system's did on macOS 27.0.1; pinned by DockTileTests.
    @nonobjc static func make(owner: AnyObject, isApplicationTile: Bool) -> NSDockTile {
        let made = NSDockTile()
        made.tile.owner = owner
        made.tile.isApplicationTile = isApplicationTile
        made.tile.showsApplicationBadge = !isApplicationTile
        return made
    }

    /// 128 points square.
    @objc var size: NSSize { NSSize(width: dockTileSide, height: dockTileSide) }

    /// The view drawn by display.
    /// QUIRK: the view is given the tile's frame, as the system's was on
    /// macOS 27.0.1; pinned by DockTileTests.
    @objc var contentView: NSView? {
        get { tile.contentView }
        set {
            tile.contentView = newValue
            newValue?.frame = NSRect(origin: .zero, size: size)
        }
    }

    /// Draws the content view into a picture and hands it to the dock
    /// service; with no view, the icon comes back.
    @objc func display() {
        guard tile.isApplicationTile else { return }
        guard let view = tile.contentView else {
            DockTileSinks.current.setPicture(nil)
            return
        }
        let bounds = NSRect(origin: .zero, size: size)
        guard let bitmap = view.bitmapImageRepForCachingDisplay(in: bounds) else { return }
        view.cacheDisplay(in: bounds, to: bitmap)
        DockTileSinks.current.setPicture(bitmap.cgImage)
    }

    /// Whether the application's badge shows on a window's tile.
    /// QUIRK: the application's own tile stays NO whatever is set, as the
    /// system's did on macOS 27.0.1; pinned by DockTileTests.
    @objc var showsApplicationBadge: Bool {
        get { tile.showsApplicationBadge }
        set { if !tile.isApplicationTile { tile.showsApplicationBadge = newValue } }
    }

    /// The badge's text, kept as given; a blank one shows no badge.
    @objc var badgeLabel: String? {
        get { tile.badgeLabel }
        set {
            tile.badgeLabel = newValue
            if tile.isApplicationTile { DockTileSinks.current.setBadge(dockBadgeText(for: newValue)) }
        }
    }

    /// The application or window.
    @objc weak var owner: AnyObject? { tile.owner }
}

@objc(NSDockTileSupport) @implementation
extension NSApplication {
    /// The application's tile, made the first time.
    @objc var dockTile: NSDockTile {
        if let tile = objc_getAssociatedObject(self, &dockTileKey) as? NSDockTile { return tile }
        let tile = NSDockTile.make(owner: self, isApplicationTile: true)
        objc_setAssociatedObject(self, &dockTileKey, tile, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return tile
    }
}

@objc(NSDockTileSupport) @implementation
extension NSWindow {
    /// The window's tile, made the first time.
    @objc var dockTile: NSDockTile {
        if let tile = objc_getAssociatedObject(self, &dockTileKey) as? NSDockTile { return tile }
        let tile = NSDockTile.make(owner: self, isApplicationTile: false)
        objc_setAssociatedObject(self, &dockTileKey, tile, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return tile
    }
}
#endif
