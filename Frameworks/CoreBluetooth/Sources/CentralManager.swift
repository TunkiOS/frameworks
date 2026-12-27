import CoreBluetoothPrivate
import Foundation
internal import CTKP
import Darwin

/// A request to the platform that has not finished.
private enum Pending {
    case connect(CBPeripheral)
    case services(CBPeripheral, [CBUUID]?)
    case characteristics(CBPeripheral, CBService, [CBUUID]?)
    case read(CBPeripheral, CBCharacteristic)
    case write(CBPeripheral, CBCharacteristic)
    case included(CBPeripheral, CBService, [CBUUID]?)
    case descriptors(CBPeripheral, CBCharacteristic)
    case readDescriptor(CBPeripheral, CBDescriptor)
    case writeDescriptor(CBPeripheral, CBDescriptor)
    case notifications(CBPeripheral, CBCharacteristic)
    case rssi(CBPeripheral)
    case l2cap(CBPeripheral)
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
    @nonobjc func openL2CAPChannel(of peripheral: CBPeripheral, psm: UInt16) {
        guard requireConnection(peripheral, { $0.peripheral?(peripheral, didOpen: nil, error: $1) }) else { return }
        submit(.l2cap(peripheral), call: { number in
            CBPlatform.shared.l2cap?.pointee.open(number, peripheral.deviceName, psm) ?? .unsupported
        }, failed: { [self] status in
            notify(peripheral) { $0.peripheral?(peripheral, didOpen: nil, error: makeError(status)) }
        })
    }

    @nonobjc func readRSSI(of peripheral: CBPeripheral) {
        guard requireConnection(peripheral, { $0.peripheral?(peripheral, didReadRSSI: NSNumber(value: 127), error: $1) }) else { return }
        submit(.rssi(peripheral), call: { number in
            guard let client = CBPlatform.shared.gattClient,
                  client.pointee.size >= MemoryLayout<TKPGATTClientInterface>.size,
                  let read = client.pointee.readRSSI else { return .unsupported }
            return read(number, peripheral.deviceName)
        }, failed: { [self] status in
            notify(peripheral) { $0.peripheral?(peripheral, didReadRSSI: NSNumber(value: 127), error: makeError(status)) }
        })
    }

    @nonobjc func discoverServices(of peripheral: CBPeripheral, matching uuids: [CBUUID]?) {
        guard requireConnection(peripheral, { $0.peripheral?(peripheral, didDiscoverServices: $1) }) else { return }
        submit(.services(peripheral, uuids), call: { [self] number in
            if let gatt = CBPlatform.shared.gattClient { return gatt.pointee.discoverServices(number, peripheral.deviceName, true) }
            return table?.pointee.discoverServices(number, peripheral.deviceName) ?? .unsupported
        }, failed: { [self] status in
            let error = makeError(status)
            notify(peripheral) { $0.peripheral?(peripheral, didDiscoverServices: error) }
        })
    }

    @nonobjc func discoverCharacteristics(of peripheral: CBPeripheral, in service: CBService, matching uuids: [CBUUID]?) {
        guard requireConnection(peripheral, { $0.peripheral?(peripheral, didDiscoverCharacteristicsFor: service, error: $1) }) else { return }
        submit(.characteristics(peripheral, service, uuids), call: { [self] number in
            if let gatt = CBPlatform.shared.gattClient { return gatt.pointee.discoverCharacteristics(number, peripheral.deviceName, service.platformInstance) }
            return table?.pointee.discoverCharacteristics(number, peripheral.deviceName, service.uuid.platformText) ?? .unsupported
        }, failed: { [self] status in
            let error = makeError(status)
            notify(peripheral) { $0.peripheral?(peripheral, didDiscoverCharacteristicsFor: service, error: error) }
        })
    }

    @nonobjc func read(_ characteristic: CBCharacteristic, of peripheral: CBPeripheral) {
        guard requireConnection(peripheral, { $0.peripheral?(peripheral, didUpdateValueFor: characteristic, error: $1) }) else { return }
        submit(.read(peripheral, characteristic), call: { [self] number in
            if let gatt = CBPlatform.shared.gattClient { return gatt.pointee.read(number, peripheral.deviceName, characteristic.platformInstance, 0) }
            return table?.pointee.read(number, peripheral.deviceName, characteristic.uuid.platformText) ?? .unsupported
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
                if let gatt = CBPlatform.shared.gattClient { return gatt.pointee.write(number, peripheral.deviceName, characteristic.platformInstance, 0, bytes, bytes.count, true) }
                return table?.pointee.write(number, peripheral.deviceName, characteristic.uuid.platformText, bytes, bytes.count, true) ?? .unsupported
            }, failed: { [self] status in
                let error = makeError(status)
                notify(peripheral) { $0.peripheral?(peripheral, didWriteValueFor: characteristic, error: error) }
            })
        } else {
            guard peripheral.state == .connected else { return }
            onPlatformQueue { [self] in
                if let gatt = CBPlatform.shared.gattClient { _ = gatt.pointee.write(0, peripheral.deviceName, characteristic.platformInstance, 0, bytes, bytes.count, false) }
                else { _ = table?.pointee.write(0, peripheral.deviceName, characteristic.uuid.platformText, bytes, bytes.count, false) }
            }
        }
    }

    @nonobjc func setNotifications(_ enabled: Bool, for characteristic: CBCharacteristic, of peripheral: CBPeripheral) {
        guard requireConnection(peripheral, { $0.peripheral?(peripheral, didUpdateNotificationStateFor: characteristic, error: $1) }) else { return }
        if let gatt = CBPlatform.shared.gattClient {
            submit(.notifications(peripheral, characteristic), call: { number in
                gatt.pointee.setNotifications(number, peripheral.deviceName, characteristic.platformInstance, enabled)
            }, failed: { [self] status in
                notify(peripheral) { $0.peripheral?(peripheral, didUpdateNotificationStateFor: characteristic, error: makeError(status)) }
            })
            return
        }
        onPlatformQueue { [self] in
            let status = table?.pointee.setNotifications(peripheral.deviceName, characteristic.uuid.platformText, enabled) ?? .unsupported
            if status == .success { CBPlatform.shared.locked { characteristic.setNotifying(enabled) } }
            let error: NSError? = status == .success ? nil : makeError(status)
            notify(peripheral) { $0.peripheral?(peripheral, didUpdateNotificationStateFor: characteristic, error: error) }
        }
    }

    @nonobjc func discoverIncludedServices(of peripheral: CBPeripheral, in service: CBService, matching uuids: [CBUUID]?) {
        guard requireConnection(peripheral, { $0.peripheral?(peripheral, didDiscoverIncludedServicesFor: service, error: $1) }) else { return }
        submit(.included(peripheral, service, uuids), call: { number in
            CBPlatform.shared.gattClient?.pointee.discoverIncludedServices(number, peripheral.deviceName, service.platformInstance) ?? .unsupported
        }, failed: { [self] status in
            notify(peripheral) { $0.peripheral?(peripheral, didDiscoverIncludedServicesFor: service, error: makeError(status)) }
        })
    }

    @nonobjc func discoverDescriptors(of peripheral: CBPeripheral, in characteristic: CBCharacteristic) {
        guard requireConnection(peripheral, { $0.peripheral?(peripheral, didDiscoverDescriptorsFor: characteristic, error: $1) }) else { return }
        submit(.descriptors(peripheral, characteristic), call: { number in
            CBPlatform.shared.gattClient?.pointee.discoverDescriptors(number, peripheral.deviceName, characteristic.platformInstance) ?? .unsupported
        }, failed: { [self] status in
            notify(peripheral) { $0.peripheral?(peripheral, didDiscoverDescriptorsFor: characteristic, error: makeError(status)) }
        })
    }

    @nonobjc func read(_ descriptor: CBDescriptor, of peripheral: CBPeripheral) {
        guard requireConnection(peripheral, { $0.peripheral?(peripheral, didUpdateValueFor: descriptor, error: $1) }) else { return }
        submit(.readDescriptor(peripheral, descriptor), call: { number in
            CBPlatform.shared.gattClient?.pointee.read(number, peripheral.deviceName, descriptor.platformInstance, 0) ?? .unsupported
        }, failed: { [self] status in
            notify(peripheral) { $0.peripheral?(peripheral, didUpdateValueFor: descriptor, error: makeError(status)) }
        })
    }

    @nonobjc func write(_ data: Data, to descriptor: CBDescriptor, of peripheral: CBPeripheral) {
        guard requireConnection(peripheral, { $0.peripheral?(peripheral, didWriteValueFor: descriptor, error: $1) }) else { return }
        let bytes = [UInt8](data)
        submit(.writeDescriptor(peripheral, descriptor), call: { number in
            CBPlatform.shared.gattClient?.pointee.write(number, peripheral.deviceName, descriptor.platformInstance, 0, bytes, bytes.count, true) ?? .unsupported
        }, failed: { [self] status in
            notify(peripheral) { $0.peripheral?(peripheral, didWriteValueFor: descriptor, error: makeError(status)) }
        })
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

    func radioMTUChanged(device: String, mtu: UInt16) {
        CBPlatform.shared.locked {
            known[device]?.setMaximumWriteLength(max(20, Int(mtu) - 3))
        }
    }

    func radioDisconnected(device: String, reason: TKPStatus) {
        let result = CBPlatform.shared.locked { () -> (CBPeripheral, Bool)? in
            guard let target = known[device] else { return nil }
            let asked = wantedDisconnects.remove(device) != nil
            target.setConnection(.disconnected)
            if CBPlatform.shared.gattClient != nil { target.setServices(nil) }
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

private func allServices(in peripheral: CBPeripheral) -> [CBService] {
    var pending = peripheral.services ?? []
    var result: [CBService] = []
    var visited = Set<ObjectIdentifier>()
    while let service = pending.popLast() {
        if visited.insert(ObjectIdentifier(service)).inserted {
            result.append(service)
            pending.append(contentsOf: service.includedServices ?? [])
        }
    }
    return result
}

extension CBCentralManager {
    func radioInstancesDiscovered(request: UInt64, instances: [GATTInstance], error: NSError?) {
        guard let operation = pending.removeValue(forKey: request) else { return }
        switch operation {
        case .services(let peripheral, let wanted):
            if error == nil {
                CBPlatform.shared.locked {
                    var services = peripheral.services ?? []
                    for value in instances {
                        guard let uuid = CBUUID.fromPlatform(value.uuid), wanted?.contains(uuid) ?? true,
                              !services.contains(where: { $0.platformInstance == value.identifier }) else { continue }
                        let service = CBService(uuid: uuid, primary: value.primary, peripheral: peripheral)
                        service.platformInstance = value.identifier
                        services.append(service)
                    }
                    peripheral.setServices(services)
                }
            }
            notify(peripheral) { $0.peripheral?(peripheral, didDiscoverServices: error) }
        case .included(let peripheral, let owner, let wanted):
            if error == nil {
                CBPlatform.shared.locked {
                    var included = owner.includedServices ?? []
                    for value in instances {
                        guard let uuid = CBUUID.fromPlatform(value.uuid), wanted?.contains(uuid) ?? true,
                              !included.contains(where: { $0.platformInstance == value.identifier }) else { continue }
                        let service = allServices(in: peripheral).first { $0.platformInstance == value.identifier } ?? CBService(uuid: uuid, primary: value.primary, peripheral: peripheral)
                        service.platformInstance = value.identifier
                        included.append(service)
                    }
                    owner.setIncludedServices(included)
                }
            }
            notify(peripheral) { $0.peripheral?(peripheral, didDiscoverIncludedServicesFor: owner, error: error) }
        case .characteristics(let peripheral, let owner, let wanted):
            if error == nil {
                CBPlatform.shared.locked {
                    var characteristics = owner.characteristics ?? []
                    for value in instances {
                        guard let uuid = CBUUID.fromPlatform(value.uuid), wanted?.contains(uuid) ?? true,
                              !characteristics.contains(where: { $0.platformInstance == value.identifier }) else { continue }
                        let characteristic = CBCharacteristic(uuid: uuid, properties: UInt(value.properties), service: owner)
                        characteristic.platformInstance = value.identifier
                        characteristics.append(characteristic)
                    }
                    owner.setCharacteristics(characteristics)
                }
            }
            notify(peripheral) { $0.peripheral?(peripheral, didDiscoverCharacteristicsFor: owner, error: error) }
        case .descriptors(let peripheral, let owner):
            if error == nil {
                CBPlatform.shared.locked {
                    var descriptors = owner.descriptors ?? []
                    for value in instances {
                        guard let uuid = CBUUID.fromPlatform(value.uuid),
                              !descriptors.contains(where: { $0.platformInstance == value.identifier }) else { continue }
                        let descriptor = CBDescriptor(uuid: uuid, characteristic: owner)
                        descriptor.platformInstance = value.identifier
                        descriptors.append(descriptor)
                    }
                    owner.setDescriptors(descriptors)
                }
            }
            notify(peripheral) { $0.peripheral?(peripheral, didDiscoverDescriptorsFor: owner, error: error) }
        default: break
        }
    }

    func radioInstanceValue(request: UInt64, device: String, instance: UInt64, value: [UInt8], error: NSError?) {
        if request == 0 {
            guard let peripheral = CBPlatform.shared.locked({ known[device] }),
                  let characteristic = CBPlatform.shared.locked({ allServices(in: peripheral).lazy.flatMap { $0.characteristics ?? [] }.first { $0.platformInstance == instance } }) else { return }
            if error == nil { CBPlatform.shared.locked { characteristic.setValue(Data(value)) } }
            notify(peripheral) { $0.peripheral?(peripheral, didUpdateValueFor: characteristic, error: error) }
            return
        }
        switch pending.removeValue(forKey: request) {
        case .read(let peripheral, let characteristic):
            if error == nil { CBPlatform.shared.locked { characteristic.setValue(Data(value)) } }
            notify(peripheral) { $0.peripheral?(peripheral, didUpdateValueFor: characteristic, error: error) }
        case .readDescriptor(let peripheral, let descriptor):
            if error == nil { CBPlatform.shared.locked { descriptor.setContent(Data(value)) } }
            notify(peripheral) { $0.peripheral?(peripheral, didUpdateValueFor: descriptor, error: error) }
        default: break
        }
    }

    func radioInstanceWritten(request: UInt64, error: NSError?) {
        switch pending.removeValue(forKey: request) {
        case .write(let peripheral, let characteristic):
            notify(peripheral) { $0.peripheral?(peripheral, didWriteValueFor: characteristic, error: error) }
        case .writeDescriptor(let peripheral, let descriptor):
            notify(peripheral) { $0.peripheral?(peripheral, didWriteValueFor: descriptor, error: error) }
        default: break
        }
    }

    func radioInstanceNotifications(request: UInt64, enabled: Bool, error: NSError?) {
        guard case .notifications(let peripheral, let characteristic)? = pending.removeValue(forKey: request) else { return }
        if error == nil { CBPlatform.shared.locked { characteristic.setNotifying(enabled) } }
        notify(peripheral) { $0.peripheral?(peripheral, didUpdateNotificationStateFor: characteristic, error: error) }
    }

    func radioChannelOpened(request: UInt64, device: String, psm: UInt16, fd: Int32, status: TKPStatus) {
        guard case .l2cap(let peripheral)? = pending.removeValue(forKey: request) else {
            if fd >= 0 { Darwin.close(fd) }
            return
        }
        let channel = status == .success ? CBPlatform.shared.makeChannel(peer: peripheral, psm: psm, fd: fd) : nil
        if status != .success && fd >= 0 { Darwin.close(fd) }
        let error: NSError? = channel != nil ? nil : makeError(status == .success ? .unavailable : status)
        notify(peripheral) { $0.peripheral?(peripheral, didOpen: channel, error: error) }
    }

    func radioRSSIRead(request: UInt64, rssi: Int, error: NSError?) {
        guard case .rssi(let peripheral)? = pending.removeValue(forKey: request) else { return }
        if error == nil { CBPlatform.shared.locked { peripheral.setSignal(rssi) } }
        notify(peripheral) { $0.peripheral?(peripheral, didReadRSSI: NSNumber(value: rssi), error: error) }
    }

    func radioDatabaseInvalidated(device: String) {
        guard let peripheral = CBPlatform.shared.locked({ known[device] }) else { return }
        let invalidated = CBPlatform.shared.locked { () -> [CBService] in
            let services = peripheral.services ?? []
            peripheral.setServices(nil)
            return services
        }
        notify(peripheral) { $0.peripheral?(peripheral, didModifyServices: invalidated) }
    }
}
