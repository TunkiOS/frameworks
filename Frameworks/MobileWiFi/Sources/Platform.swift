import Foundation
internal import CTKP

/// One finished scan, as the platform reported it.
struct ScanResult {
    var request: UInt64
    var interface: String
    var networks: [PlatformNetwork]
    var status: TKPStatus
}

/// A network as the platform described it, copied out of the callback.
struct PlatformNetwork {
    var ssid: String
    var bssid: String
    var rssi: Int
    var channel: Int
    var band: TKPWiFiBand
    var security: TKPWiFiSecurity

    init(_ raw: TKPWiFiNetwork) {
        ssid = raw.ssid.map { String(cString: $0) } ?? ""
        bssid = raw.bssid.map { String(cString: $0) } ?? ""
        rssi = Int(raw.rssi)
        channel = Int(raw.channel)
        band = raw.band
        security = raw.security
    }
}

/// Receives the platform's results for the requests it made.
protocol WiFiRequestOwner: AnyObject {
    func scanFinished(_ result: ScanResult)
    func joinFinished(request: UInt64, interface: String, status: TKPStatus)
}

/// The framework's one link to the platform layer. It opens the platform
/// library, starts it, finds the Wi-Fi extension, and drives the platform's
/// event loop while requests are outstanding. Every platform call is made on
/// `queue`, as the contract requires, and results are routed to the object
/// that made the request.
final class WiFiPlatform: @unchecked Sendable {
    static let shared = WiFiPlatform()

    /// The queue the platform is called and pumped on.
    let queue = DispatchQueue(label: "org.tunki.MobileWiFi.platform")

    private let lock = NSLock()
    private var core: UnsafePointer<TKPInterface>?
    private var wifi: UnsafePointer<TKPWiFiInterface>?
    private var loaded = false
    private var nextRequest: UInt64 = 1
    private var owners: [UInt64: WeakBox<AnyObject>] = [:]
    private var pumpTimer: DispatchSourceTimer?

    private init() {}

    /// The environment variable naming the platform library to open.
    static let libraryVariable = "TKP_PLATFORM_LIBRARY"

    /// The Wi-Fi table, opening the platform the first time; nil when the platform has no Wi-Fi.
    var table: UnsafePointer<TKPWiFiInterface>? {
        lock.lock()
        defer { lock.unlock() }
        if !loaded {
            loaded = true
            open()
        }
        return wifi
    }

    private func open() {
#if canImport(Darwin)
        let fallback = "libTunkiPlatform.dylib"
#else
        let fallback = "libTunkiPlatform.so"
#endif
        let path = ProcessInfo.processInfo.environment[WiFiPlatform.libraryVariable] ?? fallback
        guard let handle = dlopen(path, RTLD_NOW | RTLD_LOCAL), let symbol = dlsym(handle, "TKPGetInterface") else { return }
        let get = unsafeBitCast(symbol, to: TKPGetInterfaceFunction.self)
        guard let table = get(UInt32(kTKPVersion)) else { dlclose(handle); return }
        var host = TKPHost(size: UInt32(MemoryLayout<TKPHost>.size), context: nil, deliverEvent: { _, _ in })
        guard table.pointee.initialize(&host) == .success else { dlclose(handle); return }
        core = table
        guard let lookup = table.pointee.extension,
              let raw = kTKPWiFiExtension.withCString({ lookup($0, UInt32(kTKPWiFiVersion)) }) else { return }
        let extensionTable = raw.assumingMemoryBound(to: TKPWiFiInterface.self)
        wifi = extensionTable
        var handler = TKPWiFiHandler(size: UInt32(MemoryLayout<TKPWiFiHandler>.size), context: nil, scanFinished: nil, joinFinished: nil, linkChanged: nil)
        handler.scanFinished = { _, request, interface, networks, count, status in
            let list = (0..<count).map { PlatformNetwork(networks![$0]) }
            let result = ScanResult(request: request, interface: interface.map { String(cString: $0) } ?? "", networks: list, status: status)
            WiFiPlatform.shared.owner(of: request)?.scanFinished(result)
        }
        handler.joinFinished = { _, request, interface, status in
            let name = interface.map { String(cString: $0) } ?? ""
            WiFiPlatform.shared.owner(of: request)?.joinFinished(request: request, interface: name, status: status)
        }
        extensionTable.pointee.setHandler(&handler)
    }

    /// Runs `body` on the platform queue and waits for it. Never call it from the platform queue.
    func sync<R>(_ body: () -> R) -> R { queue.sync(execute: body) }

    /// The names of the Wi-Fi interfaces.
    func interfaceNames() -> [String] {
        guard let wifi, let core else { return [] }
        return sync {
            var names: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>?
            let count = wifi.pointee.interfaceNames(&names)
            var result: [String] = []
            if let names {
                for index in 0..<count { if let item = names[index] { result.append(String(cString: item)); core.pointee.free(item) } }
                core.pointee.free(names)
            }
            return result
        }
    }

    // MARK: Requests

    /// A new request number, remembered as belonging to `owner`.
    func newRequest(for owner: AnyObject) -> UInt64 {
        lock.lock()
        defer { lock.unlock() }
        let number = nextRequest
        nextRequest += 1
        owners[number] = WeakBox(owner)
        return number
    }

    /// Forgets a request, whether it finished, was refused or was cancelled.
    func forget(_ request: UInt64) {
        lock.lock()
        owners[request] = nil
        let idle = owners.isEmpty
        lock.unlock()
        if idle { queue.async { self.stopPumpingIfIdle() } }
    }

    private func owner(of request: UInt64) -> WiFiRequestOwner? {
        lock.lock()
        let found = owners.removeValue(forKey: request)?.value as? WiFiRequestOwner
        lock.unlock()
        return found
    }

    /// Starts the event loop if it is not running; it stops by itself when no request is outstanding.
    func startPumping() {
        queue.async { [self] in
            guard self.pumpTimer == nil, let core = self.core else { return }
            let timer = DispatchSource.makeTimerSource(queue: self.queue)
            timer.schedule(deadline: .now(), repeating: .milliseconds(5), leeway: .milliseconds(2))
            timer.setEventHandler { [weak self, core] in
                _ = core.pointee.pumpEvents(0)
                self?.stopPumpingIfIdle()
            }
            self.pumpTimer = timer
            timer.resume()
        }
    }

    private func stopPumpingIfIdle() {
        lock.lock()
        let idle = owners.isEmpty
        lock.unlock()
        if idle { pumpTimer?.cancel(); pumpTimer = nil }
    }
}

/// A reference that does not keep its target alive.
final class WeakBox<T: AnyObject> {
    weak var value: T?
    init(_ value: T) { self.value = value }
}
