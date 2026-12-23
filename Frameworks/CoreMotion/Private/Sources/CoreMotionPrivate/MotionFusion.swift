import Foundation

/// The reference frames of an attitude, with the bits of `CMAttitudeReferenceFrame`.
public struct ReferenceFrames: OptionSet, Sendable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public static let arbitrary = ReferenceFrames(rawValue: 1), arbitraryCorrected = ReferenceFrames(rawValue: 2)
    public static let magneticNorth = ReferenceFrames(rawValue: 4), trueNorth = ReferenceFrames(rawValue: 8)

    /// The frames there are with some sensors. True north takes the device's place on the earth, which isn't known here.
    public static func available(accelerometer: Bool, gyroscope: Bool, magnetometer: Bool) -> ReferenceFrames {
        guard accelerometer else { return [] }
        return magnetometer ? [.arbitrary, .arbitraryCorrected, .magneticNorth] : .arbitrary
    }
}

/// Follows the device's attitude. The gyroscope says how it turns; the accelerometer where down is, slowly, since it also feels
/// the device being moved; and the magnetometer where north is.
public struct MotionFusion: Sendable {
    /// How long, in seconds, it takes to follow the accelerometer: with a gyroscope, and without one.
    private static let slow = 1.0, quick = 0.1
    /// Longer pauses than this say nothing about how the device turned.
    private static let longestStep = 0.25

    public let frame: ReferenceFrames
    public private(set) var attitude = Attitude.identity
    /// How fast the device turns, in radians per second.
    public private(set) var rotationRate = Vector.zero
    /// In g, without gravity.
    public private(set) var userAcceleration = Vector.zero
    /// In microtesla, once it was measured.
    public private(set) var magneticField: Vector?
    /// Whether the attitude is known.
    public private(set) var isReady = false
    private var gyroscopeTime: Double?, accelerometerTime: Double?, isNorthKnown = false

    public init(frame: ReferenceFrames) { self.frame = frame }

    public mutating func add(rotationRate rate: Vector, at time: Double) {
        rotationRate = rate
        defer { gyroscopeTime = time }
        guard isReady, let last = gyroscopeTime, time > last, time - last < Self.longestStep, rate.length > 0 else { return }
        attitude = (attitude * Attitude(angle: rate.length * (time - last), about: rate * (1 / rate.length))).normalized
    }

    /// Takes an acceleration in g, with gravity in it, so that a device that lies on its back has -1 for z.
    public mutating func add(acceleration: Vector, at time: Double) {
        let strength = acceleration.length
        defer {
            accelerometerTime = time
            userAcceleration = isReady ? acceleration - attitude.gravity : .zero
        }
        guard strength > 0 else { return }
        let down = acceleration * (1 / strength)
        guard isReady, let last = accelerometerTime else {
            attitude = Attitude(roll: atan2(down.x, -down.z), pitch: asin(min(max(-down.y, -1), 1)), yaw: 0)
            isReady = true
            return
        }
        // The more the device is pushed, the less what it feels says about down.
        let trust = max(0, 1 - 2 * abs(strength - 1)), step = min(max(time - last, 0), Self.longestStep)
        turn(toward: down * -1, share: trust * step / (step + (gyroscopeTime == nil ? Self.quick : Self.slow)))
    }

    /// Turns so that up comes nearer to where it was measured, without a turn about it.
    private mutating func turn(toward up: Vector, share: Double) {
        let axis = attitude.up.cross(up), angle = atan2(axis.length, attitude.up.dot(up))
        if axis.length > 1e-12 {
            attitude = (attitude * Attitude(angle: -angle * share, about: axis * (1 / axis.length))).normalized
        } else if angle > 1 {
            // It's upside down, and any way will do.
            attitude = (attitude * Attitude(angle: angle * share, about: Vector(0, 1, 0))).normalized
        }
    }

    public mutating func add(magneticField field: Vector, at time: Double) {
        magneticField = field
        guard isReady, !frame.isDisjoint(with: [.arbitraryCorrected, .magneticNorth]) else { return }
        let north = attitude.toReference(field), angle = atan2(north.y, north.x)
        guard hypot(north.x, north.y) > 1e-9 else { return }
        if frame == .magneticNorth {
            // North is the x axis.
            attitude = (Attitude(angle: -angle * (isNorthKnown ? 0.02 : 1), about: Vector(0, 0, 1)) * attitude).normalized
        } else if let first = firstNorth {
            let drift = remainder(angle - first, 2 * .pi)
            attitude = (Attitude(angle: -drift * 0.02, about: Vector(0, 0, 1)) * attitude).normalized
        } else {
            firstNorth = angle
        }
        isNorthKnown = true
    }
    /// Where north was at first, which the corrected frame keeps.
    private var firstNorth: Double?

    /// Which way the top of the device points, in degrees clockwise from north, or -1 when north isn't known.
    public var heading: Double {
        guard frame == .magneticNorth, isNorthKnown else { return -1 }
        let top = attitude.toReference(Vector(0, 1, 0)), degrees = -atan2(top.y, top.x) * 180 / .pi
        return degrees < 0 ? degrees + 360 : degrees
    }
}
