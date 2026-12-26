#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// A place, direction or speed in space.
public struct Vector: Equatable, Sendable {
    public var x, y, z: Float

    public init(_ x: Float, _ y: Float, _ z: Float) { (self.x, self.y, self.z) = (x, y, z) }

    public static let zero = Vector(0, 0, 0)

    var length: Float { dot(self).squareRoot() }

    /// The same direction with a length of one, or nothing for no direction.
    var unit: Vector? {
        let length = length
        return length > 0 && length.isFinite ? Vector(x / length, y / length, z / length) : nil
    }

    var isFinite: Bool { x.isFinite && y.isFinite && z.isFinite }

    func dot(_ other: Vector) -> Float { x * other.x + y * other.y + z * other.z }

    func cross(_ other: Vector) -> Vector {
        Vector(y * other.z - z * other.y, z * other.x - x * other.z, x * other.y - y * other.x)
    }

    static func - (left: Vector, right: Vector) -> Vector { Vector(left.x - right.x, left.y - right.y, left.z - right.z) }
}

/// How sound fades with distance. The formulas are those of section 3.4 of the OpenAL 1.1 specification.
@frozen public enum DistanceModel: Int32, Sendable {
    case none = 0
    case inverse = 0xD001, inverseClamped, linear, linearClamped, exponent, exponentClamped

    func gain(distance: Float, reference: Float, maximum: Float, rolloff: Float) -> Float {
        var distance = distance
        switch self {
        case .inverseClamped, .linearClamped, .exponentClamped: distance = min(max(distance, reference), max(maximum, reference))
        case .linear: distance = min(distance, maximum)
        default: break
        }
        switch self {
        case .none: return 1
        case .inverse, .inverseClamped:
            let divisor = reference + rolloff * (distance - reference)
            return divisor > 0 ? reference / divisor : 1
        case .linear, .linearClamped:
            return maximum == reference ? 1 : max(0, 1 - rolloff * (distance - reference) / (maximum - reference))
        case .exponent, .exponentClamped:
            return distance > 0 && reference > 0 ? powf(distance / reference, -rolloff) : 1
        }
    }
}

/// Who hears: where they are, how they are turned, and how loud everything is.
public struct Listener: Equatable, Sendable {
    public var gain: Float = 1
    public var position = Vector.zero, velocity = Vector.zero
    /// Where the listener looks, and which way is up.
    public var forward = Vector(0, 0, -1), up = Vector(0, 1, 0)

    public init() {}
}

/// What holds for all sources of a context.
public struct Space: Equatable, Sendable {
    public var listener = Listener()
    public var distanceModel = DistanceModel.inverseClamped
    public var dopplerFactor: Float = 1, dopplerVelocity: Float = 1, speedOfSound: Float = 343.3

    public init() {}

    /// How loud a source is in the left and right ear, for sound of one channel.
    public func gains(_ source: SourceSettings) -> (left: Float, right: Float) {
        let offset = source.isRelative ? source.position : source.position - listener.position
        let distance = offset.length
        var gain = source.gain * distanceModel.gain(
            distance: distance, reference: source.referenceDistance, maximum: source.maxDistance, rolloff: source.rolloff)
        gain *= cone(source, offset)
        gain = min(max(gain, source.minGain), source.maxGain) * listener.gain
        // The turn to the right, from -1 to 1, shared between the ears so that the power stays the same.
        let right = source.isRelative ? Vector(1, 0, 0) : listener.forward.cross(listener.up).unit ?? Vector(1, 0, 0)
        let turn = offset.unit.map { min(max($0.dot(right), -1), 1) } ?? 0
        return (gain * ((1 - turn) / 2).squareRoot(), gain * ((1 + turn) / 2).squareRoot())
    }

    /// What a source loses by facing away.
    private func cone(_ source: SourceSettings, _ offset: Vector) -> Float {
        guard let direction = source.direction.unit, let toSource = offset.unit, source.innerAngle < 360 else { return 1 }
        let angle = acosf(min(max(-toSource.dot(direction), -1), 1)) * 360 / .pi
        if angle <= source.innerAngle { return 1 }
        if angle >= source.outerAngle { return source.outerGain }
        return 1 + (source.outerGain - 1) * (angle - source.innerAngle) / (source.outerAngle - source.innerAngle)
    }

    /// How much faster a source sounds for its movement towards the listener.
    public func dopplerShift(_ source: SourceSettings) -> Float {
        let offset = source.isRelative ? source.position : source.position - listener.position
        let speed = speedOfSound * dopplerVelocity
        guard dopplerFactor > 0, speed > 0, let toListener = offset.unit.map({ Vector(-$0.x, -$0.y, -$0.z) }) else { return 1 }
        let limit = speed / dopplerFactor
        let hearing = min(toListener.dot(source.isRelative ? .zero : listener.velocity), limit)
        let sounding = min(toListener.dot(source.velocity), limit)
        let above = speed - dopplerFactor * hearing, below = speed - dopplerFactor * sounding
        // At the speed of sound there is no answer; a source as fast as that is held a hundred times up.
        return below > above / 100 ? above / below : 100
    }
}
