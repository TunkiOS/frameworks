import SpriteCore
import SpritePhysics

/// The settings of a field node that live in its kind, read and changed as the SDK's separate
/// properties.
public enum PhysicsFieldKindMath {
    /// The direction of a linear gravity or velocity field, and zero for any other.
    public static func direction(of kind: PhysicsField.Kind) -> Vector2 {
        switch kind {
        case let .linearGravity(vector), let .velocity(vector): return vector
        default: return .zero
        }
    }

    /// The kind with its direction replaced, when it has one.
    public static func kind(_ kind: PhysicsField.Kind, direction: Vector2) -> PhysicsField.Kind {
        switch kind {
        case .linearGravity: return .linearGravity(direction)
        case .velocity: return .velocity(direction)
        default: return kind
        }
    }

    /// The smoothness and animation speed of a noise or turbulence field, and zeros for any other.
    public static func noise(of kind: PhysicsField.Kind) -> (smoothness: Float, animationSpeed: Float) {
        switch kind {
        case let .noise(smoothness, speed), let .turbulence(smoothness, speed): return (smoothness, speed)
        default: return (0, 0)
        }
    }

    /// The kind with its smoothness and animation speed replaced, when it has them.
    public static func kind(_ kind: PhysicsField.Kind, smoothness: Float? = nil, animationSpeed: Float? = nil) -> PhysicsField.Kind {
        switch kind {
        case let .noise(oldSmoothness, oldSpeed):
            return .noise(smoothness: smoothness ?? oldSmoothness, animationSpeed: animationSpeed ?? oldSpeed)
        case let .turbulence(oldSmoothness, oldSpeed):
            return .turbulence(smoothness: smoothness ?? oldSmoothness, animationSpeed: animationSpeed ?? oldSpeed)
        default:
            return kind
        }
    }
}
