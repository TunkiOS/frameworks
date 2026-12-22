import SpriteCore

/// How `SKSpriteNode.centerRect`, in unit coordinates with y up, maps onto the engine's, with y down.
public enum SpriteCenterRect {
    /// The engine's center rectangle for the sprite's.
    public static func engine(x: Double, y: Double, width: Double, height: Double) -> Rect {
        Rect(x: Float(x), y: Float(1 - (y + height)), width: Float(width), height: Float(height))
    }

    /// The sprite's center rectangle for the engine's, as x, y, width and height.
    public static func sdk(_ rect: Rect) -> (x: Double, y: Double, width: Double, height: Double) {
        (Double(rect.origin.x), Double(1 - rect.origin.y - rect.size.y), Double(rect.size.x), Double(rect.size.y))
    }
}

/// How `SKSpriteNode.scale(to:)` reaches a size.
///
/// QUIRK: the method changes the node's scale, not its size: a 10 by 20 sprite scaled to 30 by
/// 10 gets an x scale of 3 and a y scale of 0.5 (replacing any scale it had) and a frame of 30
/// by 10, and a sprite of zero size keeps a scale of 1. Observed through SKSpriteNode's
/// properties on macOS 27; pinned by `spritesScaleToASize` and the sprite block of
/// Tests/main.swift.
public enum SpriteSizing {
    /// The scale that shows a sprite of `size` at `target`, or `nil` when the sprite has no
    /// width or height to scale.
    public static func scale(showing size: Vector2, at target: Vector2) -> Vector2? {
        guard size.x != 0, size.y != 0 else { return nil }
        return target / size
    }
}
