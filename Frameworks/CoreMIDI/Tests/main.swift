import Foundation
import CoreMIDI

// Tests for the framework, run against a mock platform library (see
// MockPlatform.c). Usage: tests <path to the mock platform library> [nomidi]

setvbuf(stdout, nil, _IOLBF, 0)
guard CommandLine.arguments.count > 1 else { print("usage: tests <mock platform library> [nomidi]"); exit(2) }
let mockPath = CommandLine.arguments[1]
let noMIDI = CommandLine.arguments.count > 2
setenv("TKP_PLATFORM_LIBRARY", mockPath, 1)
guard let mock = dlopen(mockPath, RTLD_NOW | RTLD_LOCAL) else { print("cannot open \(mockPath)"); exit(2) }

func hook<T>(_ name: String, as type: T.Type) -> T {
    guard let symbol = dlsym(mock, name) else { fatalError("no hook \(name)") }
    return unsafeBitCast(symbol, to: type)
}
let mockReset = hook("MockReset", as: (@convention(c) () -> Void).self)
let mockAdd = hook("MockAddEndpoint", as: (@convention(c) (Int32, Int32, UnsafePointer<CChar>, UnsafePointer<CChar>?) -> Void).self)
let mockRemove = hook("MockRemoveEndpoint", as: (@convention(c) (Int32) -> Void).self)
let mockInject = hook("MockInject", as: (@convention(c) (Int32, UnsafePointer<UInt8>, Int) -> Void).self)
let mockConnected = hook("MockConnected", as: (@convention(c) (Int32) -> Int32).self)
let mockSendCount = hook("MockSendCount", as: (@convention(c) () -> Int32).self)
let mockLastSendDestination = hook("MockLastSendDestination", as: (@convention(c) () -> Int32).self)
let mockLastSendTime = hook("MockLastSendTime", as: (@convention(c) () -> Double).self)
let mockLastSendLength = hook("MockLastSendLength", as: (@convention(c) () -> Int).self)
let mockLastSendBytes = hook("MockLastSendBytes", as: (@convention(c) () -> UnsafePointer<UInt8>).self)
let mockEmitCount = hook("MockEmitCount", as: (@convention(c) () -> Int32).self)
let mockLastEmitSource = hook("MockLastEmitSource", as: (@convention(c) () -> Int32).self)
let mockLastEmitLength = hook("MockLastEmitLength", as: (@convention(c) () -> Int).self)
let mockLastEmitBytes = hook("MockLastEmitBytes", as: (@convention(c) () -> UnsafePointer<UInt8>).self)
let mockHasEndpoint = hook("MockHasEndpoint", as: (@convention(c) (Int32) -> Int32).self)
let mockNow = hook("MockNow", as: (@convention(c) () -> Double).self)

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

/// Lets the run loop run for a little, to show that something does not happen.
/// Host ticks in a number of seconds.
func hostTicks(_ seconds: Double) -> UInt64 {
    var base = mach_timebase_info_data_t()
    mach_timebase_info(&base)
    return UInt64(seconds * 1e9 * Double(base.denom) / Double(base.numer))
}

func settle(_ seconds: Double = 0.15) { RunLoop.main.run(until: Date().addingTimeInterval(seconds)) }

final class Log: @unchecked Sendable {
    private let lock = NSLock()
    private var items: [[UInt8]] = []
    private var stamps: [UInt64] = []
    func add(_ bytes: [UInt8], _ stamp: UInt64 = 0) { lock.lock(); items.append(bytes); stamps.append(stamp); lock.unlock() }
    var all: [[UInt8]] { lock.lock(); defer { lock.unlock() }; return items }
    var times: [UInt64] { lock.lock(); defer { lock.unlock() }; return stamps }
    var count: Int { all.count }
    func clear() { lock.lock(); items = []; stamps = []; lock.unlock() }
}

/// The packets in a list, as byte arrays.
func packets(_ list: UnsafePointer<MIDIPacketList>) -> [([UInt8], UInt64)] {
    var result: [([UInt8], UInt64)] = []
    var packet = UnsafeMutableRawPointer(mutating: list).advanced(by: 4).assumingMemoryBound(to: MIDIPacket.self)
    for _ in 0..<list.pointee.numPackets {
        let data = UnsafeRawPointer(packet).advanced(by: 10).assumingMemoryBound(to: UInt8.self)
        result.append((Array(UnsafeBufferPointer(start: data, count: Int(packet.pointee.length))), packet.pointee.timeStamp))
        packet = MIDIPacketNext(packet)
    }
    return result
}

/// The words in an event list.
func words(_ list: UnsafePointer<MIDIEventList>) -> [UInt32] {
    var result: [UInt32] = []
    var packet = UnsafeMutableRawPointer(mutating: list).advanced(by: 8).assumingMemoryBound(to: MIDIEventPacket.self)
    for _ in 0..<list.pointee.numPackets {
        let base = UnsafeRawPointer(packet).advanced(by: 12).assumingMemoryBound(to: UInt32.self)
        result.append(contentsOf: UnsafeBufferPointer(start: base, count: Int(packet.pointee.wordCount)))
        packet = MIDIEventPacketNext(packet)
    }
    return result
}

func string(_ object: MIDIObjectRef, _ key: CFString) -> String? {
    var value: Unmanaged<CFString>?
    guard MIDIObjectGetStringProperty(object, key, &value) == 0, let value else { return nil }
    return value.takeRetainedValue() as String
}

func integer(_ object: MIDIObjectRef, _ key: CFString) -> Int32? {
    var value: Int32 = 0
    return MIDIObjectGetIntegerProperty(object, key, &value) == 0 ? value : nil
}

func send(_ port: MIDIPortRef, _ destination: MIDIEndpointRef, _ bytes: [UInt8], time: MIDITimeStamp = 0) -> OSStatus {
    var buffer = [UInt8](repeating: 0, count: 2048)
    return buffer.withUnsafeMutableBytes { raw in
        let list = raw.baseAddress!.assumingMemoryBound(to: MIDIPacketList.self)
        let packet = MIDIPacketListInit(list)
        guard MIDIPacketListAdd(list, 2048, packet, time, bytes.count, bytes) != nil else { return -1 }
        return MIDISend(port, destination, list)
    }
}

func receive(_ source: MIDIEndpointRef, _ bytes: [UInt8]) -> OSStatus {
    var buffer = [UInt8](repeating: 0, count: 2048)
    return buffer.withUnsafeMutableBytes { raw in
        let list = raw.baseAddress!.assumingMemoryBound(to: MIDIPacketList.self)
        let packet = MIDIPacketListInit(list)
        guard MIDIPacketListAdd(list, 2048, packet, 0, bytes.count, bytes) != nil else { return -1 }
        return MIDIReceived(source, list)
    }
}

// Notifications arrive on this thread's run loop.
let notices = Log()
var noticeIDs: [Int32] = []
var added: [(MIDIObjectRef, MIDIObjectType, MIDIObjectRef)] = []
var removed: [MIDIObjectRef] = []
var changedProperties: [String] = []
var client: MIDIClientRef = 0
let created = MIDIClientCreateWithBlock("tests" as CFString, &client) { message in
    noticeIDs.append(message.pointee.messageID.rawValue)
    switch message.pointee.messageID {
    case .msgObjectAdded:
        message.withMemoryRebound(to: MIDIObjectAddRemoveNotification.self, capacity: 1) { added.append(($0.pointee.child, $0.pointee.childType, $0.pointee.parent)) }
    case .msgObjectRemoved:
        message.withMemoryRebound(to: MIDIObjectAddRemoveNotification.self, capacity: 1) { removed.append($0.pointee.child) }
    case .msgPropertyChanged:
        message.withMemoryRebound(to: MIDIObjectPropertyChangeNotification.self, capacity: 1) { changedProperties.append($0.pointee.propertyName.takeUnretainedValue() as String) }
    default: break
    }
}
check(created == 0 && client != 0, "client created")
check(string(client, kMIDIPropertyName) == "tests", "client name")

// MARK: Header helpers

check(MIDI1UPNoteOn(1, 2, 60, 100) == 0x2192_3C64, "MIDI 1.0 note on word")
check(MIDI1UPControlChange(0, 15, 7, 127) == 0x20BF_077F, "control change word")
check(MIDIMessageTypeForUPWord(0x4000_0000) == .channelVoice2, "message type of a word")
let noteOn2 = MIDI2NoteOn(3, 4, 60, 0, 0, 0xFFFF)
check(noteOn2.word0 == 0x4394_3C00 && noteOn2.word1 == 0xFFFF_0000, "MIDI 2.0 note on")
let sysexBytes: [UInt8] = [0x7E, 0x01, 0x02]
let sysexPacket = sysexBytes.withUnsafeBufferPointer { MIDI1UPSysExArray(0, 0, $0.baseAddress!, $0.baseAddress! + 3) }
check(sysexPacket.word0 == 0x3003_7E01 && sysexPacket.word1 == 0x0200_0000, "system exclusive packet")
check(MIDIThruConnectionParamsSize([MIDIThruConnectionParams()].withUnsafeBufferPointer { $0.baseAddress! }) == MemoryLayout<MIDIThruConnectionParams>.size, "params size")

// MARK: Lists

var buffer = [UInt8](repeating: 0, count: 64)
buffer.withUnsafeMutableBytes { raw in
    let list = raw.baseAddress!.assumingMemoryBound(to: MIDIPacketList.self)
    var packet = MIDIPacketListInit(list)
    check(list.pointee.numPackets == 0, "empty packet list")
    let note: [UInt8] = [0x90, 60, 100]
    packet = MIDIPacketListAdd(list, 64, packet, 7, 3, note)
    check(list.pointee.numPackets == 1, "packet added")
    let big = [UInt8](repeating: 0x41, count: 100)
    let refused: UnsafeMutablePointer<MIDIPacket>? = unsafeBitCast(MIDIPacketListAdd(list, 64, packet, 8, 100, big), to: UnsafeMutablePointer<MIDIPacket>?.self)
    check(refused == nil, "a packet that does not fit is refused")
    check(list.pointee.numPackets == 1, "a refused packet is not counted")
    let found = packets(list)
    check(found.count == 1 && found[0].0 == note && found[0].1 == 7, "packet contents")
}
var eventBuffer = [UInt8](repeating: 0, count: 64)
eventBuffer.withUnsafeMutableBytes { raw in
    let list = raw.baseAddress!.assumingMemoryBound(to: MIDIEventList.self)
    var packet = MIDIEventListInit(list, ._2_0)
    check(list.pointee.protocol == ._2_0 && list.pointee.numPackets == 0, "event list set up")
    let message: [UInt32] = [0x4090_3C00, 0xFFFF_0000]
    packet = MIDIEventListAdd(list, 64, packet, 9, 2, message)
    check(list.pointee.numPackets == 1, "event added")
    check(words(list) == message, "event words")
    let tooMany = [UInt32](repeating: 0, count: 65)
    let many: UnsafeMutablePointer<MIDIEventPacket>? = unsafeBitCast(MIDIEventListAdd(list, 4096, packet, 0, 65, tooMany), to: UnsafeMutablePointer<MIDIEventPacket>?.self)
    check(many == nil, "more than 64 words are refused")
    let overflow: UnsafeMutablePointer<MIDIEventPacket>? = unsafeBitCast(MIDIEventListAdd(list, 64, packet, 0, 8, [UInt32](repeating: 0, count: 8)), to: UnsafeMutablePointer<MIDIEventPacket>?.self)
    check(overflow == nil, "an event that does not fit is refused")
}

// MARK: The machine

if noMIDI {
    check(MIDIGetNumberOfSources() == 0 && MIDIGetNumberOfDestinations() == 0, "no endpoints without a platform")
    check(MIDIGetNumberOfDevices() == 0, "no devices without a platform")
} else {
    check(MIDIGetNumberOfDevices() == 1, "one device")
    let device = MIDIGetDevice(0)
    check(string(device, kMIDIPropertyName) == "Mock Keyboard", "device name")
    check(string(device, kMIDIPropertyManufacturer) == "Acme" && string(device, kMIDIPropertyModel) == "K1", "device maker and model")
    check(MIDIDeviceGetNumberOfEntities(device) == 1, "one entity")
    let entity = MIDIDeviceGetEntity(device, 0)
    check(MIDIEntityGetNumberOfSources(entity) == 1 && MIDIEntityGetNumberOfDestinations(entity) == 1, "entity endpoints")
    let keyboardIn = MIDIEntityGetSource(entity, 0)
    let keyboardOut = MIDIEntityGetDestination(entity, 0)
    check(string(keyboardIn, kMIDIPropertyDisplayName) == "Mock Keyboard Port 1", "display name leads with the device")
    var found: MIDIDeviceRef = 0
    check(MIDIEntityGetDevice(entity, &found) == 0 && found == device, "entity's device")
    var foundEntity: MIDIEntityRef = 0
    check(MIDIEndpointGetEntity(keyboardIn, &foundEntity) == 0 && foundEntity == entity, "endpoint's entity")
    check(MIDIGetNumberOfSources() == 2 && MIDIGetNumberOfDestinations() == 1, "all endpoints are listed")
    check(MIDIEntityGetSource(entity, 5) == 0 && MIDIGetSource(50) == 0 && MIDIGetDevice(9) == 0, "out of range gives zero")

    // The other program's virtual source has no device.
    var other: MIDIEndpointRef = 0
    for index in 0..<MIDIGetNumberOfSources() where string(MIDIGetSource(index), kMIDIPropertyName) == "Other Program Out" { other = MIDIGetSource(index) }
    check(other != 0, "another program's source is listed")
    var none: MIDIEntityRef = 77
    check(MIDIEndpointGetEntity(other, &none) == -10842 && none == 0, "a virtual endpoint has no entity")
    check(MIDIEndpointDispose(other) == -10832, "another program's endpoint cannot be disposed")

    // Unique identifiers are found again.
    let unique = integer(keyboardIn, kMIDIPropertyUniqueID)
    check(unique != nil && unique != 0, "endpoints have unique identifiers")
    var object: MIDIObjectRef = 0
    var type: MIDIObjectType = .other
    check(MIDIObjectFindByUniqueID(unique ?? 0, &object, &type) == 0 && object == keyboardIn && type == .source, "found by unique identifier")
    check(MIDIObjectFindByUniqueID(1234567, &object, &type) == -10842, "a missing identifier is not found")

    // Receiving from hardware.
    let inbox = Log()
    var port: MIDIPortRef = 0
    check(MIDIInputPortCreateWithBlock(client, "in" as CFString, &port, { list, connection in
        for (bytes, stamp) in packets(list) { inbox.add(bytes, stamp) }
    }) == 0, "input port")
    check(MIDIPortConnectSource(port, keyboardIn, nil) == 0, "connect source")
    check(mockConnected(1) == 1, "the platform was asked to deliver the source")
    check(MIDIPortConnectSource(port, keyboardIn, nil) == 0 && mockConnected(1) == 1, "connecting twice asks the platform once")
    mockInject(1, [0x90, 60, 100], 3)
    check(wait { inbox.count == 1 }, "a note arrives")
    check(inbox.all.first == [0x90, 60, 100], "the note's bytes")
    inbox.clear()
    let running: [UInt8] = [0x90, 60, 100, 62, 90, 0xB0, 7, 99]
    mockInject(1, running, running.count)
    check(wait { inbox.count == 3 }, "running status is resolved into messages")
    check(inbox.all == [[0x90, 60, 100], [0x90, 62, 90], [0xB0, 7, 99]], "resolved messages")
    inbox.clear()
    let sysex: [UInt8] = [0xF0, 0x7E, 0x7F, 0x06, 0x01, 0xF7]
    mockInject(1, sysex, sysex.count)
    check(wait { inbox.count == 1 } && inbox.all[0] == sysex, "system exclusive arrives whole")
    inbox.clear()
    mockInject(1, [0xF0, 1, 2], 3)
    settle()
    check(inbox.count == 0, "a partial system exclusive message waits")
    mockInject(1, [3, 0xF7], 2)
    check(wait { inbox.count == 1 } && inbox.all[0] == [0xF0, 1, 2, 3, 0xF7], "the rest completes it")
    inbox.clear()

    // Several ports share one platform connection.
    var second: MIDIPortRef = 0
    let inbox2 = Log()
    check(MIDIInputPortCreateWithBlock(client, "in2" as CFString, &second, { list, _ in for (bytes, _) in packets(list) { inbox2.add(bytes) } }) == 0, "second port")
    check(MIDIPortConnectSource(second, keyboardIn, nil) == 0 && mockConnected(1) == 1, "a second port adds no platform connection")
    mockInject(1, [0x80, 60, 0], 3)
    check(wait { inbox.count == 1 && inbox2.count == 1 }, "both ports hear it")
    check(MIDIPortDisconnectSource(second, keyboardIn) == 0 && mockConnected(1) == 1, "the platform keeps delivering for the first port")
    check(MIDIPortDisconnectSource(port, keyboardIn) == 0 && mockConnected(1) == 0, "the last disconnect stops the platform")
    check(MIDIPortDisconnectSource(port, keyboardIn) == -10833, "disconnecting what is not connected")
    inbox.clear()
    mockInject(1, [0x80, 60, 0], 3)
    settle()
    check(inbox.count == 0, "nothing arrives after disconnecting")
    check(MIDIPortDispose(second) == 0, "second port disposed")

    // The refCon of a connection comes back.
    var tag = 42
    var seen: UnsafeMutableRawPointer?
    var tagged: MIDIPortRef = 0
    check(MIDIInputPortCreateWithBlock(client, "tagged" as CFString, &tagged, { _, connection in seen = connection }) == 0, "tagged port")
    withUnsafeMutablePointer(to: &tag) { _ = MIDIPortConnectSource(tagged, keyboardIn, $0) }
    mockInject(1, [0xF8], 1)
    check(wait { seen != nil }, "the connection's refCon is delivered")
    check(MIDIPortDispose(tagged) == 0 && mockConnected(1) == 0, "disposing a port disconnects its sources")

    // Event lists in either protocol.
    let wordsLog = Log()
    var wordsPort: MIDIPortRef = 0
    check(MIDIInputPortCreateWithProtocol(client, "ump" as CFString, ._1_0, &wordsPort, { list, _ in
        for word in words(list) { wordsLog.add([UInt8(word >> 24), UInt8((word >> 16) & 0xFF), UInt8((word >> 8) & 0xFF), UInt8(word & 0xFF)]) }
    }) == 0, "event list port")
    check(MIDIPortConnectSource(wordsPort, keyboardIn, nil) == 0, "connect for event lists")
    mockInject(1, [0x92, 61, 80], 3)
    check(wait { wordsLog.count == 1 } && wordsLog.all[0] == [0x20, 0x92, 61, 80], "MIDI 1.0 words")
    wordsLog.clear()
    mockInject(1, [0xF0, 1, 2, 3, 4, 5, 6, 7, 0xF7], 9)
    check(wait { wordsLog.count == 4 }, "system exclusive as packets of six bytes")
    check(wordsLog.all[0] == [0x30, 0x16, 1, 2] && wordsLog.all[1] == [3, 4, 5, 6] && wordsLog.all[2] == [0x30, 0x31, 7, 0], "first piece starts, last piece ends")
    wordsLog.clear()
    _ = MIDIPortDispose(wordsPort)
    var wordsPort2: MIDIPortRef = 0
    check(MIDIInputPortCreateWithProtocol(client, "ump2" as CFString, ._2_0, &wordsPort2, { list, _ in
        for word in words(list) { wordsLog.add([UInt8(word >> 24), UInt8((word >> 16) & 0xFF), UInt8((word >> 8) & 0xFF), UInt8(word & 0xFF)]) }
    }) == 0, "MIDI 2.0 port")
    _ = MIDIPortConnectSource(wordsPort2, keyboardIn, nil)
    mockInject(1, [0x93, 60, 127], 3)
    check(wait { wordsLog.count == 2 }, "a MIDI 2.0 note is two words")
    check(wordsLog.all[0] == [0x40, 0x93, 60, 0] && wordsLog.all[1] == [0xFF, 0xFF, 0, 0], "velocity is widened to sixteen bits")
    wordsLog.clear()
    mockInject(1, [0x93, 60, 0], 3)
    check(wait { wordsLog.count == 2 } && wordsLog.all[0][1] == 0x83, "note on with velocity zero becomes note off")
    _ = MIDIPortDispose(wordsPort2)
    check(MIDIInputPortCreateWithProtocol(client, "bad" as CFString, MIDIProtocolID(rawValue: 7)!, &wordsPort, { _, _ in }) == -50, "an unknown protocol is refused")

    // Sending to hardware.
    var out: MIDIPortRef = 0
    check(MIDIOutputPortCreate(client, "out" as CFString, &out) == 0, "output port")
    check(send(out, keyboardOut, [0x90, 64, 90]) == 0, "send")
    check(wait { mockSendCount() == 1 }, "the platform received the send")
    check(mockLastSendDestination() == -1 && mockLastSendLength() == 3 && mockLastSendBytes()[0] == 0x90 && mockLastSendBytes()[2] == 90, "sent bytes")
    check(mockLastSendTime() == 0, "now is sent as zero")
    let future = mach_absolute_time() + hostTicks(0.5)
    check(send(out, keyboardOut, [0x80, 64, 0], time: future) == 0 && wait { mockSendCount() == 2 }, "a timed send")
    let delay = mockLastSendTime() - mockNow()
    check(delay > 0.3 && delay < 0.6, "the time is converted to the platform's clock (\(delay))")
    var eventBuffer2 = [UInt8](repeating: 0, count: 256)
    eventBuffer2.withUnsafeMutableBytes { raw in
        let list = raw.baseAddress!.assumingMemoryBound(to: MIDIEventList.self)
        let packet = MIDIEventListInit(list, ._2_0)
        _ = MIDIEventListAdd(list, 256, packet, 0, 2, [0x4091_3C00, 0xFFFF_0000])
        check(MIDISendEventList(out, keyboardOut, list) == 0, "send an event list")
    }
    check(wait { mockSendCount() == 3 }, "event list reached the platform")
    check(mockLastSendLength() == 3 && mockLastSendBytes()[0] == 0x91 && mockLastSendBytes()[1] == 0x3C && mockLastSendBytes()[2] == 0x7F, "MIDI 2.0 note is sent as MIDI 1.0")
    check(send(out, 9999, [0x90, 1, 1]) == 0 && send(9999, keyboardOut, [0x90, 1, 1]) == 0, "send reports success whatever happens")
    check(mockSendCount() == 3, "and sends nothing to nowhere")

    // A long system exclusive request completes.
    let sysexData = [UInt8]([0xF0, 0x7D] + [UInt8](repeating: 1, count: 300) + [0xF7])
    enum Flags { nonisolated(unsafe) static var requestDone = false }
    sysexData.withUnsafeBufferPointer { data in
        var request = MIDISysexSendRequest(destination: keyboardOut, data: data.baseAddress!, bytesToSend: UInt32(data.count), complete: false, reserved: (0, 0, 0),
                                           completionProc: { request in Flags.requestDone = request.pointee.complete.boolValue }, completionRefCon: nil)
        check(MIDISendSysex(&request) == 0, "send system exclusive")
        check(wait { Flags.requestDone }, "the request completes")
        check(wait { mockSendCount() == 4 } && mockLastSendLength() == sysexData.count, "all the bytes were sent")
    }

    // Changes in the platform.
    noticeIDs = []
    added = []
    mockAdd(5, 0, "Port 2", "Mock Keyboard")
    check(wait { MIDIGetNumberOfDestinations() == 2 }, "a new endpoint appears")
    check(wait { noticeIDs.contains(1) }, "the setup-changed notification arrives")
    check(added.contains { $0.1 == .destination }, "an object-added notification arrives")
    check(MIDIEntityGetNumberOfDestinations(MIDIDeviceGetEntity(MIDIGetDevice(0), 0)) == 1 && MIDIDeviceGetNumberOfEntities(MIDIGetDevice(0)) == 2, "it joins its device as a new entity")
    removed = []
    mockRemove(5)
    check(wait { MIDIGetNumberOfDestinations() == 1 }, "a removed endpoint goes")
    check(wait { !removed.isEmpty }, "an object-removed notification arrives")
    check(MIDIDeviceGetNumberOfEntities(MIDIGetDevice(0)) == 1, "an emptied entity goes with it")
    mockAdd(6, 0, "Lonely", nil)
    check(wait { MIDIGetNumberOfDestinations() == 2 }, "an endpoint without a device appears")
    mockRemove(6)
    check(wait { MIDIGetNumberOfDestinations() == 1 }, "and goes")
    check(MIDIRestart() == 0, "restart")

    // A removed source is dropped from ports connected to it.
    mockAdd(7, 1, "Temporary", "Mock Keyboard")
    check(wait { MIDIGetNumberOfSources() == 3 }, "temporary source")
    var temporary: MIDIEndpointRef = 0
    for index in 0..<MIDIGetNumberOfSources() where string(MIDIGetSource(index), kMIDIPropertyName) == "Temporary" { temporary = MIDIGetSource(index) }
    check(MIDIPortConnectSource(port, temporary, nil) == 0, "connect temporary")
    mockRemove(7)
    check(wait { MIDIGetNumberOfSources() == 2 }, "temporary gone")
    check(MIDIPortDisconnectSource(port, temporary) == -50, "its handle is no longer valid")
}

// MARK: Virtual endpoints

var virtualSource: MIDIEndpointRef = 0
let virtualInbox = Log()
var virtualDestination: MIDIEndpointRef = 0
let sourcesBefore = MIDIGetNumberOfSources()
let destinationsBefore = MIDIGetNumberOfDestinations()
added = []
noticeIDs = []
check(MIDISourceCreate(client, "Virtual Out" as CFString, &virtualSource) == 0 && virtualSource != 0, "virtual source")
check(MIDIDestinationCreateWithBlock(client, "Virtual In" as CFString, &virtualDestination, { list, _ in for (bytes, stamp) in packets(list) { virtualInbox.add(bytes, stamp) } }) == 0, "virtual destination")
check(MIDIGetNumberOfSources() == sourcesBefore + 1 && MIDIGetNumberOfDestinations() == destinationsBefore + 1, "own endpoints are listed")
check(wait { added.count == 2 && noticeIDs.contains(1) }, "creating endpoints is announced")
check(string(virtualSource, kMIDIPropertyName) == "Virtual Out" && string(virtualSource, kMIDIPropertyDisplayName) == "Virtual Out", "virtual names")
check(integer(virtualSource, kMIDIPropertyProtocolID) == 1, "default protocol")
check(integer(virtualSource, kMIDIPropertyPrivate) == nil, "unset properties are unknown")
var noEntity: MIDIEntityRef = 5
check(MIDIEndpointGetEntity(virtualSource, &noEntity) == -10842, "virtual endpoints have no entity")
var loopPort: MIDIPortRef = 0
let loopInbox = Log()
check(MIDIInputPortCreateWithBlock(client, "loop" as CFString, &loopPort, { list, _ in for (bytes, _) in packets(list) { loopInbox.add(bytes) } }) == 0, "loop port")
check(MIDIPortConnectSource(loopPort, virtualSource, nil) == 0, "connect to own virtual source")
if !noMIDI { check(mockConnected(100) <= 0, "an own source is not asked of the platform") }
check(receive(virtualSource, [0x90, 50, 50]) == 0, "MIDIReceived")
check(wait { loopInbox.count == 1 } && loopInbox.all[0] == [0x90, 50, 50], "connected ports hear a virtual source")
if !noMIDI {
    check(mockEmitCount() == 1 && mockLastEmitSource() == 100 && mockLastEmitLength() == 3, "the platform puts it out for other programs")
}
var loopOut: MIDIPortRef = 0
_ = MIDIOutputPortCreate(client, "loopOut" as CFString, &loopOut)
check(send(loopOut, virtualDestination, [0xC0, 5]) == 0, "send to own destination")
check(wait { virtualInbox.count == 1 } && virtualInbox.all[0] == [0xC0, 5], "own destination receives directly")
if !noMIDI {
    check(mockSendCount() == 4, "and not through the platform")
    mockInject(101, [0xB0, 1, 2], 3)
    check(wait { virtualInbox.count == 2 } && virtualInbox.all[1] == [0xB0, 1, 2], "other programs' data reaches own destination")
}
check(MIDIPortConnectSource(loopPort, virtualDestination, nil) == -10832, "a destination cannot be connected")
check(MIDIPortConnectSource(out0(), virtualSource, nil) == -50, "an output port cannot be connected")
func out0() -> MIDIPortRef { loopOut }

// MARK: Properties

check(MIDIObjectSetIntegerProperty(virtualSource, "custom" as CFString, 5) == 0 && integer(virtualSource, "custom" as CFString) == 5, "integer property")
check(MIDIObjectSetStringProperty(virtualSource, "label" as CFString, "hello" as CFString) == 0 && string(virtualSource, "label" as CFString) == "hello", "string property")
var wrong: Unmanaged<CFString>?
check(MIDIObjectGetStringProperty(virtualSource, "custom" as CFString, &wrong) == -10836, "wrong type")
var scratch: Int32 = 0
check(MIDIObjectGetIntegerProperty(virtualSource, "nothing" as CFString, &scratch) == -10835, "unknown property")
check(MIDIObjectGetIntegerProperty(9999, "custom" as CFString, &scratch) == -50, "unknown object")
let blob = Data([1, 2, 3]) as CFData
check(MIDIObjectSetDataProperty(virtualSource, "blob" as CFString, blob) == 0, "set data")
var gotData: Unmanaged<CFData>?
check(MIDIObjectGetDataProperty(virtualSource, "blob" as CFString, &gotData) == 0 && (gotData?.takeRetainedValue() as Data?) == Data([1, 2, 3]), "data property")
check(MIDIObjectSetDictionaryProperty(virtualSource, "info" as CFString, ["a": 1] as CFDictionary) == 0, "set dictionary")
var gotDictionary: Unmanaged<CFDictionary>?
check(MIDIObjectGetDictionaryProperty(virtualSource, "info" as CFString, &gotDictionary) == 0 && (gotDictionary?.takeRetainedValue() as? [String: Int]) == ["a": 1], "dictionary property")
changedProperties = []
check(MIDIObjectSetStringProperty(virtualSource, kMIDIPropertyName, "Renamed" as CFString) == 0, "rename")
check(wait { changedProperties.contains("name") }, "property change is announced")
check(string(virtualSource, kMIDIPropertyDisplayName) == "Renamed", "the display name follows the name")
check(MIDIObjectRemoveProperty(virtualSource, "label" as CFString) == 0 && string(virtualSource, "label" as CFString) == nil, "remove property")
check(MIDIObjectRemoveProperty(virtualSource, "label" as CFString) == 0, "removing a missing property is not an error")
let sourceID = integer(virtualSource, kMIDIPropertyUniqueID) ?? 0
check(MIDIObjectSetIntegerProperty(virtualDestination, kMIDIPropertyUniqueID, sourceID) == -10843, "a unique identifier cannot be reused")
var list: Unmanaged<CFPropertyList>?
check(MIDIObjectGetProperties(virtualSource, &list, false) == 0, "all properties")
let dictionary = list?.takeRetainedValue() as? [String: Any]
check(dictionary?["name"] as? String == "Renamed" && dictionary?["uniqueID"] != nil && dictionary?["custom"] as? Int == 5, "property list contents")

// MARK: Thru connections

var params = MIDIThruConnectionParams()
MIDIThruConnectionParamsInitialize(&params)
check(params.version == 0 && params.numSources == 0 && params.highNote == 127 && params.lowNote == 0 && params.highVelocity == 0, "default parameters")
check(withUnsafeBytes(of: params.channelMap) { Array($0) } == Array(0..<16), "identity channel map")
var thruSource: MIDIEndpointRef = 0
var thruDestination: MIDIEndpointRef = 0
let thruInbox = Log()
_ = MIDISourceCreate(client, "Thru In" as CFString, &thruSource)
_ = MIDIDestinationCreateWithBlock(client, "Thru Out" as CFString, &thruDestination, { list, _ in for (bytes, _) in packets(list) { thruInbox.add(bytes) } })
params.numSources = 1
params.numDestinations = 1
withUnsafeMutableBytes(of: &params.sources) { $0.storeBytes(of: MIDIThruConnectionEndpoint(endpointRef: thruSource, uniqueID: 0), as: MIDIThruConnectionEndpoint.self) }
withUnsafeMutableBytes(of: &params.destinations) { $0.storeBytes(of: MIDIThruConnectionEndpoint(endpointRef: thruDestination, uniqueID: 0), as: MIDIThruConnectionEndpoint.self) }
withUnsafeMutableBytes(of: &params.channelMap) { $0[0] = 3; $0[1] = 0xFF }
params.noteNumber = MIDITransform(transform: .add, param: 12)
params.filterOutBeatClock = 1
var thru: MIDIThruConnectionRef = 0
var parameterData = withUnsafeBytes(of: &params) { Data($0) } as CFData
noticeIDs = []
check(MIDIThruConnectionCreate("tests.owner" as CFString, parameterData, &thru) == 0 && thru != 0, "create thru connection")
check(wait { noticeIDs.contains(5) }, "thru change is announced")
var stored = Unmanaged.passUnretained(blob)
check(MIDIThruConnectionGetParams(thru, &stored) == 0, "get params")
let storedData = stored.takeRetainedValue() as Data?
check(storedData?.count == MemoryLayout<MIDIThruConnectionParams>.size, "params size round trip")
let storedParams = storedData.map { $0.withUnsafeBytes { $0.loadUnaligned(as: MIDIThruConnectionParams.self) } }
check(storedParams.map { withUnsafeBytes(of: $0.sources) { $0.load(as: MIDIThruConnectionEndpoint.self).uniqueID } } == integer(thruSource, kMIDIPropertyUniqueID), "unique identifiers are filled in")
check(receive(thruSource, [0x90, 60, 100]) == 0, "feed the connection")
check(wait { thruInbox.count == 1 } && thruInbox.all[0] == [0x93, 72, 100], "channel is mapped and the note transposed")
thruInbox.clear()
check(receive(thruSource, [0x91, 60, 100]) == 0, "a filtered channel")
check(receive(thruSource, [0xF8]) == 0, "a filtered clock")
settle()
check(thruInbox.count == 0, "filtered messages do not pass")
check(receive(thruSource, [0xF0, 1, 0xF7]) == 0 && wait { thruInbox.count == 1 } && thruInbox.all[0] == [0xF0, 1, 0xF7], "system exclusive passes")
thruInbox.clear()
var found2 = Unmanaged.passUnretained(blob)
check(MIDIThruConnectionFind("tests.owner" as CFString, &found2) == 0 && (found2.takeRetainedValue() as Data).count == 4, "find by owner")
params.noteNumber = MIDITransform(transform: .filterOut, param: 0)
parameterData = withUnsafeBytes(of: &params) { Data($0) } as CFData
check(MIDIThruConnectionSetParams(thru, parameterData) == 0, "replace params")
_ = receive(thruSource, [0x90, 60, 100])
settle()
check(thruInbox.count == 0, "the new parameters apply")
check(MIDIThruConnectionDispose(thru) == 0, "dispose")
_ = receive(thruSource, [0x90, 60, 100])
settle()
check(thruInbox.count == 0, "a disposed connection routes nothing")
check(MIDIThruConnectionDispose(thru) == -50, "disposing twice")
check(MIDIThruConnectionCreate(nil, Data([1, 2]) as CFData, &thru) == -50, "short parameters are refused")

// MARK: Setup

var device: MIDIDeviceRef = 0
check(MIDIExternalDeviceCreate("Synth" as CFString, "Maker" as CFString, "S1" as CFString, &device) == 0, "external device")
check(MIDIGetNumberOfExternalDevices() == 1 && MIDIGetExternalDevice(0) == device, "external devices are listed apart")
var newEntity: MIDIEntityRef = 0
check(MIDIDeviceNewEntity(device, "MIDI" as CFString, ._1_0, false, 2, 1, &newEntity) == 0, "new entity")
check(MIDIEntityGetNumberOfSources(newEntity) == 2 && MIDIEntityGetNumberOfDestinations(newEntity) == 1, "entity endpoints")
var externalType: MIDIObjectType = .other
var externalObject: MIDIObjectRef = 0
check(MIDIObjectFindByUniqueID(integer(MIDIEntityGetSource(newEntity, 0), kMIDIPropertyUniqueID) ?? 0, &externalObject, &externalType) == 0 && externalType == .externalSource, "external endpoint type")
check(MIDIEntityAddOrRemoveEndpoints(newEntity, 1, 3) == 0 && MIDIEntityGetNumberOfSources(newEntity) == 1 && MIDIEntityGetNumberOfDestinations(newEntity) == 3, "change endpoint counts")
check(MIDIDeviceRemoveEntity(device, newEntity) == 0 && MIDIDeviceGetNumberOfEntities(device) == 0, "remove entity")
check(MIDISetupRemoveExternalDevice(device) == 0 && MIDIGetNumberOfExternalDevices() == 0, "remove external device")

// MARK: Disposal

removed = []
check(MIDIEndpointDispose(virtualSource) == 0, "dispose virtual source")
check(wait { removed.contains(virtualSource) }, "removal is announced")
check(MIDIEndpointDispose(virtualSource) == -50, "disposing twice")
check(MIDIGetNumberOfSources() == sourcesBefore + 1, "the source is gone (thru source remains)")
if !noMIDI { check(mockHasEndpoint(100) == 0, "the platform's endpoint is destroyed") }
check(MIDIPortDispose(loopPort) == 0 && MIDIPortDispose(loopPort) == -50, "port dispose twice")
check(MIDIClientDispose(client) == 0, "dispose client")
check(MIDIClientDispose(client) == -50, "dispose client twice")
check(MIDIGetNumberOfDestinations() == (noMIDI ? 0 : 1), "a client's endpoints go with it")

print(failures == 0 ? "ok: \(checks) checks passed" : "\(failures) of \(checks) checks failed")
exit(failures == 0 ? 0 : 1)
