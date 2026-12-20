import CoreGraphics
import Foundation

/// An emitter cell's own values, apart from the cell's identity.
public final class EmitterCellState {
    /// Makes the state with its defaults.
    public init() {}

    /// The cell's local timing values.
    public var beginTime = 0.0
    public var duration = 0.0
    public var speed: Float = 1
    public var timeOffset = 0.0
    public var repeatCount: Float = 0
    public var repeatDuration = 0.0
    public var autoreverses = false
    public var fillMode = "removed"

    public var name: String?
    public var enabled = true
    public var birthRate: Float = 0
    public var lifetime: Float = 0
    public var lifetimeRange: Float = 0
    public var emissionLatitude: CGFloat = 0
    public var emissionLongitude: CGFloat = 0
    public var emissionRange: CGFloat = 0
    public var velocity: CGFloat = 0
    public var velocityRange: CGFloat = 0
    public var xAcceleration: CGFloat = 0
    public var yAcceleration: CGFloat = 0
    public var zAcceleration: CGFloat = 0
    public var scale: CGFloat = 1
    public var scaleRange: CGFloat = 0
    public var scaleSpeed: CGFloat = 0
    public var spin: CGFloat = 0
    public var spinRange: CGFloat = 0
    public var redRange: Float = 0
    public var greenRange: Float = 0
    public var blueRange: Float = 0
    public var alphaRange: Float = 0
    public var redSpeed: Float = 0
    public var greenSpeed: Float = 0
    public var blueSpeed: Float = 0
    public var alphaSpeed: Float = 0
    public var contentsScale: CGFloat = 1
    public var minificationFilterBias: Float = 0
    public var color: CGColor? = sRGBColor(1, 1, 1)
    public var contents: Any?
    public var contentsRect = CGRect(x: 0, y: 0, width: 1, height: 1)
    public var minificationFilter = "linear"
    public var magnificationFilter = "linear"
    public var emitterCells: [AnyObject]?
    public var style: [AnyHashable: Any]?
    /// Values stored under keys the cell does not define.
    public var extra: [String: Any] = [:]
    /// The keys that have been set, which are the ones worth archiving.
    public var assigned: Set<String> = []
}
