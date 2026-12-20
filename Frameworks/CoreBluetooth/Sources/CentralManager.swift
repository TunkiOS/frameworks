import CoreBluetoothPrivate
import Foundation
import CTKP

/// A request to the platform that has not finished.
private enum Pending {
    case connect(CBPeripheral)
    case services(CBPeripheral, [CBUUID]?)
    case characteristics(CBPeripheral, CBService, [CBUUID]?)
    case read(CBPeripheral, CBCharacteristic)
    case write(CBPeripheral, CBCharacteristic)
}

@objc @implementation
extension CBCentralManager {
    weak var delegate: (any CBCentralManagerDelegate)?

    fileprivate var delegateQueue: DispatchQueue = .main
    fileprivate var scanning = false
    fileprivate var table: UnsafePointer<TKPBluetoothInterface>?
    fileprivate var known: [String: CBPeripheral] = [:]
    @nonobjc fileprivate var pending: [UInt64: Pending] = [:]
    fileprivate var wantedDisconnects: Set<String> = []
    fileprivate var lastState: CBManagerState = .unknown

    var isScanning: Bool { CBPlatform.shared.locked { scanning } }

    public override init() {
        super.init()
        begin(delegate: nil, queue: nil)
    }

    @objc(initWithDelegate:queue:)
    convenience init(delegate: (any CBCentralManagerDelegate)?, queue: DispatchQueue?) {
        self.init(delegate: delegate, queue: queue, options: nil)
    }

    @objc(initWithDelegate:queue:options:)
    init(delegate: (any CBCentralManagerDelegate)?, queue: DispatchQueue?, options: [String: Any]?) {
        super.init()
        begin(delegate: delegate, queue: queue)
    }

    @objc(supportsFeatures:)
    class func supportsFeatures(_ features: CBCentralManagerFeature) -> Bool { false }

    @objc(retrievePeripheralsWithIdentifiers:)
    func retrievePeripherals(withIdentifiers identifiers: [UUID]) -> [CBPeripheral] {
        CBPlatform.shared.locked {
            identifiers.compactMap { uuid in DeviceIdentity.name(for: uuid).flatMap { known[$0] } }
        }
    }

    @objc(retrieveConnectedPeripheralsWithServices:)
    func retrieveConnectedPeripherals(withServices serviceUUIDs: [CBUUID]) -> [CBPeripheral] {
        CBPlatform.shared.locked {
            known.values.filter { peripheral in
                peripheral.state == .connected && (peripheral.services ?? []).contains { serviceUUIDs.contains($0.uuid) }
            }
        }
    }

    @objc(scanForPeripheralsWithServices:options:)
    func scanForPeripherals(withServices serviceUUIDs: [CBUUID]?, options: [String: Any]?) {
        guard state == .poweredOn else { return }
        let duplicates = (options?[CBCentralManagerScanOptionAllowDuplicatesKey] as? NSNumber)?.boolValue ?? false
        let texts = (serviceUUIDs ?? []).map { $0.platformText }
        CBPlatform.shared.locked { scanning = true }
        onPlatformQueue { [self] in
            guard let table else { return }
            let status = withCStrings(texts) { list, count in table.pointee.startScan(list, count, duplicates) }
            if status != .success { CBPlatform.shared.locked { scanning = false } }
        }
    }

    func stopScan() {
        CBPlatform.shared.locked { scanning = false }
        onPlatformQueue { [self] in table?.pointee.stopScan() }
    }

    @objc(connectPeripheral:options:)
    func connect(_ peripheral: CBPeripheral, options: [String: Any]?) {
        let current = CBPlatform.shared.locked { () -> CBPeripheralState in
            let before = peripheral.state
            if before == .disconnected { peripheral.setConnection(.connecting) }
            return before
        }
        guard current == .disconnected else { return }
        submit(.connect(peripheral), call: { [self] number in
            table?.pointee.connect(number, peripheral.deviceName) ?? .unsupported
        }, failed: { [self] status in
            CBPlatform.shared.locked { peripheral.setConnection(.disconnected) }
            notify { $0.centralManager?(self, didFailToConnect: peripheral, error: makeError(status, failure: .connectionFailed)) }
        })
    }

    @objc(cancelPeripheralConnection:)
    func cancelPeripheralConnection(_ peripheral: CBPeripheral) {
        let device = peripheral.deviceName
        let was = CBPlatform.shared.locked { () -> CBPeripheralState in
            let before = peripheral.state
            if before == .connected { peripheral.setConnection(.disconnecting) } else if before == .connecting { peripheral.setConnection(.disconnected) }
            if before != .disconnected { wantedDisconnects.insert(device) }
            return before
        }
        guard was != .disconnected else { return }
        onPlatformQueue { [self] in
            if was == .connecting {
                for (number, request) in pending { if case .connect(let target) = request, target === peripheral { pending[number] = nil } }
            }
            table?.pointee.disconnect(device)
        }
    }

    @objc(registerForConnectionEventsWithOptions:)
    func registerForConnectionEvents(options: [CBConnectionEventMatchingOption: Any]?) {}
}

// MARK: Setup and delivery

extension CBCentralManager {
    @nonobjc fileprivate func begin(delegate: (any CBCentralManagerDelegate)?, queue: DispatchQueue?) {
        self.delegate = delegate
        delegateQueue = queue ?? .main
        table = CBPlatform.shared.register(listener: self)
        lastState = CBPlatform.shared.radioState
        notify { $0.centralManagerDidUpdateState(self) }
    }

    /// Calls the delegate on its queue.
    @nonobjc fileprivate func notify(_ body: @escaping (any CBCentralManagerDelegate) -> Void) {
        delegateQueue.async { [weak self] in
            guard let self, let delegate = self.delegate else { return }
            body(delegate)
        }
    }

    /// Calls a peripheral's delegate on the manager's queue.
    @nonobjc fileprivate func notify(_ peripheral: CBPeripheral, _ body: @escaping (any CBPeripheralDelegate) -> Void) {
        delegateQueue.async {
            guard let delegate = peripheral.delegate else { return }
            body(delegate)
        }
    }

    /// Numbers a request, remembers what it is for and makes the call on the platform queue. A call the platform declines is forgotten and reported to `failed`.
    @nonobjc fileprivate func submit(_ request: Pending, call: @escaping (UInt64) -> TKPStatus, failed: @escaping (TKPStatus) -> Void) {
        let number = CBPlatform.shared.newRequest(for: self)
        onPlatformQueue { [self] in
            pending[number] = request
            let status = call(number)
            if status != .success {
                pending[number] = nil
                CBPlatform.shared.discardRequest(number)
                failed(status)
            }
        }
    }

    @nonobjc fileprivate func peripheral(for device: String, name: String?) -> CBPeripheral {
        CBPlatform.shared.locked {
            if let existing = known[device] {
                if let name { existing.setName(name) }
                return existing
            }
            let made = CBPeripheral(device: device, name: name, manager: self)
            known[device] = made
            return made
        }
    }

    /// Reports to a peripheral's delegate that the platform cannot do what was asked.
    @nonobjc func refuse(_ peripheral: CBPeripheral, _ what: String, _ deliver: @escaping (any CBPeripheralDelegate, CBPeripheral, NSError) -> Void) {
        let error = makeError(.operationNotSupported, "This platform does not support \(what).")
        notify(peripheral) { deliver($0, peripheral, error) }
    }

    @nonobjc fileprivate func requireConnection(_ peripheral: CBPeripheral, _ deliver: @escaping (any CBPeripheralDelegate, NSError) -> Void) -> Bool {
        guard peripheral.state == .connected else {
            let error = makeError(.notConnected)
            notify(peripheral) { deliver($0, error) }
            return false
        }
        return true
    }
}

// MARK: Requests on a peripheral

extension CBCentralManager {
    @nonobjc func discoverServices(of peripheral: CBPeripheral, matching uuids: [CBUUID]?) {
        guard requireConnection(peripheral, { $0.peripheral?(peripheral, didDiscoverServices: $1) }) else { return }
        submit(.services(peripheral, uuids), call: { [self] number in
            table?.pointee.discoverServices(number, peripheral.deviceName) ?? .unsupported
        }, failed: { [self] status in
            let error = makeError(status)
            notify(peripheral) { $0.peripheral?(peripheral, didDiscoverServices: error) }
        })
    }

    @nonobjc func discoverCharacteristics(of peripheral: CBPeripheral, in service: CBService, matching uuids: [CBUUID]?) {
        guard requireConnection(peripheral, { $0.peripheral?(peripheral, didDiscoverCharacteristicsFor: service, error: $1) }) else { return }
        submit(.characteristics(peripheral, service, uuids), call: { [self] number in
            table?.pointee.discoverCharacteristics(number, peripheral.deviceName, service.uuid.platformText) ?? .unsupported
        }, failed: { [self] status in
            let error = makeError(status)
            notify(peripheral) { $0.peripheral?(peripheral, didDiscoverCharacteristicsFor: service, error: error) }
        })
    }

    @nonobjc func read(_ characteristic: CBCharacteristic, of peripheral: CBPeripheral) {
        guard requireConnection(peripheral, { $0.peripheral?(peripheral, didUpdateValueFor: characteristic, error: $1) }) else { return }
        submit(.read(peripheral, characteristic), call: { [self] number in
            table?.pointee.read(number, peripheral.deviceName, characteristic.uuid.platformText) ?? .unsupported
        }, failed: { [self] status in
            let error = makeError(status)
            notify(peripheral) { $0.peripheral?(peripheral, didUpdateValueFor: characteristic, error: error) }
        })
    }

    @nonobjc func write(_ data: Data, to characteristic: CBCharacteristic, of peripheral: CBPeripheral, withResponse: Bool) {
        let bytes = [UInt8](data)
        if withResponse {
            guard requireConnection(peripheral, { $0.peripheral?(peripheral, didWriteValueFor: characteristic, error: $1) }) else { return }
            submit(.write(peripheral, characteristic), call: { [self] number in
                table?.pointee.write(number, peripheral.deviceName, characteristic.uuid.platformText, bytes, bytes.count, true) ?? .unsupported
            }, failed: { [self] status in
                let error = makeError(status)
                notify(peripheral) { $0.peripheral?(peripheral, didWriteValueFor: characteristic, error: error) }
            })
        } else {
            guard peripheral.state == .connected else { return }
            onPlatformQueue { [self] in
                _ = table?.pointee.write(0, peripheral.deviceName, characteristic.uuid.platformText, bytes, bytes.count, false)
            }
        }
    }

    @nonobjc func setNotifications(_ enabled: Bool, for characteristic: CBCharacteristic, of peripheral: CBPeripheral) {
        guard requireConnection(peripheral, { $0.peripheral?(peripheral, didUpdateNotificationStateFor: characteristic, error: $1) }) else { return }
        onPlatformQueue { [self] in
            let status = table?.pointee.setNotifications(peripheral.deviceName, characteristic.uuid.platformText, enabled) ?? .unsupported
            if status == .success { CBPlatform.shared.locked { characteristic.setNotifying(enabled) } }
            let error: NSError? = status == .success ? nil : makeError(status)
            notify(peripheral) { $0.peripheral?(peripheral, didUpdateNotificationStateFor: characteristic, error: error) }
        }
    }

    @nonobjc func maximumWriteLength(of peripheral: CBPeripheral) -> Int {
        CBPlatform.shared.locked { peripheral.maximumWriteLength }
    }
}

// MARK: Events from the platform

extension CBCentralManager: RadioListener {
    func radioStateChanged() {
        let state = CBPlatform.shared.radioState
        let changed = CBPlatform.shared.locked { () -> Bool in
            defer { lastState = state }
            if state != .poweredOn { scanning = false }
            return lastState != state
        }
        if changed { notify { $0.centralManagerDidUpdateState(self) } }
    }

    func radioDeviceDiscovered(device: String, name: String?, rssi: Int, advertisement: [UInt8]) {
        guard CBPlatform.shared.locked({ scanning }) else { return }
        let seen = peripheral(for: device, name: name)
        CBPlatform.shared.locked { seen.setSignal(rssi) }
        let data = Advertisement(raw: advertisement, localName: name).dictionary
        notify { $0.centralManager?(self, didDiscover: seen, advertisementData: data, rssi: NSNumber(value: rssi)) }
    }

    func radioConnected(request: UInt64, device: String, status: TKPStatus) {
        guard case .connect(let target)? = pending.removeValue(forKey: request) else { return }
        if status == .success {
            let limit = Int(table?.pointee.maximumWriteLength(device) ?? 20)
            CBPlatform.shared.locked {
                target.setConnection(.connected)
                target.setMaximumWriteLength(max(20, limit))
            }
            notify { $0.centralManager?(self, didConnect: target) }
        } else {
            CBPlatform.shared.locked { target.setConnection(.disconnected) }
            let error = makeError(status, failure: .connectionFailed)
            notify { $0.centralManager?(self, didFailToConnect: target, error: error) }
        }
    }

    func radioDisconnected(device: String, reason: TKPStatus) {
        let result = CBPlatform.shared.locked { () -> (CBPeripheral, Bool)? in
            guard let target = known[device] else { return nil }
            let asked = wantedDisconnects.remove(device) != nil
            target.setConnection(.disconnected)
            return (target, asked)
        }
        guard let (target, asked) = result else { return }
        let error: NSError? = asked || reason == .success ? nil : makeError(.peripheralDisconnected)
        let now = CFAbsoluteTimeGetCurrent()
        notify { delegate in
            let timestamped = #selector(CBCentralManagerDelegate.centralManager(_:didDisconnectPeripheral:timestamp:isReconnecting:error:))
            if (delegate as AnyObject).responds(to: timestamped) {
                delegate.centralManager?(self, didDisconnectPeripheral: target, timestamp: now, isReconnecting: false, error: error)
            } else {
                delegate.centralManager?(self, didDisconnectPeripheral: target, error: error)
            }
        }
    }

    func radioServicesDiscovered(request: UInt64, device: String, services: [String], status: TKPStatus) {
        guard case .services(let target, let wanted)? = pending.removeValue(forKey: request) else { return }
        guard status == .success else {
            let error = makeError(status)
            notify(target) { $0.peripheral?(target, didDiscoverServices: error) }
            return
        }
        CBPlatform.shared.locked {
            var list = target.services ?? []
            for text in services {
                guard let uuid = CBUUID.fromPlatform(text), wanted?.contains(uuid) ?? true,
                      !list.contains(where: { $0.uuid == uuid }) else { continue }
                list.append(CBService(uuid: uuid, primary: true, peripheral: target))
            }
            target.setServices(list)
        }
        notify(target) { $0.peripheral?(target, didDiscoverServices: nil) }
    }

    func radioCharacteristicsDiscovered(request: UInt64, device: String, service: String, characteristics: [(String, UInt8)], status: TKPStatus) {
        guard case .characteristics(let target, let owner, let wanted)? = pending.removeValue(forKey: request) else { return }
        guard status == .success else {
            let error = makeError(status)
            notify(target) { $0.peripheral?(target, didDiscoverCharacteristicsFor: owner, error: error) }
            return
        }
        CBPlatform.shared.locked {
            var list = owner.characteristics ?? []
            for (text, bits) in characteristics {
                guard let uuid = CBUUID.fromPlatform(text), wanted?.contains(uuid) ?? true,
                      !list.contains(where: { $0.uuid == uuid }) else { continue }
                list.append(CBCharacteristic(uuid: uuid, properties: UInt(bits), service: owner))
            }
            owner.setCharacteristics(list)
        }
        notify(target) { $0.peripheral?(target, didDiscoverCharacteristicsFor: owner, error: nil) }
    }

    func radioValueUpdated(request: UInt64, device: String, characteristic: String, value: [UInt8], status: TKPStatus) {
        let target: CBPeripheral
        let characteristicObject: CBCharacteristic
        if request != 0 {
            guard case .read(let owner, let object)? = pending.removeValue(forKey: request) else { return }
            (target, characteristicObject) = (owner, object)
        } else {
            guard let owner = CBPlatform.shared.locked({ known[device] }), let uuid = CBUUID.fromPlatform(characteristic),
                  let object = CBPlatform.shared.locked({ (owner.services ?? []).lazy.flatMap { $0.characteristics ?? [] }.first { $0.uuid == uuid } }) else { return }
            (target, characteristicObject) = (owner, object)
        }
        if status == .success { CBPlatform.shared.locked { characteristicObject.setValue(Data(value)) } }
        let error: NSError? = status == .success ? nil : makeError(status)
        notify(target) { $0.peripheral?(target, didUpdateValueFor: characteristicObject, error: error) }
    }

    func radioWriteFinished(request: UInt64, device: String, characteristic: String, status: TKPStatus) {
        guard case .write(let target, let object)? = pending.removeValue(forKey: request) else { return }
        let error: NSError? = status == .success ? nil : makeError(status)
        notify(target) { $0.peripheral?(target, didWriteValueFor: object, error: error) }
    }
}
