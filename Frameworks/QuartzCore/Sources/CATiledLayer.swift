import CoreGraphics
import Foundation
import QuartzCorePrivate

/// The values of a tiled layer, apart from the layer's own.
private final class TiledLayerState {
    var tileSize = CGSize(width: 256, height: 256)
    var levelsOfDetail = 1
    var levelsOfDetailBias = 0

    func copyValues(from other: TiledLayerState) {
        tileSize = other.tileSize; levelsOfDetail = other.levelsOfDetail; levelsOfDetailBias = other.levelsOfDetailBias
    }
}

@objc @implementation
extension CATiledLayer {
    @nonobjc private let tiles = TiledLayerState()

    /// Makes a tiled layer with the defaults.
    @objc override init() {
        super.init()
    }

    /// Makes the copy a presentation layer is: the tiling's values come along.
    @objc(initWithLayer:) override init(layer: Any) {
        super.init(layer: layer)
        if let other = layer as? CATiledLayer { tiles.copyValues(from: other.tiles) }
    }

    /// The values a tiled layer starts with, for the keys it adds.
    @objc(defaultValueForKey:) public override class func defaultValue(forKey key: String) -> Any? {
        switch key {
        case "tileSize": return boxedValue(CGSize(width: 256, height: 256))
        case "levelsOfDetail": return NSNumber(value: 1)
        case "levelsOfDetailBias": return NSNumber(value: 0)
        default: return super.defaultValue(forKey: key)
        }
    }

    /// How long a tile takes to fade in: a quarter of a second.
    @objc class func fadeDuration() -> CFTimeInterval { 0.25 }

    /// How many levels of detail are kept.
    @objc var levelsOfDetail: Int {
        get { tiles.levelsOfDetail }
        set { updateValue("levelsOfDetail", in: tiles, \.levelsOfDetail, to: newValue) }
    }

    /// How many levels larger than the full size are kept.
    @objc var levelsOfDetailBias: Int {
        get { tiles.levelsOfDetailBias }
        set { updateValue("levelsOfDetailBias", in: tiles, \.levelsOfDetailBias, to: newValue) }
    }

    /// The size of a tile, in pixels.
    @objc var tileSize: CGSize {
        get { tiles.tileSize }
        set { updateValue("tileSize", in: tiles, \.tileSize, to: newValue) }
    }
}
