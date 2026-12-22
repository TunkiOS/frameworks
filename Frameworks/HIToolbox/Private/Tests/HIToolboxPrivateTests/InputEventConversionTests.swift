import HIToolboxPrivate
import Testing

// Spec: Carbon events made from Core Graphics input events, as recorded
// from CreateEventWithCGEvent on macOS 27.0.1 with black-box programs.

private func value<T>(_ event: CarbonEvent, _ name: GraphiteCore.FourCharCode, _: T.Type) -> T? {
    guard let bytes = event.parameter(name)?.bytes, bytes.count == MemoryLayout<T>.size else { return nil }
    return bytes.withUnsafeBytes { $0.loadUnaligned(as: T.self) }
}

@Test func inputEventTypes() {
    let expected: [UInt32: (GraphiteCore.FourCharCode, UInt32)] = [
        1: ("mous", 1), 2: ("mous", 2), 3: ("mous", 1), 4: ("mous", 2), 5: ("mous", 5), 6: ("mous", 6),
        7: ("mous", 6), 8: ("mous", 8), 9: ("mous", 9), 10: ("keyb", 1), 11: ("keyb", 3), 12: ("keyb", 4),
        19: ("appl", 2), 20: ("appl", 1), 22: ("mous", 10), 23: ("tblt", 1), 24: ("tblt", 2), 25: ("mous", 1),
        26: ("mous", 2), 27: ("mous", 6), 29: ("gest", 3),
    ]
    for type: UInt32 in [0...33, 0xFFFF...0xFFFF].joined() {
        let (eventClass, kind) = expected[type] ?? ("cgs ", type)
        #expect(InputEventConversion.type(of: InputEventFields(type: type)) == EventType(eventClass: eventClass, kind: kind))
    }
    #expect(InputEventConversion.type(of: InputEventFields(type: 10, autorepeat: true)).kind == 2)
    #expect(InputEventConversion.type(of: InputEventFields(type: 22, continuousScroll: true)).kind == 11)
}

@Test func modifierFlags() {
    #expect(InputEventConversion.modifiers(flags: 0x0010_0000) == 0x100)
    #expect(InputEventConversion.modifiers(flags: 0x0003_0000) == 0x600)
    #expect(InputEventConversion.modifiers(flags: 0x00AC_0000) == 0x3_1800)
    // The left and right device bits are not carried.
    #expect(InputEventConversion.modifiers(flags: 0x0004_2000) == 0x1000)
}

@Test func keyboardEventParameters() {
    let fields = InputEventFields(type: 10, timestamp: 2_000_000_000, flags: 0x0010_0000, keyCode: 47, keyboardType: 82,
                                  characters: [0x2E])
    let event = InputEventConversion.event(fields, attributes: 1)
    #expect(event.time == 2)
    #expect(event.attributes == 1)
    #expect(value(event, "kcod", UInt32.self) == 47)
    #expect(event.parameter("kchr")?.bytes == [0x2E])
    #expect(value(event, "kmod", UInt32.self) == 0x100)
    #expect(value(event, "kbdt", UInt32.self) == 82)
    #expect(event.parameter("kuni")?.bytes == [0x2E, 0])
    let flags = InputEventConversion.event(InputEventFields(type: 12, keyCode: 59), attributes: 0)
    #expect(flags.parameter("kbdt") == nil)
    #expect(flags.parameter("kchr")?.bytes == [0])
    #expect(KeyboardInput.isUserCancel(event))
}

@Test func mouseEventParameters() {
    let down = InputEventConversion.event(InputEventFields(type: 1, flags: 0x0003_0000, location: (5, 6), clickCount: 2), attributes: 0)
    #expect(value(down, "kmod", UInt32.self) == 0x600)
    #expect(down.parameter("mloc")?.type == "hipt")
    #expect(value(down, "ccnt", UInt32.self) == 2)
    #expect(value(down, "mbtn", UInt16.self) == 1)
    #expect(value(down, "chor", UInt32.self) == 1)
    #expect(down.parameter("mdta") == nil)
    let location = down.parameter("mloc")!.bytes.withUnsafeBytes { ($0.loadUnaligned(as: Double.self), $0.loadUnaligned(fromByteOffset: 8, as: Double.self)) }
    #expect(location == (5, 6))

    let other = InputEventConversion.event(InputEventFields(type: 25, buttonNumber: 2), attributes: 0)
    #expect(value(other, "mbtn", UInt16.self) == 3)
    let up = InputEventConversion.event(InputEventFields(type: 2), attributes: 0)
    #expect(value(up, "chor", UInt32.self) == 0)
    let moved = InputEventConversion.event(InputEventFields(type: 5, delta: (7, -8)), attributes: 0)
    #expect(moved.parameter("mbtn") == nil)
    #expect(moved.parameter("mdta")?.bytes.count == 16)

    let wheel = InputEventConversion.event(InputEventFields(type: 22, scroll: (3, -4)), attributes: 0)
    #expect(value(wheel, "mwdl", Int32.self) == 3)
    #expect(value(wheel, "mwax", UInt16.self) == 1)
    let sideways = InputEventConversion.event(InputEventFields(type: 22, scroll: (0, 5)), attributes: 0)
    #expect(value(sideways, "mwdl", Int32.self) == 5)
    #expect(value(sideways, "mwax", UInt16.self) == 0)
    let other2 = InputEventConversion.event(InputEventFields(type: 13), attributes: 0)
    #expect(other2.parameters.isEmpty)
}

@Test func attachmentsFollowTheEvent() {
    let attachments = InputEventAttachments()
    let event = EventReference(CarbonEvent(type: EventType(eventClass: "keyb", kind: 1), time: 0))
    let object = EventReference(CarbonEvent(type: EventType(eventClass: "obj ", kind: 0), time: 0))
    #expect(attachments.object(of: event) == nil)
    attachments.attach(object, to: event)
    #expect(attachments.object(of: event) === object)
    attachments.detach(event)
    #expect(attachments.object(of: event) == nil)
}
