import CoreGraphics
import Foundation

/// A replicator layer's own values: the copies and how each differs from the last. Transforms are 16 numbers, row by row.
public final class ReplicatorLayerState {
    /// Makes the state with its defaults.
    public init() {}

    public var instanceCount = 1
    public var preservesDepth = false
    public var instanceDelay: CFTimeInterval = 0
    public var instanceTransform: [Double] = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]
    public var instanceColor: CGColor? = sRGBColor(1, 1, 1)
    public var instanceRedOffset: Float = 0
    public var instanceGreenOffset: Float = 0
    public var instanceBlueOffset: Float = 0
    public var instanceAlphaOffset: Float = 0

    public func copyValues(from other: ReplicatorLayerState) {
        instanceCount = other.instanceCount; preservesDepth = other.preservesDepth
        instanceDelay = other.instanceDelay; instanceTransform = other.instanceTransform
        instanceColor = other.instanceColor
        instanceRedOffset = other.instanceRedOffset; instanceGreenOffset = other.instanceGreenOffset
        instanceBlueOffset = other.instanceBlueOffset; instanceAlphaOffset = other.instanceAlphaOffset
    }
}
