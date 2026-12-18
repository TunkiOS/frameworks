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
    @objc var deltaX: Double { 0 }
    /// The movement along the second axis.
    @objc var deltaY: Double { 0 }
    /// The movement along the third axis.
    @objc var deltaZ: Double { 0 }
    /// Whether the scrolling deltas are in pixels.
    @objc var hasPreciseScrollingDeltas: Bool { false }
    /// The scroll distance along the first axis.
    @objc var scrollingDeltaX: Double { 0 }
    /// The scroll distance along the second axis.
    @objc var scrollingDeltaY: Double { 0 }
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

    /// The first word of data of an application or system event.
    @objc var data1: Int { 0 }
    /// The second word of data of an application or system event.
    @objc var data2: Int { 0 }

    /// The change in scale of a magnify gesture.
    @objc var magnification: Double { 0 }
    /// The change in angle of a rotate gesture, in degrees.
    @objc var rotation: Float { 0 }
}
