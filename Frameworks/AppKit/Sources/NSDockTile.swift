#if os(macOS)
import AppKitPrivate
import CoreGraphics
import Foundation
import ObjectiveC

/// The keys tiles and icons are kept under on their owners.
nonisolated(unsafe) private var dockTileKey: UInt8 = 0
nonisolated(unsafe) private var applicationIconKey: UInt8 = 0
/// The application's open requests for attention.
nonisolated(unsafe) private var attentionRequests = AttentionRequests()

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
    /// Gives the request a number, from 0, and asks the dock service.
    /// QUIRK: requests are numbered 0, 1, 2… in the order made, as the
    /// system's were on macOS 27.0.1 for an application in the background;
    /// pinned by DockTileTests.
    @objc(requestUserAttention:) func requestUserAttention(_ requestType: NSApplication.RequestUserAttentionType) -> Int {
        let request = attentionRequests.make()
        DockTileSinks.current.requestAttention(request, critical: requestType == .criticalRequest)
        return request
    }

    /// Withdraws an open request.
    @objc(cancelUserAttentionRequest:) func cancelUserAttentionRequest(_ request: Int) {
        guard attentionRequests.cancel(request) else { return }
        DockTileSinks.current.cancelAttention(request)
    }

    /// The icon set, else the bundle's icon, else a blank 128-point one.
    @objc var applicationIconImage: NSImage! {
        get {
            if let icon = objc_getAssociatedObject(self, &applicationIconKey) as? NSImage { return icon }
            return Self.bundleIcon()
        }
        set {
            // QUIRK: the icon set is kept as a copy, as the system's was on
            // macOS 27.0.1; pinned by DockTileTests.
            // The copy holds the picture the dock service is given.
            var rect = NSRect(origin: .zero, size: newValue?.size ?? .zero)
            let picture = newValue?.cgImage(forProposedRect: &rect, context: nil, hints: nil)
            let icon = newValue.map { source in
                picture.map { NSImage(cgImage: $0, size: source.size) } ?? NSImage(size: source.size)
            }
            objc_setAssociatedObject(self, &applicationIconKey, icon, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            DockTileSinks.current.setPicture(picture)
        }
    }

    /// The icon file the bundle names, or a blank tile-sized image.
    @nonobjc private static func bundleIcon() -> NSImage {
        let bundle = Bundle.main
        if let name = bundle.object(forInfoDictionaryKey: "CFBundleIconFile") as? String {
            let file = (name as NSString).pathExtension.isEmpty ? name + ".icns" : name
            if let path = bundle.path(forResource: file, ofType: nil), let icon = NSImage(contentsOfFile: path) { return icon }
        }
        return NSImage(size: NSSize(width: dockTileSide, height: dockTileSide))
    }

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
