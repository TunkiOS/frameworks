import Foundation
internal import CTKP

/// The error numbers the client functions report, in the style of the system's own error numbers.
enum WiFiFailure {
    static let noMemory: Int32 = 12
    static let busy: Int32 = 16
    static let invalid: Int32 = 22
    static let unsupported: Int32 = 45
    static let unavailable: Int32 = 50

    /// The number for a platform status.
    static func code(_ status: TKPStatus) -> Int32 {
        switch status {
        case .success: return 0
        case .unsupported: return unsupported
        case .invalid: return invalid
        case .noMemory: return noMemory
        default: return unavailable
        }
    }
}

/// A scan callback as C sees it: device, networks, error, context.
public typealias ScanCallback = @convention(c) (UnsafeRawPointer, UnsafeRawPointer?, Int32, UnsafeMutableRawPointer?) -> Void
/// A join callback as C sees it: device, network, error, context.
public typealias AssociateCallback = @convention(c) (UnsafeRawPointer, UnsafeRawPointer, Int32, UnsafeMutableRawPointer?) -> Void

/// What a caller passed with a request, kept until its result arrives.
private struct Pending<Callback> {
    var request: UInt64
    var callback: Callback?
    var context: UnsafeMutableRawPointer?
}

/// The behavior behind a device reference: one Wi-Fi interface.
final class WiFiDeviceObject: NSObject, WiFiRequestOwner, @unchecked Sendable {
    let interface: String
    /// The interface name as a string the object owns, so that a getter can return it unretained.
    let name: NSString
    weak var manager: WiFiManagerObject?
    private let lock = NSLock()
    private var scan: (Pending<ScanCallback>, [String: Any])?
    private var join: (Pending<AssociateCallback>, WiFiNetworkObject)?

    init(interface: String, manager: WiFiManagerObject) {
        self.interface = interface
        name = interface as NSString
        self.manager = manager
        super.init()
    }

    var power: Bool {
        guard let table = WiFiPlatform.shared.table else { return false }
        return WiFiPlatform.shared.sync { interface.withCString { table.pointee.power($0) } }
    }

    func setPower(_ on: Bool) -> Bool {
        guard let table = WiFiPlatform.shared.table else { return false }
        return WiFiPlatform.shared.sync { interface.withCString { table.pointee.setPower($0, on) } == .success }
    }

    /// The network the interface is on, if it is on one.
    func currentNetwork() -> WiFiNetworkObject? {
        guard let table = WiFiPlatform.shared.table else { return nil }
        let found: PlatformNetwork? = WiFiPlatform.shared.sync {
            var network = TKPWiFiNetwork(size: UInt32(MemoryLayout<TKPWiFiNetwork>.size), ssid: nil, bssid: nil, rssi: 0, channel: 0, band: TKPWiFiBand(rawValue: 0)!, security: TKPWiFiSecurity(rawValue: 0)!)
            var ssid = [CChar](repeating: 0, count: 64)
            var bssid = [CChar](repeating: 0, count: 64)
            let joined = interface.withCString { table.pointee.currentNetwork($0, &network, &ssid, ssid.count, &bssid, bssid.count) }
            guard joined else { return nil }
            return ssid.withUnsafeBufferPointer { name in
                bssid.withUnsafeBufferPointer { address in
                    if network.ssid == nil { network.ssid = name.baseAddress }
                    if network.bssid == nil { network.bssid = address.baseAddress }
                    return PlatformNetwork(network)
                }
            }
        }
        return found.map { WiFiNetworkObject($0) }
    }

    // MARK: Scanning

    func startScan(options: [String: Any]?, callback: ScanCallback?, context: UnsafeMutableRawPointer?) -> Int32 {
        guard let table = WiFiPlatform.shared.table else { return WiFiFailure.unsupported }
        guard manager?.hasSchedule == true else { return WiFiFailure.invalid }
        lock.lock()
        if scan != nil { lock.unlock(); return WiFiFailure.busy }
        let request = WiFiPlatform.shared.newRequest(for: self)
        scan = (Pending(request: request, callback: callback, context: context), options ?? [:])
        lock.unlock()
        WiFiPlatform.shared.startPumping()
        let status = WiFiPlatform.shared.sync { interface.withCString { table.pointee.scan(request, $0) } }
        if status != .success {
            lock.lock(); scan = nil; lock.unlock()
            WiFiPlatform.shared.forget(request)
            return WiFiFailure.code(status)
        }
        return 0
    }

    func cancelScan() {
        lock.lock()
        let request = scan?.0.request
        scan = nil
        lock.unlock()
        if let request { WiFiPlatform.shared.forget(request) }
    }

    func scanFinished(_ result: ScanResult) {
        lock.lock()
        guard let (pending, options) = scan, pending.request == result.request else { lock.unlock(); return }
        scan = nil
        lock.unlock()
        var found = result.networks
        if let filter = options["SSID_STR"] as? String { found = found.filter { $0.ssid == filter } }
        if (options["SCAN_MERGE"] as? NSNumber)?.boolValue == true {
            var best: [String: PlatformNetwork] = [:]
            var order: [String] = []
            for network in found {
                if let existing = best[network.ssid] {
                    if network.rssi > existing.rssi { best[network.ssid] = network }
                } else {
                    best[network.ssid] = network
                    order.append(network.ssid)
                }
            }
            found = order.compactMap { best[$0] }
        }
        let failure = WiFiFailure.code(result.status)
        let list = failure == 0 ? NSArray(array: found.map { WiFiNetworkObject($0) }) : nil
        guard let callback = pending.callback else { return }
        let context = pending.context
        deliver { callback(self.reference, list.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) }, failure, context) }
    }

    // MARK: Joining

    func startJoin(network: WiFiNetworkObject, callback: AssociateCallback?, context: UnsafeMutableRawPointer?) -> Int32 {
        guard let table = WiFiPlatform.shared.table else { return WiFiFailure.unsupported }
        guard let ssid = network.name as String? else { return WiFiFailure.invalid }
        if callback != nil, manager?.hasSchedule != true { return WiFiFailure.invalid }
        lock.lock()
        if join != nil { lock.unlock(); return WiFiFailure.busy }
        let request = WiFiPlatform.shared.newRequest(for: self)
        join = (Pending(request: request, callback: callback, context: context), network)
        lock.unlock()
        WiFiPlatform.shared.startPumping()
        let secret = network.password
        let status = WiFiPlatform.shared.sync { () -> TKPStatus in
            interface.withCString { name in
                ssid.withCString { ssidText in
                    if let secret { return secret.withCString { table.pointee.join(request, name, ssidText, $0) } }
                    return table.pointee.join(request, name, ssidText, nil)
                }
            }
        }
        if status != .success {
            lock.lock(); join = nil; lock.unlock()
            WiFiPlatform.shared.forget(request)
            return WiFiFailure.code(status)
        }
        return 0
    }

    func joinFinished(request: UInt64, interface: String, status: TKPStatus) {
        lock.lock()
        guard let (pending, network) = join, pending.request == request else { lock.unlock(); return }
        join = nil
        lock.unlock()
        if status == .success { network.setDate(NSDate(), kind: 0) }
        guard let callback = pending.callback else { return }
        let context = pending.context
        let failure = WiFiFailure.code(status)
        deliver { callback(self.reference, UnsafeRawPointer(Unmanaged.passUnretained(network).toOpaque()), failure, context) }
    }

    // MARK: Delivery

    /// This device as a reference for a callback.
    var reference: UnsafeRawPointer { UnsafeRawPointer(Unmanaged.passUnretained(self).toOpaque()) }

    /// Runs a callback on the run loop the manager is scheduled on, keeping this device alive until it has run.
    private func deliver(_ body: @escaping () -> Void) {
        guard let manager else { return }
        manager.perform { [self] in
            withExtendedLifetime(self, body)
        }
    }
}

/// Returns the interface name, owned by the device.
@c(WiFiDeviceClientGetInterfaceName)
public func deviceInterfaceName(_ device: UnsafeRawPointer) -> UnsafeRawPointer? {
    UnsafeRawPointer(Unmanaged.passUnretained(object(device, as: WiFiDeviceObject.self).name).toOpaque())
}

/// Tells whether the interface's radio is on.
@c(WiFiDeviceClientGetPower)
public func devicePower(_ device: UnsafeRawPointer) -> UInt8 {
    object(device, as: WiFiDeviceObject.self).power ? 1 : 0
}

/// Returns the network the device is on, or null.
@c(WiFiDeviceClientCopyCurrentNetwork)
public func copyDeviceCurrentNetwork(_ device: UnsafeRawPointer) -> UnsafeRawPointer? {
    object(device, as: WiFiDeviceObject.self).currentNetwork().map { retainedReference($0) }
}

/// Starts a scan and reports it to the callback on the manager's run loop.
@c(WiFiDeviceClientScanAsync)
public func scanDevice(_ device: UnsafeRawPointer, _ options: UnsafeRawPointer?, _ callback: ScanCallback?, _ context: UnsafeMutableRawPointer?) -> Int32 {
    let dictionary = options.flatMap { Unmanaged<NSDictionary>.fromOpaque($0).takeUnretainedValue() as? [String: Any] }
    return object(device, as: WiFiDeviceObject.self).startScan(options: dictionary, callback: callback, context: context)
}

/// Abandons the scan in progress, if any.
@c(WiFiDeviceClientScanCancel)
public func cancelDeviceScan(_ device: UnsafeRawPointer) {
    object(device, as: WiFiDeviceObject.self).cancelScan()
}

/// Starts joining a network, using the network's password.
@c(WiFiDeviceClientAssociateAsync)
public func associateDevice(_ device: UnsafeRawPointer, _ network: UnsafeRawPointer, _ callback: AssociateCallback?, _ context: UnsafeMutableRawPointer?) -> Int32 {
    object(device, as: WiFiDeviceObject.self).startJoin(network: object(network, as: WiFiNetworkObject.self), callback: callback, context: context)
}
