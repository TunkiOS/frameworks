import Testing
import GraphiteCore
import GraphiteEvents
@testable import HIToolboxPrivate

@Suite struct ClassicEventsTests {

    private func record(_ event: CarbonEvent, buttonDown: Bool = false) -> ClassicEvent? {
        ClassicEventConversion.record(event, ticks: 77, mouse: Point(v: 1, h: 2), buttonDown: buttonDown, modifiers: 0)
    }

    private func bytes<T>(_ value: T) -> [UInt8] { withUnsafeBytes(of: value) { Array($0) } }

    @Test func masksSelectKinds() {
        #expect(ClassicEventConversion.mask(0xFFFF, selects: ClassicEventKind.keyDown))
        #expect(!ClassicEventConversion.mask(1 << 1, selects: ClassicEventKind.keyDown))
        #expect(ClassicEventConversion.mask(0x0400, selects: ClassicEventKind.highLevel))
        #expect(!ClassicEventConversion.mask(0xFBFF, selects: ClassicEventKind.highLevel))
    }

    @Test func keysCarryTheirCodeAndCharacter() throws {
        var event = CarbonEvent(type: EventType(eventClass: "keyb", kind: 1), time: 0)
        event.setParameter("kcod", type: "magn", bytes: bytes(UInt32(0x24)))
        event.setParameter("kchr", type: "TEXT", bytes: [13])
        event.setParameter("kmod", type: "magn", bytes: bytes(UInt32(0x0100)))
        let made = try #require(record(event))
        #expect(made.what == ClassicEventKind.keyDown)
        #expect(made.message == 0x240D)
        #expect(made.modifiers == 0x0100 | ClassicEventConversion.buttonUp)
        #expect(made.when == 77)
        #expect(made.where_ == Point(v: 1, h: 2))
        var repeated = event
        repeated.type = EventType(eventClass: "keyb", kind: 2)
        #expect(record(repeated)?.what == ClassicEventKind.autoKey)
    }

    @Test func mouseButtonsSetBtnState() throws {
        var down = CarbonEvent(type: EventType(eventClass: "mous", kind: 1), time: 0)
        down.setParameter("mloc", type: "hipt", bytes: bytes(Double(30.6)) + bytes(Double(40.2)))
        let made = try #require(record(down))
        #expect(made.what == ClassicEventKind.mouseDown)
        #expect(made.where_ == Point(v: 40, h: 30))
        #expect(made.modifiers & ClassicEventConversion.buttonUp == 0)
        let up = CarbonEvent(type: EventType(eventClass: "mous", kind: 2), time: 0)
        #expect(record(up, buttonDown: true)?.modifiers == ClassicEventConversion.buttonUp)
        var floats = CarbonEvent(type: EventType(eventClass: "mous", kind: 5), time: 0)
        floats.setParameter("mloc", type: "hipt", bytes: bytes(Float(5)) + bytes(Float(6)))
        #expect(record(floats)?.where_ == Point(v: 6, h: 5))
        #expect(record(floats)?.message == ClassicEventConversion.mouseMovedMessage)
    }

    @Test func windowsAndTheApplication() throws {
        var activated = CarbonEvent(type: EventType(eventClass: "wind", kind: 5), time: 0)
        activated.setParameter("----", type: "wind", bytes: bytes(UInt(0x1234)))
        let made = try #require(record(activated))
        #expect(made.what == ClassicEventKind.activate && made.message == 0x1234)
        #expect(made.modifiers & ClassicEventConversion.activeFlag != 0)
        let resumed = CarbonEvent(type: EventType(eventClass: "appl", kind: 1), time: 0)
        #expect(record(resumed)?.message == ClassicEventConversion.suspendResumeMessage | ClassicEventConversion.resumeFlag)
        #expect(record(CarbonEvent(type: EventType(eventClass: "wind", kind: 1), time: 0)) == nil)
        #expect(record(CarbonEvent(type: EventType(eventClass: "cmds", kind: 1), time: 0)) == nil)
    }

    @Test func theSystemMaskStopsKeyUpsAtFirst() {
        let source = ClassicEventSource()
        #expect(!source.post(ClassicEvent(what: ClassicEventKind.keyUp)))
        #expect(source.post(ClassicEvent(what: ClassicEventKind.keyDown, message: 9)))
        #expect(source.post(ClassicEvent(what: ClassicEventKind.update)))
        source.systemMask = 0xFFFF
        #expect(source.post(ClassicEvent(what: ClassicEventKind.keyUp)))
        #expect(source.posted.next(mask: 1 << 3)?.message == 9)
    }
}
