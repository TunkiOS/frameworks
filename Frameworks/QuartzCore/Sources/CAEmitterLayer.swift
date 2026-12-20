import CoreGraphics
import Foundation
import QuartzCorePrivate

@objc @implementation
extension CAEmitterLayer {
    @nonobjc private let emitter = EmitterLayerState()

    /// Makes an emitter layer with the defaults.
    @objc override init() {
        super.init()
    }

    /// Makes the copy a presentation layer is: the emitter's values come along.
    @objc(initWithLayer:) override init(layer: Any) {
        super.init(layer: layer)
        if let other = layer as? CAEmitterLayer { emitter.copyValues(from: other.emitter) }
    }

    /// The values an emitter layer starts with, for the keys it adds.
    @objc(defaultValueForKey:) public override class func defaultValue(forKey key: String) -> Any? {
        switch key {
        case "birthRate", "lifetime", "velocity", "scale", "spin": return NSNumber(value: Float(1))
        case "emitterShape": return "point"
        case "emitterMode": return "volume"
        case "renderMode": return "unordered"
        default: return super.defaultValue(forKey: key)
        }
    }

    /// The cells that make the particles.
    @objc var emitterCells: [CAEmitterCell]? {
        get { emitter.emitterCells as? [CAEmitterCell] }
        set {
            updateValue("emitterCells", in: emitter, \.emitterCells, to: newValue.map { $0 as [AnyObject] },
                        equal: { ($0 as NSArray?) == ($1 as NSArray?) })
        }
    }

    /// A multiplier for the cells' birth rates.
    @objc var birthRate: Float {
        get { emitter.birthRate }
        set { updateValue("birthRate", in: emitter, \.birthRate, to: newValue) }
    }

    /// A multiplier for the cells' lifetimes.
    @objc var lifetime: Float {
        get { emitter.lifetime }
        set { updateValue("lifetime", in: emitter, \.lifetime, to: newValue) }
    }

    /// Where the emitter sits.
    @objc var emitterPosition: CGPoint {
        get { emitter.emitterPosition }
        set { updateValue("emitterPosition", in: emitter, \.emitterPosition, to: newValue) }
    }

    /// The emitter's position along the z axis.
    @objc var emitterZPosition: CGFloat {
        get { emitter.emitterZPosition }
        set { updateValue("emitterZPosition", in: emitter, \.emitterZPosition, to: newValue) }
    }

    /// The size of the emitter's shape.
    @objc var emitterSize: CGSize {
        get { emitter.emitterSize }
        set { updateValue("emitterSize", in: emitter, \.emitterSize, to: newValue) }
    }

    /// The depth of the emitter's shape.
    @objc var emitterDepth: CGFloat {
        get { emitter.emitterDepth }
        set { updateValue("emitterDepth", in: emitter, \.emitterDepth, to: newValue) }
    }

    /// The shape particles are born within.
    @objc var emitterShape: CAEmitterLayerEmitterShape {
        get { CAEmitterLayerEmitterShape(rawValue: emitter.emitterShape) }
        set { updateValue("emitterShape", in: emitter, \.emitterShape, to: newValue.rawValue) }
    }

    /// Where on the shape particles are born.
    @objc var emitterMode: CAEmitterLayerEmitterMode {
        get { CAEmitterLayerEmitterMode(rawValue: emitter.emitterMode) }
        set { updateValue("emitterMode", in: emitter, \.emitterMode, to: newValue.rawValue) }
    }

    /// The order particles are composited in.
    @objc var renderMode: CAEmitterLayerRenderMode {
        get { CAEmitterLayerRenderMode(rawValue: emitter.renderMode) }
        set { updateValue("renderMode", in: emitter, \.renderMode, to: newValue.rawValue) }
    }

    /// Whether particles keep their depth relative to one another.
    @objc var preservesDepth: Bool {
        get { emitter.preservesDepth }
        set { updateValue("preservesDepth", in: emitter, \.preservesDepth, to: newValue) }
    }

    /// A multiplier for the cells' velocities.
    @objc var velocity: Float {
        get { emitter.velocity }
        set { updateValue("velocity", in: emitter, \.velocity, to: newValue) }
    }

    /// A multiplier for the cells' scales.
    @objc var scale: Float {
        get { emitter.scale }
        set { updateValue("scale", in: emitter, \.scale, to: newValue) }
    }

    /// A multiplier for the cells' spins.
    @objc var spin: Float {
        get { emitter.spin }
        set { updateValue("spin", in: emitter, \.spin, to: newValue) }
    }

    /// The seed of the emitter's random numbers.
    @objc var seed: UInt32 {
        get { emitter.seed }
        set { updateValue("seed", in: emitter, \.seed, to: newValue) }
    }
}
