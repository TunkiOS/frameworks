import Foundation

/// A force that everything in a region feels.
public struct FieldModel: Sendable {

    public enum Kind: Sendable {
        case drag, vortex, radialGravity, linearGravity, spring, electric, magnetic
        case noise(smoothness: Double, speed: Double)
        case turbulence(smoothness: Double, speed: Double)
    }

    public var kind: Kind
    public var strength = 1.0
    public var falloffExponent = 0.0
    public var minimumDistance = 1e-6
    public var halfExtent = Vector3(repeating: .greatestFiniteMagnitude)
    public var isEllipsoid = false
    public var isOutside = false
    public var offset = Vector3.zero
    public var direction = Vector3(0, -1, 0)

    public init(_ kind: Kind) { self.kind = kind }

    /// Whether a point in the field's node's space is in the region the field acts in.
    public func contains(_ point: Vector3) -> Bool {
        let place = (point - offset) / halfExtent
        let isInside = isEllipsoid ? place.dot(place) <= 1 : abs(place.x) <= 1 && abs(place.y) <= 1 && abs(place.z) <= 1
        return isInside != isOutside
    }

    /// The force on something at a place in the field's node's space, in that space.
    public func force(at point: Vector3, velocity: Vector3, mass: Double, charge: Double, time: Double) -> Vector3 {
        let away = point - offset
        let distance = max(away.length, minimumDistance)
        let falloff = falloffExponent == 0 ? 1 : pow(distance, -falloffExponent)
        let size = strength * falloff
        switch kind {
        case .drag: return velocity * -size
        case .vortex: return direction.normalized.cross(away) * (size * mass)
        case .radialGravity: return away.normalized * (-size * mass)
        case .linearGravity: return direction.normalized * (size * mass)
        case .spring: return away * -size
        case .electric: return away.normalized * (size * charge)
        case .magnetic: return velocity.cross(direction.normalized) * (size * charge)
        case .noise(let smoothness, let speed):
            return Self.noise(point, smoothness: smoothness, time: time * speed) * size
        case .turbulence(let smoothness, let speed):
            return Self.noise(point, smoothness: smoothness, time: time * speed) * (size * velocity.length)
        }
    }

    /// A smooth push that differs from place to place, each part from -1 to 1.
    static func noise(_ point: Vector3, smoothness: Double, time: Double) -> Vector3 {
        let scale = 1 + (1 - min(max(smoothness, 0), 1)) * 4
        let p = point * scale
        func value(_ p: Vector3, _ seed: Int) -> Double {
            let cell = Vector3(p.x.rounded(.down), p.y.rounded(.down), p.z.rounded(.down))
            let part = p - cell
            let ease = part * part * (Vector3(repeating: 3) - 2 * part)
            var sum = 0.0
            for corner in 0..<8 {
                let step = Vector3(Double(corner & 1), Double(corner >> 1 & 1), Double(corner >> 2))
                let weight = (step.x == 1 ? ease.x : 1 - ease.x) * (step.y == 1 ? ease.y : 1 - ease.y) * (step.z == 1 ? ease.z : 1 - ease.z)
                sum += weight * hash(cell + step, seed)
            }
            return sum
        }
        let moved = p + Vector3(time, time * 0.7, time * 1.3)
        return Vector3(value(moved, 1), value(moved, 2), value(moved, 3))
    }

    private static func hash(_ cell: Vector3, _ seed: Int) -> Double {
        func bits(_ value: Double) -> UInt64 { UInt64(bitPattern: Int64(max(min(value, 1e15), -1e15))) }
        var h = bits(cell.x) &* 0x9E37_79B9_7F4A_7C15 ^ bits(cell.y) &* 0xC2B2_AE3D_27D4_EB4F ^ bits(cell.z) &* 0x1656_67B1_9E37_79F9
        h = (h ^ UInt64(seed) &* 0xD6E8_FEB8_6659_FD93)
        h = (h ^ (h >> 32)) &* 0xD6E8_FEB8_6659_FD93
        h ^= h >> 32
        return Double(h & 0xFFFF_FFFF) / Double(0xFFFF_FFFF as UInt64) * 2 - 1
    }
}
