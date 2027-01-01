import Foundation

@objc @implementation
extension UIEvent {
    @nonobjc final let values = EventValues()

    /// Makes an event of no kind.
    ///
    /// QUIRK: its type is none of the declared ones, -1, and it has no touches, not an empty set of them; observed on Mac
    /// Catalyst 27.0, pinned by runObjectDefaultTests.
    @objc override init() {
        super.init()
        values.type = UIEvent.EventType(rawValue: -1)!
    }

    /// Makes a touch event of a time that carries the touches.
    @objc(_compatEventWithTouches:timestamp:)
    class func _compatEvent(withTouches touches: Set<UITouch>, timestamp: TimeInterval) -> UIEvent {
        let event = UIEvent()
        event.values.type = .touches
        event.values.touches = touches
        event.values.timestamp = timestamp
        return event
    }

    /// Makes a hover event of the pointer's or pen's touch.
    @objc(_compatHoverEventWithTouch:distance:) class func _compatHover(with touch: UITouch, distance: CGFloat) -> UIEvent {
        let event = UIEvent()
        event.values.type = .hover
        event.values.touches = [touch]
        event.values.timestamp = touch.timestamp
        event.values.hoverDistance = distance
        return event
    }

    /// Makes a scroll event; it carries no touches.
    @objc(_compatScrollEventWithWindowLocation:delta:discrete:phase:timestamp:)
    class func _compatScroll(withWindowLocation location: CGPoint, delta: CGPoint, discrete: Bool, phase: UITouch.Phase, timestamp: TimeInterval) -> UIEvent {
        let event = UIEvent()
        event.values.type = .scroll
        event.values.timestamp = timestamp
        event.values.scroll = ScrollStep(location: location, delta: delta, discrete: discrete, phase: phase)
        return event
    }

    /// Makes a step of a trackpad's pinch and turn; it carries no touches.
    @objc(_compatTransformEventWithWindowLocation:scale:rotation:phase:timestamp:)
    class func _compatTransform(withWindowLocation location: CGPoint, scale: CGFloat, rotation: CGFloat, phase: UITouch.Phase, timestamp: TimeInterval) -> UIEvent {
        let event = UIEvent()
        event.values.type = .transform
        event.values.timestamp = timestamp
        event.values.transform = TransformStep(location: location, scale: scale, rotation: rotation, phase: phase)
        return event
    }

    /// Makes an event of a motion that began, ended or was called off.
    @objc(_compatMotionEventWithSubtype:phase:timestamp:)
    class func _compatMotionEvent(with subtype: UIEvent.EventSubtype, phase: UITouch.Phase, timestamp: TimeInterval) -> UIEvent {
        let event = UIEvent()
        event.values.type = .motion
        event.values.subtype = subtype
        event.values.phase = phase
        event.values.timestamp = timestamp
        return event
    }

    /// Makes an event of a remote control's button.
    @objc(_compatRemoteControlEventWithSubtype:timestamp:)
    class func _compatRemoteControlEvent(with subtype: UIEvent.EventSubtype, timestamp: TimeInterval) -> UIEvent {
        let event = UIEvent()
        event.values.type = .remoteControl
        event.values.subtype = subtype
        event.values.timestamp = timestamp
        return event
    }

    /// Makes an event that corrects estimated properties of touches.
    @objc(_compatEstimationUpdateEventWithTouches:timestamp:)
    class func _compatEstimationUpdate(withTouches touches: Set<UITouch>, timestamp: TimeInterval) -> UIEvent {
        let event = _compatEvent(withTouches: touches, timestamp: timestamp)
        event.values.correctsEstimates = true
        return event
    }

    /// Sets the modifier keys and pointer buttons held.
    @objc(_compatSetModifierFlags:buttonMask:) func _compatSetModifierFlags(_ modifierFlags: UIKeyModifierFlags, buttonMask: UIEvent.ButtonMask) {
        values.modifiers = modifierFlags
        values.buttons = buttonMask
    }

    /// Gives a touch its finer samples and those expected next.
    @objc(_compatSetCoalescedTouches:predictedTouches:forTouch:)
    func _compatSetCoalescedTouches(_ coalescedTouches: [UITouch], predictedTouches: [UITouch], for touch: UITouch) {
        values.coalesced[ObjectIdentifier(touch)] = coalescedTouches
        values.predicted[ObjectIdentifier(touch)] = predictedTouches
    }

    /// The kind of event.
    @objc var type: UIEvent.EventType { values.type }
    /// Which motion or remote control button it is; `.none` for the other kinds.
    @objc var subtype: UIEvent.EventSubtype { values.subtype }
    /// When the event happened, in seconds since the system started.
    @objc var timestamp: TimeInterval { values.timestamp }

    /// The touches of a touch event, or the pointer's of a hover event; other kinds carry none.
    @objc var allTouches: Set<UITouch>? { type == .touches || type == .hover ? values.touches : nil }

    /// The touches that began in the window.
    @objc(touchesForWindow:) func touches(for window: UIWindow) -> Set<UITouch>? {
        allTouches.map { $0.filter { $0.window === window } }
    }

    /// The touches that began in the view.
    @objc(touchesForView:) func touches(for view: UIView) -> Set<UITouch>? {
        allTouches.map { $0.filter { $0.view === view } }
    }

    /// The samples of the touch since the last event, or only the touch itself when the event has no finer ones.
    ///
    /// QUIRK: nil for a touch that is not the event's, as are the predicted ones; observed on Mac Catalyst 27.0,
    /// pinned by runPencilTests.
    @objc(coalescedTouchesForTouch:) func coalescedTouches(for touch: UITouch) -> [UITouch]? {
        guard values.touches.contains(touch) else { return nil }
        return values.coalesced[ObjectIdentifier(touch)] ?? [touch]
    }

    /// The samples expected to follow, when whoever made the event predicted any.
    @objc(predictedTouchesForTouch:) func predictedTouches(for touch: UITouch) -> [UITouch]? {
        guard values.touches.contains(touch) else { return nil }
        return values.predicted[ObjectIdentifier(touch)] ?? []
    }

    /// The modifier keys held.
    @objc var modifierFlags: UIKeyModifierFlags { values.modifiers }

    /// The buttons the event's maker gave, else the primary button while a pointer touch is down; a finger or pen
    /// presses no button.
    @objc var buttonMask: UIEvent.ButtonMask {
        if let buttons = values.buttons { return buttons }
        let pressed = values.touches.contains { touch in
            touch.type == .indirectPointer && touch.phase != .ended && touch.phase != .cancelled
                && touch.phase != .regionEntered && touch.phase != .regionMoved && touch.phase != .regionExited
        }
        return pressed ? .primary : []
    }

    /// The touches of the event that are being delivered to the recognizer.
    @objc(touchesForGestureRecognizer:) func touches(for gesture: UIGestureRecognizer) -> Set<UITouch>? {
        let delivered = values.touches.filter { touch in touch.gestureState.recognizers.contains { $0 === gesture } }
        return delivered.isEmpty ? nil : delivered
    }
}

/// An event's values, in an object of their own.
final class EventValues {
    var type = UIEvent.EventType.touches
    var subtype = UIEvent.EventSubtype.none
    /// How far a motion is.
    var phase = UITouch.Phase.ended
    var touches: Set<UITouch> = []
    var timestamp: TimeInterval = 0
    var modifiers: UIKeyModifierFlags = []
    /// The pointer's buttons, when the event's maker gave them.
    var buttons: UIEvent.ButtonMask?
    var coalesced: [ObjectIdentifier: [UITouch]] = [:]
    var predicted: [ObjectIdentifier: [UITouch]] = [:]
    /// Whether the event only corrects estimated properties of its touches.
    var correctsEstimates = false
    /// A pen's height above the screen in a hover event.
    var hoverDistance: CGFloat = 0
    /// What a scroll event scrolls by.
    var scroll: ScrollStep?
    /// What a transform event changes.
    var transform: TransformStep?
}

/// One step of a scroll, as its event carries it.
struct ScrollStep {
    var location: CGPoint
    var delta: CGPoint
    var discrete: Bool
    var phase: UITouch.Phase
}
