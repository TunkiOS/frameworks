import SpriteCore
import SpriteGraph

/// The engine's shape node, with the frame SpriteKit gives a shape: the path's outline
/// grown by half the line width, the glow, and a margin for smoothing the stroke's edge.
/// Measured on the system's shape nodes: a circle of radius 10 with a line width of 1 has
/// a frame 23.4 across, and one with a width of 11 has a frame 33.4 across.
final class SKShapeEngineNode: ShapeNode {
    /// How far past a stroke's outline the frame reaches.
    static let edgeMargin: Float = 1.2

    override var localBounds: Rect? {
        guard !path.isEmpty else { return nil }
        let bounds = path.boundingBox
        guard lineWidth > 0 || glowWidth > 0 else { return bounds }
        let reach = lineWidth + glowWidth * 2 + Self.edgeMargin * 2
        var low = bounds.origin, high = bounds.origin + bounds.size
        for polygon in path.strokePolygons(lineWidth: reach, cap: lineCap, join: lineJoin, miterLimit: miterLimit) {
            for point in polygon {
                low = Vector2(min(low.x, point.x), min(low.y, point.y))
                high = Vector2(max(high.x, point.x), max(high.y, point.y))
            }
        }
        return Rect(origin: low, size: high - low)
    }
}
