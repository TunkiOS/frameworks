import Foundation
import MobileDevicePrivate

/// A device the multiplexer has reported: the object behind an `AMDeviceRef`.
final class DeviceObject: NSObject, @unchecked Sendable {
    let udid: String
    /// 1 for USB, 2 for the network.
    let interface: Int32
    /// A number that names the device, as `AMDeviceGetConnectionID` gives.
    let connectionID: UInt32

    private let lock = NSLock()
    private var device: IDevice?
    private var client: LockdownClient?
    private var inSession = false
    private var attached = true

    init(udid: String, interface: Int32, connectionID: UInt32) {
        (self.udid, self.interface, self.connectionID) = (udid, interface, connectionID)
        super.init()
        References.register(self)
    }

    deinit { References.unregister(self) }

    var isAttached: Bool { lock.withLock { attached } }
    var isConnected: Bool { lock.withLock { client != nil } }
    var hasSession: Bool { lock.withLock { inSession } }

    /// Marks the device as gone and closes it.
    func detach() {
        lock.withLock {
            attached = false
            closeLocked()
        }
    }

    // MARK: Connecting

    func connect() -> Int32 {
        lock.withLock {
            guard attached else { return AMDError.notConnected }
            if client != nil { return AMDError.success }
            do throws(MobileDeviceError) {
                let opened = try IDevice(udid: udid, network: interface == 2)
                client = try LockdownClient(device: opened, handshake: false)
                device = opened
                return AMDError.success
            } catch {
                return error.code
            }
        }
    }

    func disconnect() -> Int32 {
        lock.withLock {
            closeLocked()
            return AMDError.success
        }
    }

    /// Lets go of the client and the device; a service still open keeps the device until it closes.
    private func closeLocked() {
        (client, device, inSession) = (nil, nil, false)
    }

    // MARK: Pairing and sessions

    private func withClient(_ body: (LockdownClient) throws(MobileDeviceError) -> Void) -> Int32 {
        lock.withLock {
            guard let client else { return AMDError.notConnected }
            do throws(MobileDeviceError) {
                try body(client)
                return AMDError.success
            } catch {
                return error.code
            }
        }
    }

    func validatePairing() -> Int32 { withClient { client throws(MobileDeviceError) in try client.validatePairing() } }
    func pair() -> Int32 { withClient { client throws(MobileDeviceError) in try client.pair() } }
    func unpair() -> Int32 { withClient { client throws(MobileDeviceError) in try client.unpair() } }

    /// Starts a session. libimobiledevice's handshake checks the pairing and
    /// starts the session on a client of its own, which replaces the first.
    func startSession() -> Int32 {
        lock.withLock {
            guard let device, client != nil else { return AMDError.notConnected }
            if inSession { return AMDError.success }
            do throws(MobileDeviceError) {
                client = try LockdownClient(device: device, handshake: true)
                inSession = true
                return AMDError.success
            } catch {
                return error.code
            }
        }
    }

    /// Ends the session: freeing the client says goodbye to lockdownd, and a fresh client is opened for the values that need none.
    func stopSession() -> Int32 {
        lock.withLock {
            guard inSession else { return AMDError.sessionInactive }
            (client, inSession) = (nil, false)
            if let device { client = try? LockdownClient(device: device, handshake: false) }
            return AMDError.success
        }
    }

    // MARK: Values

    /// A value of the device, as a property list object, or the error.
    func copyValue(domain: String?, key: String?) -> (value: Any?, error: Int32) {
        lock.withLock {
            guard let client else { return (nil, AMDError.notConnected) }
            do throws(MobileDeviceError) {
                return (try client.value(domain: domain, key: key), AMDError.success)
            } catch {
                return (nil, error.code)
            }
        }
    }

    func setValue(domain: String?, key: String?, value: Any) -> Int32 {
        withClient { client throws(MobileDeviceError) in try client.setValue(value, domain: domain, key: key) }
    }

    func removeValue(domain: String?, key: String?) -> Int32 {
        withClient { client throws(MobileDeviceError) in try client.removeValue(domain: domain, key: key) }
    }

    // MARK: Services

    /// Starts a service on the device, which needs a session, and connects to it.
    /// The backup service gets the pair record's escrow bag: without it the device
    /// cannot write protected files while it is locked, and the backup fails.
    func startService(_ name: String) -> (connection: ServiceConnectionObject?, error: Int32) {
        lock.withLock {
            guard let client else { return (nil, AMDError.notConnected) }
            guard inSession else { return (nil, AMDError.sessionInactive) }
            do throws(MobileDeviceError) {
                let service = try client.startService(name, escrowBag: name.contains("mobilebackup"))
                return (ServiceConnectionObject(service: service, name: name, device: self), AMDError.success)
            } catch {
                return (nil, error.code)
            }
        }
    }

    func lookupApplications(options: Any?) -> (result: [String: Any]?, error: Int32) {
        lock.withLock {
            guard let device, inSession else { return (nil, AMDError.sessionInactive) }
            do throws(MobileDeviceError) {
                return (DeviceEvents.applicationTable(try InstallationProxy.browse(device: device, query: options)), AMDError.success)
            } catch {
                return (nil, error.code)
            }
        }
    }
}

/// The devices the multiplexer has reported, and the numbers that name them.
enum Devices {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var attached: [String: DeviceObject] = [:]
    nonisolated(unsafe) private static var next: UInt32 = 1

    /// A fresh number, for the objects that need a name of their own.
    static func newNumber() -> UInt32 {
        lock.withLock {
            defer { next += 1 }
            return next
        }
    }

    static func device(_ reference: UnsafeRawPointer?) -> DeviceObject? {
        References.resolve(reference, as: DeviceObject.self)
    }

    /// The device for a udid, made the first time it attaches.
    static func attach(udid: String, interface: Int32) -> DeviceObject {
        lock.withLock {
            if let known = attached[udid] { return known }
            let made = DeviceObject(udid: udid, interface: interface, connectionID: next)
            next += 1
            attached[udid] = made
            return made
        }
    }

    static func find(udid: String) -> DeviceObject? { lock.withLock { attached[udid] } }
    static func all() -> [DeviceObject] { lock.withLock { Array(attached.values) } }

    /// Forgets a device that has gone and closes it. References a program kept still name the object, which is no longer valid.
    static func detach(udid: String) {
        let gone = lock.withLock { attached.removeValue(forKey: udid) }
        gone?.detach()
    }
}
