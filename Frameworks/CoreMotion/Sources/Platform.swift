internal import CTKP
import CoreMotionPrivate
import Foundation

/// Stores a value for as long as the program runs, as the platform keeps the tables it is given.
private func kept<Value>(_ value: Value) -> UnsafePointer<Value> {
    let pointer = UnsafeMutablePointer<Value>.allocate(capacity: 1)
    pointer.initialize(to: value)
    return UnsafePointer(pointer)
}

/// The sensors of the platform library's input extension. The library is called on the main thread, where window systems want
/// their events handled, and calls back there.
@MainActor final class PlatformSensors {
    private static let shared = PlatformSensors()
    private nonisolated static let lock = NSLock()
    nonisolated(unsafe) private static var found: Set<Sensor>?

    private var core: UnsafePointer<TKPInterface>?, input: UnsafePointer<TKPInputInterface>?
    private var streams: [SensorStream] = [], running: [Sensor: Double] = [:], timer: (any DispatchSourceTimer)?
    private var isStarted = false, isUpdating = false

    /// The sensors there are, once somebody asked.
    nonisolated static var known: Set<Sensor> { lock.withLock { found } ?? [] }
    /// The sensors there are. The first time, this waits for the main thread.
    nonisolated static var present: Set<Sensor> {
        if let found = lock.withLock({ found }) { return found }
        if Thread.isMainThread { MainActor.assumeIsolated { shared.open() } } else { DispatchQueue.main.sync { shared.open() } }
        return known
    }
    nonisolated static var frames: ReferenceFrames {
        let present = present
        return .available(accelerometer: present.contains(.accelerometer), gyroscope: present.contains(.gyroscope), magnetometer: present.contains(.magnetometer))
    }
    /// Does something on the main thread, at once if this is it.
    nonisolated static func change(_ body: @escaping @MainActor @Sendable (PlatformSensors) -> Void) {
        if Thread.isMainThread { MainActor.assumeIsolated { body(shared) } } else { DispatchQueue.main.async { body(shared) } }
    }

    /// Opens the platform library: the one TKP_PLATFORM_LIBRARY names, or the default. Without one there are no sensors.
    private func open() {
        guard Self.lock.withLock({ Self.found }) == nil else { return }
        var sensors: Set<Sensor> = []
        defer { Self.lock.withLock { Self.found = sensors } }
        let path = ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"] ?? "libTunkiPlatform.dylib"
        guard let library = dlopen(path, RTLD_NOW | RTLD_LOCAL), let symbol = dlsym(library, "TKPGetInterface") else { return }
        guard let table = unsafeBitCast(symbol, to: TKPGetInterfaceFunction.self)(UInt32(kTKPVersion)) else { return }
        let host = kept(TKPHost(size: UInt32(MemoryLayout<TKPHost>.size), context: nil, deliverEvent: { _, _ in }))
        guard table.pointee.initialize(host) == .success, let extended = table.pointee.extension?(kTKPInputExtension, UInt32(kTKPInputVersion)) else { return }
        let input = extended.assumingMemoryBound(to: TKPInputInterface.self)
        guard let hasSensor = input.pointee.hasSensor, input.pointee.startSensor != nil else { return }
        (core, self.input) = (table, input)
        sensors = Set(Sensor.allCases.filter { sensor in TKPSensorKind(rawValue: sensor.rawValue).map { hasSensor($0) } ?? false })
    }

    func add(_ stream: SensorStream) {
        // It may have been stopped since, on another thread.
        guard stream.isActive, !streams.contains(where: { $0 === stream }) else { return }
        streams.append(stream)
        update()
    }
    func remove(_ stream: SensorStream) {
        guard !stream.isActive else { return }
        streams.removeAll { $0 === stream }
        update()
    }

    /// Runs the sensors that are needed, as often as the one who wants the most readings does.
    func update() {
        guard let input else { return }
        var needed: [Sensor: Double] = [:]
        for stream in streams {
            for sensor in stream.sensors { needed[sensor] = min(needed[sensor] ?? .infinity, stream.interval) }
        }
        if !needed.isEmpty { startInput(input) }
        for (sensor, _) in running where needed[sensor] == nil {
            if let kind = TKPSensorKind(rawValue: sensor.rawValue) { input.pointee.stopSensor?(kind) }
            running[sensor] = nil
        }
        for (sensor, interval) in needed where running[sensor] != interval {
            guard let kind = TKPSensorKind(rawValue: sensor.rawValue), input.pointee.startSensor?(kind, interval) == .success else { continue }
            running[sensor] = interval
        }
        if needed.isEmpty {
            timer?.cancel()
            timer = nil
        } else if timer == nil {
            let timer = DispatchSource.makeTimerSource(queue: .main)
            timer.schedule(deadline: .now(), repeating: .milliseconds(5), leeway: .milliseconds(1))
            timer.setEventHandler { MainActor.assumeIsolated { PlatformSensors.shared.pump() } }
            self.timer = timer
            timer.resume()
        }
    }

    private func startInput(_ input: UnsafePointer<TKPInputInterface>) {
        guard !isStarted else { return }
        var handler = TKPInputHandler()
        handler.size = UInt32(MemoryLayout<TKPInputHandler>.size)
        handler.sensorReading = { _, reading in
            guard let reading = reading?.pointee, let sensor = Sensor(rawValue: reading.kind.rawValue) else { return }
            let value = Vector(reading.x, reading.y, reading.z), time = reading.timestamp
            MainActor.assumeIsolated { PlatformSensors.shared.receive(sensor, value, at: time) }
        }
        isStarted = input.pointee.start(kept(handler)) == .success
    }

    private func receive(_ sensor: Sensor, _ value: Vector, at time: Double) {
        let uptime = ProcessInfo.processInfo.systemUptime
        for stream in streams { stream.receive(sensor, value, at: time, uptime: uptime) }
    }

    /// Lets the platform report what is new. A handler may run the main loop while that goes on.
    private func pump() {
        guard !isUpdating, let core else { return }
        isUpdating = true
        _ = core.pointee.pumpEvents(0)
        isUpdating = false
    }
}
