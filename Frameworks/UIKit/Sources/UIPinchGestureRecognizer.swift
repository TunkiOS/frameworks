import Foundation
import CoreGraphics

@objc @implementation
extension UIPinchGestureRecognizer {
    @nonobjc fileprivate final let pinch = PinchRecord()

    /// The factor the gap between the first two fingers has changed by; one before the pinch.
    @objc var scale: CGFloat {
        get { pinch.scale }
        set {
            // The gap now counts as this factor, so later changes are relative to it.
            pinch.scale = newValue
            pinch.anchor = newValue
            if let gap = pinch.gap { pinch.referenceGap = gap }
        }
    }

    /// The change of the factor a second, at the last report.
    @objc var velocity: CGFloat { pinch.velocity }

    /// Two fingers set the starting gap; more than two are not followed.
    @objc(touchesBegan:withEvent:) public override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        for extra in record.touches.dropFirst(2) { ignore(extra, for: event) }
        guard state == .possible else { return }
        guard record.touches.count == 2, let gap = currentGap else { return }
        pinch.startGap = gap
        pinch.referenceGap = gap
        pinch.gap = gap
        pinch.time = touches.map(\.timestamp).max() ?? 0
    }

    /// A gap that changed by a few points begins the pinch; after that every move reports.
    @objc(touchesMoved:withEvent:) public override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        guard record.touches.count == 2, let gap = currentGap else { return }
        let now = touches.map(\.timestamp).max() ?? pinch.time
        switch state {
        case .possible:
            guard let start = pinch.startGap, abs(gap - start) >= PinchRecord.threshold else { return }
            pinch.gap = gap
            pinch.scale = pinch.anchor * gap / pinch.referenceGap
            pinch.time = now
            state = .began
        case .began, .changed:
            let before = pinch.scale
            pinch.gap = gap
            pinch.scale = pinch.anchor * gap / pinch.referenceGap
            if now > pinch.time { pinch.velocity = (pinch.scale - before) / CGFloat(now - pinch.time) }
            pinch.time = now
            state = .changed
        default:
            break
        }
    }

    /// Lifting a finger ends a pinch that began; with all fingers up, one that did not fails.
    @objc(touchesEnded:withEvent:) public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        let remaining = Int(numberOfTouches) - touches.count
        if state == .began || state == .changed {
            if remaining < 2 { state = .ended }
        } else if remaining <= 0 {
            state = .failed
        }
    }

    /// A cancelled touch cancels a pinch that began and fails one that did not.
    @objc(touchesCancelled:withEvent:) public override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        state = (state == .began || state == .changed) ? .cancelled : .failed
    }

    /// Back to a factor of one.
    @objc public override func reset() { pinch.clear() }
}

extension UIPinchGestureRecognizer {
    /// Goes on by a factor, as a trackpad's pinch reports it.
    @nonobjc func multiply(by factor: CGFloat, seconds: TimeInterval) {
        let before = pinch.scale
        pinch.scale *= factor
        pinch.anchor = pinch.scale
        if seconds > 0 { pinch.velocity = (pinch.scale - before) / CGFloat(seconds) }
    }

    /// The distance between the first two touches, in window points, if there is any.
    @nonobjc fileprivate var currentGap: CGFloat? {
        guard record.touches.count >= 2 else { return nil }
        let first = record.touches[0].windowLocation, second = record.touches[1].windowLocation
        let gap = hypot(second.x - first.x, second.y - first.y)
        return gap > 0 ? gap : nil
    }
}

/// A pinch recognizer's values, in an object of their own.
final class PinchRecord {
    /// How far, in points, the gap changes before a pinch begins.
    static let threshold: CGFloat = 3

    var scale: CGFloat = 1
    var velocity: CGFloat = 0
    /// The factor that `referenceGap` stands for.
    var anchor: CGFloat = 1
    var referenceGap: CGFloat = 1
    var startGap: CGFloat?
    var gap: CGFloat?
    var time: TimeInterval = 0

    func clear() {
        scale = 1
        velocity = 0
        anchor = 1
        referenceGap = 1
        startGap = nil
        gap = nil
        time = 0
    }
}
