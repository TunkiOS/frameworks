import Foundation
import IOBluetoothPrivate

// The functions of Bridge.h: the private module's models, in Foundation's types.

/// The controller: the platform layer's, if there is one that has classic Bluetooth.
private let radio: any ClassicRadio = PlatformRadio { event in
    desk.receive(event, radio: radio)
    onMain { receive(event) }
} ?? NoRadio()
private let desk = PairingDesk()
private let listeners = Listeners(radio: radio)
private let publisher = Publisher(radio: radio, listeners: listeners)

/// Does something on the main run loop, in the order this is called, also while that runs inside something else.
private func onMain(_ body: @escaping @Sendable () -> Void) {
    CFRunLoopPerformBlock(CFRunLoopGetMain(), CFRunLoopMode.commonModes.rawValue, body)
    CFRunLoopWakeUp(CFRunLoopGetMain())
}

@_cdecl("BTOnMain")
func onMainRunLoop(_ body: @escaping @convention(block) () -> Void) {
    let body = Carried(body)
    onMain { body.value() }
}

/// A closure or an object of Objective-C, on its way to the main run loop.
private struct Carried<Value>: @unchecked Sendable {
    let value: Value
    init(_ value: Value) { self.value = value }
}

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
        var values: [String: Any] = ["name": $0.name, "class": $0.classOfDevice.rawValue, "powered": $0.isPowered]
        values["address"] = $0.address?.text()
        return values as NSDictionary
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

// MARK: What happens unasked

/// Gives an event to `receive:object:` in Notifications.m.
private func receive(_ event: RadioEvent) {
    func tell(_ event: NSString, _ object: AnyObject?) {
        _ = (IOBluetoothUserNotification.self as AnyObject).perform(Selector(("receive:object:")), with: event, with: object)
    }
    switch event {
    case .power(let isOn): tell(isOn ? "on" : "off", nil)
    case .connected(let address): tell("connected", address.text() as NSString)
    case .disconnected(let address): tell("disconnected", address.text() as NSString)
    case .channelOpened(let link): tell("channel", Box(link))
    case .pairingRequested, .pairingEnded: break
    }
}

@_cdecl("BTListen")
func listen(_ isRFCOMM: Bool, _ number: UInt16) -> Bool { listeners.add(isRFCOMM ? .rfcomm : .l2cap, number).0 == .success }

@_cdecl("BTStopListening")
func stopListening(_ isRFCOMM: Bool, _ number: UInt16) { listeners.remove(isRFCOMM ? .rfcomm : .l2cap, number) }

// MARK: Channels

typealias ChannelTell = @convention(block) (NSString, NSData?, Int32) -> Void

private func teller(_ tell: @escaping ChannelTell) -> @Sendable (Channel.Event) -> Void {
    let tell = Carried(tell)
    return { event in
        onMain {
            switch event {
            case .opened(let result): tell.value("opened", nil, result.rawValue)
            case .data(let bytes): tell.value("data", Data(bytes) as NSData, 0)
            case .closed: tell.value("closed", nil, 0)
            }
        }
    }
}

@_cdecl("BTChannelCreate")
func channelCreate(_ address: NSString, _ isRFCOMM: Bool, _ number: UInt16, _ tell: @escaping ChannelTell) -> Unmanaged<AnyObject>? {
    guard let address = DeviceAddress(address as String) else { return nil }
    return retained(Box(Channel(radio: radio, address: address, proto: isRFCOMM ? .rfcomm : .l2cap, number: number, tell: teller(tell))))
}

@_cdecl("BTChannelCreateIncoming")
func channelCreateIncoming(_ link: AnyObject, _ tell: @escaping ChannelTell) -> Unmanaged<AnyObject> {
    retained(Box(Channel(link: model(link, ChannelLink.self), tell: teller(tell))))
}

@_cdecl("BTLinkDescription")
func linkDescription(_ link: AnyObject) -> NSDictionary {
    let link = model(link, ChannelLink.self)
    return ["address": link.address.text(), "rfcomm": link.proto == .rfcomm, "number": link.number]
}

@_cdecl("BTChannelOpen")
func channelOpen(_ box: AnyObject, _ waits: Bool) -> Int32 {
    let channel = model(box, Channel.self)
    guard radio.controller() != nil else { return (radio is NoRadio ? Result.unsupported : .noDevice).rawValue }
    if waits { return waiting { channel.open($0) }.rawValue }
    channel.open { _ in }
    return Result.success.rawValue
}

@_cdecl("BTChannelAccept")
func channelAccept(_ box: AnyObject) { model(box, Channel.self).accept() }

/// Sends, and waits for it if there is no block to call.
@_cdecl("BTChannelWrite")
func channelWrite(_ box: AnyObject, _ bytes: UnsafeRawPointer?, _ count: Int, _ done: (@convention(block) (Int32) -> Void)?) -> Int32 {
    let channel = model(box, Channel.self)
    guard bytes != nil || count == 0 else { return Result.badArgument.rawValue }
    let bytes = Array(UnsafeRawBufferPointer(start: bytes, count: count))
    if let done {
        let done = Carried(done)
        return channel.write(bytes) { result in onMain { done.value(result.rawValue) } }.rawValue
    }
    let result: Result = waiting { done in
        let began = channel.write(bytes, done)
        if began != .success { done(began) }
    }
    return result.rawValue
}

@_cdecl("BTChannelTake")
func channelTake(_ box: AnyObject, _ count: Int) { model(box, Channel.self).take(count) }

@_cdecl("BTChannelClose")
func channelClose(_ box: AnyObject) -> Int32 { model(box, Channel.self).close().rawValue }

@_cdecl("BTChannelIsOpen")
func channelIsOpen(_ box: AnyObject) -> Bool { model(box, Channel.self).isOpen }

@_cdecl("BTChannelMTU")
func channelMTU(_ box: AnyObject, _ isIncoming: Bool) -> UInt16 { isIncoming ? model(box, Channel.self).incomingMTU : model(box, Channel.self).outgoingMTU }

// MARK: Pairing

@_cdecl("BTPairingCreate")
func pairingCreate(_ address: NSString, _ tell: @escaping @convention(block) (NSString, UInt32, Int32) -> Void) -> Unmanaged<AnyObject>? {
    guard let address = DeviceAddress(address as String) else { return nil }
    let tell = Carried(tell)
    return retained(Box(Pairing(radio: radio, address: address) { event in
        onMain {
            switch event {
            case .started: tell.value("started", 0, 0)
            case .connecting: tell.value("connecting", 0, 0)
            case .connected: tell.value("connected", 0, 0)
            case .codeNeeded: tell.value("code", 0, 0)
            case .confirmationNeeded(let number): tell.value("confirmation", number, 0)
            case .typing(let number): tell.value("typing", number, 0)
            case .finished(let result, let isSimple): tell.value("finished", isSimple ? 1 : 0, result.rawValue)
            }
        }
    }))
}

@_cdecl("BTPairingStart")
func pairingStart(_ box: AnyObject) -> Int32 { model(box, Pairing.self).start(at: desk).rawValue }

@_cdecl("BTPairingStop")
func pairingStop(_ box: AnyObject) { model(box, Pairing.self).stop() }

@_cdecl("BTPairingReplyCode")
func pairingReplyCode(_ box: AnyObject, _ bytes: UnsafePointer<UInt8>?, _ count: Int) {
    model(box, Pairing.self).reply(code: Array(UnsafeBufferPointer(start: bytes, count: bytes == nil ? 0 : count)))
}

@_cdecl("BTPairingReplyIsSame")
func pairingReplyIsSame(_ box: AnyObject, _ isSame: Bool) { model(box, Pairing.self).reply(isSame: isSame) }

/// Pairs with a device that is connected and isn't paired, if it needs nothing of the user, and waits.
@_cdecl("BTAuthenticate")
func authenticate(_ address: NSString) -> Int32 {
    guard radio.controller() != nil else { return (radio is NoRadio ? Result.unsupported : .noDevice).rawValue }
    guard let address = DeviceAddress(address as String), let device = radio.device(address), device.isConnected else { return Result.notOpen.rawValue }
    guard !device.isPaired else { return Result.success.rawValue }
    let result: Result = waiting { done in
        let current = Current()
        let pairing = Pairing(radio: radio, address: address) { event in
            switch event {
            case .codeNeeded: current.pairing?.reply(code: [])
            case .confirmationNeeded: current.pairing?.reply(isSame: false)
            case .finished(let result, _):
                current.pairing = nil
                done(result)
            case .started, .connecting, .connected, .typing: break
            }
        }
        current.pairing = pairing
        let began = pairing.start(at: desk)
        if began != .success { done(began) }
    }
    return result.rawValue
}
private final class Current: @unchecked Sendable { var pairing: Pairing? }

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
    case let data as NSData where data.length == 16 && (kind == .unsigned || kind == .signed): .wide(Array(data as Data))
    case let data as NSData: uuid(data).map(DataElement.Value.uuid) ?? .nothing
    case let list as NSArray: .list(list.map { model($0 as AnyObject, DataElement.self) })
    default: .nothing
    }
    return retained(Box(DataElement(kind: kind, sizeDescriptor: sizeDescriptor, value: content)))
}

/// An element's kind, size descriptor, size and value. The value is as for BTElementCreate, or absent.
@_cdecl("BTElementParts")
func elementParts(_ box: AnyObject) -> NSDictionary {
    let element = model(box, DataElement.self)
    var parts: [String: Any] = ["kind": element.kind.rawValue, "descriptor": element.sizeDescriptor, "size": element.size]
    parts["value"] = switch element.value {
    case .nothing: nil
    case .unsigned(let number): number as NSNumber
    case .signed(let number): number as NSNumber
    case .wide(let bytes): Data(bytes)
    case .uuid(let uuid): Data(uuid.bytes)
    case .text(let text): text
    case .flag(let flag): flag as NSNumber
    case .list(let elements): elements.map { Box($0) }
    }
    return parts as NSDictionary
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

/// The elements' models by their numbers.
@_cdecl("BTRecordElements")
func recordElements(_ box: AnyObject) -> NSDictionary {
    let record = model(box, ServiceRecord.self)
    return Dictionary(uniqueKeysWithValues: record.attributes.map { ($0.key as NSNumber, Box($0.value)) }) as NSDictionary
}

@_cdecl("BTAttributeNumber")
func attributeNumber(_ key: NSString) -> Int32 { ServiceRecord.attributeNumber(ofKey: key as String).map(Int32.init) ?? -1 }

/// Asks a device for its records, and calls back on the main run loop.
@_cdecl("BTFindRecords")
func findRecords(_ address: NSString, _ uuids: NSArray?, _ done: @escaping @convention(block) (Int32, NSArray) -> Void) {
    let done = Carried(done)
    @Sendable func finish(_ result: Result, _ records: [ServiceRecord]) { onMain { done.value(result.rawValue, records.map { Box($0) } as NSArray) } }
    guard let address = DeviceAddress(address as String) else { return finish(.badArgument, []) }
    let services = uuids?.compactMap { ($0 as? NSData).flatMap(uuid) }
    guard services?.count == uuids?.count else { return finish(.badArgument, []) }
    radio.findRecords(address, services: services, finish)
}

/// Announces a record. The publication is nil if that failed.
@_cdecl("BTPublish")
func publish(_ box: AnyObject) -> Unmanaged<AnyObject>? { publisher.publish(model(box, ServiceRecord.self)).1.map { retained(Box($0)) } }

/// The record of a publication, which may have other numbers.
@_cdecl("BTPublishedRecord")
func publishedRecord(_ box: AnyObject) -> AnyObject { Box(model(box, Publication.self).record) }

@_cdecl("BTUnpublish")
func unpublish(_ box: AnyObject) -> Int32 { publisher.remove(model(box, Publication.self)).rawValue }

// MARK: Files

@_cdecl("BTIsPersonalInformation")
func isPersonalInformation(_ name: NSString) -> Bool { Files.isPersonalInformation(name as String) }

@_cdecl("BTUniqueName")
func uniqueName(_ name: NSString, _ folder: NSString) -> NSString {
    Files.unique(name as String) { FileManager.default.fileExists(atPath: folder.appendingPathComponent($0)) } as NSString
}
