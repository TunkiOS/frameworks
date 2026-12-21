import Testing
@testable import MobileDevicePrivate

@Test func lockdownStatusesMapToMobileDeviceErrors() {
    #expect(AMDError.error(forLockdownStatus: 0) == 0)
    #expect(AMDError.error(forLockdownStatus: -1) == AMDError.invalidArgument)
    #expect(AMDError.error(forLockdownStatus: -17) == AMDError.passwordProtected)
    #expect(AMDError.error(forLockdownStatus: -26) == AMDError.startService)
    #expect(AMDError.error(forLockdownStatus: -256) == AMDError.undefined)
    #expect(UInt32(bitPattern: AMDError.notConnected) == 0xE800_000B)
}

@Test func afcStatusesAreOffsetFromTheBase() {
    #expect(AMDError.error(forAFCStatus: 0) == 0)
    #expect(AMDError.error(forAFCStatus: 8) == 0xE800_4008)
    #expect(AMDError.text(for: AMDError.undefined) == "MobileDevice error 0xe8000001")
}

@Test func afcRequestLayout() {
    let bytes = AFCWire.request(operation: AFCWire.Operation.readDirectory, packet: 7, payload: AFCWire.path("/a"), data: [9, 9])
    #expect(Array(bytes.prefix(8)) == Array("CFA6LPAA".utf8))
    #expect(AFCWire.word(in: bytes, at: 8) == 40 + 3 + 2)
    #expect(AFCWire.word(in: bytes, at: 16) == 40 + 3)
    #expect(AFCWire.word(in: bytes, at: 24) == 7)
    #expect(AFCWire.word(in: bytes, at: 32) == 3)
    #expect(Array(bytes[40...]) == [0x2F, 0x61, 0, 9, 9])
}

@Test func afcReplyHeaderAndBody() {
    let body: [UInt8] = Array("model\0iPhone\0blocks\0".utf8)
    var packet = AFCWire.tag + AFCWire.word(40 + UInt64(body.count)) + AFCWire.word(40 + UInt64(body.count)) + AFCWire.word(3) + AFCWire.word(AFCWire.Reply.data)
    packet += body
    let header = AFCWire.replyHeader(packet)
    #expect(header?.packet == 3)
    #expect(header?.code == AFCWire.Reply.data)
    #expect(header?.bodyLength == body.count)
    let strings = AFCWire.strings(in: body)
    #expect(strings == ["model", "iPhone", "blocks"])
    #expect(AFCWire.pairs(strings).count == 1)
    #expect(AFCWire.replyHeader([1, 2, 3]) == nil)
    #expect(AFCWire.replyHeader(Array("XXXXXXXX".utf8) + [UInt8](repeating: 0, count: 32)) == nil)
}

@Test func notificationProxyFramesRoundTrip() throws {
    let framed = try #require(NotificationProxyWire.frame(command: "PostNotification", name: "com.example.ping"))
    var reader = NotificationProxyWire.FrameReader()
    reader.append(Array(framed.prefix(10)))
    #expect(reader.next() == nil)
    reader.append(Array(framed.dropFirst(10)))
    let body = try #require(try reader.next()?.get())
    #expect(NotificationProxyWire.decode(body) == NotificationProxyWire.Message(command: "PostNotification", name: "com.example.ping"))
    #expect(reader.next() == nil)
}

@Test func notificationProxyRejectsImplausibleLengths() {
    var reader = NotificationProxyWire.FrameReader()
    reader.append([0, 0, 0, 0])
    #expect(reader.next() == .failure(.badLength(0)))
    #expect(NotificationProxyWire.decode([1, 2, 3]) == nil)
}

@Test func deviceEvents() {
    #expect(DeviceEvents.message(forEvent: 1) == DeviceEvents.Message.connected)
    #expect(DeviceEvents.message(forEvent: 2) == DeviceEvents.Message.disconnected)
    #expect(DeviceEvents.message(forEvent: 3) == nil)
    #expect(DeviceEvents.interfaceType(forConnection: 2) == 2)
    #expect(DeviceEvents.interfaceType(forConnection: 1) == 1)
    let table = DeviceEvents.applicationTable([["CFBundleIdentifier": "a.b"], ["Other": 1], "x"])
    #expect(Array(table.keys) == ["a.b"])
}
