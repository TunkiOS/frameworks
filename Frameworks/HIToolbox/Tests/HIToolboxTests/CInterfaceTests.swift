import CoreFoundation
import HIToolbox
import HIToolboxHeaders
import Testing

// HIToolbox's C interface as a program sees it, on every platform the package builds.

// The status codes the tests expect, from the SDK's MacErrors.h.
private let noError: OSStatus = 0
private let unimplemented: OSStatus = -4
private let parameterNotFound = OSStatus(eventParameterNotFoundErr)

private func code(_ text: String) -> UInt32 {
    text.utf8.reduce(0) { $0 << 8 | UInt32($1) }
}

@Test func eventKeepsClassKindTimeAndParameters() throws {
    var event: EventRef?
    #expect(CreateEvent(nil, code("test"), 42, 12, EventAttributes(kEventAttributeNone), &event) == noError)
    let created = try #require(event)
    #expect(GetEventClass(created) == code("test"))
    #expect(GetEventKind(created) == 42)
    #expect(GetEventTime(created) == 12)
    #expect(GetEventRetainCount(created) == 1)

    var input: UInt32 = 0x1122_3344
    #expect(SetEventParameter(created, code("data"), code("magn"), 4, &input) == noError)
    var output: UInt32 = 0
    var type: EventParamType = 0
    var size: UInt = 0
    #expect(GetEventParameter(created, code("data"), code("magn"), &type, 4, &size, &output) == noError)
    #expect(type == code("magn") && size == 4 && output == input)
    #expect(GetEventParameter(created, code("miss"), code("magn"), nil, 0, &size, nil) == parameterNotFound)
    ReleaseEvent(created)
}

@Test func eventQueueReturnsPostedEvent() throws {
    var event: EventRef?
    #expect(CreateEvent(nil, code("queu"), 7, 0, EventAttributes(kEventAttributeNone), &event) == noError)
    let posted = try #require(event)
    // ReceiveNextEvent reads the calling thread's queue, and tests may run off the main thread.
    let queue = GetCurrentEventQueue()
    #expect(PostEventToQueue(queue, posted, EventPriority(kEventPriorityStandard)) == noError)
    #expect(IsEventInQueue(queue, posted))
    var spec = EventTypeSpec(eventClass: code("queu"), eventKind: 7)
    var received: EventRef?
    #expect(ReceiveNextEvent(1, &spec, kEventDurationNoWait, true, &received) == noError)
    #expect(received == posted)
    #expect(!IsEventInQueue(queue, posted))
    ReleaseEvent(received)
    ReleaseEvent(posted)
}

@Test func unwrittenStatusRoutinesReturnUnimplemented() {
    #expect(AEProcessEvent(nil) == unimplemented)
}

@Test func exportedConstantsHoldTheirValues() throws {
    #expect(kHIViewWindowContentID.signature == code("wind"))
    #expect(kHIViewWindowContentID.id == 1)
    #expect(kHIViewMenuContentID.signature == code("menu"))
    #expect(kHIToolboxVersionNumber > 0)
    let name = try #require(kHIObjectInitParamUserName)
    var buffer = [CChar](repeating: 0, count: 32)
    #expect(CFStringGetCString(name, &buffer, buffer.count, CFStringBuiltInEncodings.UTF8.rawValue))
    #expect(String(cString: buffer) == "username")
}
