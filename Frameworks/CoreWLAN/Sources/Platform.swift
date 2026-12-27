internal import CTKP
import CoreWLANPrivate
import Foundation

/// The framework's one link to the platform layer's C interface: it opens the
/// platform library, starts it and adapts the Wi-Fi and secrets extensions to
/// the backends the private module drives. All logic above the C calls (waiting
/// for requests, events, caching, credentials) is in `CoreWLANPrivate`.
///
/// Every call is made on the service's queue, as the platform contract
/// requires, and every callback arrives on it.
final class TKPBackend: WiFiBackend, SecretBackend, @unchecked Sendable {
    static let shared = TKPBackend()

    weak var delegate: WiFiBackendDelegate?

    private let lock = NSRecursiveLock()
    private(set) var core: UnsafePointer<TKPInterface>?
    private var wifi: UnsafePointer<TKPWiFiInterface>?
    private var secrets: UnsafePointer<TKPSecretsInterface>?
    private var loaded = false

    /// The environment variable naming the platform library to open.
    static let libraryVariable = "TKP_PLATFORM_LIBRARY"

    private init() {}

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
        let path = ProcessInfo.processInfo.environment[TKPBackend.libraryVariable] ?? fallback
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

    /// The secret store, when the platform has one.
    var secretBackend: (any SecretBackend)? {
        loadIfNeeded()
        return secrets == nil ? nil : self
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
                                              band: WiFiBand(platform: Int(entry.band.rawValue)),
                                              security: WiFiSecurityLevel(platform: Int(entry.security.rawValue))))
                }
            }
            TKPBackend.shared.delegate?.scanFinished(request: request, interface: name, records: records, status: wifiStatus(status))
        }
        handler.joinFinished = { _, request, _, status in
            TKPBackend.shared.delegate?.joinFinished(request: request, status: wifiStatus(status))
        }
        handler.linkChanged = { _, interface in
            guard let interface else { return }
            TKPBackend.shared.delegate?.linkChanged(String(cString: interface))
        }
        wifi.pointee.setHandler(&handler)
    }

    // MARK: WiFiBackend

    func pump() { _ = core?.pointee.pumpEvents(0) }

    func interfaceNames() -> [String] {
        guard let wifi, let core else { return [] }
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

    func hardwareAddress(_ interface: String) -> String? {
        guard let wifi, let core else { return nil }
        guard let raw = interface.withCString({ wifi.pointee.hardwareAddress($0) }) else { return nil }
        let text = String(cString: raw)
        core.pointee.free(raw)
        return text
    }

    func power(_ interface: String) -> Bool {
        guard let wifi else { return false }
        return interface.withCString { wifi.pointee.power($0) }
    }

    func setPower(_ interface: String, on: Bool) -> WiFiStatus {
        guard let wifi else { return .unsupported }
        return wifiStatus(interface.withCString { wifi.pointee.setPower($0, on) })
    }

    func leave(_ interface: String) {
        guard let wifi else { return }
        interface.withCString { wifi.pointee.leave($0) }
    }

    func currentNetwork(_ interface: String) -> ScanRecord? {
        guard let wifi else { return nil }
        var network = TKPWiFiNetwork(size: UInt32(MemoryLayout<TKPWiFiNetwork>.size), ssid: nil, bssid: nil, rssi: 0, channel: 0,
                                     band: TKPWiFiBand(rawValue: 0)!, security: TKPWiFiSecurity(rawValue: 0)!)
        var ssidBuffer = [CChar](repeating: 0, count: 256)
        var bssidBuffer = [CChar](repeating: 0, count: 64)
        let found = interface.withCString { name in
            wifi.pointee.currentNetwork(name, &network, &ssidBuffer, ssidBuffer.count, &bssidBuffer, bssidBuffer.count)
        }
        guard found else { return nil }
        return ScanRecord(ssid: network.ssid.map { String(cString: $0) } ?? String(cString: ssidBuffer),
                          bssid: network.bssid.map { String(cString: $0) } ?? String(cString: bssidBuffer),
                          rssi: Int(network.rssi), channel: Int(network.channel),
                          band: WiFiBand(platform: Int(network.band.rawValue)),
                          security: WiFiSecurityLevel(platform: Int(network.security.rawValue)))
    }

    func startScan(request: UInt64, interface: String) -> WiFiStatus {
        guard let wifi else { return .unsupported }
        return wifiStatus(interface.withCString { wifi.pointee.scan(request, $0) })
    }

    func startJoin(request: UInt64, interface: String, ssid: String, passphrase: String?) -> WiFiStatus {
        guard let wifi else { return .unsupported }
        let status = interface.withCString { name in
            ssid.withCString { network in
                if let passphrase { return passphrase.withCString { wifi.pointee.join(request, name, network, $0) } }
                return wifi.pointee.join(request, name, network, nil)
            }
        }
        return wifiStatus(status)
    }

    // MARK: SecretBackend

    func set(service: String, key: String, value: [UInt8]) -> Bool {
        guard let secrets else { return false }
        return value.withUnsafeBytes { secrets.pointee.set(service, key, $0.baseAddress, $0.count) } == .success
    }

    func remove(service: String, key: String) -> Bool {
        guard let secrets else { return false }
        return secrets.pointee.remove(service, key) == .success
    }

    func copy(service: String, key: String) -> SecretLookup {
        guard let secrets, let core else { return .failed }
        var bytes: UnsafeMutableRawPointer?
        var length = 0
        var present = false
        guard secrets.pointee.copy(service, key, &bytes, &length, &present) == .success else { return .failed }
        guard present, let bytes else { return .missing }
        let value = Array(UnsafeRawBufferPointer(start: bytes, count: length))
        core.pointee.free(bytes)
        return .found(value)
    }
}

/// How the private module names a platform status.
func wifiStatus(_ status: TKPStatus) -> WiFiStatus {
    switch status {
    case .success: return .success
    case .unsupported: return .unsupported
    case .invalid: return .invalid
    case .noMemory: return .noMemory
    case .unavailable: return .unavailable
    default: return .failure
    }
}

/// The framework's platform link: the service the classes call, and the credential store.
enum WL {
    static let service = WiFiService(backend: TKPBackend.shared)
    static let credentials = CredentialStore(provider: { TKPBackend.shared.secretBackend },
                                             onQueue: { body in service.onQueue(body) })
}
