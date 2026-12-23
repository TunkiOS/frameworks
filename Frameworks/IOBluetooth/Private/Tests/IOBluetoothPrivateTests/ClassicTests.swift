import Foundation
import IOBluetoothPrivate
import Testing

/// What a test may look at while other threads add to it.
final class Log<Entry: Sendable>: @unchecked Sendable {
    private let lock = NSLock()
    private var entries: [Entry] = []
    var all: [Entry] { lock.withLock { entries } }
    func add(_ entry: Entry) { lock.withLock { entries.append(entry) } }
}

/// Waits until something is so, for at most some seconds.
func eventually(_ isSo: () -> Bool) async -> Bool {
    for _ in 0..<1000 {
        if isSo() { return true }
        try? await Task.sleep(for: .milliseconds(5))
    }
    return isSo()
}

/// Two sockets that are connected. Packets are kept apart if it isn't a stream.
func sockets(isStream: Bool = true) -> (Int32, Int32) {
    var pair: [Int32] = [-1, -1]
    #if canImport(Darwin)
    let (stream, packets) = (SOCK_STREAM, SOCK_DGRAM)
    #else
    let (stream, packets) = (Int32(SOCK_STREAM.rawValue), Int32(SOCK_SEQPACKET.rawValue))
    #endif
    precondition(socketpair(AF_UNIX, isStream ? stream : packets, 0, &pair) == 0)
    return (pair[0], pair[1])
}

/// Sends bytes at once.
func give(_ descriptor: Int32, _ bytes: [UInt8]) -> Bool { send(descriptor, bytes, bytes.count, 0) == bytes.count }

/// A radio that does what the test scripts, and notes what it was asked.
final class ScriptedRadio: ClassicRadio, @unchecked Sendable {
    let asked = Log<String>()
    var known: [RemoteDevice] = [], inUse: Set<UInt16> = [], records: [ServiceUUID: [ServiceRecord]] = [:]
    var result = Result.success, link: ChannelLink?, chosen: UInt16 = 9
    var finishPairing: (@Sendable (Result) -> Void)?, finishOpening: (@Sendable (Result, ChannelLink?) -> Void)?, opensLater = false

    func controller() -> Controller? { Controller(address: phone, name: "Mac", classOfDevice: ClassOfDevice(rawValue: 0), isPowered: true) }
    func devices() -> [RemoteDevice] { known }
    func setPowered(_ isPowered: Bool) -> Bool { true }
    func startDiscovery() -> Bool { true }
    func stopDiscovery() {}
    func disconnect(_ address: DeviceAddress) -> Result { asked.add("disconnect"); return .success }
    func pair(_ address: DeviceAddress, _ done: @escaping @Sendable (Result) -> Void) { finishPairing = done }
    func cancelPairing(_ address: DeviceAddress) { asked.add("cancel") }
    func reply(to request: UInt64, _ answer: PairingAnswer) { asked.add("\(request) \(answer)") }
    func findRecords(_ address: DeviceAddress, service: ServiceUUID?, _ done: @escaping @Sendable (Result, [ServiceRecord]) -> Void) {
        done(result, service.map { records[$0] ?? [] } ?? Array(records.values.joined()))
    }
    func publish(_ record: [UInt8], _ done: @escaping @Sendable (Result, UInt64) -> Void) { asked.add("publish"); done(result, 5) }
    func unpublish(_ record: UInt64) -> Result { asked.add("unpublish \(record)"); return .success }
    func openChannel(_ address: DeviceAddress, _ proto: ChannelProtocol, _ number: UInt16, _ done: @escaping @Sendable (Result, ChannelLink?) -> Void) {
        if opensLater { finishOpening = done } else { done(result, link) }
    }
    func listen(_ proto: ChannelProtocol, _ number: UInt16, _ done: @escaping @Sendable (Result, UInt16) -> Void) {
        asked.add("listen \(proto) \(number)")
        inUse.contains(number) ? done(.error, 0) : done(.success, number == 0 ? chosen : number)
    }
    func stopListening(_ proto: ChannelProtocol, _ number: UInt16) { asked.add("stop \(proto) \(number)") }
}

// MARK: Records' bytes, by the rules of the Bluetooth specification

@Test func elementsBytes() {
    func check(_ element: DataElement, _ bytes: [UInt8]) {
        #expect(element.encoded() == bytes)
        var rest = (bytes + [0xAA])[...]
        let read = DataElement(reading: &rest)
        #expect(read == element && read?.kind == element.kind && read?.sizeDescriptor == element.sizeDescriptor && Array(rest) == [0xAA])
    }
    check(DataElement(kind: .none, sizeDescriptor: 0, value: .nothing), [0])
    check(DataElement(kind: .unsigned, sizeDescriptor: 0, value: .unsigned(200)), [0x08, 200])
    check(DataElement(kind: .unsigned, sizeDescriptor: 1, value: .unsigned(0x1234)), [0x09, 0x12, 0x34])
    check(number(0x10005), [0x0A, 0, 1, 0, 5])
    check(DataElement(kind: .unsigned, sizeDescriptor: 3, value: .unsigned(.max)), [0x0B] + [UInt8](repeating: 0xFF, count: 8))
    check(DataElement(kind: .unsigned, sizeDescriptor: 4, value: .wide(Array(1...16))), [0x0C] + Array(1...16))
    for (descriptor, count) in [(0, 1), (1, 2), (2, 4), (3, 8)] as [(UInt8, Int)] {
        check(DataElement(kind: .signed, sizeDescriptor: descriptor, value: .signed(-2)), [0x10 | descriptor] + [UInt8](repeating: 0xFF, count: count - 1) + [0xFE])
    }
    check(uuid(0x1101), [0x19, 0x11, 1])
    check(DataElement(kind: .text, sizeDescriptor: 5, value: .text("hé")), [0x25, 3, 0x68, 0xC3, 0xA9])
    check(DataElement(kind: .url, sizeDescriptor: 5, value: .text("u")), [0x45, 1, 0x75])
    check(DataElement(kind: .flag, sizeDescriptor: 0, value: .flag(true)), [0x28, 1])
    check(list(uuid(3), DataElement(kind: .unsigned, sizeDescriptor: 0, value: .unsigned(7))), [0x35, 5, 0x19, 0, 3, 0x08, 7])
    check(DataElement(kind: .text, sizeDescriptor: 6, value: .text(String(repeating: "a", count: 256))), [0x26, 1, 0] + [UInt8](repeating: 0x61, count: 256))
    // A size may be written with more bytes than it needs.
    var long: ArraySlice<UInt8> = [0x36, 0, 2, 0x28, 1]
    #expect(DataElement(reading: &long)?.description == "{ bool8(TRUE) }")
}

@Test func badBytes() {
    for bytes in [[], [0x0A, 0, 1], [0x35, 5, 0x19], [0x25], [0x26, 1], [0x18, 1], [0x1D, 2, 0, 3], [0x29, 0, 1], [0xF8], [0x0D, 1, 1], [0x35, 1, 0x09]] as [[UInt8]] {
        var rest = bytes[...]
        #expect(DataElement(reading: &rest) == nil, "\(bytes)")
    }
    var nested: [UInt8] = []
    for _ in 0..<60 { nested = [0x35, UInt8(nested.count)] + nested }
    var rest = nested[...]
    #expect(DataElement(reading: &rest) == nil)
    #expect(DataElement(kind: .text, sizeDescriptor: 5, value: .unsigned(1)).encoded() == nil)
    #expect(list(DataElement(kind: .uuid, sizeDescriptor: 1, value: .text("x"))).encoded() == nil)
    for bytes in [[0x35, 3, 0x09, 0, 1], [0x35, 4, 0x28, 1, 0x28, 1], [0x35, 0, 0], [0x09, 0, 1]] as [[UInt8]] { #expect(ServiceRecord(encoded: bytes) == nil) }
}

let serial = ServiceRecord(attributes: [0: number(0x10005), 1: list(uuid(0x1101)),
                                        4: list(list(uuid(0x100)), list(uuid(3), DataElement(kind: .unsigned, sizeDescriptor: 0, value: .unsigned(7))))])

@Test func recordsBytes() throws {
    let bytes = try #require(serial.encoded())
    #expect(bytes.prefix(5) == [0x35, 33, 0x09, 0, 0] && ServiceRecord(encoded: bytes)?.attributes == serial.attributes)
    #expect(serial.replacingParameter(ofProtocol: 3, with: 12).parameter(ofProtocol: 3) == 12)
    #expect(serial.replacingParameter(ofProtocol: 3, with: 0x1001).encoded()?.suffix(3) == [0x09, 0x10, 1])
    #expect(serial.replacingParameter(ofProtocol: 0x100, with: 1).attributes == serial.attributes)
    #expect(ServiceRecord.attributeNumber(ofKey: "0001 - ServiceClassIDList") == 1 && ServiceRecord.attributeNumber(ofKey: "0100") == 0x100)
    #expect(ServiceRecord.attributeNumber(ofKey: "LocalAttributes") == nil && ServiceRecord.attributeNumber(ofKey: "") == nil && ServiceRecord.attributeNumber(ofKey: "-1") == nil)
}

@Test func findingRecords() {
    let radio = ScriptedRadio(), other = ServiceRecord(attributes: [0: number(6)])
    radio.records = [ServiceUUID(0x1101): [serial], ServiceUUID(3): [serial, other]]
    func find(_ services: [ServiceUUID]?) -> (Result, [ServiceRecord]) { waiting { done in radio.findRecords(headset, services: services) { done(($0, $1)) } } }
    #expect(find([ServiceUUID(0x1101), ServiceUUID(3)]).1.map(\.handle) == [0x10005, 6] && find([]).1.isEmpty && find(nil).1.count == 3)
    radio.result = .error
    #expect(find([ServiceUUID(3)]).0 == .error)
    let none: (Result, [ServiceRecord]) = waiting { done in NoRadio().findRecords(headset, services: nil) { done(($0, $1)) } }
    #expect(none.0 == .noDevice)
}

// MARK: Channels

@Test func streams() async {
    let (here, there) = sockets(), radio = ScriptedRadio(), log = Log<Channel.Event>(), written = Log<Result>()
    radio.link = ChannelLink(address: headset, proto: .rfcomm, number: 3, incomingMTU: 0, outgoingMTU: 10, descriptor: here)
    let channel = Channel(radio: radio, address: headset, proto: .rfcomm, number: 3) { log.add($0) }
    #expect(!channel.isOpen && channel.outgoingMTU == 0 && channel.write([1]) { _ in } == .notOpen)
    #expect(waiting { channel.open($0) } == .success && channel.isOpen && channel.outgoingMTU == 10 && channel.incomingMTU == 127)
    #expect(waiting { channel.open($0) } == .badArgument)
    // Nothing of what is too long is sent.
    #expect(channel.write([UInt8](repeating: 0, count: 11)) { written.add($0) } == .badArgument)
    #expect(channel.write([1, 2]) { written.add($0) } == .success && channel.write([3]) { written.add($0) } == .success && channel.write([]) { written.add($0) } == .success)
    #expect(await eventually { written.all.count == 3 } && written.all == [.success, .success, .success])
    var bytes = [UInt8](repeating: 0, count: 8)
    #expect(recv(there, &bytes, 8, 0) == 3 && bytes.prefix(3) == [1, 2, 3])
    #expect(give(there, [7, 8]))
    #expect(await eventually { log.all.count == 2 } && log.all == [.opened(.success), .data([7, 8])])
    close(there)
    #expect(await eventually { log.all.last == .closed } && !channel.isOpen && channel.close() == .notOpen && channel.write([1]) { _ in } == .notOpen)
}

@Test func closingHere() async {
    let (here, there) = sockets(), radio = ScriptedRadio(), log = Log<Channel.Event>()
    radio.link = ChannelLink(address: headset, proto: .rfcomm, number: 3, incomingMTU: 0, outgoingMTU: 0, descriptor: here)
    let channel = Channel(radio: radio, address: headset, proto: .rfcomm, number: 3) { log.add($0) }
    #expect(waiting { channel.open($0) } == .success)
    // The other side takes nothing, so this waits until the channel is closed.
    let written = Log<Result>()
    #expect(channel.write([UInt8](repeating: 1, count: 4_000_000)) { written.add($0) } == .success)
    try? await Task.sleep(for: .milliseconds(50))
    #expect(written.all.isEmpty && channel.close() == .success && channel.close() == .notOpen)
    #expect(await eventually { written.all.count == 1 } && written.all != [.success] && log.all == [.opened(.success), .closed])
    var bytes = [UInt8](repeating: 0, count: 0x10000)
    while recv(there, &bytes, bytes.count, 0) > 0 {}
    close(there)
}

@Test func packets() async {
    let (here, there) = sockets(isStream: false), log = Log<Channel.Event>()
    let link = ChannelLink(address: headset, proto: .l2cap, number: 0x1001, incomingMTU: 100, outgoingMTU: 200, descriptor: here)
    let channel = Channel(link: link) { log.add($0) }
    #expect(give(there, [1, 2]) && give(there, [3]))
    try? await Task.sleep(for: .milliseconds(20))
    #expect(channel.isIncoming && log.all.isEmpty)
    channel.accept()
    channel.accept()
    #expect(await eventually { log.all.count == 3 } && log.all == [.opened(.success), .data([1, 2]), .data([3])])
    #expect(channel.incomingMTU == 100 && waiting { _ = channel.write([4, 5], $0) } == .success && waiting { _ = channel.write([6], $0) } == .success)
    var bytes = [UInt8](repeating: 0, count: 8)
    #expect(recv(there, &bytes, 8, 0) == 2 && recv(there, &bytes, 8, 0) == 1)
    #expect(channel.close() == .success)
    close(there)
}

@Test func dataThatNobodyTakes() async {
    let (here, there) = sockets(), log = Log<Channel.Event>()
    let channel = Channel(link: ChannelLink(address: headset, proto: .rfcomm, number: 3, incomingMTU: 0, outgoingMTU: 0, descriptor: here)) { log.add($0) }
    channel.accept()
    let total = 1_000_000, sender = Thread {
        var sent = 0
        let block = [UInt8](repeating: 5, count: 10_000)
        while sent < total { sent += max(0, send(there, block, block.count, 0)) }
        close(there)
    }
    sender.start()
    func read() -> Int { log.all.reduce(0) { if case .data(let bytes) = $1 { $0 + bytes.count } else { $0 } } }
    try? await Task.sleep(for: .milliseconds(300))
    #expect(read() > 0 && read() < total && log.all.last != .closed)
    var taken = 0
    let isClosed = await eventually {
        let now = read()
        channel.take(now - taken)
        taken = now
        return log.all.last == .closed
    }
    #expect(isClosed && read() == total, "\(read()) of \(total) bytes were read")
}

@Test func channelsThatDoNotOpen() async {
    let radio = ScriptedRadio(), log = Log<Channel.Event>()
    radio.result = .timeout
    #expect(waiting { Channel(radio: radio, address: headset, proto: .l2cap, number: 25) { log.add($0) }.open($0) } == .timeout && log.all == [.opened(.timeout)])
    // One that is closed too early is closed when it opens.
    radio.opensLater = true
    let (here, there) = sockets(), result = Log<Result>()
    let channel = Channel(radio: radio, address: headset, proto: .rfcomm, number: 1) { log.add($0) }
    channel.open { result.add($0) }
    #expect(channel.close() == .success)
    radio.finishOpening?(.success, ChannelLink(address: headset, proto: .rfcomm, number: 1, incomingMTU: 0, outgoingMTU: 0, descriptor: here))
    #expect(result.all == [.aborted] && log.all.last == .opened(.aborted))
    var byte: UInt8 = 0
    #expect(recv(there, &byte, 1, 0) == 0)
    close(there)
}

@Test func channelsThatNobodyKeeps() {
    let (here, there) = sockets()
    do { _ = Channel(link: ChannelLink(address: headset, proto: .rfcomm, number: 1, incomingMTU: 0, outgoingMTU: 0, descriptor: here)) { _ in } }
    var byte: UInt8 = 0
    #expect(recv(there, &byte, 1, 0) == 0)
    close(there)
}

// MARK: Pairing

@Test func pairingWithACode() {
    let radio = ScriptedRadio(), desk = PairingDesk(), log = Log<Pairing.Event>()
    let pairing = Pairing(radio: radio, address: headset) { log.add($0) }
    #expect(pairing.start(at: desk) == .success && pairing.start(at: desk) == .success && log.all == [.started, .connecting])
    desk.receive(.connected(headset), radio: radio)
    desk.receive(.pairingRequested(PairingRequest(identifier: 1, address: headset, need: .pin)), radio: radio)
    #expect(log.all.suffix(2) == [.connected, .codeNeeded] && radio.asked.all.isEmpty)
    pairing.reply(isSame: true)
    #expect(radio.asked.all.isEmpty)
    pairing.reply(code: Array("1234".utf8))
    pairing.reply(code: Array("9999".utf8))
    #expect(radio.asked.all == ["1 pin(\"1234\")"])
    radio.finishPairing?(.success)
    #expect(log.all.last == .finished(.success, isSimple: false))
    // It has ended, so a later request is nobody's.
    desk.receive(.pairingRequested(PairingRequest(identifier: 2, address: headset, need: .authorization)), radio: radio)
    #expect(radio.asked.all.last == "2 refused")
}

@Test func pairingWithNumbers() {
    let radio = ScriptedRadio(), desk = PairingDesk(), log = Log<Pairing.Event>()
    radio.known = [RemoteDevice(address: headset)]
    radio.known[0].isConnected = true
    let pairing = Pairing(radio: radio, address: headset) { log.add($0) }
    _ = pairing.start(at: desk)
    #expect(log.all == [.started, .connected])
    func ask(_ identifier: UInt64, _ need: PairingRequest.Need) { desk.receive(.pairingRequested(PairingRequest(identifier: identifier, address: headset, need: need)), radio: radio) }
    ask(1, .confirmation(123456))
    #expect(log.all.last == .confirmationNeeded(123456))
    pairing.reply(isSame: false)
    ask(2, .passkey)
    pairing.reply(code: Array("012345".utf8))
    ask(3, .passkey)
    pairing.reply(code: Array("12a".utf8))
    ask(4, .pin)
    pairing.reply(code: [])
    ask(5, .authorization)
    ask(6, .typing(7))
    #expect(log.all.last == .typing(7) && radio.asked.all == ["1 refused", "2 passkey(12345)", "3 refused", "4 refused", "5 accepted"])
    // An answer after the request has ended goes nowhere.
    ask(8, .confirmation(1))
    desk.receive(.pairingEnded(8), radio: radio)
    pairing.reply(isSame: true)
    #expect(radio.asked.all.count == 5)
    radio.finishPairing?(.notPermitted)
    #expect(log.all.last == .finished(.notPermitted, isSimple: true))
}

@Test func pairingThatIsStopped() {
    let radio = ScriptedRadio(), desk = PairingDesk(), log = Log<Pairing.Event>()
    let pairing = Pairing(radio: radio, address: headset) { log.add($0) }
    pairing.stop()
    #expect(radio.asked.all.isEmpty)
    _ = pairing.start(at: desk)
    desk.receive(.pairingRequested(PairingRequest(identifier: 1, address: headset, need: .confirmation(1))), radio: radio)
    let count = log.all.count
    pairing.stop()
    radio.finishPairing?(.aborted)
    #expect(radio.asked.all == ["1 refused", "cancel", "disconnect"] && log.all.count == count)
    // Another device's request isn't this one's.
    _ = pairing.start(at: desk)
    desk.receive(.pairingRequested(PairingRequest(identifier: 2, address: phone, need: .authorization)), radio: radio)
    #expect(radio.asked.all.last == "2 refused")
    #expect(Pairing(radio: NoRadio(), address: headset) { _ in }.start(at: desk) == .unsupported)
}

// MARK: Services of this computer

@Test func publishing() throws {
    let radio = ScriptedRadio(), listeners = Listeners(radio: radio), publisher = Publisher(radio: radio, listeners: listeners)
    let first = try #require(publisher.publish(serial).1)
    #expect(first.record.parameter(ofProtocol: 3) == 7 && radio.asked.all == ["listen rfcomm 7", "publish"])
    // The number is this program's already, so the other one gets another.
    let second = try #require(publisher.publish(serial).1)
    #expect(second.record.parameter(ofProtocol: 3) == 9)
    #expect(publisher.remove(first) == .success && publisher.remove(second) == .success)
    #expect(radio.asked.all.suffix(5) == ["publish", "stop rfcomm 7", "unpublish 5", "stop rfcomm 9", "unpublish 5"])
    // Another program's.
    radio.inUse = [7]
    let third = try #require(publisher.publish(serial).1)
    #expect(third.record.parameter(ofProtocol: 3) == 9 && publisher.remove(third) == .success)
    radio.inUse = [0, 7]
    #expect(publisher.publish(serial).0 == .error)
    radio.inUse = []
    radio.result = .notPermitted
    #expect(publisher.publish(serial).0 == .notPermitted && radio.asked.all.last == "stop rfcomm 7")
    radio.result = .success
    let bad = ServiceRecord(attributes: [1: DataElement(kind: .uuid, sizeDescriptor: 1, value: .text("x"))])
    #expect(publisher.publish(bad).0 == .badArgument && Publisher(radio: NoRadio(), listeners: listeners).publish(serial).0 == .noDevice)
}

@Test func sharedListening() {
    let radio = ScriptedRadio(), listeners = Listeners(radio: radio)
    #expect(listeners.add(.l2cap, 25) == (.success, 25) && listeners.add(.l2cap, 25) == (.success, 25) && listeners.add(.rfcomm, 0) == (.success, 9))
    listeners.remove(.l2cap, 25)
    #expect(radio.asked.all == ["listen l2cap 25", "listen rfcomm 0"])
    listeners.remove(.l2cap, 25)
    listeners.remove(.l2cap, 25)
    #expect(radio.asked.all.last == "stop l2cap 25" && radio.asked.all.count == 3)
}

@Test func changes() {
    var one = RemoteDevice(address: headset), two = RemoteDevice(address: phone)
    one.isConnected = true
    var tracker = ChangeTracker(isPowered: false, devices: [one, two])
    #expect(tracker.update(one) == nil && tracker.update(two) == nil && tracker.update(isPowered: false) == nil && tracker.update(isPowered: true) == .power(true))
    two.isConnected = true
    #expect(tracker.update(two) == .connected(phone) && tracker.update(two) == nil && tracker.remove(headset) == .disconnected(headset) && tracker.remove(headset) == nil)
    two.isConnected = false
    #expect(tracker.update(two) == .disconnected(phone))
}
