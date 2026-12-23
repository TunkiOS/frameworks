import Foundation

@objc @implementation
extension UIEvent {
    @nonobjc private let touches = TouchList()
    @nonobjc private let time = EventTime()

    /// Makes a touch event with no subtype.
    @objc override init() { super.init() }

    /// Makes a touch event of a time that carries the touches.
    @objc(_compatEventWithTouches:timestamp:)
    class func _compatEvent(withTouches touches: Set<UITouch>, timestamp: TimeInterval) -> UIEvent {
        let event = UIEvent()
        event.touches.all = touches
        event.time.value = timestamp
        return event
    }

    /// The kind of event.
    @objc var type: UIEvent.EventType { .touches }
    /// The event's subtype, `.none` for most kinds.
    @objc var subtype: UIEvent.EventSubtype { .none }
    /// When the event happened, in seconds since the system started.
    @objc var timestamp: TimeInterval { time.value }

    /// The touches of a touch event; other kinds carry none.
    @objc var allTouches: Set<UITouch>? { type == .touches ? touches.all : nil }

    /// The touches that began in the window.
    @objc(touchesForWindow:) func touches(for window: UIWindow) -> Set<UITouch>? {
        allTouches.map { $0.filter { $0.window === window } }
    }

    /// The touches that began in the view.
    @objc(touchesForView:) func touches(for view: UIView) -> Set<UITouch>? {
        allTouches.map { $0.filter { $0.view === view } }
    }

    /// Only the touch itself: no finer samples are kept.
    @objc(coalescedTouchesForTouch:) func coalescedTouches(for touch: UITouch) -> [UITouch]? { [touch] }

    /// No prediction is made.
    @objc(predictedTouchesForTouch:) func predictedTouches(for touch: UITouch) -> [UITouch]? { [] }

    /// No keyboard state reaches events here.
    @objc var modifierFlags: UIKeyModifierFlags { [] }

    /// The primary button while a pointer touch is down; a finger or pen presses no button.
    @objc var buttonMask: UIEvent.ButtonMask {
        let pressed = touches.all.contains { touch in
            touch.type == .indirectPointer && touch.phase != .ended && touch.phase != .cancelled
                && touch.phase != .regionEntered && touch.phase != .regionMoved && touch.phase != .regionExited
        }
        return pressed ? .primary : []
    }

    /// The touches of the event that are being delivered to the recognizer.
    @objc(touchesForGestureRecognizer:) func touches(for gesture: UIGestureRecognizer) -> Set<UITouch>? {
        let delivered = touches.all.filter { touch in touch.gestureState.recognizers.contains { $0 === gesture } }
        return delivered.isEmpty ? nil : delivered
    }
}

/// A touch event's touches, in an object of their own.
final class TouchList { var all: Set<UITouch> = [] }
/// An event's time, in an object of their own.
final class EventTime { var value: TimeInterval = 0 }
