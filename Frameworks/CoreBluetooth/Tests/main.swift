import Foundation
import CoreBluetooth

// Tests for the framework, run against a mock platform library (see
// MockPlatform.c). Usage: tests <path to the mock platform library>

setvbuf(stdout, nil, _IOLBF, 0)
guard CommandLine.arguments.count > 1 else { print("usage: tests <mock platform library>"); exit(2) }
let mockPath = CommandLine.arguments[1]
setenv("TKP_PLATFORM_LIBRARY", mockPath, 1)
guard let mock = dlopen(mockPath, RTLD_NOW | RTLD_LOCAL) else { print("cannot open \(mockPath)"); exit(2) }

func hook<T>(_ name: String, as type: T.Type) -> T {
    guard let symbol = dlsym(mock, name) else { fatalError("no hook \(name)") }
    return unsafeBitCast(symbol, to: type)
}
let mockReset = hook("MockReset", as: (@convention(c) () -> Void).self)
let mockPublishedServiceCount = hook("MockPublishedServiceCount", as: (@convention(c) () -> Int32).self)
let mockPublishedCharacteristicCount = hook("MockPublishedCharacteristicCount", as: (@convention(c) () -> Int32).self)
let mockIsAdvertising = hook("MockIsAdvertising", as: (@convention(c) () -> Int32).self)
let mockAdvertisedName = hook("MockAdvertisedName", as: (@convention(c) () -> UnsafePointer<CChar>).self)
let mockAdvertisedServices = hook("MockAdvertisedServices", as: (@convention(c) () -> UnsafePointer<CChar>).self)
let mockIsScanning = hook("MockIsScanning", as: (@convention(c) () -> Int32).self)
let mockIsNotifying = hook("MockIsNotifying", as: (@convention(c) () -> Int32).self)
let mockSetNotifyFull = hook("MockSetNotifyFull", as: (@convention(c) (Int32) -> Void).self)
let mockNotifyCount = hook("MockNotifyCount", as: (@convention(c) () -> Int32).self)
let mockLastNotify = hook("MockLastNotify", as: (@convention(c) (UnsafeMutablePointer<UInt8>, Int) -> Int).self)
let mockSetState = hook("MockSetState", as: (@convention(c) (Int32) -> Void).self)
let mockSubscribe = hook("MockCentralSubscribe", as: (@convention(c) (UnsafePointer<CChar>, UnsafePointer<CChar>, Int32) -> Void).self)
let mockRead = hook("MockCentralRead", as: (@convention(c) (UnsafePointer<CChar>, UnsafePointer<CChar>) -> Void).self)
let mockWrite = hook("MockCentralWrite", as: (@convention(c) (UnsafePointer<CChar>, UnsafePointer<CChar>, UnsafePointer<UInt8>, Int) -> Void).self)
let mockServerResult = hook("MockLastServerResult", as: (@convention(c) () -> Int32).self)
let mockServerBytes = hook("MockLastServerBytes", as: (@convention(c) (UnsafeMutablePointer<UInt8>, Int) -> Int).self)
let mockDrop = hook("MockDropPeripheral", as: (@convention(c) () -> Void).self)

var failures = 0
var checks = 0
func check(_ condition: @autoclosure () -> Bool, _ name: String, line: Int = #line) {
    checks += 1
    if !condition() { failures += 1; print("FAIL line \(line): \(name)") }
}

/// Runs the main run loop until `condition` holds or `seconds` pass.
@discardableResult
func wait(_ seconds: Double = 3, _ condition: () -> Bool) -> Bool {
    let end = Date().addingTimeInterval(seconds)
    while !condition() && Date() < end { RunLoop.main.run(until: Date().addingTimeInterval(0.01)) }
    return condition()
}

func settle(_ seconds: Double = 0.1) { RunLoop.main.run(until: Date().addingTimeInterval(seconds)) }

// MARK: CBUUID

do {
    let short = CBUUID(string: "180D")
    check(short.uuidString == "180D", "short UUID text")
    check(short.data == Data([0x18, 0x0D]), "short UUID data")
    check(CBUUID(string: "180d") == short, "UUID text is case-insensitive")
    check(CBUUID(string: "0000180D-0000-1000-8000-00805F9B34FB") == short, "base-UUID form equals the short form")
    let expanded = CBUUID(string: "0000180D-0000-1000-8000-00805F9B34FB")
    check(expanded.uuidString == "0000180D-0000-1000-8000-00805F9B34FB", "explicit 128-bit UUID keeps its width")
    check(expanded.data.count == 16 && expanded.hash == short.hash, "equivalent forms preserve width and hash equally")
    check(CBUUID(data: expanded.data).data.count == 16, "data initializer preserves width")
    check(CBUUID(nsuuid: expanded.uuid).data.count == 16, "NSUUID initializer preserves width")
    let wide = CBUUID(string: "6E400001-B5A3-F393-E0A9-E50E24DCCA9E")
    check(wide.data.count == 16, "128-bit data length")
    check(wide.uuidString == "6E400001-B5A3-F393-E0A9-E50E24DCCA9E", "128-bit text")
    check(CBUUID(nsuuid: UUID(uuidString: "6E400001-B5A3-F393-E0A9-E50E24DCCA9E")!) == wide, "from NSUUID")
    check(short.uuid.uuidString == "0000180D-0000-1000-8000-00805F9B34FB", "short UUID widened")
    check(CBUUID(string: "0000180D").data.count == 4, "a 32-bit UUID stays 32 bits")
    check(CBUUID(data: Data([0x00, 0x00, 0x2A, 0x37])).uuidString == "00002A37", "32-bit text")
    check(CBUUID(data: Data([0x12, 0x34, 0x56, 0x78])).uuidString == "12345678", "32-bit text")
    check(Set([short, CBUUID(string: "180D")]).count == 1, "UUIDs hash equally")
    check((short.copy() as AnyObject) === short, "UUID copy is itself")
    check(CBUUIDClientCharacteristicConfigurationString == "2902", "descriptor constant")
}

// MARK: Errors

do {
    let error = NSError(domain: CBError.errorDomain, code: CBError.notConnected.rawValue)
    check(CBErrorDomain == "CBErrorDomain", "error domain")
    check((error as? CBError)?.code == .notConnected, "CBError bridging")
    check(CBATTError.insufficientResources.rawValue == 0x11, "ATT error code")
    check(CBError.encryptionTimedOut.rawValue == 15, "error code numbering")
}

// MARK: Central manager

final class CentralDelegate: NSObject, CBCentralManagerDelegate, CBPeripheralDelegate {
    var states: [CBManagerState] = []
    var discovered: [(CBPeripheral, [String: Any], NSNumber)] = []
    var connected: [CBPeripheral] = []
    var failed: [(CBPeripheral, Error?)] = []
    var disconnected: [(CBPeripheral, Error?)] = []
    var servicesError: [Error?] = []
    var characteristicsFor: [(CBService, Error?)] = []
    var updates: [(CBCharacteristic, Error?)] = []
    var writes: [(CBCharacteristic, Error?)] = []
    var notifyStates: [(CBCharacteristic, Error?)] = []
    var descriptorErrors: [Error?] = []
    var l2capErrors: [Error?] = []
    var rssiErrors: [Error?] = []

    func centralManagerDidUpdateState(_ central: CBCentralManager) { states.append(central.state) }
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber) {
        discovered.append((peripheral, advertisementData, RSSI))
    }
    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) { connected.append(peripheral) }
    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) { failed.append((peripheral, error)) }
    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) { disconnected.append((peripheral, error)) }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) { servicesError.append(error) }
    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) { characteristicsFor.append((service, error)) }
    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) { updates.append((characteristic, error)) }
    func peripheral(_ peripheral: CBPeripheral, didWriteValueFor characteristic: CBCharacteristic, error: Error?) { writes.append((characteristic, error)) }
    func peripheral(_ peripheral: CBPeripheral, didUpdateNotificationStateFor characteristic: CBCharacteristic, error: Error?) { notifyStates.append((characteristic, error)) }
    func peripheral(_ peripheral: CBPeripheral, didDiscoverDescriptorsFor characteristic: CBCharacteristic, error: Error?) { descriptorErrors.append(error) }
    func peripheral(_ peripheral: CBPeripheral, didOpen channel: CBL2CAPChannel?, error: Error?) { l2capErrors.append(error) }
    func peripheral(_ peripheral: CBPeripheral, didReadRSSI RSSI: NSNumber, error: Error?) { rssiErrors.append(error) }
}

mockReset()
do {
    let delegate = CentralDelegate()
    let central = CBCentralManager(delegate: delegate, queue: nil)
    check(wait { !delegate.states.isEmpty }, "central reports its state at start")
    check(central.state == .poweredOn, "central state is powered on")
    check(central.authorization == .allowedAlways && CBCentralManager.authorization == .allowedAlways, "authorization allowed")
    check(!central.isScanning, "not scanning at start")
    check(!CBCentralManager.supportsFeatures(.extendedScanAndConnect), "extended scan unsupported")

    central.scanForPeripherals(withServices: [CBUUID(string: "180D")], options: [CBCentralManagerScanOptionAllowDuplicatesKey: true])
    check(central.isScanning, "scanning after scan")
    check(wait { !delegate.discovered.isEmpty }, "a peripheral is discovered")
    if let (peripheral, advert, rssi) = delegate.discovered.first {
        check(peripheral.name == "Mock Sensor", "discovered name")
        check(rssi.intValue == -40, "discovered RSSI")
        check(advert[CBAdvertisementDataLocalNameKey] as? String == "Mock Sensor", "advertised local name")
        check((advert[CBAdvertisementDataServiceUUIDsKey] as? [CBUUID]) == [CBUUID(string: "180D")], "advertised services")
        check(advert[CBAdvertisementDataManufacturerDataKey] as? Data == Data([0x4C, 0x00, 0x01]), "manufacturer data")
        check((advert[CBAdvertisementDataTxPowerLevelKey] as? NSNumber)?.intValue == -4, "tx power")
        check((advert[CBAdvertisementDataServiceDataKey] as? [CBUUID: Data])?[CBUUID(string: "180F")] == Data([0x55, 0x66]), "service data")
        check((advert[CBAdvertisementDataIsConnectable] as? NSNumber)?.boolValue == true, "connectable flag")
        check(peripheral.state == .disconnected, "new peripheral is disconnected")
        check(peripheral.identifier == delegate.discovered.first!.0.identifier, "identifier is stable")

        central.stopScan()
        check(!central.isScanning, "not scanning after stop")
        check(wait { mockIsScanning() == 0 }, "platform told to stop scanning")

        peripheral.delegate = delegate
        check(central.retrievePeripherals(withIdentifiers: [peripheral.identifier]) == [peripheral], "peripheral retrievable by identifier")

        // Requests before a connection fail.
        peripheral.discoverServices(nil)
        check(wait { !delegate.servicesError.isEmpty }, "discovery without a connection reports")
        check((delegate.servicesError.first as? NSError)?.code == CBError.notConnected.rawValue, "not connected error")

        central.connect(peripheral, options: nil)
        check(peripheral.state == .connecting, "connecting")
        check(wait { !delegate.connected.isEmpty }, "connected")
        check(peripheral.state == .connected, "state connected")
        check(peripheral.maximumWriteValueLength(for: .withoutResponse) == 100, "maximum write without response")
        check(peripheral.maximumWriteValueLength(for: .withResponse) == 512, "maximum write with response")
        check(central.retrieveConnectedPeripherals(withServices: [CBUUID(string: "180D")]).isEmpty, "no connected peripherals before services are known")

        peripheral.discoverServices([CBUUID(string: "180D")])
        check(wait { delegate.servicesError.count == 2 }, "services discovered")
        check(delegate.servicesError.last! == nil, "service discovery succeeded")
        guard let service = peripheral.services?.first else { fatalError("no service") }
        check(service.uuid == CBUUID(string: "180D") && service.isPrimary && service.peripheral === peripheral, "service fields")
        check(central.retrieveConnectedPeripherals(withServices: [CBUUID(string: "180D")]) == [peripheral], "connected peripheral retrievable by service")

        peripheral.discoverCharacteristics(nil, for: service)
        check(wait { !delegate.characteristicsFor.isEmpty }, "characteristics discovered")
        let characteristics = service.characteristics ?? []
        check(characteristics.count == 2, "two characteristics")
        guard characteristics.count == 2 else { fatalError("no characteristics") }
        let measurement = characteristics[0], control = characteristics[1]
        check(measurement.uuid == CBUUID(string: "2A37") && measurement.properties == [.read, .notify], "measurement properties")
        check(control.properties == [.read, .write], "control properties")
        check(control.service === service, "characteristic's service")
        check(!measurement.isNotifying && measurement.value == nil, "fresh characteristic")

        peripheral.readValue(for: measurement)
        check(wait { !delegate.updates.isEmpty }, "read finished")
        check(measurement.value == Data([0x06, 0x40]), "read value")

        peripheral.writeValue(Data([9, 8, 7]), for: control, type: .withResponse)
        check(wait { !delegate.writes.isEmpty }, "write finished")
        check(delegate.writes.first!.1 == nil, "write succeeded")
        peripheral.readValue(for: control)
        check(wait { delegate.updates.count == 2 }, "second read finished")
        check(control.value == Data([9, 8, 7]), "written value read back")

        peripheral.writeValue(Data([1]), for: measurement, type: .withResponse)
        check(wait { delegate.writes.count == 2 }, "refused write finished")
        check(delegate.writes.last!.1 != nil, "refused write reports an error")

        peripheral.writeValue(Data([4, 5]), for: control, type: .withoutResponse)
        peripheral.readValue(for: control)
        check(wait { delegate.updates.count == 3 }, "read after write without response")
        check(control.value == Data([4, 5]), "write without response applied")

        peripheral.setNotifyValue(true, for: measurement)
        check(wait { !delegate.notifyStates.isEmpty }, "notification state reported")
        check(measurement.isNotifying && mockIsNotifying() == 1, "notifying")
        check(wait { delegate.updates.count == 4 }, "a notification arrived")
        check(measurement.value == Data([0xAA]), "notified value")

        peripheral.discoverDescriptors(for: measurement)
        check(wait { !delegate.descriptorErrors.isEmpty }, "descriptor discovery answers")
        check((delegate.descriptorErrors.first as? NSError)?.code == CBError.operationNotSupported.rawValue, "descriptors unsupported")
        peripheral.openL2CAPChannel(0x80)
        check(wait { !delegate.l2capErrors.isEmpty }, "L2CAP answers")
        check((delegate.l2capErrors.first as? NSError)?.code == CBError.operationNotSupported.rawValue, "L2CAP unsupported")
        peripheral.readRSSI()
        check(wait { !delegate.rssiErrors.isEmpty }, "RSSI answers")

        central.cancelPeripheralConnection(peripheral)
        check(peripheral.state == .disconnecting, "disconnecting")
        check(wait { !delegate.disconnected.isEmpty }, "disconnected")
        check(delegate.disconnected.first!.1 == nil, "requested disconnect has no error")
        check(peripheral.state == .disconnected, "state disconnected")

        central.connect(peripheral, options: nil)
        check(wait { delegate.connected.count == 2 }, "reconnected")
        mockDrop()
        check(wait { delegate.disconnected.count == 2 }, "link loss reported")
        check((delegate.disconnected.last!.1 as NSError?)?.code == CBError.peripheralDisconnected.rawValue, "link loss error")

        mockSetState(3)
        check(wait { delegate.states.last == .poweredOff }, "state change reaches the delegate")
    }
}

// MARK: Peripheral manager

final class ManagerDelegate: NSObject, CBPeripheralManagerDelegate {
    var states: [CBManagerState] = []
    var added: [Error?] = []
    var advertising: [Error?] = []
    var subscribes: [(CBCentral, CBCharacteristic)] = []
    var unsubscribes: [CBCharacteristic] = []
    var ready = 0
    var respondToReads = true
    var l2cap: [Error?] = []

    func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) { states.append(peripheral.state) }
    func peripheralManager(_ peripheral: CBPeripheralManager, didAdd service: CBService, error: Error?) { added.append(error) }
    func peripheralManagerDidStartAdvertising(_ peripheral: CBPeripheralManager, error: Error?) { advertising.append(error) }
    func peripheralManager(_ peripheral: CBPeripheralManager, central: CBCentral, didSubscribeTo characteristic: CBCharacteristic) { subscribes.append((central, characteristic)) }
    func peripheralManager(_ peripheral: CBPeripheralManager, central: CBCentral, didUnsubscribeFrom characteristic: CBCharacteristic) { unsubscribes.append(characteristic) }
    func peripheralManagerIsReady(toUpdateSubscribers peripheral: CBPeripheralManager) { ready += 1 }
    func peripheralManager(_ peripheral: CBPeripheralManager, didReceiveRead request: CBATTRequest) {
        if respondToReads {
            request.value = Data([0x10, 0x20])
            peripheral.respond(to: request, withResult: .success)
        } else {
            peripheral.respond(to: request, withResult: .readNotPermitted)
        }
    }
    func peripheralManager(_ peripheral: CBPeripheralManager, didReceiveWrite requests: [CBATTRequest]) {
        guard let first = requests.first else { return }
        peripheral.respond(to: first, withResult: first.value == Data([1, 2, 3]) ? .success : .invalidAttributeValueLength)
    }
    func peripheralManager(_ peripheral: CBPeripheralManager, didPublishL2CAPChannel PSM: CBL2CAPPSM, error: Error?) { l2cap.append(error) }
}

mockReset()
do {
    let delegate = ManagerDelegate()
    let manager = CBPeripheralManager(delegate: delegate, queue: nil)
    check(wait { !delegate.states.isEmpty }, "peripheral manager reports its state")
    check(manager.state == .poweredOn && !manager.isAdvertising, "peripheral manager ready")

    let dynamic = CBMutableCharacteristic(type: CBUUID(string: "2A38"), properties: [.read, .write, .notify], value: nil, permissions: [.readable, .writeable])
    let fixed = CBMutableCharacteristic(type: CBUUID(string: "2A00"), properties: .read, value: Data("Tunki".utf8), permissions: .readable)
    let service = CBMutableService(type: CBUUID(string: "180D"), primary: true)
    service.characteristics = [dynamic, fixed]
    check(dynamic.service === service && service.isPrimary, "characteristics join their service")
    check(fixed.value == Data("Tunki".utf8) && dynamic.permissions == [.readable, .writeable], "mutable characteristic fields")

    manager.add(service)
    check(wait { !delegate.added.isEmpty }, "service added")
    check(delegate.added.first! == nil, "service add succeeded")
    check(mockPublishedServiceCount() == 1 && mockPublishedCharacteristicCount() == 2, "platform got the table")

    manager.add(service)
    check(wait { delegate.added.count == 2 }, "duplicate add answers")
    check((delegate.added.last as? NSError)?.code == CBError.invalidParameters.rawValue, "duplicate service refused")

    manager.startAdvertising([CBAdvertisementDataLocalNameKey: "Tunki", CBAdvertisementDataServiceUUIDsKey: [CBUUID(string: "180D")]])
    check(wait { !delegate.advertising.isEmpty }, "advertising started")
    check(manager.isAdvertising && mockIsAdvertising() == 1, "advertising")
    check(String(cString: mockAdvertisedName()) == "Tunki" && String(cString: mockAdvertisedServices()) == "180D", "advertised name and services")
    manager.startAdvertising(nil)
    check(wait { delegate.advertising.count == 2 }, "second advertise answers")
    check((delegate.advertising.last as? NSError)?.code == CBError.alreadyAdvertising.rawValue, "already advertising")

    mockSubscribe("11:22:33:44:55:66", "2A38", 1)
    check(wait { !delegate.subscribes.isEmpty }, "subscription reported")
    let remote = delegate.subscribes.first!.0
    check(dynamic.subscribedCentrals == [remote], "subscribed centrals tracked")
    check(remote.maximumUpdateValueLength == 20, "central update length")

    check(manager.updateValue(Data([0xDE, 0xAD]), for: dynamic, onSubscribedCentrals: nil), "update accepted")
    check(wait { mockNotifyCount() == 1 }, "notification reached the platform")
    var buffer = [UInt8](repeating: 0, count: 8)
    let count = mockLastNotify(&buffer, 8)
    check(Array(buffer[0..<count]) == [0xDE, 0xAD], "notification bytes")

    mockSetNotifyFull(1)
    _ = manager.updateValue(Data([1]), for: dynamic, onSubscribedCentrals: nil)
    check(wait { !manager.updateValue(Data([2]), for: dynamic, onSubscribedCentrals: nil) }, "a full queue refuses updates")
    mockSetNotifyFull(0)
    check(wait { delegate.ready == 1 }, "delegate told when room returns")
    check(wait { mockNotifyCount() >= 2 }, "unsent update goes out after room returns")

    mockRead("11:22:33:44:55:66", "2A00")
    check(wait { mockServerResult() >= 0 }, "fixed read answered")
    var out = [UInt8](repeating: 0, count: 16)
    var length = mockServerBytes(&out, 16)
    check(Array(out[0..<length]) == Array("Tunki".utf8), "fixed value served without the delegate")

    mockRead("11:22:33:44:55:66", "2A38")
    check(wait { mockServerResult() >= 0 }, "dynamic read answered")
    length = mockServerBytes(&out, 16)
    check(Array(out[0..<length]) == [0x10, 0x20], "dynamic read value from the delegate")

    delegate.respondToReads = false
    mockRead("11:22:33:44:55:66", "2A38")
    check(wait { mockServerResult() != -100 }, "refused read answered")
    check(mockServerResult() < 0, "refused read is negative")

    mockWrite("11:22:33:44:55:66", "2A38", [1, 2, 3], 3)
    check(wait { mockServerResult() != -100 }, "write answered")
    check(mockServerResult() == 1, "accepted write")
    mockWrite("11:22:33:44:55:66", "2A38", [9], 1)
    check(wait { mockServerResult() != -100 }, "bad write answered")
    check(mockServerResult() == 0, "refused write")

    mockSubscribe("11:22:33:44:55:66", "2A38", 0)
    check(wait { !delegate.unsubscribes.isEmpty }, "unsubscription reported")
    check(dynamic.subscribedCentrals?.isEmpty == true, "subscription cleared")

    manager.publishL2CAPChannel(withEncryption: false)
    check(wait { !delegate.l2cap.isEmpty }, "L2CAP publish answers")
    check((delegate.l2cap.first as? NSError)?.code == CBError.operationNotSupported.rawValue, "L2CAP publish unsupported")

    manager.stopAdvertising()
    check(!manager.isAdvertising, "advertising stopped")
    manager.removeAllServices()
    check(wait { mockPublishedServiceCount() == 0 }, "services withdrawn")
}

print("\(checks - failures)/\(checks) checks passed")
exit(failures == 0 ? 0 : 1)
