import Foundation
import CoreGraphics

@objc @implementation
extension UILongPressGestureRecognizer {
    @nonobjc private let press = PressRecord()

    /// Seconds the fingers must stay down.
    @objc var minimumPressDuration: TimeInterval {
        get { press.duration }
        set { press.duration = newValue }
    }

    /// Points the fingers may move before the press is given up.
    @objc var allowableMovement: CGFloat {
        get { press.movement }
        set { press.movement = newValue }
    }

    /// Fingers that must be down. The number is kept as given; a press needs one finger at least.
    @objc var numberOfTouchesRequired: UInt {
        get { press.touchesGiven }
        set { press.touchesGiven = newValue }
    }

    /// Taps before the hold: each must lift before the hold is long enough, and the next touch must come
    /// within a tap recognizer's interval.
    @objc var numberOfTapsRequired: UInt {
        get { press.tapsGiven }
        set { press.tapsGiven = newValue }
    }

    /// The hold starts when the required number of fingers is down; more fingers fail it.
    @objc(touchesBegan:withEvent:) public override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        let count = Int(numberOfTouches)
        if recognized { return }
        if count > press.touchesRequired { state = .failed; return }
        press.waitingSince = nil
        record.waiting = false
        if count == press.touchesRequired {
            press.start = touches.map(\.timestamp).max() ?? 0
            press.origin = location(in: nil)
        }
    }

    /// Moving too far before the hold is long enough fails it; after it, moving reports a change.
    @objc(touchesMoved:withEvent:) public override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        let now = touches.map(\.timestamp).max() ?? 0
        reachDuration(at: now)
        if recognized {
            state = .changed
        } else if let origin = press.origin {
            let here = location(in: nil)
            if hypot(here.x - origin.x, here.y - origin.y) > press.movement { state = .failed }
        }
    }

    /// Lifting ends a recognized press, and fails one that was not held long enough.
    @objc(touchesEnded:withEvent:) public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        guard Int(numberOfTouches) == touches.count else { return }
        let now = touches.map(\.timestamp).max() ?? 0
        if !recognized, press.tapsDone < press.tapsRequired, press.start.map({ now - $0 < press.duration }) ?? false {
            // A tap of the series before the hold: wait for the next touch.
            press.tapsDone += 1
            press.start = nil
            press.origin = nil
            press.waitingSince = now
            record.waiting = true
            return
        }
        reachDuration(at: now)
        state = recognized ? .ended : .failed
    }

    /// A cancelled touch cancels a recognized press and fails one that was not.
    @objc(touchesCancelled:withEvent:) public override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        state = recognized ? .cancelled : .failed
    }

    /// Time passing is what makes the hold long enough.
    @objc(_compatTimeAdvancedTo:) public override func _compatTimeAdvanced(to time: TimeInterval) {
        if let since = press.waitingSince, time - since > TapRecord.repeatInterval {
            press.waitingSince = nil
            record.waiting = false
            state = .failed
            return
        }
        reachDuration(at: time)
    }

    /// Forgets the hold.
    @objc public override func reset() { press.clear() }
}

extension UILongPressGestureRecognizer {
    /// Whether the press has been recognized and is going on.
    @nonobjc fileprivate var recognized: Bool { state == .began || state == .changed }

    /// Begins the gesture if the fingers have been down long enough by the time given.
    @nonobjc fileprivate func reachDuration(at time: TimeInterval) {
        guard state == .possible, press.tapsDone >= press.tapsRequired, let start = press.start, time - start >= press.duration else { return }
        state = .began
    }
}

/// A long-press recognizer's values, in an object of their own.
final class PressRecord {
    var duration: TimeInterval = 0.5
    var movement: CGFloat = 10
    /// The counts as they were set, which is what the properties give back.
    var touchesGiven: UInt = 1
    var tapsGiven: UInt = 0
    /// The counts the recognition goes by.
    var touchesRequired: Int { max(Int(clamping: touchesGiven), 1) }
    var tapsRequired: Int { Int(clamping: tapsGiven) }
    var start: TimeInterval?
    var origin: CGPoint?
    /// The taps of the series counted so far, and when the last one lifted.
    var tapsDone = 0
    var waitingSince: TimeInterval?

    func clear() {
        start = nil
        origin = nil
        tapsDone = 0
        waitingSince = nil
    }
}
