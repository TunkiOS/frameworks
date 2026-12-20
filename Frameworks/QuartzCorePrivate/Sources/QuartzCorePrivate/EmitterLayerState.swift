import CoreGraphics
import Foundation

/// An emitter layer's own values: where particles are born and how the cells are driven. Cells are held as objects.
public final class EmitterLayerState {
    /// Makes the state with its defaults.
    public init() {}

    public var emitterCells: [AnyObject]?
    public var birthRate: Float = 1
    public var lifetime: Float = 1
    public var emitterPosition = CGPoint.zero
    public var emitterZPosition: CGFloat = 0
    public var emitterSize = CGSize.zero
    public var emitterDepth: CGFloat = 0
    public var emitterShape = "point"
    public var emitterMode = "volume"
    public var renderMode = "unordered"
    public var preservesDepth = false
    public var velocity: Float = 1
    public var scale: Float = 1
    public var spin: Float = 1
    public var seed: UInt32 = 0
    /// The media time the system began, which particles are counted from.
    public var started: Double = 0
    /// A fixed number of seconds since the start to draw, instead of the time now.
    public var fixedTime: Double?

    public func copyValues(from other: EmitterLayerState) {
        emitterCells = other.emitterCells; birthRate = other.birthRate; lifetime = other.lifetime
        emitterPosition = other.emitterPosition; emitterZPosition = other.emitterZPosition
        emitterSize = other.emitterSize; emitterDepth = other.emitterDepth
        emitterShape = other.emitterShape; emitterMode = other.emitterMode; renderMode = other.renderMode
        preservesDepth = other.preservesDepth; velocity = other.velocity; scale = other.scale
        spin = other.spin; seed = other.seed
        started = other.started; fixedTime = other.fixedTime
    }
}
