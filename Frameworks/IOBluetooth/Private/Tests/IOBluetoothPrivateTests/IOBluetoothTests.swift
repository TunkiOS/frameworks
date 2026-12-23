import IOBluetoothPrivate
import Testing

let headset = DeviceAddress("00-1b-ab-03-04-ff")!, phone = DeviceAddress("11:22:33:44:55:66")!

@Test func addresses() {
    #expect(headset.bytes == [0, 0x1B, 0xAB, 3, 4, 0xFF] && headset.text() == "00-1b-ab-03-04-ff" && headset.text(separator: ":") == "00:1b:ab:03:04:ff")
    for text in ["00:1B:AB:03:04:FF", "001bab0304ff", "00 1b ab 03 04 ff", "00-1b-ab-03-04-ff-11"] { #expect(DeviceAddress(text) == headset) }
    for text in ["0-1-2-3-4-5", "zz-1b-ab-03-04-ff", "00-1b", "", "00-1b-ab-03-04-f"] { #expect(DeviceAddress(text) == nil) }
    #expect(DeviceAddress(bytes: [1]) == nil)
}

@Test func classes() {
    let device = ClassOfDevice(rawValue: 0x240404)
    #expect(device.services == 0x120 && device.major == 4 && device.minor == 1)
}

@Test func identifiers() {
    let short = ServiceUUID(0x1101), middle = ServiceUUID(bytes: [0, 0, 0x11, 1])!
    #expect(short == middle && short.widened(to: 2)?.bytes == [0x11, 1] && short.widened(to: 4)?.bytes == [0, 0, 0x11, 1])
    #expect(short.widened(to: 16)?.bytes == [0, 0, 0x11, 1, 0, 0, 0x10, 0, 0x80, 0, 0, 0x80, 0x5F, 0x9B, 0x34, 0xFB])
    #expect(middle.widened(to: 2) == nil && short.widened(to: 3) == nil && short.widened(to: 17) == nil && short.widened(to: 8) == nil)
    #expect(ServiceUUID(bytes: [1, 2, 3]) == nil && short != ServiceUUID(0x1102))
    #expect(short.text == "00001101-0000-1000-8000-00805f9b34fb" && ServiceUUID(text: short.text) == short && ServiceUUID(text: "1101")?.bytes == [0x11, 1])
    #expect(ServiceUUID(text: "11") == nil && ServiceUUID(text: "110x") == nil && ServiceUUID(text: "") == nil)
}

func number(_ value: UInt64) -> DataElement { DataElement(kind: .unsigned, sizeDescriptor: 2, value: .unsigned(value)) }
func uuid(_ value: UInt16) -> DataElement { DataElement(kind: .uuid, sizeDescriptor: 1, value: .uuid(ServiceUUID(value))) }
func list(_ elements: DataElement...) -> DataElement { DataElement(kind: .sequence, sizeDescriptor: 5, value: .list(elements)) }

// The text macOS 27 has for the same elements.
@Test func elements() {
    let text = DataElement(kind: .text, sizeDescriptor: 5, value: .text("s")), flag = DataElement(kind: .flag, sizeDescriptor: 0, value: .flag(true))
    let nested = list(number(1), uuid(3), list(number(2)), text, flag)
    #expect(nested.description == "{ uint32(1), uuid16(00 03), { uint32(2) }, string(s), bool8(TRUE) }")
    #expect(DataElement(kind: .signed, sizeDescriptor: 2, value: .signed(-5)).description == "int32(-5)")
    #expect(DataElement(kind: .unsigned, sizeDescriptor: 0, value: .unsigned(5)).description == "uint8(5)")
    #expect(DataElement(kind: .url, sizeDescriptor: 5, value: .text("u")).description == "url(u)")
    #expect(DataElement(kind: .none, sizeDescriptor: 0, value: .nothing).description == "nil")
    #expect(nested.contains(number(2)) && nested.contains(nested) && !nested.contains(number(3)) && number(1).contains(number(1)))
    #expect(DataElement(kind: .unsigned, sizeDescriptor: 0, value: .unsigned(5)) == number(5))
}

@Test func sizes() {
    #expect(DataElement.sizeDescriptor(kind: .unsigned, size: 4) == 2 && DataElement.sizeDescriptor(kind: .uuid, size: 16) == 4)
    #expect(DataElement.sizeDescriptor(kind: .unsigned, size: 3) == nil)
    #expect(DataElement.sizeDescriptor(kind: .text, size: 255) == 5 && DataElement.sizeDescriptor(kind: .text, size: 300) == 6)
    #expect(DataElement.sizeDescriptor(kind: .sequence, size: 70000) == 7)
    #expect(DataElement.encodedLength(size: 4, sizeDescriptor: 2) == 5 && DataElement.encodedLength(size: 1, sizeDescriptor: 5) == 3)
}

@Test func records() {
    let serial = ServiceRecord(attributes: [0: number(0x10005), 1: list(uuid(0x1101)), 4: list(list(uuid(0x100)), list(uuid(3), number(7))),
                                            0x100: DataElement(kind: .text, sizeDescriptor: 5, value: .text("Serial"))])
    #expect(serial.name == "Serial" && serial.handle == 0x10005 && serial.parameter(ofProtocol: 3) == 7 && serial.parameter(ofProtocol: 0x100) == nil)
    #expect(serial.contains(ServiceUUID(0x1101)) && serial.contains(ServiceUUID(3)) && !serial.contains(ServiceUUID(0x1102)))
    #expect(serial.containsAll([ServiceUUID(0x1101), ServiceUUID(3)]) && !serial.containsAll([ServiceUUID(3), ServiceUUID(9)]) && !serial.containsAll([]))
    let port = ServiceRecord(attributes: [4: list(list(uuid(0x100), number(25)))])
    #expect(port.parameter(ofProtocol: 0x100) == 25 && port.name == nil && port.handle == nil && port.handsFreeFeatures == 0)
    let alternatives = ServiceRecord(attributes: [4: list(list(list(uuid(0x100)), list(uuid(3), number(7))))])
    #expect(alternatives.parameter(ofProtocol: 3) == nil)
}

final class MockRadio: ClassicRadio, @unchecked Sendable {
    var here: Controller? = Controller(address: phone, name: "Mac", classOfDevice: ClassOfDevice(rawValue: 0), isPowered: true)
    var known: [RemoteDevice] = []
    var isSearching = false, answers = true
    func controller() -> Controller? { here }
    func devices() -> [RemoteDevice] { known }
    func setPowered(_ isPowered: Bool) -> Bool { here?.isPowered = isPowered; return true }
    func connect(_ address: DeviceAddress, _ done: @escaping @Sendable (Result) -> Void) { done(answers ? .success : .error) }
    func disconnect(_ address: DeviceAddress) -> Result { answers ? .success : .error }
    func startDiscovery() -> Bool { isSearching = answers; return answers }
    func stopDiscovery() { isSearching = false }
}

@Test func connections() {
    let radio = MockRadio()
    // A device can be connected to by its address, though it wasn't seen.
    #expect(radio.setConnected(true, headset) == .success)
    radio.known = [RemoteDevice(address: headset)]
    #expect(radio.setConnected(true, headset) == .success && radio.setConnected(false, headset) == .success)
    radio.known[0].isConnected = true
    #expect(radio.setConnected(true, headset) == .alreadyConnected && Result.alreadyConnected.rawValue == 11)
    radio.known[0].isConnected = false
    radio.answers = false
    #expect(radio.setConnected(true, headset) == .error && NoRadio().setConnected(true, headset) == .noDevice)
    #expect(Result.notOpen.rawValue == Int32(bitPattern: 0xE00002CD) && Result.timeout.rawValue == Int32(bitPattern: 0xE00002D6))
    #expect(Result.notPermitted.rawValue == Int32(bitPattern: 0xE00002E2) && Result.aborted.rawValue == Int32(bitPattern: 0xE00002EB))
    #expect(Result.noMemory.rawValue == Int32(bitPattern: 0xE00002BD) && Result.inputOutput.rawValue == Int32(bitPattern: 0xE00002CA))
    #expect(Result.noDevice.rawValue == Int32(bitPattern: 0xE00002C0) && Result.unsupported.rawValue == Int32(bitPattern: 0xE00002C7))
    #expect(Result.error.rawValue == Int32(bitPattern: 0xE00002BC) && Result.badArgument.rawValue == Int32(bitPattern: 0xE00002C2))
    #expect(Result.notReady.rawValue == Int32(bitPattern: 0xE00002D8) && Result.notFound.rawValue == Int32(bitPattern: 0xE00002F0))
}

@Test func inquiries() {
    let radio = MockRadio()
    var events: [Inquiry.Event] = []
    let inquiry = Inquiry(radio: radio) { events.append($0) }
    inquiry.length = 2
    #expect(inquiry.start() == .success && inquiry.isRunning && radio.isSearching && events.isEmpty)
    inquiry.begin()
    var seen = RemoteDevice(address: headset), old = RemoteDevice(address: phone)
    seen.signalStrength = -40
    radio.known = [seen, old]
    inquiry.poll()
    #expect(events == [.started, .found(headset)])
    old.signalStrength = -50
    radio.known = [seen, old]
    inquiry.poll()
    #expect(events == [.started, .found(headset), .found(phone), .completed(isAborted: false)] && !radio.isSearching)
    #expect(inquiry.found == [headset, phone])
    inquiry.poll()
    inquiry.stop()
    #expect(events.count == 4)

    inquiry.clear()
    events = []
    seen.classOfDevice = ClassOfDevice(rawValue: 0x240404)
    radio.known = [seen, old]
    (inquiry.services, inquiry.major) = (0x100, 4)
    #expect(inquiry.start() == .success)
    inquiry.poll()
    inquiry.stop()
    #expect(events == [.found(headset), .completed(isAborted: true)])
}

@Test func inquiriesThatCannotStart() {
    let radio = MockRadio()
    let inquiry = Inquiry(radio: radio) { _ in Issue.record("nothing began") }
    radio.answers = false
    #expect(inquiry.start() == .error)
    #expect(radio.setPowered(false) && inquiry.start() == .notReady)
    radio.here = nil
    #expect(inquiry.start() == .noDevice && !inquiry.isRunning)
    inquiry.begin()
    inquiry.stop()
}

@Test func files() {
    #expect(Files.isPersonalInformation("a.vcf") && !Files.isPersonalInformation("a.VCF") && !Files.isPersonalInformation("a.ics") && !Files.isPersonalInformation("vcf"))
    let taken: Set = ["a.txt", "b", "b#1"]
    #expect(Files.unique("a.txt", isTaken: taken.contains) == "a#1.txt" && Files.unique("b", isTaken: taken.contains) == "b#2")
    #expect(Files.unique("c.txt", isTaken: taken.contains) == "c.txt")
}
