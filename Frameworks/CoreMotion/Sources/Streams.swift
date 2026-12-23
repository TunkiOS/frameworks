import CoreMotionPrivate
import Foundation

/// Readings for one manager. It is used from any thread; readings come on the main one.
final class SensorStream: NSObject, @unchecked Sendable {
    typealias Handler = @convention(block) (UnsafePointer<Double>) -> Void

    let kind: MotionStream
    private let lock = NSLock()
    private var pacer: Pacer, handler: Handler?, isStarted = false, reading: [Double]?
    private var fusion = MotionFusion(frame: .arbitrary), barometer = Barometer()

    init(_ kind: MotionStream) {
        self.kind = kind
        pacer = Pacer(interval: kind.defaultInterval)
    }

    var interval: Double { lock.withLock { pacer.interval } }
    var isActive: Bool { lock.withLock { isStarted } }
    var latest: [Double]? { lock.withLock { isStarted ? reading : nil } }
    /// The sensors it takes now.
    var sensors: Set<Sensor> { lock.withLock { isStarted ? kind.sensors(among: PlatformSensors.known, frame: fusion.frame) : [] } }

    func setInterval(_ asked: Double) {
        lock.withLock { pacer.interval = MotionStream.interval(asked) }
        if isActive { PlatformSensors.change { $0.update() } }
    }

    /// Starts, if there are the sensors for it. One that runs keeps running, for the handler that was given last.
    func start(frame: ReferenceFrames, handler: Handler?) -> Bool {
        guard !kind.sensors(among: PlatformSensors.present, frame: frame).isEmpty, kind != .deviceMotion || PlatformSensors.frames.isSuperset(of: frame) else { return false }
        let isNew = lock.withLock {
            defer { (isStarted, self.handler) = (true, handler) }
            guard !isStarted || fusion.frame != frame else { return false }
            (reading, fusion, barometer) = (nil, MotionFusion(frame: frame), Barometer())
            return !isStarted
        }
        if isNew { PlatformSensors.change { $0.add(self) } }
        return true
    }

    func stop() {
        let wasStarted = lock.withLock {
            defer { (isStarted, handler, reading) = (false, nil, nil) }
            return isStarted
        }
        if wasStarted { PlatformSensors.change { $0.remove(self) } }
    }

    /// Takes a sensor's reading: when it was made, for how much time went by, and when it came, on the clock that programs see.
    func receive(_ sensor: Sensor, _ value: Vector, at time: Double, uptime: Double) {
        let due: (Handler?, [Double])? = lock.withLock {
            guard isStarted, kind.sensors(among: PlatformSensors.known, frame: fusion.frame).contains(sensor) else { return nil }
            var values = [uptime]
            switch kind {
            case .accelerometer:
                let value = SensorUnits.gravities(value)
                values += [value.x, value.y, value.z]
            case .gyroscope, .magnetometer:
                values += [value.x, value.y, value.z]
            case .altitude:
                values += [barometer.relativeAltitude(pressure: value.x), value.x / 10]
            case .deviceMotion:
                switch sensor {
                case .gyroscope: fusion.add(rotationRate: value, at: time)
                case .magnetometer: fusion.add(magneticField: value, at: time)
                default: fusion.add(acceleration: SensorUnits.gravities(value), at: time)
                }
                guard sensor == .accelerometer, fusion.isReady else { return nil }
                let attitude = fusion.attitude, push = fusion.userAcceleration, rate = fusion.rotationRate, field = fusion.magneticField ?? .zero
                values += [attitude.x, attitude.y, attitude.z, attitude.w, push.x, push.y, push.z, rate.x, rate.y, rate.z, field.x, field.y, field.z]
                values += [fusion.magneticField == nil ? 0 : 1, fusion.heading]
            }
            reading = values
            return pacer.isDue(at: time) ? (handler, values) : nil
        }
        due?.0?(due!.1)
    }
}
