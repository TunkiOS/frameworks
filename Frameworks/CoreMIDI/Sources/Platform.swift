import Foundation
internal import CTKP

/// What the platform reports about one endpoint.
struct PlatformEndpoint {
    var id: Int32
    var isSource: Bool
    var name: String
    var device: String?
    var manufacturer: String?
    var model: String?
    var isVirtual: Bool
    var offline: Bool
}

/// The framework's one link to the platform layer: it opens the platform
/// library, starts it, runs its event loop while any client exists, and hands
/// the MIDI extension's data and changes to the registry.
///
/// Every call into the platform is made on `queue`, as the contract requires,
/// and every platform callback arrives on it. A platform without a MIDI
/// extension leaves `midi` nil, and the framework then works among the
/// programs' own virtual endpoints only.
final class MIDIPlatform: @unchecked Sendable {
    static let shared = MIDIPlatform()

    /// The queue the platform is called and pumped on.
    let queue = DispatchQueue(label: "org.tunki.CoreMIDI.platform")
    private let queueKey = DispatchSpecificKey<Bool>()
    private let lock = NSLock()
    private var loaded = false
    private var core: UnsafePointer<TKPInterface>?
    private var midi: UnsafePointer<TKPMIDIInterface>?
    private var pumpTimer: DispatchSourceTimer?
    private var users = 0

    /// The environment variable naming the platform library to open.
    static let libraryVariable = "TKP_PLATFORM_LIBRARY"

    private init() { queue.setSpecific(key: queueKey, value: true) }

    private func onQueue<R>(_ body: () -> R) -> R {
        if DispatchQueue.getSpecific(key: queueKey) == true { return body() }
        return queue.sync(execute: body)
    }

    private func loadIfNeeded() {
        lock.lock()
        defer { lock.unlock() }
        guard !loaded else { return }
        loaded = true
        let path = ProcessInfo.processInfo.environment[MIDIPlatform.libraryVariable] ?? "libTunkiPlatform.dylib"
        guard let handle = dlopen(path, RTLD_NOW | RTLD_LOCAL), let symbol = dlsym(handle, "TKPGetInterface") else { return }
        let get = unsafeBitCast(symbol, to: TKPGetInterfaceFunction.self)
        guard let table = get(UInt32(kTKPVersion)) else { dlclose(handle); return }
        var host = TKPHost(size: UInt32(MemoryLayout<TKPHost>.size), context: nil, deliverEvent: { _, _ in })
        guard table.pointee.initialize(&host) == .success else { dlclose(handle); return }
        core = table
        guard let lookup = table.pointee.extension else { return }
        if let raw = kTKPMIDIExtension.withCString({ lookup($0, UInt32(kTKPMIDIVersion)) }) {
            midi = raw.assumingMemoryBound(to: TKPMIDIInterface.self)
            installHandler()
        }
    }

    /// Whether the platform has a MIDI extension.
    var available: Bool {
        loadIfNeeded()
        return midi != nil
    }

    private func installHandler() {
        guard let midi else { return }
        var handler = TKPMIDIHandler(size: UInt32(MemoryLayout<TKPMIDIHandler>.size), context: nil, received: nil, endpointsChanged: nil)
        handler.received = { _, endpoint, timestamp, data, length in
            guard let data else { return }
            let bytes = Array(UnsafeBufferPointer(start: data, count: length))
            MIDIPlatform.shared.deliver(endpoint: endpoint, timestamp: timestamp, bytes: bytes)
        }
        handler.endpointsChanged = { _ in Hub.shared.platformEndpointsChanged() }
        midi.pointee.setHandler(&handler)
    }

    private func deliver(endpoint: Int32, timestamp: Double, bytes: [UInt8]) {
        let ticks = timestamp > 0 ? hostTicks(seconds: timestamp) : 0
        Hub.shared.platformReceived(endpoint: endpoint, time: ticks, bytes: bytes)
    }

    /// The host tick a platform time falls on.
    func hostTicks(seconds: Double) -> UInt64 {
        guard let core else { return HostClock.now() }
        let delta = seconds - core.pointee.monotonicTime()
        let now = Double(HostClock.now())
        return UInt64(max(0, now + delta * HostClock.ticksPerSecond))
    }

    /// The platform time of a host tick; zero for "now".
    private func seconds(hostTicks ticks: UInt64) -> Double {
        guard ticks != 0, let core else { return 0 }
        let delta = (Double(ticks) - Double(HostClock.now())) / HostClock.ticksPerSecond
        return core.pointee.monotonicTime() + delta
    }

    // MARK: Event loop

    /// Notes that a client exists, starting the event loop if it is the first.
    func retain() {
        guard available, let core else { return }
        lock.lock()
        users += 1
        lock.unlock()
        queue.async {
            guard self.pumpTimer == nil else { return }
            let timer = DispatchSource.makeTimerSource(queue: self.queue)
            timer.schedule(deadline: .now(), repeating: .milliseconds(2), leeway: .milliseconds(1))
            timer.setEventHandler { _ = core.pointee.pumpEvents(0) }
            self.pumpTimer = timer
            timer.resume()
        }
    }

    /// Notes that a client is gone, stopping the event loop when none is left.
    func release() {
        guard available else { return }
        lock.lock()
        users = max(0, users - 1)
        let idle = users == 0
        lock.unlock()
        if idle {
            queue.async {
                self.pumpTimer?.cancel()
                self.pumpTimer = nil
            }
        }
    }

    // MARK: Calls

    /// Every endpoint the platform knows.
    func enumerate() -> [PlatformEndpoint] {
        guard available, let midi else { return [] }
        return onQueue {
            var found: [PlatformEndpoint] = []
            withUnsafeMutablePointer(to: &found) { pointer in
                midi.pointee.enumerate({ context, info in
                    guard let context, let info else { return }
                    let list = context.assumingMemoryBound(to: [PlatformEndpoint].self)
                    let value = info.pointee
                    list.pointee.append(PlatformEndpoint(
                        id: value.endpoint, isSource: value.direction.rawValue == 0,
                        name: value.name.map { String(cString: $0) } ?? "",
                        device: value.device.map { String(cString: $0) },
                        manufacturer: value.manufacturer.map { String(cString: $0) },
                        model: value.model.map { String(cString: $0) },
                        isVirtual: value.virtualEndpoint, offline: value.offline))
                }, UnsafeMutableRawPointer(pointer))
            }
            return found
        }
    }

    func connect(_ source: Int32) -> Bool {
        guard available, let midi else { return false }
        return onQueue { midi.pointee.connect(source) == .success }
    }

    func disconnect(_ source: Int32) {
        guard available, let midi else { return }
        onQueue { midi.pointee.disconnect(source) }
    }

    /// Sends complete messages to a destination at a host time (zero for now).
    func send(_ destination: Int32, at ticks: UInt64, _ bytes: [UInt8]) -> Bool {
        guard available, let midi, !bytes.isEmpty else { return false }
        let when = seconds(hostTicks: ticks)
        return onQueue { bytes.withUnsafeBufferPointer { midi.pointee.send(destination, when, $0.baseAddress, $0.count) == .success } }
    }

    func createVirtual(name: String, source: Bool) -> Int32? {
        guard available, let midi else { return nil }
        return onQueue {
            var id: Int32 = 0
            let direction = TKPMIDIDirection(rawValue: source ? 0 : 1)!
            let status = name.withCString { midi.pointee.virtualCreate($0, direction, &id) }
            return status == .success && id != 0 ? id : nil
        }
    }

    func destroyVirtual(_ endpoint: Int32) {
        guard available, let midi else { return }
        onQueue { midi.pointee.virtualDestroy(endpoint) }
    }

    func emit(_ source: Int32, at ticks: UInt64, _ bytes: [UInt8]) -> Bool {
        guard available, let midi, !bytes.isEmpty else { return false }
        let when = seconds(hostTicks: ticks)
        return onQueue { bytes.withUnsafeBufferPointer { midi.pointee.emit(source, when, $0.baseAddress, $0.count) == .success } }
    }
}
