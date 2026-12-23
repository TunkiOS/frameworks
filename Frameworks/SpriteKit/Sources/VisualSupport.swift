import CoreGraphics
import SpriteCore
import SpriteKitPrivate

// Helpers shared by the visual node types.

/// The engine's blend mode for an `SKBlendMode` value (see `BlendModeCode`).
func engineBlendMode(_ rawValue: Int) -> BlendMode { BlendModeCode.engine(rawValue) }

extension CGPath {
    /// The path as an engine path.
    var enginePath: Path {
        var result = Path()
        applyWithBlock { pointer in
            let element = pointer.pointee
            let points = element.points
            switch element.type {
            case .moveToPoint: result.move(to: points[0].vector)
            case .addLineToPoint: result.addLine(to: points[0].vector)
            case .addQuadCurveToPoint: result.addQuadCurve(to: points[1].vector, control: points[0].vector)
            case .addCurveToPoint: result.addCurve(to: points[2].vector, control1: points[0].vector, control2: points[1].vector)
            case .closeSubpath: result.closeSubpath()
            @unknown default: break
            }
        }
        return result
    }
}

extension Path {
    /// The path as a Core Graphics path.
    var cgPath: CGPath {
        let result = CGMutablePath()
        for element in elements {
            switch element {
            case let .move(point): result.move(to: CGPoint(point))
            case let .line(point): result.addLine(to: CGPoint(point))
            case let .quadCurve(point, control): result.addQuadCurve(to: CGPoint(point), control: CGPoint(control))
            case let .curve(point, control1, control2): result.addCurve(to: CGPoint(point), control1: CGPoint(control1), control2: CGPoint(control2))
            case .close: result.closeSubpath()
            }
        }
        return result
    }
}
