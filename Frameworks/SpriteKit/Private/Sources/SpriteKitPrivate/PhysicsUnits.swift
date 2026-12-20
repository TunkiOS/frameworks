import SpriteCore

/// Conversions between SpriteKit's physics units and the engine's.
///
/// SpriteKit measures world quantities in meters at 150 points to the meter, while the engine
/// works in points. Masses are kilograms in both once a density is divided by the area
/// of a square meter in points; linear forces and impulses then need no change. The values
/// here were measured through the public API with a body that has no damping or gravity: an impulse of 1 on
/// a ten-point circle (0.01396 kilograms) gives it 71.6 points a second, and an angular impulse of
/// 1 gives it 32 229 radians a second, which is 22 500 times what the same number does to the
/// engine's inertia in kilogram points squared.
///
/// QUIRK: observed on macOS 27.0.1 by applying impulses to a body that is on a node in a scene;
/// pinned by `defaultBodiesHaveSpriteKitsMass` and `angularImpulsesFollowTheMeasuredScale`.
public enum PhysicsUnits {
    /// Points in a meter.
    public static let pointsPerMeter: Float = 150

    /// Points squared in a square meter, which also scales torque and angular impulse.
    public static let pointsSquaredPerSquareMeter: Float = pointsPerMeter * pointsPerMeter

    /// The engine's gravity, in points per second squared, for SpriteKit's in meters.
    public static func engineGravity(_ gravity: Vector2) -> Vector2 { gravity * pointsPerMeter }

    /// SpriteKit's gravity, in meters per second squared, for the engine's.
    public static func gravity(fromEngine gravity: Vector2) -> Vector2 { gravity / pointsPerMeter }

    /// The engine's density for SpriteKit's (kilograms per square meter).
    public static func engineDensity(_ density: Float) -> Float { density / pointsSquaredPerSquareMeter }

    /// SpriteKit's density for the engine's.
    public static func density(fromEngine density: Float) -> Float { density * pointsSquaredPerSquareMeter }

    /// SpriteKit's area, in square meters, for an area in square points.
    public static func area(fromEngine area: Float) -> Float { area / pointsSquaredPerSquareMeter }

    /// The engine's torque, or angular impulse, for SpriteKit's.
    public static func engineAngular(_ value: Float) -> Float { value * pointsSquaredPerSquareMeter }
}
