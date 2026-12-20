import HIToolboxPrivate
import CoreFoundation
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

@Test func eventLoopTimerCanSuspendReactivateAndRemoveItself() {
    let loop = HIToolboxPrivate.EventLoop()
    var count = 0
    let timer = loop.makeTimer(delay: -1, interval: 0) { timer in
        count += 1
        if count == 2 { #expect(timer.remove()) }
        loop.quit()
    }
    loop.installTimer(timer)
    #expect(!loop.run(timeout: 0.01))
    #expect(count == 0)
    #expect(timer.reschedule(after: 0))
    #expect(loop.run(timeout: 0.5))
    #expect(count == 1)
    #expect(!loop.run(timeout: 0.01))
    #expect(timer.reschedule(after: 0.01))
    #expect(loop.run(timeout: 0.5))
    #expect(count == 2)
    #expect(!timer.reschedule(after: 0))
}

@Test func eventLoopTimerCanPostMatchingEvents() {
    let loop = HIToolboxPrivate.EventLoop()
    let type = EventType(eventClass: "test", kind: 2)
    let event = EventReference(CarbonEvent(type: type, time: 0))
    let timer = loop.makeTimer(delay: 0.01, interval: 0) { timer in
        #expect(loop.post(event, priority: .standard))
        #expect(timer.remove())
    }
    loop.installTimer(timer)
    if case .event(let received) = loop.receive(matching: [type], timeout: 0.5, pull: true) {
        #expect(received === event)
        received.release()
    } else {
        Issue.record("Expected the timer to post a matching event")
    }
}

@Test func coreFoundationRunLoopServicesCarbonTimers() {
    let loop = HIToolboxPrivate.EventLoop()
    #expect(loop.runLoop === CFRunLoopGetCurrent())
    var fired = false
    let timer = loop.makeTimer(delay: 0.01, interval: 0) { timer in
        fired = true
        #expect(timer.remove())
    }
    loop.installTimer(timer)
    #if canImport(Darwin)
    CFRunLoopRunInMode(.defaultMode, 0.05, false)
    #else
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.05, false)
    #endif
    #expect(fired)
}
