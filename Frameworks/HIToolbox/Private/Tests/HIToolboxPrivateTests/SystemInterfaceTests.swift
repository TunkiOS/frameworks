import HIToolboxPrivate
import Testing

// Spec: presentation modes, mouse tracking, mouse position, commands, hot
// keys and the dispatcher's record, as recorded from the system Carbon on
// macOS 27.0.1 with black-box programs.

@Test func systemUIModeValidation() {
    let presentation = SystemUIPresentation()
    #expect(presentation.current == (0, 0))
    #expect(presentation.set(mode: 1, options: 0))
    #expect(presentation.current == (1, 0))
    #expect(presentation.set(mode: 3, options: 1))
    #expect(presentation.set(mode: 0, options: 8))
    #expect(presentation.current == (0, 8))
    #expect(presentation.set(mode: 4, options: 1 << 16))
    #expect(!presentation.set(mode: 5, options: 0))
    #expect(!presentation.set(mode: 0, options: 1 << 17))
    #expect(!presentation.set(mode: 2, options: .max))
    #expect(presentation.current == (4, 1 << 16))
}

@Test func mouseTrackingParameters() {
    #expect(MouseTracking.parameters("stic")! == (1.0 / 3.0, 6, 6))
    #expect(MouseTracking.parameters("prox")! == (0.125, 3, 3))
    #expect(MouseTracking.parameters("clho")! == (0.25, 0, 0))
    #expect(MouseTracking.parameters("drag")! == (0, 4, 4))
    #expect(MouseTracking.parameters("zzzz") == nil)
    #expect(MouseTracking.parameters(GraphiteCore.FourCharCode(0)) == nil)
}

@Test func mousePositionSpaces() {
    for space: UInt32 in 1...4 { #expect(MousePosition.location(space: space, global: (3, 4)) == (3, 4)) }
    #expect(MousePosition.location(space: 0, global: (3, 4)) == (0, 0))
    #expect(MousePosition.location(space: 99, global: (3, 4)) == (0, 0))
}

@Test func commandRouting() {
    let event = CommandEvent.make(command: [0, 0, 0, 0, 0x64, 0x63, 0x62, 0x61], time: 5)
    #expect(event.type == EventType(eventClass: "cmds", kind: 1))
    #expect(event.parameter("----")?.type == "hcmd")
    #expect(event.parameter("----")?.bytes.count == 8)
    #expect(CommandEvent.isDispatched(attributes: 0))
    for attributes: UInt32 in [1, 2, 4, 0x100] { #expect(!CommandEvent.isDispatched(attributes: attributes)) }
}

@Test func hotKeyRegistrations() throws {
    let hotKeys = HotKeys()
    let target = EventDispatchTarget()
    let first = try hotKeys.register(keyCode: 0x7A, modifiers: 0x1B00, signature: 0x7465_7374, identifier: 1,
                                     target: target, options: 0).get()
    #expect(throws: HotKeys.Failure.exists) {
        try hotKeys.register(keyCode: 0x7A, modifiers: 0x1B00, signature: 1, identifier: 2, target: target, options: 0).get()
    }
    #expect(throws: HotKeys.Failure.parameter) {
        try hotKeys.register(keyCode: 0x76, modifiers: 0, signature: 1, identifier: 2, target: target, options: 0x10).get()
    }
    _ = try hotKeys.register(keyCode: 0x78, modifiers: 0, signature: 1, identifier: 2, target: target,
                             options: HotKeys.exclusiveOption).get()

    var delivered: [UInt8] = []
    var kind: UInt32 = 0
    _ = target.install(key: EventHandlerKey(procedure: 1, userData: 0),
                       types: [EventType(eventClass: "keyb", kind: 5), EventType(eventClass: "keyb", kind: 6)]) { event, _ in
        delivered = event.event.parameter("----", type: "hkid")?.bytes ?? []
        kind = event.event.type.kind
        return .handled
    }
    #expect(hotKeys.deliver(keyCode: 0x7A, modifiers: 0x1B00, pressed: true, time: 1) == .handled)
    #expect(kind == 5)
    #expect(delivered == withUnsafeBytes(of: UInt32(0x7465_7374)) { Array($0) } + withUnsafeBytes(of: UInt32(1)) { Array($0) })
    #expect(hotKeys.deliver(keyCode: 0x7A, modifiers: 0x1B00, pressed: false, time: 1) == .handled)
    #expect(kind == 6)
    #expect(hotKeys.deliver(keyCode: 0x7A, modifiers: 0, pressed: true, time: 1) == .notHandled)

    let address = UnsafeRawPointer(Unmanaged.passUnretained(first).toOpaque())
    #expect(hotKeys.registration(at: address) === first)
    #expect(hotKeys.unregister(first))
    #expect(!hotKeys.unregister(first))
    #expect(hotKeys.registration(at: address) == nil)
    _ = try hotKeys.register(keyCode: 0x7A, modifiers: 0x1B00, signature: 1, identifier: 1, target: target, options: 0).get()
}

@Test func symbolicHotKeyModeStack() {
    let modes = SymbolicHotKeyModes()
    #expect(modes.mode == 0)
    let first = modes.push(1)
    #expect(first != 0)
    #expect(modes.mode == 1)
    let second = modes.push(2)
    #expect(second != first)
    #expect(modes.mode == 2)
    // Withdrawing a request under the newest leaves the mode alone.
    modes.pop(first)
    #expect(modes.mode == 2)
    modes.pop(second)
    #expect(modes.mode == 0)
    modes.pop(0)
    modes.pop(0x1234)
    #expect(modes.mode == 0)
}

@Test func dispatcherRecordsUserInput() {
    let record = UserInputRecord()
    var mouse = CarbonEvent(type: EventType(eventClass: "mous", kind: 1), time: 0, attributes: 1)
    mouse.setParameter("chor", type: "magn", bytes: withUnsafeBytes(of: UInt32(3)) { Array($0) })
    mouse.setParameter("kmod", type: "magn", bytes: withUnsafeBytes(of: UInt32(0x100)) { Array($0) })
    let reference = EventReference(mouse)
    #expect(record.currentEvent == nil && record.recordedButtons == nil)
    #expect(record.begin(reference))
    #expect(record.currentEvent === reference)
    // Buttons come from a chord; modifiers only from a modifiers-changed event.
    #expect(record.recordedButtons == 3)
    #expect(record.recordedModifiers == nil)
    record.end()
    #expect(record.currentEvent == nil)
    #expect(record.recordedButtons == 3)

    var plain = mouse
    plain.attributes = 0
    plain.setParameter("chor", type: "magn", bytes: withUnsafeBytes(of: UInt32(2)) { Array($0) })
    #expect(!record.begin(EventReference(plain)))
    #expect(record.recordedButtons == 3)

    var flags = CarbonEvent(type: EventType(eventClass: "keyb", kind: 4), time: 0, attributes: 1)
    flags.setParameter("kmod", type: "magn", bytes: withUnsafeBytes(of: UInt32(0x100)) { Array($0) })
    #expect(record.begin(EventReference(flags)))
    record.end()
    #expect(record.recordedModifiers == 0x100)
}

@Test func dispatcherPassesUnhandledEventsToTheApplication() {
    UserInputRecord.shared.reset()
    let type = EventType(eventClass: "disp", kind: 1)
    var seen: EventReference?
    let key = EventHandlerKey(procedure: 0xD15, userData: 0)
    let id = EventDispatchTarget.application.install(key: key, types: [type]) { _, _ in
        seen = UserInputRecord.shared.currentEvent
        return .handled
    }
    defer { _ = id.map { EventDispatchTarget.application.remove($0) } }
    let user = EventReference(CarbonEvent(type: type, time: 0, attributes: 1))
    #expect(EventDispatchTarget.dispatch(user) == .handled)
    #expect(seen === user)
    #expect(UserInputRecord.shared.currentEvent == nil)
    let other = EventReference(CarbonEvent(type: type, time: 0))
    #expect(EventDispatchTarget.dispatch(other) == .handled)
    #expect(seen == nil)
}

@Test func describingEvents() {
    var event = CarbonEvent(type: EventType(eventClass: "keyb", kind: 1), time: 2, attributes: 1)
    event.setParameter("kcod", type: "magn", bytes: [0x35, 0, 0, 0])
    let text = EventDescription.text(event, retainCount: 1)
    #expect(text.contains("'keyb' kind 1"))
    #expect(text.contains("'kcod' 'magn' (4 bytes) 35 00 00 00"))
    #expect(EventDescription.text(queue: []).hasPrefix("Event queue: 0 events"))
}
