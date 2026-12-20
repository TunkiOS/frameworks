import Dispatch
import Synchronization

/// One synchronous caller waiting for a request the platform finishes later.
private final class Waiter: @unchecked Sendable {
    let semaphore = DispatchSemaphore(value: 0)
    var status: WiFiStatus = .success
    var records: [ScanRecord] = []
}

/// The link between the framework and a Wi-Fi platform: it drives the
/// platform's event loop, turns its callbacks into answers for callers that
/// wait and events for observers, keeps the latest scan of each interface,
/// and compares snapshots to find out what about an interface changed.
///
/// Every call into the backend is made on `queue`, as the platform contract
/// requires, and every callback from it arrives there.
public final class WiFiService: WiFiBackendDelegate, @unchecked Sendable {
    /// The queue the backend is called and pumped on.
    public let queue = DispatchQueue(label: "org.tunki.CoreWLAN.platform")
    private let queueKey = DispatchSpecificKey<Bool>()
    private let backend: any WiFiBackend

    private struct State {
        var nextRequest: UInt64 = 1
        var waiters: [UInt64: Waiter] = [:]
        var observers: [WeakBox<AnyObject>] = []
        var cache: [String: [ScanRecord]] = [:]
    }
    private let state = Mutex(State())
    // Only touched on the queue.
    private var snapshots: [String: LinkSnapshot] = [:]
    private var pumpTimer: DispatchSourceTimer?

    /// Makes a service over a platform.
    public init(backend: any WiFiBackend) {
        self.backend = backend
        queue.setSpecific(key: queueKey, value: true)
        backend.delegate = self
    }

    /// Runs a body on the queue and returns its result, without deadlocking when already there.
    public func onQueue<R>(_ body: () -> R) -> R {
        if DispatchQueue.getSpecific(key: queueKey) == true { return body() }
        return queue.sync(execute: body)
    }

    /// Whether the platform has Wi-Fi.
    public var available: Bool { backend.available }

    // MARK: Event loop

    /// Starts the event loop if it is stopped. Must run on the queue.
    private func ensurePumping() {
        guard pumpTimer == nil else { return }
        let timer = DispatchSource.makeTimerSource(queue: queue)
        timer.schedule(deadline: .now(), repeating: .milliseconds(5), leeway: .milliseconds(2))
        timer.setEventHandler { [weak self] in
            guard let self else { return }
            self.backend.pump()
            let idle = self.state.withLock { state -> Bool in
                state.observers.removeAll { $0.value == nil }
                return state.observers.isEmpty && state.waiters.isEmpty
            }
            if idle { self.pumpTimer?.cancel(); self.pumpTimer = nil }
        }
        pumpTimer = timer
        timer.resume()
    }

    // MARK: Reading the platform

    /// The names of the Wi-Fi interfaces.
    public func interfaceNames() -> [String] {
        guard available else { return [] }
        return onQueue { backend.interfaceNames() }
    }

    /// The interface's hardware address, if the platform knows it.
    public func hardwareAddress(_ interface: String) -> String? {
        guard available else { return nil }
        return onQueue { backend.hardwareAddress(interface) }
    }

    /// Whether the interface is powered.
    public func power(_ interface: String) -> Bool {
        guard available else { return false }
        return onQueue { backend.power(interface) }
    }

    /// Turns the interface on or off.
    public func setPower(_ interface: String, on: Bool) -> WiFiStatus {
        guard available else { return .unsupported }
        return onQueue { backend.setPower(interface, on: on) }
    }

    /// Leaves the current network.
    public func leave(_ interface: String) {
        guard available else { return }
        onQueue { backend.leave(interface) }
    }

    /// The network the interface is on, or nil when it is on none.
    public func currentNetwork(_ interface: String) -> ScanRecord? {
        guard available else { return nil }
        return onQueue { backend.currentNetwork(interface) }
    }

    /// The results of the interface's latest scan.
    public func cachedScan(_ interface: String) -> [ScanRecord] {
        state.withLock { $0.cache[interface] ?? [] }
    }

    // MARK: Asynchronous requests, waited for

    private func allocate(_ waiter: Waiter) -> UInt64 {
        state.withLock { state in
            let number = state.nextRequest
            state.nextRequest += 1
            state.waiters[number] = waiter
            return number
        }
    }

    private func release(_ number: UInt64) -> Waiter? { state.withLock { $0.waiters.removeValue(forKey: number) } }

    /// How a scan ended.
    public struct ScanOutcome: Sendable {
        /// The platform's answer.
        public var status: WiFiStatus
        /// The networks found.
        public var records: [ScanRecord]
        /// Whether the wait ran out.
        public var timedOut: Bool
    }

    /// Scans on an interface and waits for the results, up to `timeout` seconds.
    public func scan(_ interface: String, timeout: Double = 20) -> ScanOutcome {
        guard available else { return ScanOutcome(status: .unsupported, records: [], timedOut: false) }
        let waiter = Waiter()
        let request = allocate(waiter)
        let started = onQueue { () -> WiFiStatus in
            let status = backend.startScan(request: request, interface: interface)
            if status == .success { ensurePumping() }
            return status
        }
        guard started == .success else {
            _ = release(request)
            return ScanOutcome(status: started, records: [], timedOut: false)
        }
        if waiter.semaphore.wait(timeout: .now() + timeout) == .timedOut {
            _ = release(request)
            return ScanOutcome(status: .unavailable, records: [], timedOut: true)
        }
        return ScanOutcome(status: waiter.status, records: waiter.records, timedOut: false)
    }

    /// Joins a network and waits for the answer, up to `timeout` seconds. A nil `passphrase` joins an open network.
    public func join(_ interface: String, ssid: String, passphrase: String?, timeout: Double = 30) -> (status: WiFiStatus, timedOut: Bool) {
        guard available else { return (.unsupported, false) }
        let waiter = Waiter()
        let request = allocate(waiter)
        let started = onQueue { () -> WiFiStatus in
            let status = backend.startJoin(request: request, interface: interface, ssid: ssid, passphrase: passphrase)
            if status == .success { ensurePumping() }
            return status
        }
        guard started == .success else {
            _ = release(request)
            return (started, false)
        }
        if waiter.semaphore.wait(timeout: .now() + timeout) == .timedOut {
            _ = release(request)
            return (.unavailable, true)
        }
        return (waiter.status, false)
    }

    // MARK: Callbacks from the backend

    public func scanFinished(request: UInt64, interface: String, records: [ScanRecord], status: WiFiStatus) {
        if status == .success {
            state.withLock { $0.cache[interface] = records }
            notify(interface, [.scanCache])
        }
        guard let waiter = release(request) else { return }
        waiter.status = status
        waiter.records = records
        waiter.semaphore.signal()
    }

    public func joinFinished(request: UInt64, status: WiFiStatus) {
        guard let waiter = release(request) else { return }
        waiter.status = status
        waiter.semaphore.signal()
    }

    public func linkChanged(_ interface: String) {
        let now = snapshot(interface)
        let before = snapshots[interface] ?? LinkSnapshot()
        snapshots[interface] = now
        let events = LinkEvent.events(from: before, to: now)
        if !events.isEmpty { notify(interface, events) }
    }

    // MARK: Observers

    /// Tells the service an object wants to hear about interface events, and takes a first snapshot of each interface.
    public func observe(_ observer: LinkObserver) {
        guard available else { return }
        queue.async {
            self.state.withLock { state in
                state.observers.removeAll { $0.value == nil }
                state.observers.append(WeakBox(observer))
            }
            for name in self.backend.interfaceNames() where self.snapshots[name] == nil { self.snapshots[name] = self.snapshot(name) }
            self.ensurePumping()
        }
    }

    private func snapshot(_ interface: String) -> LinkSnapshot {
        var snapshot = LinkSnapshot()
        snapshot.power = backend.power(interface)
        if let network = backend.currentNetwork(interface) {
            snapshot.ssid = network.ssid
            snapshot.bssid = network.bssid
            snapshot.rssi = network.rssi
        }
        return snapshot
    }

    private func notify(_ interface: String, _ events: [LinkEvent]) {
        let live = state.withLock { $0.observers.compactMap { $0.value as? LinkObserver } }
        for observer in live { observer.interface(interface, produced: events) }
    }
}
