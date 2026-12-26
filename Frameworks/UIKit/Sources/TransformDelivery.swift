import Foundation
import CoreGraphics

/// One step of a trackpad's pinch and turn, as its event carries it.
struct TransformStep {
    var location: CGPoint
    /// The factor the size changes by in this step.
    var scale: CGFloat
    /// The angle turned in this step, in radians, clockwise being positive.
    var rotation: CGFloat
    var phase: UITouch.Phase
}

/// A recognizer a trackpad's pinch and turn drive without touches.
@MainActor protocol TransformRecognizing: UIGestureRecognizer {
    /// Goes on by a step; the first change of its kind begins the gesture.
    func transform(by step: TransformStep, seconds: TimeInterval)
}

/// Hands transform events to the pinch and rotation recognizers under the pointer.
@MainActor
enum TransformDelivery {
    private struct Session {
        let window: UIWindow
        let recognizers: [any TransformRecognizing]
        var latest: TimeInterval
    }

    private static var session: Session?

    /// The window a step belongs to wherever the pointer is: that of the gesture it goes on with or ends.
    static func window(goingOnWith step: TransformStep) -> UIWindow? { step.phase == .began ? nil : session?.window }

    /// Takes one step. A gesture goes on until a step ends it or another begins, wherever the pointer is by now.
    static func deliver(_ step: TransformStep, event: UIEvent, in window: UIWindow) {
        if step.phase == .began || session.map({ $0.window !== window }) ?? false { end(cancelled: false) }
        if session == nil {
            guard step.phase == .began || step.phase == .moved else { return }
            session = Session(window: window, recognizers: start(step, event: event, in: window), latest: event.timestamp)
        }
        guard let current = session else { return }
        let seconds = event.timestamp - current.latest
        session?.latest = event.timestamp
        for recognizer in current.recognizers where recognizer.isEnabled {
            recognizer.record.lastModifiers = event.modifierFlags
            if step.scale != 1 || step.rotation != 0 { recognizer.transform(by: step, seconds: seconds) }
        }
        GestureEngine.settle(event: nil)
        if step.phase == .ended || step.phase == .cancelled { end(cancelled: step.phase == .cancelled) }
    }

    /// The recognizers of the view at the location and of the views above it that are enabled and accept the event.
    private static func start(_ step: TransformStep, event: UIEvent, in window: UIWindow) -> [any TransformRecognizing] {
        var found: [any TransformRecognizing] = []
        var current = window.hitTest(step.location, with: event)
        while let view = current {
            for gesture in view.record.gestures where gesture.isEnabled && gesture.state == .possible && gesture.record.isIdle {
                if let recognizer = gesture as? any TransformRecognizing, GestureEngine.accepts(event, gesture) { found.append(recognizer) }
            }
            current = view.superview
        }
        for recognizer in found {
            recognizer.record.scrolling = true
            recognizer.record.lastCentroid = step.location
            GestureEngine.join(recognizer)
        }
        return found
    }

    private static func end(cancelled: Bool) {
        guard let current = session else { return }
        session = nil
        for recognizer in current.recognizers {
            let going = recognizer.state == .began || recognizer.state == .changed
            recognizer.state = going ? (cancelled ? .cancelled : .ended) : .failed
            recognizer.record.scrolling = false
        }
        GestureEngine.settle(event: nil)
        GestureEngine.finish()
    }
}

extension UIPinchGestureRecognizer: TransformRecognizing {
    @nonobjc func transform(by step: TransformStep, seconds: TimeInterval) {
        guard step.scale != 1, step.scale > 0 else { return }
        multiply(by: step.scale, seconds: seconds)
        state = state == .possible ? .began : .changed
    }
}

extension UIRotationGestureRecognizer: TransformRecognizing {
    @nonobjc func transform(by step: TransformStep, seconds: TimeInterval) {
        guard step.rotation != 0 else { return }
        turn(by: step.rotation, seconds: seconds)
        state = state == .possible ? .began : .changed
    }
}
