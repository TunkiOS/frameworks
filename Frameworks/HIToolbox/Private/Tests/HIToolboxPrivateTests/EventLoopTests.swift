import HIToolboxPrivate
import Testing

@Test func eventLoopQueueKeepsReferences() throws {
    let loop = HIToolboxPrivate.EventLoop()
    let type = EventType(eventClass: "test", kind: 1)
    let event = EventReference(CarbonEvent(type: type, time: 20))
    #expect(loop.post(event, priority: .standard))
    if case .timedOut = loop.receive(matching: [EventType(eventClass: "test", kind: 2)], timeout: 0, pull: true) {
        #expect(loop.count == 1)
    } else {
        Issue.record("Unmatched event was received")
    }
    if case .event(let result) = loop.receive(matching: [type], timeout: 0, pull: false) {
        #expect(result === event)
        #expect(result.retainCount == 2)
    } else {
        Issue.record("Expected borrowed event")
    }
    if case .event(let result) = loop.receive(matching: [type], timeout: 0, pull: true) {
        result.release()
        #expect(event.retainCount == 1)
        #expect(loop.count == 0)
    } else {
        Issue.record("Expected pulled event")
    }
}

@Test func numericParameterCoercion() throws {
    let bytes = withUnsafeBytes(of: UInt32(42)) { Array($0) }
    let parameter = EventParameter(type: "magn", bytes: bytes)
    let converted = try #require(ParameterConversion.convert(parameter, to: "TEXT"))
    #expect(converted.bytes == Array("42".utf8))
    #expect(ParameterConversion.convert(parameter, to: "long")?.bytes == bytes)
}
