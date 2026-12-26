import Foundation
import CoreGraphics

/// What the window needs to remember about a touch for the recognizers watching it, and for the view
/// that the recognizers may hold messages from.
final class GestureTouchState {
    /// The recognizers the touch goes to.
    var recognizers: [UIGestureRecognizer] = []
    /// Whether the view has been sent `touchesBegan`.
    var delivered = false
    /// Whether `touchesBegan` is held back until the recognizers that delay it have decided.
    var heldBegan = false
    /// Whether `touchesEnded` is held back in the same way.
    var heldEnded = false
    /// Whether the view has been told the touch is over, by cancellation or by its end.
    var closed = false
}

/// The part of gesture recognition that spans recognizers: which touches go to which recognizer, the
/// order in which recognizers wait for each other, the failure of those another recognizer prevents, and
/// the messages the view is held back from or cancelled in.
@MainActor
enum GestureEngine {
    private static var live: [WeakRecognizer] = []
    private static var tracked: [UITouch] = []
    /// How many touch deliveries or time steps are going on; outside of one, a state set directly is settled at once.
    private static var depth = 0

    /// Runs a step of delivery: settling waits until the outermost one is over.
    static func run(_ body: () -> Void) {
        depth += 1
        defer { depth -= 1 }
        body()
    }

    static var recognizers: [UIGestureRecognizer] { live.compactMap(\.value) }

    // MARK: Touches in

    /// Finds the recognizers a new touch goes to: those of the hit view and each view above it that are
    /// enabled, take the touch's type, and accept the event (asked of the recognizer, then its delegate)
    /// and then the touch (asked of the delegate).
    static func attach(_ touch: UITouch, hitView: UIView?, event: UIEvent? = nil) {
        var found: [UIGestureRecognizer] = []
        var current = hitView
        while let view = current {
            for recognizer in view.record.gestures where recognizer.record.enabled && !found.contains(where: { $0 === recognizer }) {
                // A hover recognizer follows the pointer, not touches.
                guard !(recognizer is UIHoverGestureRecognizer), takesType(of: touch, recognizer) else { continue }
                if let event {
                    guard accepts(event, recognizer) else { continue }
                }
                if recognizer.delegate?.gestureRecognizer?(recognizer, shouldReceive: touch) ?? true {
                    found.append(recognizer)
                }
            }
            current = view.superview
        }
        touch._compatSetGestureRecognizers(found)
        guard !found.isEmpty else { return }
        tracked.append(touch)
        found.forEach(join)
    }

    /// Makes the recognizer part of what is going on.
    static func join(_ recognizer: UIGestureRecognizer) {
        recognizer.record.inPlay = true
        if !live.contains(where: { $0.value === recognizer }) { live.append(WeakRecognizer(recognizer)) }
    }

    /// Whether the recognizer, then its delegate, accept the event.
    static func accepts(_ event: UIEvent, _ recognizer: UIGestureRecognizer) -> Bool {
        recognizer.shouldReceive(event) && recognizer.delegate?.gestureRecognizer?(recognizer, shouldReceive: event) ?? true
    }

    /// Finds the recognizers a new press goes to: those of each view up the chain from the press's responder
    /// that are enabled, take the press's type, and accept the event and then the press, as for a touch.
    ///
    /// QUIRK: the press's list of recognizers stays nil when there is none; observed on Mac Catalyst 27.0, pinned
    /// by runPressRecognizerTests.
    static func attach(_ press: UIPress, event: UIPressesEvent) {
        var found: [UIGestureRecognizer] = []
        var current = press.pressResponder
        while let responder = current {
            for recognizer in (responder as? UIView)?.record.gestures ?? [] where recognizer.record.enabled
                && recognizer.record.pressTypes.contains(where: { $0.intValue == press.pressType.rawValue })
                && accepts(event, recognizer)
                && recognizer.delegate?.gestureRecognizer?(recognizer, shouldReceive: press) ?? true {
                found.append(recognizer)
            }
            current = responder.next
        }
        press._compatSetGestureRecognizers(found.isEmpty ? nil : found)
        found.forEach(join)
    }

    /// Sends presses of one phase to the recognizers that follow them.
    static func feed(_ phase: UIPressPhase, _ presses: [UIPress], event: UIPressesEvent) {
        var order: [UIGestureRecognizer] = []
        for recognizer in presses.flatMap({ $0.recognizers ?? [] }) where !order.contains(where: { $0 === recognizer }) { order.append(recognizer) }
        for recognizer in order {
            let record = recognizer.record
            let own = presses.filter { press in
                press.recognizers?.contains { $0 === recognizer } ?? false && !record.ignoredPresses.contains(ObjectIdentifier(press))
            }
            record.lastModifiers = event.modifierFlags
            if phase == .began { record.presses.append(contentsOf: own) }
            if !own.isEmpty, record.enabled, record.view != nil {
                switch phase {
                case .began: recognizer.pressesBegan(Set(own), with: event)
                case .changed: recognizer.pressesChanged(Set(own), with: event)
                case .ended: recognizer.pressesEnded(Set(own), with: event)
                default: recognizer.pressesCancelled(Set(own), with: event)
                }
            }
            if phase == .ended || phase == .cancelled {
                record.presses.removeAll { press in presses.contains { $0 === press } }
                for press in presses { record.ignoredPresses.remove(ObjectIdentifier(press)) }
            }
        }
    }

    /// Whether the touch is of a type the recognizer takes, and, when it takes one type at a time, of the
    /// type of the touches it already has.
    static func takesType(of touch: UITouch, _ recognizer: UIGestureRecognizer) -> Bool {
        let type = touch.type.rawValue
        guard recognizer.record.touchTypes.contains(where: { $0.intValue == type }) else { return false }
        guard recognizer.requiresExclusiveTouchType else { return true }
        return recognizer.record.touches.allSatisfy { $0.type == touch.type }
    }

    /// Sends touches of one phase to the recognizers that follow them, each recognizer the touches it
    /// follows, in the order the recognizers first appear.
    static func feed(_ phase: UITouch.Phase, _ touches: [UITouch], event: UIEvent) {
        var order: [UIGestureRecognizer] = []
        var share: [ObjectIdentifier: [UITouch]] = [:]
        for touch in touches {
            for recognizer in touch.gestureState.recognizers where recognizer.record.enabled && recognizer.record.view != nil
                && !recognizer.record.ignored.contains(ObjectIdentifier(touch)) {
                let key = ObjectIdentifier(recognizer)
                if share[key] == nil { order.append(recognizer) }
                share[key, default: []].append(touch)
            }
        }
        // All have their new touches before the first hears of them: one without any would be left out of the gesture if
        // what the first does ends some other recognizer, and could then not be failed by it.
        if phase == .began {
            for recognizer in order {
                let known = recognizer.record.touches
                recognizer.record.touches.append(contentsOf: (share[ObjectIdentifier(recognizer)] ?? []).filter { touch in !known.contains { $0 === touch } })
            }
        }
        for recognizer in order {
            recognizer.record.lastModifiers = event.modifierFlags
            recognizer.record.lastButtons = event.buttonMask
            let own = share[ObjectIdentifier(recognizer)] ?? []
            let set = Set(own)
            if !recognizer.record.touches.isEmpty { recognizer.record.lastCentroid = recognizer.location(in: nil) }
            switch phase {
            case .began: recognizer.touchesBegan(set, with: event)
            case .moved: recognizer.touchesMoved(set, with: event)
            case .ended: recognizer.touchesEnded(set, with: event)
            default: recognizer.touchesCancelled(set, with: event)
            }
            if phase == .ended || phase == .cancelled {
                recognizer.record.touches.removeAll { touch in own.contains { $0 === touch } }
            }
        }
        // A recognizer that took no part (turned off, say) still lets go of touches that are over.
        if phase == .ended || phase == .cancelled {
            for touch in touches {
                for recognizer in touch.gestureState.recognizers { recognizer.record.touches.removeAll { $0 === touch } }
            }
        }
    }

    // MARK: Messages to the view

    /// Whether the touch's message for this phase goes to its view now; a message that is held back is
    /// sent by `settle` once the recognizers have decided.
    static func shouldDeliver(_ touch: UITouch, _ phase: UITouch.Phase) -> Bool {
        let state = touch.gestureState
        guard !state.closed else { return false }
        guard !state.recognizers.isEmpty else { return true }
        switch phase {
        case .began:
            if gates(state, ended: false) { state.heldBegan = true; return false }
            state.delivered = true
            return true
        case .moved:
            return !state.heldBegan
        case .ended:
            if state.heldBegan || gates(state, ended: true) { state.heldEnded = true; return false }
            state.closed = true
            return true
        default:
            let sent = state.delivered
            state.closed = true
            return sent
        }
    }

    /// Whether a recognizer that delays the message is still undecided.
    private static func gates(_ state: GestureTouchState, ended: Bool) -> Bool {
        state.recognizers.contains { recognizer in
            let record = recognizer.record
            guard record.enabled, record.state == .possible else { return false }
            if ended { return record.delaysEnded && (record.pending != nil || record.waiting) }
            return record.delaysBegan && record.inPlay
        }
    }

    /// Acts on what the recognizers have decided: a touch whose recognizer recognized its gesture is
    /// cancelled in its view, and held messages whose recognizers are done go out.
    static func settle(event: UIEvent?) {
        for touch in tracked {
            let state = touch.gestureState
            guard let view = touch.view, !state.closed else { continue }
            let cancelling = state.recognizers.contains { $0.record.cancelsTouches && $0.isRecognized }
            if cancelling {
                if state.delivered { view.touchesCancelled([touch], with: event) }
                state.closed = true
                state.heldBegan = false
                state.heldEnded = false
                continue
            }
            if state.heldBegan && !gates(state, ended: false) {
                state.heldBegan = false
                state.delivered = true
                view.touchesBegan([touch], with: event)
            }
            if state.heldEnded && !state.heldBegan && !gates(state, ended: true) {
                state.heldEnded = false
                state.closed = true
                view.touchesEnded([touch], with: event)
            }
        }
        tracked.removeAll { $0.gestureState.closed }
    }

    /// Puts recognizers whose gesture is over, with no touches, presses or scroll left, back to possible, and forgets
    /// those with nothing going on.
    static func finish() {
        for recognizer in recognizers {
            let record = recognizer.record
            let over = record.state == .ended || record.state == .cancelled || record.state == .failed
            if over && record.isIdle {
                recognizer.reset()
                record.state = .possible
                record.pending = nil
                record.waiting = false
            }
            if record.state == .possible && record.isIdle && record.pending == nil && !record.waiting {
                record.inPlay = false
            }
        }
        live.removeAll { $0.value == nil || $0.value?.record.inPlay == false }
    }

    /// Tells every recognizer in play that time reached a moment, then settles.
    static func advance(to time: TimeInterval) {
        run {
            for recognizer in recognizers where recognizer.record.inPlay { recognizer._compatTimeAdvanced(to: time) }
            reevaluate()
            settle(event: nil)
            finish()
        }
    }

    // MARK: Recognizers among each other

    /// The recognizers in play that this one must wait for: those it was told to wait for, and those
    /// either side's delegate or subclass asks for.
    static func requirements(of recognizer: UIGestureRecognizer) -> [UIGestureRecognizer] {
        var found = recognizer.record.requirements.compactMap(\.value)
        for other in related(to: recognizer) where !found.contains(where: { $0 === other }) {
            let asked = recognizer.shouldRequireFailure(of: other)
                || (recognizer.delegate?.gestureRecognizer?(recognizer, shouldRequireFailureOf: other) ?? false)
                || other.shouldBeRequiredToFail(by: recognizer)
                || (other.delegate?.gestureRecognizer?(other, shouldBeRequiredToFailBy: recognizer) ?? false)
            if asked { found.append(other) }
        }
        return found.filter { $0.record.inPlay && $0.record.enabled }
    }

    /// Whether the recognizer has to wait: one it requires is still undecided.
    static func isBlocked(_ recognizer: UIGestureRecognizer) -> Bool {
        requirements(of: recognizer).contains { $0.record.state == .possible }
    }

    /// The other recognizers in play whose views are on one chain with this one's.
    private static func related(to recognizer: UIGestureRecognizer) -> [UIGestureRecognizer] {
        guard let view = recognizer.record.view else { return [] }
        return recognizers.filter { other in
            guard other !== recognizer, other.record.inPlay, let otherView = other.record.view else { return false }
            return view.isDescendant(of: otherView) || otherView.isDescendant(of: view)
        }
    }

    private static func simultaneous(_ first: UIGestureRecognizer, _ second: UIGestureRecognizer) -> Bool {
        (first.delegate?.gestureRecognizer?(first, shouldRecognizeSimultaneouslyWith: second) ?? false)
            || (second.delegate?.gestureRecognizer?(second, shouldRecognizeSimultaneouslyWith: first) ?? false)
    }

    /// Reacts to a state change: a recognizer that recognized stops the others it prevents, and a change
    /// may release or fail the recognizers waiting on this one.
    static func stateChanged(_ recognizer: UIGestureRecognizer, from old: UIGestureRecognizer.State) {
        let new = recognizer.record.state
        if new != .possible { join(recognizer) }
        if new == .began || (new == .ended && old == .possible) { prevent(by: recognizer) }
        reevaluate()
        if depth == 0 {
            settle(event: nil)
            finish()
        }
    }

    /// Stops the recognizers that a recognized one does not go together with.
    static func prevent(by recognizer: UIGestureRecognizer) {
        for other in related(to: recognizer) where !simultaneous(recognizer, other)
            && recognizer.canPrevent(other) && other.canBePrevented(by: recognizer) {
            switch other.record.state {
            case .possible:
                other.record.pending = nil
                other.commit(.failed)
            case .began, .changed:
                other.commit(.cancelled)
            default:
                break
            }
        }
    }

    /// Settles the recognizers that reached a state while waiting: failed if what they waited for was
    /// recognized, released if it all failed.
    static func reevaluate() {
        var progressed = true
        while progressed {
            progressed = false
            for recognizer in recognizers {
                guard let pending = recognizer.record.pending, recognizer.record.state == .possible else { continue }
                let needed = requirements(of: recognizer)
                if needed.contains(where: { $0.isRecognized }) {
                    recognizer.record.pending = nil
                    recognizer.commit(.failed)
                    progressed = true
                } else if !needed.contains(where: { $0.record.state == .possible }) {
                    recognizer.record.pending = nil
                    recognizer.commit(pending)
                    progressed = true
                }
            }
        }
    }
}
