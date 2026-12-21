import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// Where the application's Dock tile goes: the platform's dock service.
/// AppKit keeps the tile's state and tells the sink each change; the
/// platform draws the tile, shows the badge and the menu, and bounces.
public protocol DockTileSink: AnyObject {
    /// The text on the badge; nil takes the badge away.
    func setBadge(_ label: String?)
    #if canImport(CoreGraphics)
    /// The picture the tile shows; nil goes back to the application's icon.
    func setPicture(_ picture: CGImage?)
    #endif
    /// Asks for the user's attention, until cancelled when critical.
    func requestAttention(_ request: Int, critical: Bool)
    /// Withdraws a request for attention.
    func cancelAttention(_ request: Int)
    /// The application's Dock menu may have changed; ask for it again.
    func dockMenuChanged()
}

/// The sink used when the platform has installed none: it drops everything.
public final class SilentDockTileSink: DockTileSink {
    /// Makes the sink.
    public init() {}
    /// Drops the badge.
    public func setBadge(_ label: String?) {}
    #if canImport(CoreGraphics)
    /// Drops the picture.
    public func setPicture(_ picture: CGImage?) {}
    #endif
    /// Drops the request.
    public func requestAttention(_ request: Int, critical: Bool) {}
    /// Drops the cancellation.
    public func cancelAttention(_ request: Int) {}
    /// Drops the notice.
    public func dockMenuChanged() {}
}

/// The installed sink.
public enum DockTileSinks {
    nonisolated(unsafe) private static var installed: DockTileSink = SilentDockTileSink()

    /// The sink AppKit tells; a silent one until the platform installs its own.
    public static var current: DockTileSink {
        get { installed }
        set { installed = newValue }
    }
}

/// The requests for attention still open, numbered from 0 in the order made.
public struct AttentionRequests: Sendable {
    private var next = 0
    private var open: Set<Int> = []

    /// None yet.
    public init() {}

    /// Opens a request and gives its number.
    public mutating func make() -> Int {
        defer { next += 1 }
        open.insert(next)
        return next
    }

    /// Closes a request; false when it was not open.
    public mutating func cancel(_ request: Int) -> Bool {
        open.remove(request) != nil
    }

    /// Whether a request is open.
    public func isOpen(_ request: Int) -> Bool { open.contains(request) }
}

/// The badge text a tile shows for the label it is given: a label made
/// only of white space shows no badge.
public func dockBadgeText(for label: String?) -> String? {
    guard let label, !label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
    return label
}
