import CoreGraphics
import Foundation

/// A backdrop layer's own values.
public final class BackdropLayerState {
    /// Makes the state with its defaults.
    public init() {}
    /// The scale of what is behind, for filtering.
    public var scale: CGFloat = 1
    /// Whether filtering may be done in place.
    public var allowsInPlaceFiltering = false
    /// The name of the group of backdrops that share what is behind them.
    public var groupName: String?
    /// Whether the window server takes part in filtering.
    public var windowServerAware = true

    /// Takes every value from another state.
    public func copyValues(from o: BackdropLayerState) {
        scale = o.scale; allowsInPlaceFiltering = o.allowsInPlaceFiltering
        groupName = o.groupName; windowServerAware = o.windowServerAware
    }
}
