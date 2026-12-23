import Foundation
import IOBluetooth

// No test asks the system's Bluetooth for anything: without a part of the platform for classic Bluetooth, the
// framework is as on a computer with no controller. The values of elements and records are those of macOS 27.

func number(_ value: UInt32) -> IOReturn { IOReturn(bitPattern: value) }
let noDevice = number(0xE000_02C0), badArgument = number(0xE000_02C2), unsupported = number(0xE000_02C7), notFound = number(0xE000_02F0)

func settle(_ seconds: Double = 0.1) { RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds)) }

// Addresses.
var address = BluetoothDeviceAddress(data: (0, 0x1B, 0xAB, 3, 4, 255)), read = BluetoothDeviceAddress()
precondition(IOBluetoothNSStringFromDeviceAddress(&address) == "00-1b-ab-03-04-ff")
precondition(IOBluetoothNSStringFromDeviceAddressColon(&address) == "00:1b:ab:03:04:ff")
precondition(IOBluetoothNSStringToDeviceAddress("00:1B:AB:03:04:FF", &read) == 0 && read.data.5 == 255 && read.data.1 == 0x1B)
precondition(IOBluetoothNSStringToDeviceAddress("0-1-2-3-4-5", &read) == badArgument && IOBluetoothNSStringToDeviceAddress(nil, &read) == badArgument)

// Identifiers.
func uuid(_ value: UInt16) -> IOBluetoothSDPUUID { IOBluetoothSDPUUID(uuid16: value) }
let short = uuid(0x1101), middle = IOBluetoothSDPUUID(uuid32: 0x1101)!, long = short.getWithLength(16)!
precondition(short as Data == Data([0x11, 1]) && middle as Data == Data([0, 0, 0x11, 1]) && long.length == 16 && long.getWithLength(2) == nil)
precondition(short.isEqual(to: middle) && middle.isEqual(to: long) && short.isEqual(middle) && short.isEqual(Data([0x11, 1])) && short.hash == long.hash)
precondition(!short.isEqual(to: uuid(0x1102)) && !short.isEqual(to: nil))
let ofThree: IOBluetoothSDPUUID? = IOBluetoothSDPUUID(bytes: [1, 2, 3], length: 3), ofFour: IOBluetoothSDPUUID? = IOBluetoothSDPUUID(data: Data(count: 4))
precondition(ofThree == nil && ofFour?.length == 4)

// Elements.
func element(_ value: Any) -> IOBluetoothSDPDataElement! { IOBluetoothSDPDataElement(elementValue: value as? NSObject) }
let five = element(NSNumber(value: 5))!
precondition(five.getTypeDescriptor() == 1 && five.getSizeDescriptor() == 2 && five.getSize() == 4 && five.getNumberValue() == 5 && five.getStringValue() == nil)
let flag = element(NSNumber(value: true))!, text = element("hi")!, service = element(short)!, wide = element(String(repeating: "a", count: 300))!
precondition(flag.getTypeDescriptor() == 5 && flag.getSize() == 1 && text.getSize() == 2 && text.getSizeDescriptor() == 5 && wide.getSizeDescriptor() == 6)
precondition(service.getTypeDescriptor() == 3 && service.getSizeDescriptor() == 1 && service.getUUIDValue() == short && service.getDataValue() == Data([0x11, 1]))
precondition(element(Data([1, 2, 3])) == nil && element(Date()) == nil && element(["a": 7]) == nil)
let sized = element(["DataElementType": 1, "DataElementSize": 2, "DataElementValue": 7] as [String: Any])!
precondition(sized.getSizeDescriptor() == 1 && sized.description == "uint16(7)")
let list = element([1, uuid(3), [2], "s", true] as [Any])!
precondition(list.description == "{ uint32(1), uuid16(00 03), { uint32(2) }, string(s), bool8(TRUE) }")
precondition(element([1, "a"] as [Any])!.getSize() == 8 && list.getArrayValue()!.count == 5)
precondition(list.contains(element(2)) && list.contains(list) && !list.contains(five) && list.containsValue(uuid(3).getWithLength(4)) && five == element(5))
let signed = IOBluetoothSDPDataElement(type: 2, sizeDescriptor: 2, size: 4, value: NSNumber(value: -5))!
precondition(signed.description == "int32(-5)")

// Attributes and records.
let attribute = IOBluetoothSDPServiceAttribute(id: 0x100, attributeElementValue: "svc" as NSString)!
precondition(attribute.getID() == 0x100 && attribute.getDataElement().getStringValue() == "svc" && attribute.getIDDataElement().description == "uint16(256)")
func record(_ values: [Int: Any]) -> IOBluetoothSDPServiceRecord {
    IOBluetoothSDPServiceRecord(serviceDictionary: values.mapValues { element($0)! }, device: nil)
}
let serial = record([0: 0x10005, 1: [short], 4: [[uuid(0x100)], [uuid(3), 7]] as [[Any]], 0x100: "Serial"])
var channel: BluetoothRFCOMMChannelID = 99, port: BluetoothL2CAPPSM = 99, handle: BluetoothSDPServiceRecordHandle = 99
precondition(serial.getServiceName() == "Serial" && serial.getRFCOMMChannelID(&channel) == 0 && channel == 7)
precondition(serial.getL2CAPPSM(&port) == notFound && port == 99 && serial.getRFCOMMChannelID(nil) == badArgument)
precondition(serial.getHandle(&handle) == 0 && handle == 0x10005)
precondition(record([4: [[uuid(0x100), 25]] as [[Any]]]).getL2CAPPSM(&port) == 0 && port == 25)
precondition(serial.matchesUUID16(0x1101) && serial.matchesUUID16(3) && !serial.matchesUUID16(0x1102))
precondition(serial.matchesUUIDArray([short, uuid(3)]) && !serial.matchesUUIDArray([short, uuid(9)]) && !serial.matchesUUIDArray([]))
precondition(serial.matchesSearch([[uuid(9)], [uuid(3)]]) && !serial.matchesSearch([[uuid(3), uuid(9)]]) && !serial.matchesSearch([]))
precondition(serial.hasService(from: [uuid(9), short]) && !serial.hasService(from: []))
precondition(serial.sortedAttributes.map { ($0 as! IOBluetoothSDPServiceAttribute).getID() } == [0, 1, 4, 0x100])
precondition(serial.getAttributeDataElement(77) == nil && serial.handsFreeSupportedFeatures() == 0 && serial.device == nil)

// Archives.
let classes: [String: AnyClass] = ["IOBluetoothSDPUUID": IOBluetoothSDPUUID.self, "IOBluetoothSDPDataElement": IOBluetoothSDPDataElement.self,
                                   "IOBluetoothSDPServiceAttribute": IOBluetoothSDPServiceAttribute.self,
                                   "IOBluetoothSDPServiceRecord": IOBluetoothSDPServiceRecord.self, "IOBluetoothDevice": IOBluetoothDevice.self]
func copied<T: NSObject & NSSecureCoding>(_ object: T) -> T {
    let data = try! NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
    let reader = try! NSKeyedUnarchiver(forReadingFrom: data)
    for (name, type): (String, AnyClass) in classes { reader.setClass(type, forClassName: name) }
    return reader.decodeObject(of: Array(classes.values) + [NSArray.self], forKey: NSKeyedArchiveRootObjectKey) as! T
}
precondition(copied(short) == short && copied(list) == list && copied(list).getSize() == list.getSize())
precondition(copied(attribute).getID() == 0x100 && copied(attribute).getDataElement() == attribute.getDataElement())
precondition(copied(serial).description.contains("ServiceName: Serial"))

// Devices, without a controller.
precondition(IOBluetoothHostController.default() == nil && IOBluetoothDevice.pairedDevices().isEmpty && IOBluetoothDevice.favoriteDevices().isEmpty)
let device = IOBluetoothDevice(addressString: "00:1B:AB:03:04:FF")!
precondition(device.addressString == "00-1b-ab-03-04-ff" && device.getAddress().pointee.data.5 == 255 && device.nameOrAddress == "00-1b-ab-03-04-ff")
precondition(device === IOBluetoothDevice(address: &address) && device === copied(device) && IOBluetoothDevice(addressString: "x") == nil)
precondition(device.name == nil && !device.isPaired() && !device.isConnected() && device.rssi() == 127 && device.classOfDevice == 0 && device.services == nil)
precondition(device.openConnection() == noDevice && device.closeConnection() == noDevice && !device.isHandsFreeDevice)
var opened: IOBluetoothRFCOMMChannel?
precondition(device.openRFCOMMChannelSync(&opened, withChannelID: 1, delegate: nil) == unsupported && opened == nil)

final class Target: NSObject {
    var log: [String] = []
    @objc func connectionComplete(_ device: IOBluetoothDevice, status: IOReturn) { log.append("connection \(status == noDevice)") }
    @objc func remoteNameRequestComplete(_ device: IOBluetoothDevice, status: IOReturn) { log.append("name \(status == noDevice)") }
    @objc func sdpQueryComplete(_ device: IOBluetoothDevice, status: IOReturn) { log.append("services \(status == noDevice)") }
}
let target = Target()
precondition(device.performSDPQuery(target) == 0 && device.remoteNameRequest(target) == 0 && target.log.isEmpty)
settle()
precondition(target.log == ["services true", "name true"])
precondition(device.openConnection(target) == 0)
settle()
precondition(target.log.last == "connection true")

let inquiry = IOBluetoothDeviceInquiry(delegate: target)!
precondition(inquiry.inquiryLength == 10 && inquiry.updateNewDeviceNames && inquiry.delegate as AnyObject === target)
precondition(inquiry.start() == noDevice && inquiry.stop() == 0 && inquiry.foundDevices().isEmpty)
let pair = IOBluetoothDevicePair(device: device)!
precondition(pair.device() === device && pair.start() == unsupported)

// Files.
precondition(IOBluetoothIsFileAppleDesignatedPIMData("a.vcf") && !IOBluetoothIsFileAppleDesignatedPIMData("a.txt"))
let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
try Data().write(to: folder.appendingPathComponent("a.txt"))
precondition(IOBluetoothGetUniqueFileNameAndPath("a.txt", folder.path) == folder.path + "/a#1.txt")
precondition(IOBluetoothGetUniqueFileNameAndPath("b.txt", folder.path) == folder.path + "/b.txt" && IOBluetoothGetUniqueFileNameAndPath(nil, folder.path) == nil)
try FileManager.default.removeItem(at: folder)
print("IOBluetooth tests passed")
