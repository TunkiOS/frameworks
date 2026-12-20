import CoreGraphics
import Foundation

/// A tiled layer's own values: the size of a tile and the levels of detail.
public final class TiledLayerState {
    /// Makes the state with its defaults.
    public init() {}

    public var tileSize = CGSize(width: 256, height: 256)
    public var levelsOfDetail = 1
    public var levelsOfDetailBias = 0

    public func copyValues(from other: TiledLayerState) {
        tileSize = other.tileSize; levelsOfDetail = other.levelsOfDetail; levelsOfDetailBias = other.levelsOfDetailBias
    }
}
