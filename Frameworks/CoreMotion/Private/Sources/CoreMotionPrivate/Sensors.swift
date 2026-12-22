import Foundation

/// The sensors that a platform can have, by its numbers.
public enum Sensor: Int32, CaseIterable, Sendable { case accelerometer, gyroscope, magnetometer, pressure }

/// What a program asks for.
@frozen public enum MotionStream: Int, Sendable {
    case accelerometer, gyroscope, magnetometer, deviceMotion, altitude

    /// The sensors it takes, of the ones there are, or none if it can't be had.
    public func sensors(among present: Set<Sensor>, frame: ReferenceFrames) -> Set<Sensor> {
        switch self {
        case .accelerometer: return present.intersection([.accelerometer])
        case .gyroscope: return present.intersection([.gyroscope])
        case .magnetometer: return present.intersection([.magnetometer])
        case .altitude: return present.intersection([.pressure])
        case .deviceMotion:
            guard present.contains(.accelerometer) else { return [] }
            return present.intersection([.accelerometer, .gyroscope, .magnetometer])
        }
    }

    /// How long, in seconds, there is between two updates until the program says otherwise.
    // QUIRK: the magnetometer's is longer. Observed on macOS 27.0 (Mac Catalyst), and pinned by the public tests ("intervals").
    public var defaultInterval: Double { self == .magnetometer ? 0.04 : 0.01 }

    /// The interval that is used when a program asks for one.
    // QUIRK: shorter ones, zero and negative ones become 0.01 at once. Observed and pinned like the one above.
    public static func interval(_ asked: Double) -> Double { asked >= 0.01 ? asked : 0.01 }
}

/// Which of a sensor's readings are passed on, when it sends more than were asked for.
public struct Pacer: Sendable {
    public var interval: Double
    private var next: Double?
    public init(interval: Double) { self.interval = interval }

    /// Whether the reading of a time is due.
    public mutating func isDue(at time: Double) -> Bool {
        // Sensors aren't punctual, and one that is early by a little isn't skipped.
        if let next, time < next - interval / 4, time > next - 2 * interval { return false }
        // Counting from when it was due keeps the rate. After a pause it starts again.
        next = max((next ?? time) + interval, time + interval / 2)
        return true
    }
}

/// How much higher the device is than when it started.
public struct Barometer: Sendable {
    private var first: Double?
    public init() {}

    /// The change in meters for a pressure in hectopascal, by the international barometric formula.
    public mutating func relativeAltitude(pressure: Double) -> Double {
        guard pressure > 0 else { return 0 }
        let first = first ?? pressure
        self.first = first
        return 44330.77 * (1 - pow(pressure / first, 0.190263))
    }
}

/// Units of the platform and of the interface.
public enum SensorUnits {
    /// Meters per second squared, up when the device rests, to g, down when it does.
    public static func gravities(_ acceleration: Vector) -> Vector { acceleration * (-1 / 9.80665) }
}

/// The kinds of motion, by the numbers they have in archives.
public struct ActivityKind: Equatable, Sendable {
    public var isUnknown = false, isStationary = false, isWalking = false, isRunning = false, isAutomotive = false, isCycling = false
    // QUIRK: the numbers were observed by reading archives with each of them on macOS 27.0. The public tests ("activities") pin them.
    public init(archived number: Int) {
        switch number {
        case 0: isUnknown = true
        case 1, 2: isStationary = true
        case 4: isWalking = true
        case 5: isAutomotive = true
        case 6: isCycling = true
        case 8: isRunning = true
        case 10, 11: (isStationary, isAutomotive) = (true, true)
        default: break
        }
    }
}
