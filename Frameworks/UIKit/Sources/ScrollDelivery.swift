import Foundation
import CoreGraphics
import UIKitPrivate

/// Hands scroll events to the pan recognizers that take their kind, as a pan without touches.
@MainActor
enum ScrollDelivery {
    /// A scroll that is going on.
    private struct Session {
        let window: UIWindow
        let discrete: Bool
        let location: CGPoint
        let pans: [UIPanGestureRecognizer]
        var input = ScrollInput()
        var latest: TimeInterval
    }

    private static var session: Session?

    /// The window a step belongs to wherever the pointer is: that of the trackpad's scroll it goes on with or ends.
    /// Nil for a step that may start a scroll, and for a wheel's, which goes to the window under the pointer.
    static func window(goingOnWith step: ScrollStep) -> UIWindow? {
        guard let session, !session.discrete, !step.discrete, step.phase != .began else { return nil }
        return session.window
    }

    /// Takes one step of a scroll: it starts one when none is going on, and else goes on with it, wherever the
    /// pointer is by now.
    static func deliver(_ step: ScrollStep, event: UIEvent, in window: UIWindow) {
        let time = event.timestamp
        if let old = session {
            let starts = !step.discrete && step.phase == .began
            let rested = step.discrete && time - old.latest > ScrollInput.wheelRest
            if old.window !== window || old.discrete != step.discrete || starts || rested { end(at: rested ? old.latest + ScrollInput.wheelRest : time) }
        }
        if session == nil {
            guard step.discrete || step.phase == .began || step.phase == .moved else { return }
            session = Session(window: window, discrete: step.discrete, location: step.location,
                              pans: start(step, event: event, in: window), latest: time)
        }
        let ends = !step.discrete && (step.phase == .ended || step.phase == .cancelled)
        if !ends || step.delta != .zero { move(by: step.delta, at: time, modifiers: event.modifierFlags) }
        if ends { end(at: time, cancelled: step.phase == .cancelled) }
    }

    /// A wheel at rest ends its scroll.
    static func advance(to time: TimeInterval) {
        guard let session, session.discrete, time - session.latest >= ScrollInput.wheelRest else { return }
        GestureEngine.run { end(at: session.latest + ScrollInput.wheelRest) }
    }

    /// Ends the scroll going on, as a finger landing does.
    static func stop(at time: TimeInterval) { end(at: time) }

    /// The pan recognizers a scroll at the location drives: those of the view there and of the views above it that
    /// are enabled, take scrolls of the kind, and accept the event.
    private static func start(_ step: ScrollStep, event: UIEvent, in window: UIWindow) -> [UIPanGestureRecognizer] {
        var pans: [UIPanGestureRecognizer] = []
        var current = window.hitTest(step.location, with: event)
        while let view = current {
            for case let pan as UIPanGestureRecognizer in view.record.gestures where pan.isEnabled
                && ScrollInput.mask(Int(pan.allowedScrollTypesMask.rawValue), takes: step.discrete) && pan.state == .possible
                && GestureEngine.accepts(event, pan) {
                pans.append(pan)
            }
            current = view.superview
        }
        for pan in pans {
            pan.record.scrolling = true
            GestureEngine.join(pan)
            pan.scrollBegan(at: step.location)
        }
        return pans
    }

    private static func move(by delta: CGPoint, at time: TimeInterval, modifiers: UIKeyModifierFlags) {
        guard var current = session else { return }
        current.input.move(by: delta, at: time)
        current.latest = time
        session = current
        for pan in current.pans where pan.isEnabled {
            pan.record.lastModifiers = modifiers
            (pan as? ScrollViewPanGestureRecognizer)?.latestTime = time
            pan.scrollMoved(by: delta, velocity: current.input.velocity)
        }
        GestureEngine.settle(event: nil)
    }

    private static func end(at time: TimeInterval, cancelled: Bool = false) {
        guard let current = session else { return }
        // A wheel that came to rest did not move since its last step, so nothing coasts on from it.
        if current.discrete { move(by: .zero, at: time, modifiers: current.pans.first?.modifierFlags ?? []) }
        session = nil
        for pan in current.pans {
            pan.scrollEnded(cancelled: cancelled)
            pan.record.scrolling = false
        }
        GestureEngine.settle(event: nil)
        GestureEngine.finish()
    }
}
