import Foundation
internal import CTKP
import Darwin

struct GATTInstance {
    let identifier: UInt64
    let uuid: String
    let properties: UInt8
    let primary: Bool
}

func gattError(_ result: TKPGATTResult) -> NSError? {
    guard result.status != .success else { return nil }
    if let domain = result.domain, String(cString: domain) == "att" {
        return NSError(domain: CBATTErrorDomain, code: Int(result.code))
    }
    return makeError(result.status)
}

/// What the managers need of a radio, delivered on the platform queue. A manager that uses the platform's events adopts it and registers with `CBPlatform`.
protocol RadioListener: AnyObject {
    func radioStateChanged()
    func radioDeviceDiscovered(device: String, name: String?, rssi: Int, advertisement: [UInt8])
    func radioConnected(request: UInt64, device: String, status: TKPStatus)
    func radioDisconnected(device: String, reason: TKPStatus)
    func radioServicesDiscovered(request: UInt64, device: String, services: [String], status: TKPStatus)
    func radioCharacteristicsDiscovered(request: UInt64, device: String, service: String, characteristics: [(String, UInt8)], status: TKPStatus)
    func radioValueUpdated(request: UInt64, device: String, characteristic: String, value: [UInt8], status: TKPStatus)
    func radioWriteFinished(request: UInt64, device: String, characteristic: String, status: TKPStatus)
    func radioMTUChanged(device: String, mtu: UInt16)
    func radioChannelOpened(request: UInt64, device: String, psm: UInt16, fd: Int32, status: TKPStatus)

    func radioInstancesDiscovered(request: UInt64, instances: [GATTInstance], error: NSError?)
    func radioInstanceValue(request: UInt64, device: String, instance: UInt64, value: [UInt8], error: NSError?)
    func radioInstanceWritten(request: UInt64, error: NSError?)
    func radioInstanceNotifications(request: UInt64, enabled: Bool, error: NSError?)
    func radioDatabaseInvalidated(device: String)
    func radioRSSIRead(request: UInt64, rssi: Int, error: NSError?)
}

extension RadioListener {
    func radioStateChanged() {}
    func radioDeviceDiscovered(device: String, name: String?, rssi: Int, advertisement: [UInt8]) {}
    func radioConnected(request: UInt64, device: String, status: TKPStatus) {}
    func radioDisconnected(device: String, reason: TKPStatus) {}
    func radioServicesDiscovered(request: UInt64, device: String, services: [String], status: TKPStatus) {}
    func radioCharacteristicsDiscovered(request: UInt64, device: String, service: String, characteristics: [(String, UInt8)], status: TKPStatus) {}
    func radioValueUpdated(request: UInt64, device: String, characteristic: String, value: [UInt8], status: TKPStatus) {}
    func radioWriteFinished(request: UInt64, device: String, characteristic: String, status: TKPStatus) {}
    func radioMTUChanged(device: String, mtu: UInt16) {}
    func radioChannelOpened(request: UInt64, device: String, psm: UInt16, fd: Int32, status: TKPStatus) { if fd >= 0 { close(fd) } }
    func radioInstancesDiscovered(request: UInt64, instances: [GATTInstance], error: NSError?) {}
    func radioInstanceValue(request: UInt64, device: String, instance: UInt64, value: [UInt8], error: NSError?) {}
    func radioInstanceWritten(request: UInt64, error: NSError?) {}
    func radioInstanceNotifications(request: UInt64, enabled: Bool, error: NSError?) {}
    func radioDatabaseInvalidated(device: String) {}
    func radioRSSIRead(request: UInt64, rssi: Int, error: NSError?) {}
}

/// What a peripheral manager needs from the radio's server side.
protocol ServerListener: AnyObject {
    /// Answers a remote read of a characteristic; nil refuses it.
    func serverRead(central: String, characteristic: String) -> [UInt8]?
    /// Answers a remote write; false refuses it.
    func serverWrite(central: String, characteristic: String, value: [UInt8]) -> Bool
    func serverSubscriptionChanged(central: String, characteristic: String, subscribed: Bool)
    func serverCentralDisconnected(central: String)
    func serverInstancePublished(request: UInt64, error: NSError?)
    func serverInstanceUnpublished(request: UInt64, error: NSError?)
    func serverInstanceRead(transaction: String, central: String, attribute: UInt64, offset: UInt16) -> Bool
    func serverInstanceWrite(transaction: String, central: String, writes: [(UInt64, Data)]) -> Bool
    func serverInstanceSubscription(central: String, attribute: UInt64, subscribed: Bool)
    func serverInstanceNotified(request: UInt64, error: NSError?)
    func serverNotificationCapacityChanged()
    func serverChannelPublished(request: UInt64, psm: UInt16, status: TKPStatus)
    func serverChannelUnpublished(request: UInt64, psm: UInt16, status: TKPStatus)
    func serverChannelOpened(device: String, psm: UInt16, fd: Int32, status: TKPStatus)
}

/// The framework's one link to the platform layer: it opens the platform
/// library, starts it, drives its event loop and hands the Bluetooth
/// extension's events to the managers that asked for them.
///
/// Every call into the platform is made on `queue`, as the contract
/// requires, and every platform callback arrives on it. State that managers
/// and their objects share is guarded by `lock`, which is never held while
/// waiting for a delegate.
final class CBPlatform: @unchecked Sendable {
    static let shared = CBPlatform()

    /// The queue the platform is called and pumped on.
    let queue = DispatchQueue(label: "org.tunki.CoreBluetooth.platform")
    private let queueKey = DispatchSpecificKey<Bool>()
    /// Guards the state managers share with the platform queue.
    let lock = NSRecursiveLock()

    private(set) var core: UnsafePointer<TKPInterface>?
    private(set) var radio: UnsafePointer<TKPBluetoothInterface>?
    private var library: UnsafeMutableRawPointer?
    private func hasRadioField<T>(_ field: KeyPath<TKPBluetoothInterface, T>) -> Bool {
        guard let radio, radio.pointee.version == kTKPBluetoothVersion,
              let offset = MemoryLayout<TKPBluetoothInterface>.offset(of: field) else { return false }
        return radio.pointee.size >= offset + MemoryLayout<T>.size
    }
    var gattClient: UnsafePointer<TKPGATTClientInterface>? {
        guard hasRadioField(\.gattClient) else { return nil }
        return radio?.pointee.gattClient
    }
    var gattServer: UnsafePointer<TKPGATTServerInterface>? {
        guard hasRadioField(\.gattServer) else { return nil }
        return radio?.pointee.gattServer
    }
    var l2cap: UnsafePointer<TKPL2CAPInterface>? {
        guard hasRadioField(\.l2cap) else { return nil }
        return radio?.pointee.l2cap
    }
    private var listeners: [WeakBox<AnyObject>] = []
    private var servers: [WeakBox<AnyObject>] = []
    private var pumpTimer: DispatchSourceTimer?
    private var loaded = false
    private var nextRequest: UInt64 = 1
    private var owners: [UInt64: WeakBox<AnyObject>] = [:]
    private var channelPublications: [UInt16: WeakBox<AnyObject>] = [:]
    private var activeChannels = 0

    private final class ChannelLifetime {
        deinit { CBPlatform.shared.channelReleased() }
    }

    private init() {
        queue.setSpecific(key: queueKey, value: true)
    }

    /// Synchronous admission queries must execute on the platform event queue.
    func synchronized<T>(_ body: () -> T) -> T {
        if DispatchQueue.getSpecific(key: queueKey) == true { return body() }
        return queue.sync(execute: body)
    }

    /// The environment variable naming the platform library to open.
    static let libraryVariable = "TKP_PLATFORM_LIBRARY"

    /// Opens the platform library the first time it is needed. A platform without a Bluetooth extension leaves `radio` nil, which managers report as an unsupported device.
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
        let path = ProcessInfo.processInfo.environment[CBPlatform.libraryVariable] ?? fallback
        guard let handle = dlopen(path, RTLD_NOW | RTLD_LOCAL), let symbol = dlsym(handle, "TKPGetInterface") else { return }
        let get = unsafeBitCast(symbol, to: TKPGetInterfaceFunction.self)
        guard let table = get(UInt32(kTKPVersion)) else { dlclose(handle); return }
        var host = TKPHost(size: UInt32(MemoryLayout<TKPHost>.size), context: nil, deliverEvent: { _, _ in })
        guard table.pointee.initialize(&host) == .success else { dlclose(handle); return }
        library = handle
        core = table
        guard let lookup = table.pointee.extension,
              let raw = kTKPBluetoothExtension.withCString({ lookup($0, UInt32(kTKPBluetoothVersion)) }) else { return }
        radio = raw.assumingMemoryBound(to: TKPBluetoothInterface.self)
        installHandlers()
    }

    private func installHandlers() {
        guard let radio else { return }
        let size = UInt32(MemoryLayout<TKPBluetoothHandler>.size)
        var handler = TKPBluetoothHandler(size: size, context: nil, stateChanged: nil, deviceDiscovered: nil, connected: nil, disconnected: nil,
                                          servicesDiscovered: nil, characteristicsDiscovered: nil, valueUpdated: nil, writeFinished: nil, mtuChanged: nil)
        handler.stateChanged = { _, _ in
            CBPlatform.shared.eachListener { $0.radioStateChanged() }
        }
        handler.deviceDiscovered = { _, device, name, rssi, data, length in
            let id = String(cString: device!)
            let label = name.map { String(cString: $0) }
            let bytes = bytesOf(data, length)
            CBPlatform.shared.eachListener { $0.radioDeviceDiscovered(device: id, name: label, rssi: Int(rssi), advertisement: bytes) }
        }
        handler.connected = { _, request, device, status in
            let id = String(cString: device!)
            CBPlatform.shared.routed(request) { $0.radioConnected(request: request, device: id, status: status) }
        }
        handler.disconnected = { _, device, reason in
            let id = String(cString: device!)
            CBPlatform.shared.eachListener { $0.radioDisconnected(device: id, reason: reason) }
        }
        handler.servicesDiscovered = { _, request, device, services, count, status in
            let id = String(cString: device!)
            let list = (0..<count).compactMap { services?[$0].map { String(cString: $0) } }
            CBPlatform.shared.routed(request) { $0.radioServicesDiscovered(request: request, device: id, services: list, status: status) }
        }
        handler.characteristicsDiscovered = { _, request, device, service, uuids, properties, count, status in
            let id = String(cString: device!)
            let owner = String(cString: service!)
            let list: [(String, UInt8)] = (0..<count).compactMap { index in
                guard let text = uuids?[index] else { return nil }
                return (String(cString: text), properties?[index] ?? 0)
            }
            CBPlatform.shared.routed(request) { $0.radioCharacteristicsDiscovered(request: request, device: id, service: owner, characteristics: list, status: status) }
        }
        handler.valueUpdated = { _, request, device, characteristic, value, length, status in
            let id = String(cString: device!)
            let uuid = String(cString: characteristic!)
            let bytes = bytesOf(value, length)
            if request == 0 {
                CBPlatform.shared.eachListener { $0.radioValueUpdated(request: 0, device: id, characteristic: uuid, value: bytes, status: status) }
            } else {
                CBPlatform.shared.routed(request) { $0.radioValueUpdated(request: request, device: id, characteristic: uuid, value: bytes, status: status) }
            }
        }
        handler.writeFinished = { _, request, device, characteristic, status in
            let id = String(cString: device!)
            let uuid = String(cString: characteristic!)
            CBPlatform.shared.routed(request) { $0.radioWriteFinished(request: request, device: id, characteristic: uuid, status: status) }
        }
        handler.mtuChanged = { _, device, mtu in
            let peer = String(cString: device!)
            CBPlatform.shared.eachListener { $0.radioMTUChanged(device: peer, mtu: mtu) }
        }
        radio.pointee.setHandler(&handler)
        installChannelHandler()
        if let client = gattClient {
            var handler = TKPGATTClientHandler()
            handler.size = UInt32(MemoryLayout<TKPGATTClientHandler>.size)
            handler.discovered = { _, request, _, _, _, entries, count, result in
                let values = (0..<count).compactMap { index -> GATTInstance? in
                    guard let value = entries?[index], let uuid = value.uuid else { return nil }
                    return GATTInstance(identifier: value.identifier, uuid: String(cString: uuid),
                                        properties: value.properties.rawValue, primary: value.primary)
                }
                let error = gattError(result)
                CBPlatform.shared.routed(request) { $0.radioInstancesDiscovered(request: request, instances: values, error: error) }
            }
            handler.valueUpdated = { _, request, device, attribute, value, length, result in
                let peer = String(cString: device!), bytes = bytesOf(value, length), error = gattError(result)
                if request == 0 {
                    CBPlatform.shared.eachListener { $0.radioInstanceValue(request: 0, device: peer, instance: attribute, value: bytes, error: error) }
                } else {
                    CBPlatform.shared.routed(request) { $0.radioInstanceValue(request: request, device: peer, instance: attribute, value: bytes, error: error) }
                }
            }
            handler.writeFinished = { _, request, _, _, result in
                let error = gattError(result)
                CBPlatform.shared.routed(request) { $0.radioInstanceWritten(request: request, error: error) }
            }
            handler.notificationsChanged = { _, request, _, _, enabled, result in
                let error = gattError(result)
                CBPlatform.shared.routed(request) { $0.radioInstanceNotifications(request: request, enabled: enabled, error: error) }
            }
            handler.databaseInvalidated = { _, device in
                let peer = String(cString: device!)
                CBPlatform.shared.eachListener { $0.radioDatabaseInvalidated(device: peer) }
            }
            handler.rssiRead = { _, request, _, rssi, result in
                let error = gattError(result)
                CBPlatform.shared.routed(request) { $0.radioRSSIRead(request: request, rssi: Int(rssi), error: error) }
            }
            client.pointee.setHandler(&handler)
        }

        guard radio.pointee.setServerHandler != nil else { return }
        var server = TKPBluetoothServerHandler()
        server.size = UInt32(MemoryLayout<TKPBluetoothServerHandler>.size)
        server.read = { _, central, characteristic, buffer, capacity in
            let who = String(cString: central!), what = String(cString: characteristic!)
            guard let answer = CBPlatform.shared.firstServer({ $0.serverRead(central: who, characteristic: what) }) ?? nil else { return -1 }
            let count = min(answer.count, capacity)
            if count > 0 { answer.withUnsafeBufferPointer { buffer!.update(from: $0.baseAddress!, count: count) } }
            return Int32(count)
        }
        server.write = { _, central, characteristic, value, length in
            let who = String(cString: central!), what = String(cString: characteristic!)
            let bytes = bytesOf(value, length)
            return CBPlatform.shared.firstServer({ $0.serverWrite(central: who, characteristic: what, value: bytes) }) ?? false
        }
        server.subscriptionChanged = { _, central, characteristic, subscribed in
            let who = String(cString: central!), what = String(cString: characteristic!)
            CBPlatform.shared.eachServer { $0.serverSubscriptionChanged(central: who, characteristic: what, subscribed: subscribed) }
        }
        server.centralDisconnected = { _, central in
            let who = String(cString: central!)
            CBPlatform.shared.eachServer { $0.serverCentralDisconnected(central: who) }
        }
        radio.pointee.setServerHandler(&server)
        if let gatt = gattServer {
            var handler = TKPGATTServerHandler()
            handler.size = UInt32(MemoryLayout<TKPGATTServerHandler>.size)
            handler.published = { _, request, _, result in
                let error = gattError(result)
                CBPlatform.shared.routed(request) { ($0 as? ServerListener)?.serverInstancePublished(request: request, error: error) }
            }
            handler.unpublished = { _, request, _, result in
                let error = gattError(result)
                CBPlatform.shared.routed(request) { ($0 as? ServerListener)?.serverInstanceUnpublished(request: request, error: error) }
            }
            handler.read = { _, transaction, central, attribute, offset, _ in
                let id = String(cString: transaction!), peer = String(cString: central!)
                let handled = CBPlatform.shared.firstServer { server -> Bool? in
                    server.serverInstanceRead(transaction: id, central: peer, attribute: attribute, offset: offset) ? true : nil
                } ?? false
                if !handled { CBPlatform.shared.answer(id, status: 2, value: nil) }
            }
            handler.write = { _, transaction, central, writes, count, _ in
                let id = String(cString: transaction!), peer = String(cString: central!)
                let values: [(UInt64, Data)] = (0..<count).compactMap { index in
                    guard let write = writes?[index] else { return nil }
                    return (write.attribute, Data(bytesOf(write.value, write.length)))
                }
                let handled = CBPlatform.shared.firstServer { server -> Bool? in
                    server.serverInstanceWrite(transaction: id, central: peer, writes: values) ? true : nil
                } ?? false
                if !handled { CBPlatform.shared.answer(id, status: 3, value: nil) }
            }
            handler.subscriptionChanged = { _, central, attribute, configuration in
                let peer = String(cString: central!)
                CBPlatform.shared.eachServer { $0.serverInstanceSubscription(central: peer, attribute: attribute, subscribed: configuration != 0) }
            }
            handler.centralDisconnected = { _, central in
                let peer = String(cString: central!)
                CBPlatform.shared.eachServer { $0.serverCentralDisconnected(central: peer) }
            }
            handler.notificationFinished = { _, request, _, _, result in
                let error = gattError(result)
                CBPlatform.shared.routed(request) { ($0 as? ServerListener)?.serverInstanceNotified(request: request, error: error) }
            }
            handler.notificationCapacityChanged = { _ in
                CBPlatform.shared.eachServer { $0.serverNotificationCapacityChanged() }
            }
            gatt.pointee.setHandler(&handler)
        }
    }

    private func installChannelHandler() {
        guard let l2cap else { return }
        var handler = TKPL2CAPHandler()
        handler.size = UInt32(MemoryLayout<TKPL2CAPHandler>.size)
        handler.published = { _, request, psm, status in
            let platform = CBPlatform.shared
            let handled = platform.routed(request) { listener in
                if status == .success { platform.locked { platform.channelPublications[psm] = WeakBox(listener) } }
                (listener as? ServerListener)?.serverChannelPublished(request: request, psm: psm, status: status)
            }
            if !handled, status == .success { _ = platform.l2cap?.pointee.unpublish(0, psm) }
        }
        handler.unpublished = { _, request, psm, status in
            let platform = CBPlatform.shared
            if status == .success { platform.locked { _ = platform.channelPublications.removeValue(forKey: psm) } }
            platform.routed(request) { ($0 as? ServerListener)?.serverChannelUnpublished(request: request, psm: psm, status: status) }
        }
        handler.opened = { _, request, device, psm, fd, status in
            let platform = CBPlatform.shared
            guard let device else { if fd >= 0 { close(fd) }; return }
            let peer = String(cString: device)
            if request == 0 {
                let server = platform.locked { platform.channelPublications[psm]?.value as? ServerListener }
                if let server { server.serverChannelOpened(device: peer, psm: psm, fd: fd, status: status) }
                else if fd >= 0 { close(fd) }
            } else {
                let handled = platform.routed(request) { $0.radioChannelOpened(request: request, device: peer, psm: psm, fd: fd, status: status) }
                if !handled && fd >= 0 { close(fd) }
            }
        }
        l2cap.pointee.setHandler(&handler)
    }

    func ownsChannel(_ psm: UInt16, owner: AnyObject) -> Bool {
        locked { channelPublications[psm]?.value === owner }
    }

    func makeChannel(peer: CBPeer, psm: UInt16, fd: Int32) -> CBL2CAPChannel? {
        guard fd >= 0 else { return nil }
        locked { activeChannels += 1 }
        let lifetime = ChannelLifetime()
        guard let (input, output) = makeL2CAPStreams(fd: fd, lifetime: lifetime) else { return nil }
        return CBL2CAPChannel(peer: peer, input: input, output: output, psm: psm)
    }

    private func channelReleased() {
        queue.async { [self] in
            // Process the socket EOF before an otherwise idle platform stops pumping.
            _ = core?.pointee.pumpEvents(0)
            locked { activeChannels -= 1 }
        }
    }

    private func removeAbandonedChannelPublications() {
        let abandoned = locked { channelPublications.filter { $0.value.value == nil }.map(\.key) }
        for psm in abandoned {
            _ = l2cap?.pointee.unpublish(0, psm)
            locked { _ = channelPublications.removeValue(forKey: psm) }
        }
    }

    // MARK: Registration

    /// Tells the platform a manager is using the radio, opening the platform if this is the first. Returns the radio table, or nil when the platform has no radio.
    @discardableResult
    func register(listener: RadioListener) -> UnsafePointer<TKPBluetoothInterface>? {
        loadIfNeeded()
        queue.async {
            self.lock.lock()
            self.listeners.removeAll { $0.value == nil }
            self.listeners.append(WeakBox(listener))
            self.lock.unlock()
            self.startPumping()
        }
        return radio
    }

    /// Registers a manager as a server of remote requests too.
    func register(server: ServerListener) {
        queue.async {
            self.lock.lock()
            self.servers.removeAll { $0.value == nil }
            self.servers.append(WeakBox(server))
            self.lock.unlock()
        }
    }

    /// The state of the radio as the framework's states.
    var radioState: CBManagerState {
        loadIfNeeded()
        guard let radio else { return .unsupported }
        switch radio.pointee.state() {
        case .unsupported: return .unsupported
        case .unauthorized: return .unauthorized
        case .poweredOff: return .poweredOff
        case .poweredOn: return .poweredOn
        default: return .unknown
        }
    }

    /// A fresh request number, remembered as belonging to `listener` so its result finds the right manager.
    func newRequest(for listener: AnyObject) -> UInt64 {
        lock.lock()
        defer { lock.unlock() }
        let number = nextRequest
        nextRequest += 1
        owners[number] = WeakBox(listener)
        return number
    }

    func newInstanceIdentifier() -> UInt64 {
        lock.lock()
        defer { lock.unlock() }
        let number = nextRequest
        nextRequest += 1
        return number
    }

    func answer(_ transaction: String, status: UInt8, value: Data?) {
        onPlatformQueue {
            guard let server = self.gattServer else { return }
            if let value {
                value.withUnsafeBytes { bytes in
                    _ = server.pointee.respond(transaction, status, bytes.bindMemory(to: UInt8.self).baseAddress, value.count)
                }
            } else { _ = server.pointee.respond(transaction, status, nil, 0) }
        }
    }

    /// Forgets a request that was never accepted.
    func discardRequest(_ number: UInt64) {
        lock.lock()
        owners[number] = nil
        lock.unlock()
    }

    // MARK: Dispatch of platform events

    private func eachListener(_ body: (RadioListener) -> Void) {
        lock.lock()
        let live = listeners.compactMap { $0.value as? RadioListener }
        lock.unlock()
        for listener in live { body(listener) }
    }

    @discardableResult private func routed(_ request: UInt64, _ body: (RadioListener) -> Void) -> Bool {
        lock.lock()
        let owner = owners.removeValue(forKey: request)?.value as? RadioListener
        lock.unlock()
        if let owner { body(owner); return true }
        return false
    }

    private func eachServer(_ body: (ServerListener) -> Void) {
        lock.lock()
        let live = servers.compactMap { $0.value as? ServerListener }
        lock.unlock()
        for server in live { body(server) }
    }

    /// Asks each server in turn until one answers; nil if none does.
    private func firstServer<R>(_ body: (ServerListener) -> R?) -> R? {
        lock.lock()
        let live = servers.compactMap { $0.value as? ServerListener }
        lock.unlock()
        for server in live { if let answer = body(server) { return answer } }
        return nil
    }

    // MARK: Event loop

    private func startPumping() {
        guard pumpTimer == nil, let core else { return }
        let timer = DispatchSource.makeTimerSource(queue: queue)
        timer.schedule(deadline: .now(), repeating: .milliseconds(5), leeway: .milliseconds(2))
        timer.setEventHandler { [weak self] in
            guard let self else { return }
            _ = core.pointee.pumpEvents(0)
            self.removeAbandonedChannelPublications()
            self.lock.lock()
            self.listeners.removeAll { $0.value == nil }
            self.servers.removeAll { $0.value == nil }
            let idle = self.listeners.isEmpty && self.servers.isEmpty && self.activeChannels == 0
            self.lock.unlock()
            if idle { self.pumpTimer?.cancel(); self.pumpTimer = nil }
        }
        pumpTimer = timer
        timer.resume()
    }
}

/// Runs a call on the platform queue, from any thread.
func onPlatformQueue(_ body: @escaping () -> Void) {
    CBPlatform.shared.queue.async(execute: body)
}
