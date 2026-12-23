import Foundation
import IOBluetoothPrivate

// The functions of Bridge.h: the private module's models, in Foundation's types.

/// The controller. The platform layer has only Bluetooth Low Energy, so there is none yet: a part of it for classic
/// Bluetooth would be used here.
private let radio: any ClassicRadio = NoRadio()

/// Holds a model for the Objective-C classes.
private final class Box<Model>: NSObject {
    var model: Model
    init(_ model: Model) { self.model = model }
}

private func model<Model>(_ box: AnyObject, _ type: Model.Type) -> Model { (box as! Box<Model>).model }
private func retained(_ object: AnyObject) -> Unmanaged<AnyObject> { .passRetained(object) }

// MARK: Addresses

@_cdecl("BTAddress")
func address(_ text: NSString) -> NSString? { DeviceAddress(text as String)?.text() as NSString? }

@_cdecl("BTAddressText")
func addressText(_ bytes: UnsafePointer<UInt8>, _ separator: NSString) -> NSString? {
    DeviceAddress(bytes: Array(UnsafeBufferPointer(start: bytes, count: 6)))?.text(separator: separator as String) as NSString?
}

@_cdecl("BTAddressBytes")
func addressBytes(_ text: NSString, _ bytes: UnsafeMutablePointer<UInt8>) -> Bool {
    guard let address = DeviceAddress(text as String) else { return false }
    for (index, byte) in address.bytes.enumerated() { bytes[index] = byte }
    return true
}

// MARK: The controller and its devices

@_cdecl("BTController")
func controller() -> NSDictionary? {
    radio.controller().map {
        ["address": $0.address.text(), "name": $0.name, "class": $0.classOfDevice.rawValue, "powered": $0.isPowered] as NSDictionary
    }
}

@_cdecl("BTSetPowered")
func setPowered(_ isPowered: Bool) -> Int32 {
    (radio.controller() == nil ? Result.noDevice : radio.setPowered(isPowered) ? .success : .error).rawValue
}

@_cdecl("BTDevice")
func device(_ address: NSString) -> NSDictionary? {
    guard let device = DeviceAddress(address as String).flatMap(radio.device) else { return nil }
    var values: [String: Any] = ["class": device.classOfDevice.rawValue, "paired": device.isPaired, "connected": device.isConnected,
                                 "favorite": device.isFavorite, "services": device.services.map { Data($0.bytes) }]
    values["name"] = device.name
    values["signal"] = device.signalStrength
    return values as NSDictionary
}

@_cdecl("BTDevices")
func devices(_ favorites: Bool) -> NSArray {
    radio.devices().filter { favorites ? $0.isFavorite : $0.isPaired }.map { $0.address.text() } as NSArray
}

@_cdecl("BTSetConnected")
func setConnected(_ isConnected: Bool, _ address: NSString) -> Int32 {
    (DeviceAddress(address as String).map { radio.setConnected(isConnected, $0) } ?? .badArgument).rawValue
}

// MARK: Inquiries

@_cdecl("BTInquiryCreate")
func inquiryCreate(_ tell: @escaping @convention(block) (NSString) -> Void) -> Unmanaged<AnyObject> {
    retained(Box(Inquiry(radio: radio) { event in
        switch event {
        case .started: tell("started")
        case .found(let address): tell(address.text() as NSString)
        case .completed(let isAborted): tell(isAborted ? "aborted" : "completed")
        }
    }))
}

@_cdecl("BTInquiryStart")
func inquiryStart(_ box: AnyObject, _ length: UInt8) -> Int32 {
    let inquiry = model(box, Inquiry.self)
    guard !inquiry.isRunning else { return Result.success.rawValue }
    inquiry.length = Int(length)
    let result = inquiry.start()
    if result == .success {
        RunLoop.main.perform { inquiry.begin() }
        let timer = Timer(timeInterval: 1, repeats: true) { timer in
            inquiry.poll()
            if !inquiry.isRunning { timer.invalidate() }
        }
        RunLoop.main.add(timer, forMode: .common)
    }
    return result.rawValue
}

@_cdecl("BTInquiryStop")
func inquiryStop(_ box: AnyObject) { model(box, Inquiry.self).stop() }

@_cdecl("BTInquiryFound")
func inquiryFound(_ box: AnyObject) -> NSArray { model(box, Inquiry.self).found.map { $0.text() } as NSArray }

@_cdecl("BTInquiryClear")
func inquiryClear(_ box: AnyObject) { model(box, Inquiry.self).clear() }

@_cdecl("BTInquirySetCriteria")
func inquirySetCriteria(_ box: AnyObject, _ services: UInt32, _ major: UInt32, _ minor: UInt32) {
    let inquiry = model(box, Inquiry.self)
    (inquiry.services, inquiry.major, inquiry.minor) = (services, major, minor)
}

// MARK: Identifiers

private func uuid(_ data: NSData) -> ServiceUUID? { ServiceUUID(bytes: Array(data as Data)) }

@_cdecl("BTWidenedUUID")
func widenedUUID(_ data: NSData, _ length: Int) -> NSData? { uuid(data)?.widened(to: length).map { Data($0.bytes) as NSData } }

@_cdecl("BTSameUUID")
func sameUUID(_ one: NSData, _ other: NSData) -> Bool { uuid(one).map { $0 == uuid(other) } ?? false }

// MARK: Elements

@_cdecl("BTElementCreate")
func elementCreate(_ kind: UInt8, _ sizeDescriptor: UInt8, _ value: AnyObject?) -> Unmanaged<AnyObject> {
    let kind = DataElement.Kind(rawValue: kind) ?? .none
    let content: DataElement.Value = switch value {
    case let number as NSNumber where kind == .flag: .flag(number.boolValue)
    case let number as NSNumber where kind == .signed || number.compare(0) == .orderedAscending: .signed(number.int64Value)
    case let number as NSNumber: .unsigned(number.uint64Value)
    case let text as NSString: .text(text as String)
    case let data as NSData: uuid(data).map(DataElement.Value.uuid) ?? .nothing
    case let list as NSArray: .list(list.map { model($0 as AnyObject, DataElement.self) })
    default: .nothing
    }
    return retained(Box(DataElement(kind: kind, sizeDescriptor: sizeDescriptor, value: content)))
}

@_cdecl("BTElementDescription")
func elementDescription(_ box: AnyObject) -> NSString { model(box, DataElement.self).description as NSString }

@_cdecl("BTElementContains")
func elementContains(_ box: AnyObject, _ other: AnyObject) -> Bool { model(box, DataElement.self).contains(model(other, DataElement.self)) }

@_cdecl("BTElementIsEqual")
func elementIsEqual(_ box: AnyObject, _ other: AnyObject) -> Bool { model(box, DataElement.self) == model(other, DataElement.self) }

@_cdecl("BTSizeDescriptor")
func sizeDescriptor(_ kind: UInt8, _ size: Int) -> Int {
    DataElement.Kind(rawValue: kind).flatMap { DataElement.sizeDescriptor(kind: $0, size: size) }.map(Int.init) ?? -1
}

@_cdecl("BTEncodedLength")
func encodedLength(_ size: Int, _ sizeDescriptor: UInt8) -> Int { DataElement.encodedLength(size: size, sizeDescriptor: sizeDescriptor) }

// MARK: Records

@_cdecl("BTRecordCreate")
func recordCreate(_ elements: NSDictionary) -> Unmanaged<AnyObject> {
    var attributes: [UInt16: DataElement] = [:]
    for (key, element) in elements {
        if let key = key as? NSNumber { attributes[key.uint16Value] = model(element as AnyObject, DataElement.self) }
    }
    return retained(Box(ServiceRecord(attributes: attributes)))
}

@_cdecl("BTRecordName")
func recordName(_ box: AnyObject) -> NSString? { model(box, ServiceRecord.self).name as NSString? }

@_cdecl("BTRecordHandle")
func recordHandle(_ box: AnyObject, _ handle: UnsafeMutablePointer<UInt64>) -> Bool {
    guard let found = model(box, ServiceRecord.self).handle else { return false }
    handle.pointee = found
    return true
}

@_cdecl("BTRecordParameter")
func recordParameter(_ box: AnyObject, _ protocol: UInt16, _ parameter: UnsafeMutablePointer<UInt64>) -> Bool {
    guard let found = model(box, ServiceRecord.self).parameter(ofProtocol: `protocol`) else { return false }
    parameter.pointee = found
    return true
}

@_cdecl("BTRecordHandsFreeFeatures")
func recordHandsFreeFeatures(_ box: AnyObject) -> UInt64 { model(box, ServiceRecord.self).handsFreeFeatures }

@_cdecl("BTRecordContainsAll")
func recordContainsAll(_ box: AnyObject, _ uuids: NSArray) -> Bool {
    let wanted = uuids.compactMap { ($0 as? NSData).flatMap(uuid) }
    return wanted.count == uuids.count && model(box, ServiceRecord.self).containsAll(wanted)
}

// MARK: Files

@_cdecl("BTIsPersonalInformation")
func isPersonalInformation(_ name: NSString) -> Bool { Files.isPersonalInformation(name as String) }

@_cdecl("BTUniqueName")
func uniqueName(_ name: NSString, _ folder: NSString) -> NSString {
    Files.unique(name as String) { FileManager.default.fileExists(atPath: folder.appendingPathComponent($0)) } as NSString
}
