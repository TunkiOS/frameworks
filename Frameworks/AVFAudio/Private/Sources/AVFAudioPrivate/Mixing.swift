import Foundation

public struct Vector: Equatable, Sendable {
    public var x: Float, y: Float, z: Float
    public init(_ x: Float, _ y: Float, _ z: Float) { (self.x, self.y, self.z) = (x, y, z) }
    public static let zero = Vector(0, 0, 0)

    static func - (a: Vector, b: Vector) -> Vector { Vector(a.x - b.x, a.y - b.y, a.z - b.z) }
    func dot(_ other: Vector) -> Float { x * other.x + y * other.y + z * other.z }
    func cross(_ other: Vector) -> Vector { Vector(y * other.z - z * other.y, z * other.x - x * other.z, x * other.y - y * other.x) }
    var length: Float { dot(self).squareRoot() }
    var unit: Vector { let length = length; return length > 0 ? Vector(x / length, y / length, z / length) : self }
}

/// Which way somebody faces. The angles are in degrees: a turn to the right, a look up, and a tilt to the right.
public struct Facing: Equatable, Sendable {
    public var forward = Vector(0, 0, -1), up = Vector(0, 1, 0)
    public init() {}
    public init(forward: Vector, up: Vector) { (self.forward, self.up) = (forward, up) }
    public init(yaw: Float, pitch: Float, roll: Float) {
        let (y, p, r) = (yaw * .pi / 180, pitch * .pi / 180, roll * .pi / 180)
        forward = Vector(sin(y) * cos(p), sin(p), -cos(y) * cos(p))
        let level = Vector(cos(y), 0, sin(y)), top = level.cross(forward)
        up = Vector(top.x * cos(r) + level.x * sin(r), top.y * cos(r) + level.y * sin(r), top.z * cos(r) + level.z * sin(r))
    }
    public var angles: (yaw: Float, pitch: Float, roll: Float) {
        let forward = forward.unit, yaw = atan2(forward.x, -forward.z), pitch = asin(min(max(forward.y, -1), 1))
        let level = Vector(cos(yaw), 0, sin(yaw)), top = level.cross(forward), up = up.unit
        return (yaw * 180 / .pi, pitch * 180 / .pi, atan2(up.dot(level), up.dot(top)) * 180 / .pi)
    }
}

/// What a source of sound asks of the mixers it goes to.
public struct MixSettings: Equatable, Sendable {
    public var volume: Float = 1, pan: Float = 0
    public var algorithm = 0, sourceMode = 0, inHeadMode = 0
    public var rate: Float = 1, reverb: Float = 0, obstruction: Float = 0, occlusion: Float = 0
    public var position = Vector.zero
    public init() {}

    /// How much of each channel that comes in goes to each that goes out: `out` numbers for every channel in.
    public func gains(from input: Int, to output: Int) -> [Float] {
        let volume = max(0, volume), pan = min(max(pan, -1), 1)
        var gains = [Float](repeating: 0, count: input * output)
        switch (input, output) {
        case (1, 1): gains[0] = volume
        case (1, 2...):
            // A single channel is as loud anywhere between the two sides.
            let angle = (pan + 1) * .pi / 4
            (gains[0], gains[1]) = (volume * cos(angle), volume * sin(angle))
        case (2, 1): (gains[0], gains[1]) = (volume * Float(0.5).squareRoot(), volume * Float(0.5).squareRoot())
        default:
            for channel in 0..<min(input, output) { gains[channel * output + channel] = volume }
            // Two channels keep their sides, and the one that the sound goes away from becomes weaker.
            if input == 2 {
                gains[0] *= min(1, 1 - pan)
                gains[output + 1] *= min(1, 1 + pan)
            }
        }
        return gains
    }
}

/// How loud something is for how far away it is.
public struct DistanceModel: Equatable, Sendable {
    /// 1 is exponential, 2 inverse, 3 linear.
    public var model = 2, reference: Float = 1, maximum: Float = 100_000, rolloff: Float = 1
    public init() {}

    public func gain(_ distance: Float) -> Float {
        let far = min(max(distance, reference), max(maximum, reference))
        switch model {
        case 1: return reference > 0 ? pow(far / reference, -rolloff) : 1
        case 3: return maximum > reference ? min(max(1 - rolloff * (far - reference) / (maximum - reference), 0), 1) : 1
        default:
            let whole = reference + rolloff * (far - reference)
            return whole > 0 ? reference / whole : 1
        }
    }
}

/// Where a listener is, and what the two ears get of a point.
public struct Listener: Equatable, Sendable {
    public var position = Vector.zero, facing = Facing()
    public init() {}

    // QUIRK: a point is panned with equal power between the two channels until it is 45 degrees off the middle, ahead or behind,
    // and is heard from one channel only beyond that; its height counts for the distance alone. Observed on macOS 27 with a
    // constant signal through an environment node, every 10 degrees. Test: spatial panning.
    public func pan(_ point: Vector) -> (left: Float, right: Float, distance: Float) {
        let away = point - position, right = facing.forward.cross(facing.up).unit
        let (side, ahead) = (away.dot(right), away.dot(facing.forward.unit))
        let quarter = Float.pi / 4, angle = side == 0 && ahead == 0 ? 0 : min(max(atan2(side, abs(ahead)), -quarter), quarter)
        return (cos(quarter + angle), sin(quarter + angle), away.length)
    }
}

/// Gains that go to where they are wanted little by little.
struct GainRamp {
    // QUIRK: a gain changes by 40 in a second, whatever it is and wherever it goes. Observed on macOS 27 for the volume and pan of a
    // player and the volume of a mixer, set while the engine renders. Test: volume changes slide.
    static let speed: Float = 40
    private(set) var now: [Float] = []

    /// Adds a block to another, with gains as `MixSettings` has them.
    mutating func mix(_ input: Planes, into output: inout Planes, gains: [Float], rate: Double) {
        if now.count != gains.count { now = gains }
        let step = Self.speed / Float(rate), width = output.count
        for index in gains.indices {
            var gain = now[index]
            let wanted = gains[index], source = index / width, target = index % width
            guard gain != 0 || wanted != 0 else { continue }
            output[target].withUnsafeMutableBufferPointer { out in
                input[source].withUnsafeBufferPointer { samples in
                    for frame in 0..<min(out.count, samples.count) {
                        out[frame] += samples[frame] * gain
                        if gain != wanted { gain = gain < wanted ? min(wanted, gain + step) : max(wanted, gain - step) }
                    }
                }
            }
            now[index] = gain
        }
    }
    mutating func reset() { now = [] }
}
