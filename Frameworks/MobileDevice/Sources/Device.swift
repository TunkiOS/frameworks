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
    private var device: OpaquePointer?
    private var client: OpaquePointer?
    private var connected = false
    private var inSession = false
    private var attached = true

    init(udid: String, interface: Int32, connectionID: UInt32) {
        (self.udid, self.interface, self.connectionID) = (udid, interface, connectionID)
        super.init()
        References.register(self)
    }

    deinit {
        References.unregister(self)
        closeLocked()
    }

    var isAttached: Bool { lock.withLock { attached } }

    /// Marks the device as gone and closes it.
    func detach() {
        lock.withLock {
            attached = false
            closeLocked()
        }
    }

    // MARK: Connecting

    func connect() -> Int32 {
        guard let backend = Libraries.backend else { return AMDError.notConnected }
        return lock.withLock {
            guard attached else { return AMDError.notConnected }
            if connected { return AMDError.success }
            let (opened, status) = backend.deviceNew(udid: udid, network: interface == 2)
            guard status == 0, let opened else { return AMDError.notConnected }
            let (made, lockdownStatus) = backend.lockdownNew(device: opened, handshake: false)
            guard lockdownStatus == 0, let made else {
                backend.deviceFree(opened)
                return AMDError.error(forLockdownStatus: lockdownStatus)
            }
            (device, client, connected) = (opened, made, true)
            return AMDError.success
        }
    }

    func disconnect() -> Int32 {
        lock.withLock {
            closeLocked()
            return AMDError.success
        }
    }

    private func closeLocked() {
        guard let backend = Libraries.backend else { return }
        if let client { backend.lockdownFree(client) }
        if let device { backend.deviceFree(device) }
        (client, device, connected, inSession) = (nil, nil, false, false)
    }

    // MARK: Pairing and sessions

    private func withClient(_ body: (Backend, OpaquePointer) -> Int32) -> Int32 {
        guard let backend = Libraries.backend else { return AMDError.notConnected }
        return lock.withLock {
            guard connected, let client else { return AMDError.notConnected }
            return AMDError.error(forLockdownStatus: body(backend, client))
        }
    }

    func validatePairing() -> Int32 { withClient { $0.validatePair(client: $1) } }
    func pair() -> Int32 { withClient { $0.pair(client: $1) } }
    func unpair() -> Int32 { withClient { $0.unpair(client: $1) } }

    /// Starts a session. libimobiledevice's handshake checks the pairing and
    /// starts the session on a client of its own, which replaces the first.
    func startSession() -> Int32 {
        guard let backend = Libraries.backend else { return AMDError.notConnected }
        return lock.withLock {
            guard connected, let device else { return AMDError.notConnected }
            if inSession { return AMDError.success }
            let (made, status) = backend.lockdownNew(device: device, handshake: true)
            guard status == 0, let made else { return AMDError.error(forLockdownStatus: status) }
            if let client { backend.lockdownFree(client) }
            (client, inSession) = (made, true)
            return AMDError.success
        }
    }

    /// Ends the session: freeing the client says goodbye to lockdownd, and a fresh client is opened for the values that need none.
    func stopSession() -> Int32 {
        guard let backend = Libraries.backend else { return AMDError.notConnected }
        return lock.withLock {
            guard inSession else { return AMDError.sessionInactive }
            if let client { backend.lockdownFree(client) }
            (client, inSession) = (nil, false)
            if let device { client = backend.lockdownNew(device: device, handshake: false).0 }
            return AMDError.success
        }
    }

    // MARK: Values

    /// A value of the device, as a property list object, or the error.
    func copyValue(domain: String?, key: String?) -> (value: Any?, error: Int32) {
        guard let backend = Libraries.backend else { return (nil, AMDError.notConnected) }
        return lock.withLock {
            guard connected, let client else { return (nil, AMDError.notConnected) }
            let (xml, status) = backend.getValue(client: client, domain: domain, key: key)
            guard status == 0, let xml else { return (nil, AMDError.error(forLockdownStatus: status)) }
            guard let value = try? PropertyListSerialization.propertyList(from: Data(xml), options: [], format: nil) else {
                return (nil, AMDError.invalidResponse)
            }
            return (value, AMDError.success)
        }
    }

    func setValue(domain: String?, key: String?, value: Any) -> Int32 {
        guard let xml = try? PropertyListSerialization.data(fromPropertyList: value, format: .xml, options: 0) else {
            return AMDError.invalidArgument
        }
        return withClient { $0.setValue(client: $1, domain: domain, key: key, xml: Array(xml)) }
    }

    func removeValue(domain: String?, key: String?) -> Int32 {
        withClient { $0.removeValue(client: $1, domain: domain, key: key) }
    }

    // MARK: Services

    /// Starts a service on the device, which needs a session, and connects to it.
    func startService(_ name: String) -> (connection: ServiceConnectionObject?, error: Int32) {
        guard let backend = Libraries.backend else { return (nil, AMDError.notConnected) }
        return lock.withLock {
            guard connected, let device, let client else { return (nil, AMDError.notConnected) }
            guard inSession else { return (nil, AMDError.sessionInactive) }
            let (descriptor, status) = backend.startService(client: client, name: name)
            guard status == 0, let descriptor else { return (nil, AMDError.error(forLockdownStatus: status)) }
            defer { backend.descriptorFree(descriptor) }
            let (service, serviceStatus) = backend.serviceNew(device: device, descriptor: descriptor)
            guard serviceStatus == 0, let service else { return (nil, AMDError.mux) }
            if backend.descriptorWantsSSL(descriptor) { backend.serviceEnableSSL(service) }
            return (ServiceConnectionObject(service: service, device: self), AMDError.success)
        }
    }

    func lookupApplications(options: Any?) -> (result: [String: Any]?, error: Int32) {
        guard let backend = Libraries.backend else { return (nil, AMDError.notConnected) }
        return lock.withLock {
            guard connected, let device, inSession else { return (nil, AMDError.sessionInactive) }
            let query = options.flatMap { try? PropertyListSerialization.data(fromPropertyList: $0, format: .xml, options: 0) }
            let (xml, status) = backend.browseApplications(device: device, queryXML: query.map { Array($0) })
            guard status == 0, let xml else { return (nil, AMDError.startService) }
            guard let list = (try? PropertyListSerialization.propertyList(from: Data(xml), options: [], format: nil)) as? [Any] else {
                return (nil, AMDError.invalidResponse)
            }
            return (DeviceEvents.applicationTable(list), AMDError.success)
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
