#if os(macOS)
import Foundation

@objc @implementation
extension NSEvent {
    /// Makes an application-defined event with every detail zero.
    @objc override init() { super.init() }

    /// The kind of event; a plain event is application-defined.
    @objc var type: NSEvent.EventType { .applicationDefined }
    /// The modifier keys held; none here.
    @objc var modifierFlags: NSEvent.ModifierFlags { [] }
    /// When the event happened, in seconds since the system started.
    @objc var timestamp: TimeInterval { 0 }
    /// The window the event is for, by number; zero means none.
    @objc var windowNumber: Int { 0 }

    /// The clicks in a mouse sequence.
    @objc var clickCount: Int { 0 }
    /// The mouse button, zero for the primary one.
    @objc var buttonNumber: Int { 0 }
    /// The running count of mouse events.
    @objc var eventNumber: Int { 0 }
    /// The pressure of a mouse or pen.
    @objc var pressure: Float { 0 }
    /// The pointer's place in its window.
    @objc var locationInWindow: NSPoint { NSPoint() }

    /// The movement along the first axis.
    @objc var deltaX: CGFloat { 0 }
    /// The movement along the second axis.
    @objc var deltaY: CGFloat { 0 }
    /// The movement along the third axis.
    @objc var deltaZ: CGFloat { 0 }
    /// Whether the scrolling deltas are in pixels.
    @objc var hasPreciseScrollingDeltas: Bool { false }
    /// The scroll distance along the first axis.
    @objc var scrollingDeltaX: CGFloat { 0 }
    /// The scroll distance along the second axis.
    @objc var scrollingDeltaY: CGFloat { 0 }
    /// The phase of the momentum after a scroll.
    @objc var momentumPhase: NSEvent.Phase { [] }
    /// Whether the user reversed the scroll direction in the settings.
    @objc(directionInvertedFromDevice) var isDirectionInvertedFromDevice: Bool { @objc(isDirectionInvertedFromDevice) get { false } }
    /// The phase of a gesture or scroll.
    @objc var phase: NSEvent.Phase { [] }

    /// What a key event typed, with modifiers applied.
    @objc var characters: String? { nil }
    /// What a key event types without modifiers other than shift.
    @objc var charactersIgnoringModifiers: String? { nil }
    /// Whether a key event is an automatic repeat.
    @objc(ARepeat) var isARepeat: Bool { @objc(isARepeat) get { false } }
    /// The hardware key code of a key event.
    @objc var keyCode: UInt16 { 0 }

    /// The refinement of the kind; zero for a plain event.
    @objc var subtype: NSEvent.EventSubtype { NSEvent.EventSubtype(rawValue: 0)! }

    /// The first word of data of an application or system event.
    @objc var data1: Int { 0 }
    /// The second word of data of an application or system event.
    @objc var data2: Int { 0 }

    /// For enter and exit events, the tracking area that reported it; none here.
    @objc var trackingArea: NSTrackingArea? { nil }

    /// The change in scale of a magnify gesture.
    @objc var magnification: CGFloat { 0 }
    /// The change in angle of a rotate gesture, in degrees.
    @objc var rotation: Float { 0 }

    /// A mouse event; see the header.
    @objc(mouseEventWithType:location:modifierFlags:timestamp:windowNumber:context:eventNumber:clickCount:pressure:)
    class func mouseEvent(with type: NSEvent.EventType, location: NSPoint, modifierFlags flags: NSEvent.ModifierFlags, timestamp time: TimeInterval, windowNumber wNum: Int, context unusedPassNil: NSGraphicsContext?, eventNumber eNum: Int, clickCount cNum: Int, pressure: Float) -> NSEvent? {
        let accepted: [NSEvent.EventType] = [.leftMouseDown, .leftMouseUp, .rightMouseDown, .rightMouseUp, .otherMouseDown, .otherMouseUp, .leftMouseDragged, .rightMouseDragged, .otherMouseDragged, .mouseMoved]
        guard accepted.contains(type) else { return nil }
        let event = StoredEvent()
        event.kind = type; event.point = location; event.flags = flags; event.time = time
        event.number = wNum; event.sequence = eNum; event.clicks = cNum; event.force = pressure
        return event
    }

    /// A key event; see the header.
    @objc(keyEventWithType:location:modifierFlags:timestamp:windowNumber:context:characters:charactersIgnoringModifiers:isARepeat:keyCode:)
    class func keyEvent(with type: NSEvent.EventType, location: NSPoint, modifierFlags flags: NSEvent.ModifierFlags, timestamp time: TimeInterval, windowNumber wNum: Int, context unusedPassNil: NSGraphicsContext?, characters keys: String, charactersIgnoringModifiers ukeys: String, isARepeat flag: Bool, keyCode code: UInt16) -> NSEvent? {
        guard [.keyDown, .keyUp, .flagsChanged].contains(type) else { return nil }
        let event = StoredEvent()
        event.kind = type; event.point = location; event.flags = flags; event.time = time
        event.number = wNum; event.keys = type == .flagsChanged ? nil : keys
        event.plainKeys = type == .flagsChanged ? nil : ukeys
        event.repeated = flag; event.code = code
        return event
    }

    /// An event of the other kinds; see the header.
    @objc(otherEventWithType:location:modifierFlags:timestamp:windowNumber:context:subtype:data1:data2:)
    class func otherEvent(with type: NSEvent.EventType, location: NSPoint, modifierFlags flags: NSEvent.ModifierFlags, timestamp time: TimeInterval, windowNumber wNum: Int, context unusedPassNil: NSGraphicsContext?, subtype: Int16, data1 d1: Int, data2 d2: Int) -> NSEvent? {
        guard [.appKitDefined, .systemDefined, .applicationDefined, .periodic].contains(type) else { return nil }
        let event = StoredEvent()
        event.kind = type; event.point = location; event.flags = flags; event.time = time
        event.number = wNum; event.sub = subtype; event.first = d1; event.second = d2
        return event
    }
}

/// An event that keeps the details it was made with.
final class StoredEvent: NSEvent {
    var kind: NSEvent.EventType = .applicationDefined
    var point = NSPoint()
    var flags: NSEvent.ModifierFlags = []
    var time: TimeInterval = 0
    var number = 0
    var sequence = 0
    var clicks = 0
    var force: Float = 0
    var keys: String?
    var plainKeys: String?
    var repeated = false
    var code: UInt16 = 0
    var sub: Int16 = 0
    var first = 0
    var second = 0
    var trackNumber = 0
    var user: UnsafeMutableRawPointer?

    override init() { super.init() }

    /// Never reached: archives name NSEvent, whose decoding makes the event through a factory.
    required init?(coder: NSCoder) { nil }

    override var type: NSEvent.EventType { kind }
    override var locationInWindow: NSPoint { point }
    override var modifierFlags: NSEvent.ModifierFlags { flags }
    override var timestamp: TimeInterval { time }
    override var windowNumber: Int { number }
    override var eventNumber: Int { sequence }
    override var clickCount: Int { clicks }
    override var pressure: Float { force }
    override var characters: String? { keys }
    override var charactersIgnoringModifiers: String? { plainKeys }
    override var isARepeat: Bool { repeated }
    override var keyCode: UInt16 { code }
    override var subtype: NSEvent.EventSubtype { NSEvent.EventSubtype(rawValue: sub) ?? NSEvent.EventSubtype(rawValue: 0)! }
    override var data1: Int { first }
    override var data2: Int { second }
    override var trackingNumber: Int { trackNumber }
    override var userData: UnsafeMutableRawPointer? { user }
}
#endif
