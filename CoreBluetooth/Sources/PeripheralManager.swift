import Foundation
import CTKP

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
    @nonobjc fileprivate var unsent: [(String, [UInt8])] = []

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
            if published.contains(where: { $0 === service || $0.uuid == service.uuid }) { return true }
            published.append(service)
            return false
        }
        if duplicate {
            let error = makeError(.invalidParameters, "A service with this UUID is already published.")
            notify { $0.peripheralManager?(self, didAdd: service, error: error) }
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
        CBPlatform.shared.locked { published.removeAll { $0 === service } }
        republish { _ in }
    }

    func removeAllServices() {
        CBPlatform.shared.locked { published.removeAll() }
        republish { _ in }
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
        let name = characteristic.uuid.platformText
        onPlatformQueue { [self] in send(name, bytes) }
        return true
    }

    @objc(publishL2CAPChannelWithEncryption:)
    func publishL2CAPChannel(withEncryption encryptionRequired: Bool) {
        let error = makeError(.operationNotSupported, "This platform does not support L2CAP channels.")
        notify { $0.peripheralManager?(self, didPublishL2CAPChannel: 0, error: error) }
    }

    @objc(unpublishL2CAPChannel:)
    func unpublishL2CAPChannel(_ PSM: CBL2CAPPSM) {
        let error = makeError(.operationNotSupported, "This platform does not support L2CAP channels.")
        notify { $0.peripheralManager?(self, didUnpublishL2CAPChannel: PSM, error: error) }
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
            let made = CBCentral(deviceName: device)
            centrals[device] = made
            return made
        }
    }
}

// MARK: Events from the platform

extension CBPeripheralManager: RadioListener {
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
