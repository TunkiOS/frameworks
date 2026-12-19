import CoreGraphics
import Foundation
import QuartzCorePrivate

/// The values of a replicator layer, apart from the layer's own.
private final class ReplicatorLayerState {
    var instanceCount = 1
    var preservesDepth = false
    var instanceDelay: CFTimeInterval = 0
    var instanceTransform = identityTransform()
    var instanceColor: CGColor? = sRGBColor(1, 1, 1)
    var instanceRedOffset: Float = 0
    var instanceGreenOffset: Float = 0
    var instanceBlueOffset: Float = 0
    var instanceAlphaOffset: Float = 0

    func copyValues(from other: ReplicatorLayerState) {
        instanceCount = other.instanceCount; preservesDepth = other.preservesDepth
        instanceDelay = other.instanceDelay; instanceTransform = other.instanceTransform
        instanceColor = other.instanceColor
        instanceRedOffset = other.instanceRedOffset; instanceGreenOffset = other.instanceGreenOffset
        instanceBlueOffset = other.instanceBlueOffset; instanceAlphaOffset = other.instanceAlphaOffset
    }
}

@objc @implementation
extension CAReplicatorLayer {
    @nonobjc private let replicator = ReplicatorLayerState()

    /// Makes a replicator layer with the defaults.
    @objc override init() {
        super.init()
    }

    /// Makes the copy a presentation layer is: the replication's values come along.
    @objc(initWithLayer:) override init(layer: Any) {
        super.init(layer: layer)
        if let other = layer as? CAReplicatorLayer { replicator.copyValues(from: other.replicator) }
    }

    /// The values a replicator layer starts with, for the keys it adds.
    @objc(defaultValueForKey:) public override class func defaultValue(forKey key: String) -> Any? {
        switch key {
        case "instanceCount": return NSNumber(value: 1)
        case "instanceColor": return sRGBColor(1, 1, 1)
        default: return super.defaultValue(forKey: key)
        }
    }

    /// How many copies there are, the original included.
    @objc var instanceCount: Int {
        get { replicator.instanceCount }
        set { updateValue("instanceCount", in: replicator, \.instanceCount, to: newValue) }
    }

    /// Whether the copies keep their depth relative to one another.
    @objc var preservesDepth: Bool {
        get { replicator.preservesDepth }
        set { updateValue("preservesDepth", in: replicator, \.preservesDepth, to: newValue) }
    }

    /// The time each copy's animations start after the previous copy's.
    @objc var instanceDelay: CFTimeInterval {
        get { replicator.instanceDelay }
        set { updateValue("instanceDelay", in: replicator, \.instanceDelay, to: newValue) }
    }

    /// The transform applied once more for each copy.
    @objc var instanceTransform: CATransform3D {
        get { replicator.instanceTransform }
        set {
            updateValue("instanceTransform", in: replicator, \.instanceTransform, to: newValue,
                        equal: { CATransform3DEqualToTransform($0, $1) })
        }
    }

    /// The color the first copy is multiplied by.
    @objc var instanceColor: CGColor? {
        get { replicator.instanceColor }
        set { updateValue("instanceColor", in: replicator, \.instanceColor, to: newValue) }
    }

    /// The change of the red component from one copy to the next.
    @objc var instanceRedOffset: Float {
        get { replicator.instanceRedOffset }
        set { updateValue("instanceRedOffset", in: replicator, \.instanceRedOffset, to: newValue) }
    }

    /// The change of the green component from one copy to the next.
    @objc var instanceGreenOffset: Float {
        get { replicator.instanceGreenOffset }
        set { updateValue("instanceGreenOffset", in: replicator, \.instanceGreenOffset, to: newValue) }
    }

    /// The change of the blue component from one copy to the next.
    @objc var instanceBlueOffset: Float {
        get { replicator.instanceBlueOffset }
        set { updateValue("instanceBlueOffset", in: replicator, \.instanceBlueOffset, to: newValue) }
    }

    /// The change of the alpha component from one copy to the next.
    @objc var instanceAlphaOffset: Float {
        get { replicator.instanceAlphaOffset }
        set { updateValue("instanceAlphaOffset", in: replicator, \.instanceAlphaOffset, to: newValue) }
    }
}
