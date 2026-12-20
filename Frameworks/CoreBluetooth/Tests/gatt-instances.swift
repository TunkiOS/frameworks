import CoreBluetooth
import Foundation

let path = CommandLine.arguments[1]
setenv("TKP_PLATFORM_LIBRARY", path, 1)
let library = dlopen(path, RTLD_NOW | RTLD_LOCAL)!
func hook<T>(_ name: String, _: T.Type) -> T { unsafeBitCast(dlsym(library, name)!, to: T.self) }
hook("MockEnableGattInstances", (@convention(c) () -> Void).self)()

func wait(_ description: String, _ condition: () -> Bool) {
    let end = Date().addingTimeInterval(3)
    while !condition() && Date() < end { RunLoop.main.run(until: Date().addingTimeInterval(0.01)) }
    precondition(condition(), description)
}

final class Client: NSObject, CBCentralManagerDelegate, CBPeripheralDelegate {
    var peripheral: CBPeripheral?
    var connected = false
    var ready = false
    var discovered = false
    var included = false
    var characteristics = false
    var descriptors = false
    var values = 0
    var writes = 0
    var subscribed = false
    var rssi: Int?

    func centralManagerDidUpdateState(_ central: CBCentralManager) { ready = central.state == .poweredOn }
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber) {
        self.peripheral = peripheral
        peripheral.delegate = self
        central.stopScan()
        central.connect(peripheral)
    }
    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) { connected = true }
    func peripheral(_ peripheral: CBPeripheral, didReadRSSI RSSI: NSNumber, error: Error?) { precondition(error == nil); rssi = RSSI.intValue }
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) { precondition(error == nil); discovered = true }
    func peripheral(_ peripheral: CBPeripheral, didDiscoverIncludedServicesFor service: CBService, error: Error?) { precondition(error == nil); included = true }
    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) { precondition(error == nil); characteristics = true }
    func peripheral(_ peripheral: CBPeripheral, didDiscoverDescriptorsFor characteristic: CBCharacteristic, error: Error?) { precondition(error == nil); descriptors = true }
    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) { precondition(error == nil); values += 1 }
    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor descriptor: CBDescriptor, error: Error?) { precondition(error == nil); values += 1 }
    func peripheral(_ peripheral: CBPeripheral, didWriteValueFor descriptor: CBDescriptor, error: Error?) { precondition(error == nil); writes += 1 }
    func peripheral(_ peripheral: CBPeripheral, didUpdateNotificationStateFor characteristic: CBCharacteristic, error: Error?) { precondition(error == nil); subscribed = characteristic.isNotifying }
}

let client = Client()
let manager = CBCentralManager(delegate: client, queue: nil)
wait("radio ready") { client.ready }
manager.scanForPeripherals(withServices: nil)
wait("connection") { client.connected }
let peripheral = client.peripheral!
peripheral.readRSSI()
wait("connected signal strength") { client.rssi == -43 }
peripheral.discoverServices(nil)
wait("services") { client.discovered }
let services = peripheral.services!
precondition(services.count == 2 && services[0].uuid == services[1].uuid && services[0] !== services[1])
peripheral.discoverIncludedServices(nil, for: services[1])
wait("included service") { client.included }
precondition(services[1].includedServices?.first?.isPrimary == false)
peripheral.discoverCharacteristics(nil, for: services[1])
wait("characteristics") { client.characteristics }
let characteristics = services[1].characteristics!
precondition(characteristics.count == 2 && characteristics[0].uuid == characteristics[1].uuid && characteristics[0] !== characteristics[1])
peripheral.readValue(for: characteristics[1])
wait("instance value") { client.values == 1 }
precondition(characteristics[1].value == Data([11]) && characteristics[0].value == nil)
peripheral.discoverDescriptors(for: characteristics[1])
wait("descriptors") { client.descriptors }
let descriptor = characteristics[1].descriptors!.first!
peripheral.readValue(for: descriptor)
wait("descriptor value") { client.values == 2 }
precondition(descriptor.value as? Data == Data([20]))
peripheral.writeValue(Data([9]), for: descriptor)
wait("descriptor write") { client.writes == 1 }
precondition(hook("MockLastInstance", (@convention(c) () -> UInt64).self)() == 20)
peripheral.setNotifyValue(true, for: characteristics[1])
wait("notification completion") { client.subscribed }
precondition(!characteristics[0].isNotifying)

final class Server: NSObject, CBPeripheralManagerDelegate {
    var ready = false
    var additions = 0
    var read: CBATTRequest?
    var subscribed: CBCentral?
    var readyToUpdate = 0
    func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) { ready = peripheral.state == .poweredOn }
    func peripheralManager(_ peripheral: CBPeripheralManager, didAdd service: CBService, error: Error?) { precondition(error == nil); additions += 1 }
    func peripheralManager(_ peripheral: CBPeripheralManager, didReceiveRead request: CBATTRequest) { read = request }
    func peripheralManager(_ peripheral: CBPeripheralManager, central: CBCentral, didSubscribeTo characteristic: CBCharacteristic) { subscribed = central }
    func peripheralManagerIsReady(toUpdateSubscribers peripheral: CBPeripheralManager) { readyToUpdate += 1 }
}
let server = Server()
let serverManager = CBPeripheralManager(delegate: server, queue: nil)
wait("server ready") { server.ready }
let service = CBMutableService(type: CBUUID(string: "180D"), primary: true)
let local = CBMutableCharacteristic(type: CBUUID(string: "2A37"), properties: [.read, .notify], value: nil, permissions: [.readable])
local.descriptors = [CBMutableDescriptor(type: CBUUID(string: "2901"), value: "description")]
service.characteristics = [local]
serverManager.add(service)
wait("local publication") { server.additions == 1 }
hook("MockInstanceRead", (@convention(c) () -> Void).self)()
wait("deferred read") { server.read != nil }
// A delegate can retain the request and answer on a later turn of its queue.
server.read!.value = Data([42])
serverManager.respond(to: server.read!, withResult: .success)
let result = hook("MockLastServerResult", (@convention(c) () -> Int32).self)
wait("server response") { result() == 0 }
hook("MockInstanceSubscribe", (@convention(c) () -> Void).self)()
wait("subscription") { server.subscribed != nil }
hook("MockInstanceMTU", (@convention(c) (UInt16) -> Void).self)(100)
wait("negotiated central update length") { server.subscribed?.maximumUpdateValueLength == 97 }
precondition(peripheral.maximumWriteValueLength(for: .withoutResponse) == 97)
precondition(serverManager.updateValue(Data([1]), for: local, onSubscribedCentrals: [server.subscribed!]))
let count = hook("MockNotifyCount", (@convention(c) () -> Int32).self)
wait("targeted notification") { count() == 1 }
let setFull = hook("MockSetNotifyFull", (@convention(c) (Int32) -> Void).self)
setFull(1)
precondition(!serverManager.updateValue(Data([2]), for: local, onSubscribedCentrals: [server.subscribed!]))
precondition(!serverManager.updateValue(Data([3]), for: local, onSubscribedCentrals: nil))
precondition(count() == 1)
setFull(0)
wait("notification capacity") { server.readyToUpdate == 1 }
precondition(serverManager.updateValue(Data([2]), for: local, onSubscribedCentrals: nil))
wait("notification after readiness") { count() == 2 }
precondition(server.readyToUpdate == 1)
serverManager.remove(service)
let published = hook("MockPublishedServiceCount", (@convention(c) () -> Int32).self)
wait("service removal") { published() == 0 }
print("CoreBluetooth GATT instance tests passed")
