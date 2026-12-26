import Foundation
import CoreGraphics

@objc @implementation
extension UITapGestureRecognizer {
    @nonobjc fileprivate let tap = TapRecord()

    /// Taps in a row it takes to recognize.
    @objc var numberOfTapsRequired: UInt {
        get { tap.tapsRequired }
        set { tap.tapsRequired = newValue }
    }

    /// Fingers that must be down together.
    @objc var numberOfTouchesRequired: UInt {
        get { tap.touchesRequired }
        set { tap.touchesRequired = newValue }
    }

    /// The buttons a pointer's click needs.
    @objc var buttonMaskRequired: UIEvent.ButtonMask {
        get { tap.buttons }
        set { tap.buttons = newValue }
    }

    /// A finger landing: too many fingers, or a landing far from the earlier tap, fails the gesture.
    @objc(touchesBegan:withEvent:) public override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        let count = Int(numberOfTouches)
        for touch in touches { tap.origins[ObjectIdentifier(touch)] = touch.windowLocation }
        tap.waitingSince = nil
        record.waiting = false
        if count > max(Int(tap.touchesRequired), 1) { state = .failed; return }
        if touches.contains(where: { $0.type == .indirectPointer }), event.buttonMask != tap.buttons { state = .failed; return }
        tap.mostDown = max(tap.mostDown, count)
        let landing = touches.first?.windowLocation ?? .zero
        if let first = tap.firstTap, hypot(landing.x - first.x, landing.y - first.y) > TapRecord.repeatDistance {
            state = .failed
            return
        }
        if tap.completed == 0 { tap.firstTap = landing }
    }

    /// A finger that strays too far from where it landed makes this no tap.
    @objc(touchesMoved:withEvent:) public override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        for touch in touches {
            guard let origin = tap.origins[ObjectIdentifier(touch)] else { continue }
            let now = touch.windowLocation
            if hypot(now.x - origin.x, now.y - origin.y) > TapRecord.allowableMovement { state = .failed; return }
        }
    }

    /// The last finger lifting completes a tap, when as many fingers were down as required.
    @objc(touchesEnded:withEvent:) public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        guard Int(numberOfTouches) == touches.count else { return }
        guard tap.mostDown == max(Int(tap.touchesRequired), 1) else { state = .failed; return }
        tap.mostDown = 0
        complete(at: touches.first?.timestamp)
    }

    /// A key or button going down: a second one while the first is down fails the gesture.
    @objc(pressesBegan:withEvent:) public override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent) {
        tap.waitingSince = nil
        record.waiting = false
        if record.presses.count > 1 { state = .failed }
    }

    /// A key or button going up completes a tap.
    @objc(pressesEnded:withEvent:) public override func pressesEnded(_ presses: Set<UIPress>, with event: UIPressesEvent) {
        complete(at: presses.first?.timestamp)
    }

    /// A press that was cut short ends the attempt.
    @objc(pressesCancelled:withEvent:) public override func pressesCancelled(_ presses: Set<UIPress>, with event: UIPressesEvent) {
        state = .failed
    }

    /// A cancelled touch ends the attempt.
    @objc(touchesCancelled:withEvent:) public override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        state = .failed
    }

    /// Waiting too long for the next tap of a series fails the gesture.
    @objc(_compatTimeAdvancedTo:) public override func _compatTimeAdvanced(to time: TimeInterval) {
        guard let since = tap.waitingSince, time - since > TapRecord.repeatInterval else { return }
        tap.waitingSince = nil
        record.waiting = false
        state = .failed
    }

    /// Forgets the taps counted.
    @objc public override func reset() { tap.clear() }
}

extension UITapGestureRecognizer {
    /// Counts a tap: the gesture is recognized when there are enough, and else waits for the next.
    @nonobjc fileprivate func complete(at time: TimeInterval?) {
        tap.completed += 1
        if tap.completed >= max(Int(tap.tapsRequired), 1) {
            state = .ended
        } else {
            tap.waitingSince = time
            record.waiting = true
        }
    }
}

/// A tap recognizer's values, in an object of their own.
final class TapRecord {
    /// How long, in seconds, the next tap of a series may take to come.
    static let repeatInterval: TimeInterval = 0.35
    /// How far, in points, a tap may land from the first tap of the series.
    static let repeatDistance: CGFloat = 45
    /// How far, in points, a finger may move during a tap.
    static let allowableMovement: CGFloat = 10

    var tapsRequired: UInt = 1
    var buttons: UIEvent.ButtonMask = .primary
    var touchesRequired: UInt = 1
    var completed = 0
    var mostDown = 0
    var firstTap: CGPoint?
    var waitingSince: TimeInterval?
    var origins: [ObjectIdentifier: CGPoint] = [:]

    func clear() {
        completed = 0
        mostDown = 0
        firstTap = nil
        waitingSince = nil
        origins = [:]
    }
}
