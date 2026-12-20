import CoreGraphics
import Foundation

/// A shape layer's own values: its path and how it is filled and stroked. Typed strings are kept as their raw values.
public final class ShapeLayerState {
    /// Makes the state with its defaults.
    public init() {}

    public var path: CGPath?
    public var fillColor: CGColor? = sRGBColor(0, 0, 0)
    public var fillRule = "non-zero"
    public var strokeColor: CGColor?
    public var strokeStart: CGFloat = 0
    public var strokeEnd: CGFloat = 1
    public var lineWidth: CGFloat = 1
    public var miterLimit: CGFloat = 10
    public var lineCap = "butt"
    public var lineJoin = "miter"
    public var lineDashPhase: CGFloat = 0
    public var lineDashPattern: [NSNumber]?

    public func copyValues(from other: ShapeLayerState) {
        path = other.path; fillColor = other.fillColor; fillRule = other.fillRule
        strokeColor = other.strokeColor; strokeStart = other.strokeStart; strokeEnd = other.strokeEnd
        lineWidth = other.lineWidth; miterLimit = other.miterLimit
        lineCap = other.lineCap; lineJoin = other.lineJoin
        lineDashPhase = other.lineDashPhase; lineDashPattern = other.lineDashPattern
    }
}
