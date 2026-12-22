import SpriteCore

/// The geometry decisions of `SKShapeNode`'s factories and line settings.
public enum ShapeGeometry {
    /// The corner of a rectangle of a size centered on the origin.
    public static func centeredOrigin(width: Double, height: Double) -> (x: Double, y: Double) {
        (-width / 2, -height / 2)
    }

    /// The corner radius of a rounded rectangle: never negative, and no more than half the
    /// shorter side.
    public static func cornerRadius(_ radius: Double, width: Double, height: Double) -> Double {
        min(max(radius, 0), min(width, height) / 2)
    }

    /// How far a path with the given bounds moves so that their center is at the origin.
    public static func centeringOffset(x: Double, y: Double, width: Double, height: Double) -> (x: Double, y: Double) {
        (-(x + width / 2), -(y + height / 2))
    }

    /// The engine's line cap for a `CGLineCap` code (butt 0, round 1, square 2); others butt.
    public static func lineCap(code: Int32) -> LineCap {
        switch code {
        case 1: .round
        case 2: .square
        default: .butt
        }
    }

    /// The `CGLineCap` code of an engine line cap.
    public static func code(of cap: LineCap) -> Int32 {
        switch cap {
        case .butt: 0
        case .round: 1
        case .square: 2
        }
    }

    /// The engine's line join for a `CGLineJoin` code (miter 0, round 1, bevel 2); others bevel.
    public static func lineJoin(code: Int32) -> LineJoin {
        switch code {
        case 0: .miter
        case 1: .round
        default: .bevel
        }
    }

    /// The `CGLineJoin` code of an engine line join.
    public static func code(of join: LineJoin) -> Int32 {
        switch join {
        case .miter: 0
        case .round: 1
        case .bevel: 2
        }
    }

    /// A line or glow width, never negative.
    public static func width(_ value: Double) -> Float {
        Float(max(value, 0))
    }
}
