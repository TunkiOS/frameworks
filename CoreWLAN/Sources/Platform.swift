import Foundation
import CTKP

/// What the platform reported about one network.
struct ScanRecord {
    var ssid: String
    var bssid: String
    var rssi: Int
    var channel: Int
    var band: TKPWiFiBand
    var security: TKPWiFiSecurity
}

/// A copy of what an interface shows, taken to find out which part of it changed.
struct LinkSnapshot: Equatable {
    var power = false
    var ssid: String?
    var bssid: String?
    var rssi = 0
}

/// Something that happened to an interface, worked out by comparing snapshots.
enum LinkEvent {
    case power, ssid, bssid, link, linkQuality(rssi: Int), scanCache
}

/// What the framework's objects implement to hear about interface events. Called on the platform queue.
protocol LinkObserver: AnyObject {
    func interface(_ name: String, produced events: [LinkEvent])
}

/// One synchronous caller waiting for a request the platform finishes later.
final class Waiter {
    let semaphore = DispatchSemaphore(value: 0)
    var status: TKPStatus = .success
    var networks: [ScanRecord] = []
}

/// The framework's one link to the platform layer: it opens the platform
/// library, starts it, drives its event loop and turns the Wi-Fi extension's
/// callbacks into answers for waiting callers and events for observers.
///
/// Every call into the platform is made on `queue`, as the contract
/// requires, and every platform callback arrives on it.
final class WLPlatform: @unchecked Sendable {
    static let shared = WLPlatform()

    /// The queue the platform is called and pumped on.
    let queue = DispatchQueue(label: "org.tunki.CoreWLAN.platform")
    private let queueKey = DispatchSpecificKey<Bool>()
    private let lock = NSRecursiveLock()

    private(set) var core: UnsafePointer<TKPInterface>?
    private(set) var wifi: UnsafePointer<TKPWiFiInterface>?
    private(set) var secrets: UnsafePointer<TKPSecretsInterface>?
    private var loaded = false
    private var nextRequest: UInt64 = 1
    private var waiters: [UInt64: Waiter] = [:]
    private var observers: [WeakBox<AnyObject>] = []
    private var snapshots: [String: LinkSnapshot] = [:]
    private var cache: [String: [ScanRecord]] = [:]
    private var pumpTimer: DispatchSourceTimer?

    /// The environment variable naming the platform library to open.
    static let libraryVariable = "TKP_PLATFORM_LIBRARY"

    private init() { queue.setSpecific(key: queueKey, value: true) }

    /// Runs a body on the platform queue and returns its result, without deadlocking when already there.
    func onQueue<R>(_ body: () -> R) -> R {
        if DispatchQueue.getSpecific(key: queueKey) == true { return body() }
        return queue.sync(execute: body)
    }

    /// Opens the platform library the first time it is needed. A platform without a Wi-Fi extension leaves `wifi` nil.
    private func loadIfNeeded() {
        lock.lock()
        defer { lock.unlock() }
        guard !loaded else { return }
        loaded = true
#if canImport(Darwin)
        let fallback = "libTunkiPlatform.dylib"
#else
        let fallback = "libTunkiPlatform.so"
#endif
        let path = ProcessInfo.processInfo.environment[WLPlatform.libraryVariable] ?? fallback
        guard let handle = dlopen(path, RTLD_NOW | RTLD_LOCAL), let symbol = dlsym(handle, "TKPGetInterface") else { return }
        let get = unsafeBitCast(symbol, to: TKPGetInterfaceFunction.self)
        guard let table = get(UInt32(kTKPVersion)) else { dlclose(handle); return }
        var host = TKPHost(size: UInt32(MemoryLayout<TKPHost>.size), context: nil, deliverEvent: { _, _ in })
        guard table.pointee.initialize(&host) == .success else { dlclose(handle); return }
        core = table
        guard let lookup = table.pointee.extension else { return }
        if let raw = kTKPSecretsExtension.withCString({ lookup($0, UInt32(kTKPSecretsVersion)) }) {
            secrets = raw.assumingMemoryBound(to: TKPSecretsInterface.self)
        }
        if let raw = kTKPWiFiExtension.withCString({ lookup($0, UInt32(kTKPWiFiVersion)) }) {
            wifi = raw.assumingMemoryBound(to: TKPWiFiInterface.self)
            installHandler()
        }
    }

    /// Whether the platform has a Wi-Fi extension.
    var available: Bool {
        loadIfNeeded()
        return wifi != nil
    }

    /// The platform's secret store, if it has one.
    var secretStore: UnsafePointer<TKPSecretsInterface>? {
        loadIfNeeded()
        return secrets
    }

    private func installHandler() {
        guard let wifi else { return }
        var handler = TKPWiFiHandler(size: UInt32(MemoryLayout<TKPWiFiHandler>.size), context: nil,
                                     scanFinished: nil, joinFinished: nil, linkChanged: nil)
        handler.scanFinished = { _, request, interface, networks, count, status in
            let name = interface.map { String(cString: $0) } ?? ""
            var records: [ScanRecord] = []
            if let networks {
                for index in 0..<count {
                    let entry = networks[index]
                    records.append(ScanRecord(ssid: entry.ssid.map { String(cString: $0) } ?? "",
                                              bssid: entry.bssid.map { String(cString: $0) } ?? "",
                                              rssi: Int(entry.rssi), channel: Int(entry.channel),
                                              band: entry.band, security: entry.security))
                }
            }
            WLPlatform.shared.finishScan(request: request, interface: name, records: records, status: status)
        }
        handler.joinFinished = { _, request, _, status in
            WLPlatform.shared.finish(request: request, status: status)
        }
        handler.linkChanged = { _, interface in
            guard let interface else { return }
            WLPlatform.shared.linkChanged(String(cString: interface))
        }
        wifi.pointee.setHandler(&handler)
    }

    // MARK: Event loop

    /// Starts the event loop if it is stopped. Must run on the queue.
    private func ensurePumping() {
        guard pumpTimer == nil, let core else { return }
        let timer = DispatchSource.makeTimerSource(queue: queue)
        timer.schedule(deadline: .now(), repeating: .milliseconds(5), leeway: .milliseconds(2))
        timer.setEventHandler { [weak self] in
            guard let self else { return }
            _ = core.pointee.pumpEvents(0)
            self.lock.lock()
            self.observers.removeAll { $0.value == nil }
            let idle = self.observers.isEmpty && self.waiters.isEmpty
            self.lock.unlock()
            if idle { self.pumpTimer?.cancel(); self.pumpTimer = nil }
        }
        pumpTimer = timer
        timer.resume()
    }

    // MARK: Reading the platform

    /// The names of the Wi-Fi interfaces.
    func interfaceNames() -> [String] {
        guard available, let wifi, let core else { return [] }
        return onQueue {
            var names: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>?
            let count = wifi.pointee.interfaceNames(&names)
            var result: [String] = []
            if let names {
                for index in 0..<count {
                    guard let entry = names[index] else { continue }
                    result.append(String(cString: entry))
                    core.pointee.free(entry)
                }
                core.pointee.free(names)
            }
            return result
        }
    }

    /// The interface's hardware address, if the platform knows it.
    func hardwareAddress(_ interface: String) -> String? {
        guard available, let wifi, let core else { return nil }
        return onQueue {
            guard let raw = interface.withCString({ wifi.pointee.hardwareAddress($0) }) else { return nil }
            let text = String(cString: raw)
            core.pointee.free(raw)
            return text
        }
    }

    func power(_ interface: String) -> Bool {
        guard available, let wifi else { return false }
        return onQueue { interface.withCString { wifi.pointee.power($0) } }
    }

    func setPower(_ interface: String, on: Bool) -> TKPStatus {
        guard available, let wifi else { return .unsupported }
        return onQueue { interface.withCString { wifi.pointee.setPower($0, on) } }
    }

    func leave(_ interface: String) {
        guard available, let wifi else { return }
        onQueue { interface.withCString { wifi.pointee.leave($0) } }
    }

    /// The network the interface is on, or nil when it is on none.
    func currentNetwork(_ interface: String) -> ScanRecord? {
        guard available, let wifi else { return nil }
        return onQueue { currentNetworkOnQueue(wifi, interface) }
    }

    private func currentNetworkOnQueue(_ wifi: UnsafePointer<TKPWiFiInterface>, _ interface: String) -> ScanRecord? {
        var network = TKPWiFiNetwork(size: UInt32(MemoryLayout<TKPWiFiNetwork>.size), ssid: nil, bssid: nil, rssi: 0, channel: 0, band: TKPWiFiBand(rawValue: 0)!, security: TKPWiFiSecurity(rawValue: 0)!)
        var ssidBuffer = [CChar](repeating: 0, count: 256)
        var bssidBuffer = [CChar](repeating: 0, count: 64)
        let found = interface.withCString { name in
            wifi.pointee.currentNetwork(name, &network, &ssidBuffer, ssidBuffer.count, &bssidBuffer, bssidBuffer.count)
        }
        guard found else { return nil }
        let ssid = network.ssid.map { String(cString: $0) } ?? String(cString: ssidBuffer)
        let bssid = network.bssid.map { String(cString: $0) } ?? String(cString: bssidBuffer)
        return ScanRecord(ssid: ssid, bssid: bssid, rssi: Int(network.rssi), channel: Int(network.channel), band: network.band, security: network.security)
    }

    /// The results of the interface's latest scan.
    func cachedScan(_ interface: String) -> [ScanRecord] {
        lock.lock()
        defer { lock.unlock() }
        return cache[interface] ?? []
    }

    // MARK: Asynchronous requests, waited for

    private func allocate(_ waiter: Waiter) -> UInt64 {
        lock.lock()
        defer { lock.unlock() }
        let number = nextRequest
        nextRequest += 1
        waiters[number] = waiter
        return number
    }

    private func release(_ number: UInt64) -> Waiter? {
        lock.lock()
        defer { lock.unlock() }
        return waiters.removeValue(forKey: number)
    }

    /// Scans on an interface and waits for the results, up to `timeout` seconds.
    func scan(_ interface: String, timeout: TimeInterval = 20) -> (status: TKPStatus, records: [ScanRecord], timedOut: Bool) {
        guard available, let wifi else { return (.unsupported, [], false) }
        let waiter = Waiter()
        let request = allocate(waiter)
        let started = onQueue { () -> TKPStatus in
            let status = interface.withCString { wifi.pointee.scan(request, $0) }
            if status == .success { ensurePumping() }
            return status
        }
        guard started == .success else { _ = release(request); return (started, [], false) }
        if waiter.semaphore.wait(timeout: .now() + timeout) == .timedOut {
            _ = release(request)
            return (.unavailable, [], true)
        }
        return (waiter.status, waiter.networks, false)
    }

    /// Joins a network and waits for the answer, up to `timeout` seconds. A nil `passphrase` joins an open network.
    func join(_ interface: String, ssid: String, passphrase: String?, timeout: TimeInterval = 30) -> (status: TKPStatus, timedOut: Bool) {
        guard available, let wifi else { return (.unsupported, false) }
        let waiter = Waiter()
        let request = allocate(waiter)
        let started = onQueue { () -> TKPStatus in
            let status = interface.withCString { name in
                ssid.withCString { network in
                    if let passphrase { return passphrase.withCString { wifi.pointee.join(request, name, network, $0) } }
                    return wifi.pointee.join(request, name, network, nil)
                }
            }
            if status == .success { ensurePumping() }
            return status
        }
        guard started == .success else { _ = release(request); return (started, false) }
        if waiter.semaphore.wait(timeout: .now() + timeout) == .timedOut {
            _ = release(request)
            return (.unavailable, true)
        }
        return (waiter.status, false)
    }

    private func finishScan(request: UInt64, interface: String, records: [ScanRecord], status: TKPStatus) {
        if status == .success {
            lock.lock()
            cache[interface] = records
            lock.unlock()
            notify(interface, [.scanCache])
        }
        guard let waiter = release(request) else { return }
        waiter.status = status
        waiter.networks = records
        waiter.semaphore.signal()
    }

    private func finish(request: UInt64, status: TKPStatus) {
        guard let waiter = release(request) else { return }
        waiter.status = status
        waiter.semaphore.signal()
    }

    // MARK: Observers

    /// Tells the platform an object wants to hear about interface events, and takes a first snapshot of each interface.
    func observe(_ observer: LinkObserver) {
        guard available else { return }
        queue.async {
            self.lock.lock()
            self.observers.removeAll { $0.value == nil }
            self.observers.append(WeakBox(observer))
            self.lock.unlock()
            for name in self.interfaceNames() where self.snapshots[name] == nil { self.snapshots[name] = self.snapshot(name) }
            self.ensurePumping()
        }
    }

    private func snapshot(_ interface: String) -> LinkSnapshot {
        guard let wifi else { return LinkSnapshot() }
        var state = LinkSnapshot()
        state.power = interface.withCString { wifi.pointee.power($0) }
        if let network = currentNetworkOnQueue(wifi, interface) {
            state.ssid = network.ssid
            state.bssid = network.bssid
            state.rssi = network.rssi
        }
        return state
    }

    private func linkChanged(_ interface: String) {
        let now = snapshot(interface)
        let before = snapshots[interface] ?? LinkSnapshot()
        snapshots[interface] = now
        var events: [LinkEvent] = []
        if now.power != before.power { events.append(.power) }
        if now.ssid != before.ssid { events.append(.ssid) }
        if now.bssid != before.bssid { events.append(.bssid) }
        if (now.ssid == nil) != (before.ssid == nil) || now.bssid != before.bssid { events.append(.link) }
        if now.ssid != nil && now.rssi != before.rssi { events.append(.linkQuality(rssi: now.rssi)) }
        if !events.isEmpty { notify(interface, events) }
    }

    private func notify(_ interface: String, _ events: [LinkEvent]) {
        lock.lock()
        let live = observers.compactMap { $0.value as? LinkObserver }
        lock.unlock()
        for observer in live { observer.interface(interface, produced: events) }
    }
}
