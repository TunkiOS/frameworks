import CoreGraphics
import Foundation

/// A gradient layer's own values: its colors, their locations and the line they run along.
public final class GradientLayerState {
    /// Makes the state with its defaults.
    public init() {}

    public var colors: [Any]?
    public var locations: [NSNumber]?
    public var startPoint = CGPoint(x: 0.5, y: 0)
    public var endPoint = CGPoint(x: 0.5, y: 1)
    public var type = "axial"

    public func copyValues(from other: GradientLayerState) {
        colors = other.colors; locations = other.locations
        startPoint = other.startPoint; endPoint = other.endPoint; type = other.type
    }
}
