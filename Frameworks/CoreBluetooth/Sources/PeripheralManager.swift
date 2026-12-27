import CoreBluetoothPrivate
import Foundation
internal import CTKP
import Darwin

/// How long a remote request waits for the application to answer.
private let requestTimeout = 3.0

@objc @implementation
extension CBPeripheralManager {
    weak var delegate: (any CBPeripheralManagerDelegate)?

    fileprivate var delegateQueue: DispatchQueue = .main
    fileprivate var advertising = false
    fileprivate var table: UnsafePointer<TKPBluetoothInterface>?
    fileprivate var published: [CBMutableService] = []
    fileprivate var centrals: [String: CBCentral] = [:]
    fileprivate var lastState: CBManagerState = .unknown
    fileprivate var waitingForRoom = false
    @nonobjc fileprivate var pendingPublications: [UInt64: CBMutableService] = [:]
    @nonobjc fileprivate var pendingRemovals: [UInt64: CBMutableService] = [:]
    @nonobjc fileprivate var unsent: [(String, [UInt8])] = []
    @nonobjc fileprivate var blockedNotification: (targets: [String], attribute: UInt64, length: Int)?

    var isAdvertising: Bool { CBPlatform.shared.locked { advertising } }

    class func authorizationStatus() -> CBPeripheralManagerAuthorizationStatus {
        switch CBManager.authorization {
        case .notDetermined: return .notDetermined
        case .restricted: return .restricted
        case .denied: return .denied
        default: return .authorized
        }
    }

    public override init() {
        super.init()
        begin(delegate: nil, queue: nil)
    }

    @objc(initWithDelegate:queue:)
    convenience init(delegate: (any CBPeripheralManagerDelegate)?, queue: DispatchQueue?) {
        self.init(delegate: delegate, queue: queue, options: nil)
    }

    @objc(initWithDelegate:queue:options:)
    init(delegate: (any CBPeripheralManagerDelegate)?, queue: DispatchQueue?, options: [String: Any]?) {
        super.init()
        begin(delegate: delegate, queue: queue)
    }

    @objc(startAdvertising:)
    func startAdvertising(_ advertisementData: [String: Any]?) {
        let name = advertisementData?[CBAdvertisementDataLocalNameKey] as? String
        let uuids = (advertisementData?[CBAdvertisementDataServiceUUIDsKey] as? [CBUUID] ?? []).map { $0.platformText }
        if isAdvertising {
            let error = makeError(.alreadyAdvertising)
            notify { $0.peripheralManagerDidStartAdvertising?(self, error: error) }
            return
        }
        onPlatformQueue { [self] in
            let status = withCStrings(uuids) { list, count in
                if let name { return name.withCString { table?.pointee.startAdvertising($0, list, count) ?? .unsupported } }
                return table?.pointee.startAdvertising(nil, list, count) ?? .unsupported
            }
            if status == .success { CBPlatform.shared.locked { advertising = true } }
            let error: NSError? = status == .success ? nil : makeError(status)
            notify { $0.peripheralManagerDidStartAdvertising?(self, error: error) }
        }
    }

    func stopAdvertising() {
        CBPlatform.shared.locked { advertising = false }
        onPlatformQueue { [self] in table?.pointee.stopAdvertising() }
    }

    @objc(setDesiredConnectionLatency:forCentral:)
    func setDesiredConnectionLatency(_ latency: CBPeripheralManagerConnectionLatency, for central: CBCentral) {}

    @objc(addService:)
    func add(_ service: CBMutableService) {
        let duplicate = CBPlatform.shared.locked { () -> Bool in
            if published.contains(where: { $0 === service || (CBPlatform.shared.gattServer == nil && $0.uuid == service.uuid) }) { return true }
            published.append(service)
            return false
        }
        if duplicate {
            let error = makeError(.invalidParameters, "A service with this UUID is already published.")
            notify { $0.peripheralManager?(self, didAdd: service, error: error) }
            return
        }
        if CBPlatform.shared.gattServer != nil {
            onPlatformQueue { [self] in publishInstance(service) }
            return
        }
        republish { [self] status in
            if status != .success { CBPlatform.shared.locked { published.removeAll { $0 === service } } }
            let error: NSError? = status == .success ? nil : makeError(status)
            notify { $0.peripheralManager?(self, didAdd: service, error: error) }
        }
    }

    @objc(removeService:)
    func remove(_ service: CBMutableService) {
        if CBPlatform.shared.gattServer != nil {
            onPlatformQueue { [self] in unpublishInstance(service) }
        } else {
            CBPlatform.shared.locked { published.removeAll { $0 === service } }
            republish { _ in }
        }
    }

    func removeAllServices() {
        if CBPlatform.shared.gattServer != nil {
            let services = CBPlatform.shared.locked { Array(published.reversed()) }
            onPlatformQueue { [self] in for service in services { unpublishInstance(service) } }
        } else {
            CBPlatform.shared.locked { published.removeAll() }
            republish { _ in }
        }
    }

    @objc(respondToRequest:withResult:)
    func respond(to request: CBATTRequest, withResult result: CBATTError.Code) {
        request.respond(code: result.rawValue)
    }

    @objc(updateValue:forCharacteristic:onSubscribedCentrals:)
    func updateValue(_ value: Data, for characteristic: CBMutableCharacteristic, onSubscribedCentrals centrals: [CBCentral]?) -> Bool {
        let blocked = CBPlatform.shared.locked { waitingForRoom }
        guard !blocked else { return false }
        let bytes = [UInt8](value)
        if let server = CBPlatform.shared.gattServer {
            return CBPlatform.shared.synchronized { [self] in
                let targets = CBPlatform.shared.locked {
                    let requested = centrals.map { Set($0.map(\.identifier)) }
                    return characteristic.subscribed.filter { requested?.contains($0.identifier) ?? true }
                        .compactMap { DeviceIdentity.name(for: $0.identifier) }
                }
                guard !targets.isEmpty else { return true }
                guard !CBPlatform.shared.locked({ waitingForRoom }) else { return false }
                let attribute = characteristic.platformInstance
                if server.pointee.size >= MemoryLayout<TKPGATTServerInterface>.size,
                   let canNotify = server.pointee.canNotify {
                    let status = withCStrings(targets) { canNotify($0, $1, attribute, bytes.count) }
                    if status == .noMemory {
                        blockedNotification = (targets, attribute, bytes.count)
                        CBPlatform.shared.locked { waitingForRoom = true }
                        return false
                    }
                    guard status == .success else { return false }
                }
                var accepted = false
                for device in targets {
                    let request = CBPlatform.shared.newRequest(for: self)
                    let status = server.pointee.notify(request, device, attribute, bytes, bytes.count)
                    if status == .success { accepted = true }
                    else { CBPlatform.shared.discardRequest(request) }
                }
                return accepted
            }
        }
        let name = characteristic.uuid.platformText
        onPlatformQueue { [self] in send(name, bytes) }
        return true
    }

    @objc(publishL2CAPChannelWithEncryption:)
    func publishL2CAPChannel(withEncryption encryptionRequired: Bool) {
        onPlatformQueue { [self] in
            let request = CBPlatform.shared.newRequest(for: self)
            let status = CBPlatform.shared.l2cap?.pointee.publish(request, encryptionRequired) ?? .unsupported
            if status != .success {
                CBPlatform.shared.discardRequest(request)
                notify { $0.peripheralManager?(self, didPublishL2CAPChannel: 0, error: makeError(status)) }
            }
        }
    }

    @objc(unpublishL2CAPChannel:)
    func unpublishL2CAPChannel(_ PSM: CBL2CAPPSM) {
        onPlatformQueue { [self] in
            guard let l2cap = CBPlatform.shared.l2cap else {
                notify { $0.peripheralManager?(self, didUnpublishL2CAPChannel: PSM, error: makeError(.unsupported)) }
                return
            }
            guard CBPlatform.shared.ownsChannel(PSM, owner: self) else {
                notify { $0.peripheralManager?(self, didUnpublishL2CAPChannel: PSM, error: makeError(.invalidParameters)) }
                return
            }
            let request = CBPlatform.shared.newRequest(for: self)
            let status = l2cap.pointee.unpublish(request, PSM)
            if status != .success {
                CBPlatform.shared.discardRequest(request)
                notify { $0.peripheralManager?(self, didUnpublishL2CAPChannel: PSM, error: makeError(status)) }
            }
        }
    }
}

// MARK: Setup, delivery and publishing

extension CBPeripheralManager {
    @nonobjc fileprivate func begin(delegate: (any CBPeripheralManagerDelegate)?, queue: DispatchQueue?) {
        self.delegate = delegate
        delegateQueue = queue ?? .main
        table = CBPlatform.shared.register(listener: self)
        CBPlatform.shared.register(server: self)
        lastState = CBPlatform.shared.radioState
        notify { $0.peripheralManagerDidUpdateState(self) }
    }

    @nonobjc fileprivate func notify(_ body: @escaping (any CBPeripheralManagerDelegate) -> Void) {
        delegateQueue.async { [weak self] in
            guard let self, let delegate = self.delegate else { return }
            body(delegate)
        }
    }

    /// Sends the whole table of published services to the platform, which takes it as one.
    @nonobjc fileprivate func republish(_ done: @escaping (TKPStatus) -> Void) {
        let snapshot = CBPlatform.shared.locked { published }
        onPlatformQueue { [self] in
            guard let table, table.pointee.publishServices != nil else { done(.unsupported); return }
            table.pointee.unpublishServices()
            if snapshot.isEmpty { done(.success); return }
            done(publish(snapshot, to: table))
        }
    }

    @nonobjc private func publish(_ services: [CBMutableService], to table: UnsafePointer<TKPBluetoothInterface>) -> TKPStatus {
        var strings: [UnsafeMutablePointer<CChar>] = []
        var lists: [UnsafeMutablePointer<TKPGATTCharacteristic>] = []
        defer {
            strings.forEach { free($0) }
            lists.forEach { $0.deallocate() }
        }
        var entries: [TKPGATTService] = []
        for service in services {
            let characteristics = (service.characteristics ?? []).compactMap { $0 as? CBMutableCharacteristic }
            let list = UnsafeMutablePointer<TKPGATTCharacteristic>.allocate(capacity: max(characteristics.count, 1))
            lists.append(list)
            for (index, characteristic) in characteristics.enumerated() {
                let uuid = strdup(characteristic.uuid.platformText)!
                strings.append(uuid)
                (list + index).initialize(to: TKPGATTCharacteristic(uuid: UnsafePointer(uuid), properties: TKPGATTProperties(rawValue: UInt8(truncatingIfNeeded: characteristic.properties.rawValue))))
            }
            let uuid = strdup(service.uuid.platformText)!
            strings.append(uuid)
            entries.append(TKPGATTService(uuid: UnsafePointer(uuid), primary: service.isPrimary, characteristics: UnsafePointer(list), count: characteristics.count))
        }
        return table.pointee.publishServices(entries, entries.count)
    }

    /// Sends a value to the subscribed centrals; a platform that has no room keeps it to try again soon.
    @nonobjc fileprivate func send(_ characteristic: String, _ bytes: [UInt8]) {
        guard let table else { return }
        let status = table.pointee.notify(characteristic, bytes, bytes.count)
        guard status == .noMemory || status == .unavailable else { return }
        CBPlatform.shared.locked { waitingForRoom = true }
        unsent.append((characteristic, bytes))
        if unsent.count == 1 { retryUnsent() }
    }

    @nonobjc private func retryUnsent() {
        CBPlatform.shared.queue.asyncAfter(deadline: .now() + 0.02) { [weak self] in
            guard let self, let table = self.table else { return }
            while let (name, bytes) = self.unsent.first {
                let status = table.pointee.notify(name, bytes, bytes.count)
                if status == .noMemory || status == .unavailable { self.retryUnsent(); return }
                self.unsent.removeFirst()
            }
            CBPlatform.shared.locked { self.waitingForRoom = false }
            self.notify { $0.peripheralManagerIsReady?(toUpdateSubscribers: self) }
        }
    }

    @nonobjc fileprivate func characteristic(named text: String) -> CBMutableCharacteristic? {
        guard let uuid = CBUUID.fromPlatform(text) else { return nil }
        return CBPlatform.shared.locked {
            published.lazy.flatMap { $0.characteristics ?? [] }.compactMap { $0 as? CBMutableCharacteristic }.first { $0.uuid == uuid }
        }
    }

    @nonobjc fileprivate func central(named device: String) -> CBCentral {
        CBPlatform.shared.locked {
            if let existing = centrals[device] { return existing }
            let limit = CBPlatform.shared.gattServer != nil ? Int(table?.pointee.maximumWriteLength(device) ?? 20) : 20
            let made = CBCentral(deviceName: device, maximumUpdateValueLength: max(20, limit))
            centrals[device] = made
            return made
        }
    }
}

// MARK: Events from the platform

extension CBPeripheralManager: RadioListener {
    func radioMTUChanged(device: String, mtu: UInt16) {
        CBPlatform.shared.locked {
            centrals[device]?.setMaximumUpdateValueLength(Int(mtu) - 3)
        }
    }

    func radioStateChanged() {
        let state = CBPlatform.shared.radioState
        let changed = CBPlatform.shared.locked { () -> Bool in
            defer { lastState = state }
            if state != .poweredOn { advertising = false }
            return lastState != state
        }
        if changed { notify { $0.peripheralManagerDidUpdateState(self) } }
    }
}

extension CBPeripheralManager: ServerListener {
    func serverRead(central device: String, characteristic name: String) -> [UInt8]? {
        guard let characteristic = characteristic(named: name) else { return nil }
        if let fixed = characteristic.value { return [UInt8](fixed) }
        let request = CBATTRequest(central: central(named: device), characteristic: characteristic, offset: 0, value: nil)
        let responds = CBPlatform.shared.locked { delegate }.map { ($0 as AnyObject).responds(to: #selector(CBPeripheralManagerDelegate.peripheralManager(_:didReceiveRead:))) } ?? false
        guard responds else { return nil }
        notify { $0.peripheralManager?(self, didReceiveRead: request) }
        guard let code = request.wait(seconds: requestTimeout), code == CBATTError.success.rawValue else { return nil }
        return request.value.map { [UInt8]($0) } ?? []
    }

    func serverWrite(central device: String, characteristic name: String, value: [UInt8]) -> Bool {
        guard let characteristic = characteristic(named: name) else { return false }
        let request = CBATTRequest(central: central(named: device), characteristic: characteristic, offset: 0, value: Data(value))
        let responds = CBPlatform.shared.locked { delegate }.map { ($0 as AnyObject).responds(to: #selector(CBPeripheralManagerDelegate.peripheralManager(_:didReceiveWrite:))) } ?? false
        guard responds else { return false }
        notify { $0.peripheralManager?(self, didReceiveWrite: [request]) }
        guard let code = request.wait(seconds: requestTimeout) else { return false }
        return code == CBATTError.success.rawValue
    }

    func serverSubscriptionChanged(central device: String, characteristic name: String, subscribed: Bool) {
        guard let characteristic = characteristic(named: name) else { return }
        let who = central(named: device)
        CBPlatform.shared.locked {
            var list = characteristic.subscribed.filter { $0 !== who }
            if subscribed { list.append(who) }
            characteristic.setSubscribers(list)
        }
        notify { delegate in
            if subscribed {
                delegate.peripheralManager?(self, central: who, didSubscribeTo: characteristic)
            } else {
                delegate.peripheralManager?(self, central: who, didUnsubscribeFrom: characteristic)
            }
        }
    }

    func serverCentralDisconnected(central device: String) {
        defer { serverNotificationCapacityChanged() }
        guard let who = CBPlatform.shared.locked({ centrals.removeValue(forKey: device) }) else { return }
        let affected = CBPlatform.shared.locked { () -> [CBMutableCharacteristic] in
            let all = published.flatMap { $0.characteristics ?? [] }.compactMap { $0 as? CBMutableCharacteristic }
            let hit = all.filter { $0.subscribed.contains { $0 === who } }
            for characteristic in hit { characteristic.setSubscribers(characteristic.subscribed.filter { $0 !== who }) }
            return hit
        }
        for characteristic in affected { notify { $0.peripheralManager?(self, central: who, didUnsubscribeFrom: characteristic) } }
    }
}

extension CBPeripheralManager {
    @nonobjc fileprivate func publishInstance(_ service: CBMutableService) {
        guard let server = CBPlatform.shared.gattServer else { return }
        service.platformInstance = CBPlatform.shared.newInstanceIdentifier()
        let request = CBPlatform.shared.newRequest(for: self)
        let status = withLocalService(service) { definition in
            server.pointee.publish(request, definition)
        }
        if status == .success { pendingPublications[request] = service }
        else {
            CBPlatform.shared.discardRequest(request)
            CBPlatform.shared.locked { published.removeAll { $0 === service } }
            notify { $0.peripheralManager?(self, didAdd: service, error: makeError(status)) }
        }
    }

    @nonobjc fileprivate func unpublishInstance(_ service: CBMutableService) {
        guard let server = CBPlatform.shared.gattServer else { return }
        let request = CBPlatform.shared.newRequest(for: self)
        let status = server.pointee.unpublish(request, service.platformInstance)
        if status == .success { pendingRemovals[request] = service }
        else { CBPlatform.shared.discardRequest(request) }
    }

    // The PAL owns publication and ATT transactions. Construct borrowed C
    // definitions for the duration of the call from the framework objects.
    @nonobjc private func withLocalService(_ service: CBMutableService,
                                           _ body: (UnsafePointer<TKPGATTLocalService>) -> TKPStatus) -> TKPStatus {
        var strings: [UnsafeMutablePointer<CChar>] = []
        var buffers: [UnsafeMutablePointer<UInt8>] = []
        var lists: [UnsafeMutablePointer<TKPGATTLocalAttribute>] = []
        defer {
            strings.forEach { free($0) }
            buffers.forEach { $0.deallocate() }
            lists.forEach { $0.deallocate() }
        }
        func text(_ uuid: CBUUID) -> UnsafePointer<CChar>? {
            guard let string = strdup(uuid.platformText) else { return nil }
            strings.append(string)
            return UnsafePointer(string)
        }
        func attribute(_ object: CBAttribute, permissions: UInt8, value: Data?) -> TKPGATTLocalAttribute {
            object.platformInstance = CBPlatform.shared.newInstanceIdentifier()
            let bytes = value.map { [UInt8]($0) } ?? []
            let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: max(bytes.count, 1))
            buffers.append(buffer)
            if !bytes.isEmpty { buffer.initialize(from: bytes, count: bytes.count) }
            return TKPGATTLocalAttribute(identifier: object.platformInstance, uuid: text(object.uuid),
                permissions: TKPGATTAttributePermissions(rawValue: permissions), value: UnsafePointer(buffer), length: bytes.count)
        }
        var characteristics: [TKPGATTLocalCharacteristic] = []
        for characteristic in (service.characteristics ?? []).compactMap({ $0 as? CBMutableCharacteristic }) {
            let local = attribute(characteristic, permissions: UInt8(truncatingIfNeeded: characteristic.permissions.rawValue), value: characteristic.value)
            let descriptors = (characteristic.descriptors ?? []).compactMap { $0 as? CBMutableDescriptor }
            let list = UnsafeMutablePointer<TKPGATTLocalAttribute>.allocate(capacity: max(descriptors.count, 1))
            lists.append(list)
            for (index, descriptor) in descriptors.enumerated() {
                let value = descriptor.value as? Data ?? (descriptor.value as? String).map { Data($0.utf8) }
                (list + index).initialize(to: attribute(descriptor, permissions: 1, value: value))
            }
            characteristics.append(TKPGATTLocalCharacteristic(attribute: local,
                properties: TKPGATTProperties(rawValue: UInt8(truncatingIfNeeded: characteristic.properties.rawValue)),
                descriptors: UnsafePointer(list), descriptorCount: descriptors.count))
        }
        let included = (service.includedServices ?? []).map { $0.platformInstance }
        let uuid = text(service.uuid)
        return characteristics.withUnsafeBufferPointer { characteristics in
            included.withUnsafeBufferPointer { included in
                var definition = TKPGATTLocalService(identifier: service.platformInstance, uuid: uuid, primary: service.isPrimary,
                    characteristics: characteristics.baseAddress, characteristicCount: characteristics.count,
                    includedServices: included.baseAddress, includedServiceCount: included.count)
                return body(&definition)
            }
        }
    }

    @nonobjc private func localAttribute(_ identifier: UInt64) -> CBAttribute? {
        CBPlatform.shared.locked {
            for characteristic in published.flatMap({ $0.characteristics ?? [] }) {
                if characteristic.platformInstance == identifier { return characteristic }
                if let descriptor = characteristic.descriptors?.first(where: { $0.platformInstance == identifier }) { return descriptor }
            }
            return nil
        }
    }

    func serverInstancePublished(request: UInt64, error: NSError?) {
        guard let service = pendingPublications.removeValue(forKey: request) else { return }
        if error != nil { CBPlatform.shared.locked { published.removeAll { $0 === service } } }
        notify { $0.peripheralManager?(self, didAdd: service, error: error) }
    }

    func serverInstanceUnpublished(request: UInt64, error: NSError?) {
        guard let service = pendingRemovals.removeValue(forKey: request), error == nil else { return }
        CBPlatform.shared.locked { published.removeAll { $0 === service } }
    }

    func serverInstanceRead(transaction: String, central device: String, attribute identifier: UInt64, offset: UInt16) -> Bool {
        guard let attribute = localAttribute(identifier) else { return false }
        if let descriptor = attribute as? CBDescriptor {
            let value = descriptor.value as? Data ?? (descriptor.value as? String).map { Data($0.utf8) }
            CBPlatform.shared.answer(transaction, status: value == nil ? 2 : 0, value: value)
            return true
        }
        guard let characteristic = attribute as? CBCharacteristic else { return false }
        if let fixed = characteristic.value {
            CBPlatform.shared.answer(transaction, status: 0, value: fixed)
            return true
        }
        let responds = CBPlatform.shared.locked { delegate }.map { ($0 as AnyObject).responds(to: #selector(CBPeripheralManagerDelegate.peripheralManager(_:didReceiveRead:))) } ?? false
        guard responds else { CBPlatform.shared.answer(transaction, status: 2, value: nil); return true }
        let request = CBATTRequest(central: central(named: device), characteristic: characteristic, offset: Int(offset), value: nil) { result, value in
            let fullValue = value.map { Data(repeating: 0, count: Int(offset)) + $0 }
            CBPlatform.shared.answer(transaction, status: UInt8(clamping: result), value: fullValue)
        }
        notify { $0.peripheralManager?(self, didReceiveRead: request) }
        return true
    }

    func serverInstanceWrite(transaction: String, central device: String, writes: [(UInt64, Data)]) -> Bool {
        let attributes = writes.compactMap { localAttribute($0.0) as? CBCharacteristic }
        guard !attributes.isEmpty else { return false }
        let responds = CBPlatform.shared.locked { delegate }.map { ($0 as AnyObject).responds(to: #selector(CBPeripheralManagerDelegate.peripheralManager(_:didReceiveWrite:))) } ?? false
        guard attributes.count == writes.count, responds else { CBPlatform.shared.answer(transaction, status: 3, value: nil); return true }
        let central = central(named: device)
        let requests = zip(attributes, writes).map { attribute, write in
            CBATTRequest(central: central, characteristic: attribute, offset: 0, value: write.1) { result, _ in
                CBPlatform.shared.answer(transaction, status: UInt8(clamping: result), value: nil)
            }
        }
        notify { $0.peripheralManager?(self, didReceiveWrite: requests) }
        return true
    }

    func serverInstanceSubscription(central device: String, attribute: UInt64, subscribed: Bool) {
        defer { serverNotificationCapacityChanged() }
        guard let characteristic = localAttribute(attribute) as? CBMutableCharacteristic else { return }
        let who = central(named: device)
        CBPlatform.shared.locked {
            var list = characteristic.subscribed.filter { $0 !== who }
            if subscribed { list.append(who) }
            characteristic.setSubscribers(list)
        }
        notify { delegate in
            if subscribed { delegate.peripheralManager?(self, central: who, didSubscribeTo: characteristic) }
            else { delegate.peripheralManager?(self, central: who, didUnsubscribeFrom: characteristic) }
        }
    }

    func serverChannelPublished(request: UInt64, psm: UInt16, status: TKPStatus) {
        notify { $0.peripheralManager?(self, didPublishL2CAPChannel: psm, error: status == .success ? nil : makeError(status)) }
    }

    func serverChannelUnpublished(request: UInt64, psm: UInt16, status: TKPStatus) {
        notify { $0.peripheralManager?(self, didUnpublishL2CAPChannel: psm, error: status == .success ? nil : makeError(status)) }
    }

    func serverChannelOpened(device: String, psm: UInt16, fd: Int32, status: TKPStatus) {
        let channel = status == .success ? CBPlatform.shared.makeChannel(peer: central(named: device), psm: psm, fd: fd) : nil
        if status != .success && fd >= 0 { Darwin.close(fd) }
        let error: NSError? = channel != nil ? nil : makeError(status == .success ? .unavailable : status)
        notify { $0.peripheralManager?(self, didOpen: channel, error: error) }
    }

    func serverInstanceNotified(request: UInt64, error: NSError?) {
        // Completion releases capacity in the PAL, which separately broadcasts readiness.
    }

    func serverNotificationCapacityChanged() {
        guard let blocked = blockedNotification, let server = CBPlatform.shared.gattServer,
              server.pointee.size >= MemoryLayout<TKPGATTServerInterface>.size,
              let canNotify = server.pointee.canNotify else { return }
        let status = withCStrings(blocked.targets) { canNotify($0, $1, blocked.attribute, blocked.length) }
        guard status != .noMemory else { return }
        blockedNotification = nil
        CBPlatform.shared.locked { waitingForRoom = false }
        notify { $0.peripheralManagerIsReady?(toUpdateSubscribers: self) }
    }
}
