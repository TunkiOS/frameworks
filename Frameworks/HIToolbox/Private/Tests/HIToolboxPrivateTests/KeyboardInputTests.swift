import HIToolboxPrivate
import Testing

// Spec: the Event Manager's keyboard answers, as recorded from the system
// Carbon on macOS 27.0.1 with black-box programs.

private func keyEvent(kind: UInt32, keyCode: UInt32, modifiers: UInt32? = nil) -> CarbonEvent {
    var event = CarbonEvent(type: EventType(eventClass: "keyb", kind: kind), time: 0)
    event.setParameter("kcod", type: "magn", bytes: withUnsafeBytes(of: keyCode) { Array($0) })
    if let modifiers { event.setParameter("kmod", type: "magn", bytes: withUnsafeBytes(of: modifiers) { Array($0) }) }
    return event
}

@Test func keyboardLayoutTypes() {
    // Observed: 1 ANSI, 4 ISO, 18 JIS, 0 and 10 unknown, the ANSI, ISO, JIS
    // cycle from 24, its breaks at 194 and 201, and nothing from 208 or below 0.
    let cases: [(Int16, GraphiteCore.FourCharCode)] = [
        (-1, KeyboardInput.unknown), (0, KeyboardInput.unknown), (1, KeyboardInput.ansi), (4, KeyboardInput.iso),
        (10, KeyboardInput.unknown), (18, KeyboardInput.jis), (19, KeyboardInput.unknown), (40, KeyboardInput.ansi),
        (41, KeyboardInput.iso), (42, KeyboardInput.jis), (82, KeyboardInput.ansi), (193, KeyboardInput.ansi),
        (194, KeyboardInput.jis), (200, KeyboardInput.jis), (201, KeyboardInput.jis), (204, KeyboardInput.ansi),
        (207, KeyboardInput.jis), (208, KeyboardInput.unknown), (259, KeyboardInput.unknown),
    ]
    for (type, layout) in cases {
        #expect(KeyboardInput.layoutType(keyboardType: type) == layout, "keyboard type \(type)")
    }
    // The keyboard reported without one to ask is an ANSI one.
    #expect(KeyboardInput.layoutType(keyboardType: Int16(KeyboardInput.defaultKeyboardType)) == KeyboardInput.ansi)
}

@Test func keyRepeatThresholds() {
    #expect(KeyboardInput.keyThreshold == 30)
    #expect(KeyboardInput.keyRepeatThreshold == 5)
}

@Test func userCancelEvents() {
    let command = KeyboardInput.commandKey
    // Escape, pressed or repeating, whatever the modifiers.
    #expect(KeyboardInput.isUserCancel(keyEvent(kind: 1, keyCode: 0x35)))
    #expect(KeyboardInput.isUserCancel(keyEvent(kind: 2, keyCode: 0x35, modifiers: KeyboardInput.optionKey)))
    #expect(!KeyboardInput.isUserCancel(keyEvent(kind: 3, keyCode: 0x35)))
    #expect(!KeyboardInput.isUserCancel(keyEvent(kind: 4, keyCode: 0x35)))
    // Command with the period key, or the keypad's; control does not matter.
    #expect(KeyboardInput.isUserCancel(keyEvent(kind: 1, keyCode: 47, modifiers: command)))
    #expect(KeyboardInput.isUserCancel(keyEvent(kind: 1, keyCode: 65, modifiers: command)))
    #expect(KeyboardInput.isUserCancel(keyEvent(kind: 1, keyCode: 47, modifiers: command | 0x1000)))
    // Shift or option turn the key into another character.
    #expect(!KeyboardInput.isUserCancel(keyEvent(kind: 1, keyCode: 47, modifiers: command | KeyboardInput.shiftKey)))
    #expect(!KeyboardInput.isUserCancel(keyEvent(kind: 1, keyCode: 47, modifiers: command | KeyboardInput.optionKey)))
    #expect(!KeyboardInput.isUserCancel(keyEvent(kind: 1, keyCode: 47)))
    #expect(!KeyboardInput.isUserCancel(keyEvent(kind: 3, keyCode: 47, modifiers: command)))
    // Only keyboard events count, and the character parameter is not read.
    var other = keyEvent(kind: 1, keyCode: 0x35)
    other.type = EventType(eventClass: "test", kind: 1)
    #expect(!KeyboardInput.isUserCancel(other))
    var period = CarbonEvent(type: EventType(eventClass: "keyb", kind: 1), time: 0)
    period.setParameter("kchr", type: "TEXT", bytes: [UInt8(ascii: ".")])
    #expect(!KeyboardInput.isUserCancel(period))
    // A key code given as a 16-bit integer is coerced.
    var short = CarbonEvent(type: EventType(eventClass: "keyb", kind: 1), time: 0)
    short.setParameter("kcod", type: "shor", bytes: withUnsafeBytes(of: Int16(0x35)) { Array($0) })
    #expect(KeyboardInput.isUserCancel(short))
}

@Test func commandCharacters() {
    func check(_ character: Character, keyCode: UInt32, modifiers: UInt16, _ test: Int16) -> Bool {
        KeyboardInput.isCommandCharacter(message: UInt32(character.asciiValue!) | keyCode << 8, modifiers: modifiers, test: test)
    }
    let period = Int16(UInt8(ascii: "."))
    #expect(check(".", keyCode: 47, modifiers: 0x100, period))
    #expect(!check(".", keyCode: 47, modifiers: 0x100, Int16(UInt8(ascii: ","))))
    // The key decides, not the character code, the kind or the command key.
    #expect(check("x", keyCode: 47, modifiers: 0, period))
    #expect(!check(".", keyCode: 0, modifiers: 0x100, period))
    // Shift is tried both ways; option changes the key's character.
    #expect(check("x", keyCode: 47, modifiers: 0x100, Int16(UInt8(ascii: ">"))))
    #expect(check("x", keyCode: 47, modifiers: 0x200, period))
    #expect(check("x", keyCode: 47, modifiers: 0x1000, period))
    #expect(check("x", keyCode: 47, modifiers: 0x400, period))
    #expect(!check("x", keyCode: 47, modifiers: 0x800, period))
    #expect(check("a", keyCode: 0, modifiers: 0x100, Int16(UInt8(ascii: "A"))))
    #expect(check("[", keyCode: 33, modifiers: 0, Int16(UInt8(ascii: "{"))))
    // Only the low byte of the test character counts.
    #expect(check("a", keyCode: 0, modifiers: 0, 0x161))
    #expect(!check("x", keyCode: 0x7F, modifiers: 0, Int16(UInt8(ascii: "x"))))
}

@Test func classicMasks() {
    let keyDown = EventType(eventClass: "keyb", kind: 1)
    let repeating = EventType(eventClass: "keyb", kind: 2)
    let keyUp = EventType(eventClass: "keyb", kind: 3)
    #expect(KeyboardInput.classicMask(0x0008, matches: keyDown))
    #expect(KeyboardInput.classicMask(0x0020, matches: repeating))
    #expect(KeyboardInput.classicMask(0x0010, matches: keyUp))
    #expect(!KeyboardInput.classicMask(0xFFFF, matches: EventType(eventClass: "keyb", kind: 4)))
    #expect(!KeyboardInput.classicMask(0xFFFF, matches: EventType(eventClass: "mous", kind: 1)))
    #expect(!KeyboardInput.classicMask(0, matches: keyDown))
}

private func post(_ loop: EventLoop, _ types: [EventType]) -> [EventReference] {
    types.map { type in
        let event = EventReference(CarbonEvent(type: type, time: 0))
        loop.post(event, priority: .standard)
        return event
    }
}

@Test func flushingClassicMasksStopsAtTheStopMask() {
    let loop = EventLoop()
    let events = post(loop, [EventType(eventClass: "mous", kind: 1), EventType(eventClass: "keyb", kind: 1),
                             EventType(eventClass: "keyb", kind: 2), EventType(eventClass: "keyb", kind: 3),
                             EventType(eventClass: "keyb", kind: 1)])
    loop.flushClassic(mask: 0xFFFF, stopMask: 0x0010)
    #expect(events.map(loop.contains) == [true, false, false, true, true])
    loop.flush()
}

@Test func userCancelLeavesOtherEvents() {
    let loop = EventLoop()
    let events = post(loop, [EventType(eventClass: "mous", kind: 1), EventType(eventClass: "wind", kind: 1),
                             EventType(eventClass: "keyb", kind: 1)])
    let cancel = EventReference(keyEvent(kind: 1, keyCode: 0x35))
    loop.post(cancel, priority: .standard)
    let after = post(loop, [EventType(eventClass: "keyb", kind: 1)])
    #expect(loop.takeUserCancel())
    #expect(events.map(loop.contains) == [false, true, false])
    #expect(!loop.contains(cancel))
    #expect(loop.contains(after[0]))
    #expect(!loop.takeUserCancel())
    loop.flush()
}

@Test func searchingTheQueue() {
    let loop = EventLoop()
    let events = post(loop, [EventType(eventClass: "qqqq", kind: 1), EventType(eventClass: "qqqq", kind: 2)])
    #expect(loop.first(matching: []) === events[0])
    #expect(loop.first(matching: [EventType(eventClass: "qqqq", kind: 2)]) === events[1])
    #expect(loop.first(matching: [EventType(eventClass: "zzzz", kind: 2)]) == nil)
    #expect(events[0].retainCount == 2)
    loop.remove { $0.event.type.kind == 1 }
    #expect(!loop.contains(events[0]) && loop.contains(events[1]))
    #expect(events[0].retainCount == 1)
    loop.flush()
}
