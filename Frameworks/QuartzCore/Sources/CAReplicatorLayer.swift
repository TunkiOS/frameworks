import CoreGraphics
import Foundation
import QuartzCorePrivate

@objc @implementation
extension CAReplicatorLayer {
    @nonobjc private let replicator = ReplicatorLayerState()

    /// Makes a replicator layer with the defaults.
    @objc override init() {
        super.init()
    }

    /// Makes the copy a presentation layer is: the replication's values come along.
    /// Makes the layer from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Archiving is secure.
    @objc public override class var supportsSecureCoding: Bool { true }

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
        get { CATransform3D(doubles: replicator.instanceTransform) }
        set {
            updateValue("instanceTransform", in: replicator, \.instanceTransform, to: newValue.doubles,
                        equal: { $0 == $1 })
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
