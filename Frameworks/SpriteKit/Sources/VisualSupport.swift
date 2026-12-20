import CoreGraphics
import SpriteCore

// Helpers shared by the visual node types.

/// The engine's blend mode for an `SKBlendMode` value. Subtract and the doubled multiply
/// have no engine counterpart and draw as alpha.
func engineBlendMode(_ rawValue: Int) -> BlendMode {
    switch rawValue {
    case 1: .add
    case 3: .multiply
    case 5: .screen
    case 6: .replace
    default: .alpha
    }
}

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
