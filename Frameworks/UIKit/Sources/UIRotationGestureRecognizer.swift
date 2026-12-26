import Foundation
import CoreGraphics

@objc @implementation
extension UIRotationGestureRecognizer {
    @nonobjc fileprivate final let turn = RotationRecord()

    /// The angle the first two fingers have turned through, in radians, clockwise on screen being positive.
    @objc var rotation: CGFloat {
        get { turn.angle }
        set { turn.angle = newValue }
    }

    /// The change of the angle a second, at the last report.
    @objc var velocity: CGFloat { turn.velocity }

    /// Two fingers set the starting direction; more than two are not followed.
    @objc(touchesBegan:withEvent:) public override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        for extra in record.touches.dropFirst(2) { ignore(extra, for: event) }
        guard state == .possible else { return }
        guard record.touches.count == 2, let direction = currentDirection else { return }
        turn.last = direction
        turn.sinceStart = 0
        turn.time = touches.map(\.timestamp).max() ?? 0
    }

    /// A turn of a few degrees begins the rotation; after that every move reports. The step from one
    /// direction to the next is the shorter way round, so the angle keeps counting past a half turn.
    @objc(touchesMoved:withEvent:) public override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        guard record.touches.count == 2, let direction = currentDirection, let last = turn.last else { return }
        let now = touches.map(\.timestamp).max() ?? turn.time
        var step = direction - last
        while step > .pi { step -= 2 * .pi }
        while step <= -.pi { step += 2 * .pi }
        turn.last = direction
        switch state {
        case .possible:
            turn.sinceStart += step
            guard abs(turn.sinceStart) >= RotationRecord.threshold else { return }
            turn.angle = turn.sinceStart
            turn.time = now
            state = .began
        case .began, .changed:
            turn.angle += step
            if now > turn.time { turn.velocity = step / CGFloat(now - turn.time) }
            turn.time = now
            state = .changed
        default:
            break
        }
    }

    /// Lifting a finger ends a rotation that began; with all fingers up, one that did not fails.
    @objc(touchesEnded:withEvent:) public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        let remaining = Int(numberOfTouches) - touches.count
        if state == .began || state == .changed {
            if remaining < 2 { state = .ended }
        } else if remaining <= 0 {
            state = .failed
        }
    }

    /// A cancelled touch cancels a rotation that began and fails one that did not.
    @objc(touchesCancelled:withEvent:) public override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        state = (state == .began || state == .changed) ? .cancelled : .failed
    }

    /// Back to no turn.
    @objc public override func reset() { turn.clear() }
}

extension UIRotationGestureRecognizer {
    /// Goes on by an angle, as a trackpad's turn reports it.
    @nonobjc func turn(by step: CGFloat, seconds: TimeInterval) {
        turn.angle += step
        if seconds > 0 { turn.velocity = step / CGFloat(seconds) }
    }

    /// The direction from the first touch to the second, in radians, in window points.
    @nonobjc fileprivate var currentDirection: CGFloat? {
        guard record.touches.count >= 2 else { return nil }
        let first = record.touches[0].windowLocation, second = record.touches[1].windowLocation
        guard first != second else { return nil }
        return atan2(second.y - first.y, second.x - first.x)
    }
}

/// A rotation recognizer's values, in an object of their own.
final class RotationRecord {
    /// How far, in radians, the fingers turn before the rotation begins: three degrees.
    static let threshold: CGFloat = 3 * .pi / 180

    var angle: CGFloat = 0
    var velocity: CGFloat = 0
    var last: CGFloat?
    var sinceStart: CGFloat = 0
    var time: TimeInterval = 0

    func clear() {
        angle = 0
        velocity = 0
        last = nil
        sinceStart = 0
        time = 0
    }
}
