import Foundation
import CoreGraphics

@objc @implementation
extension UIPanGestureRecognizer {
    @nonobjc fileprivate let pan = PanRecord()

    /// The fewest fingers that count; one by default, and kept as given, even zero.
    @objc var minimumNumberOfTouches: UInt {
        get { pan.minimum }
        set { pan.minimum = newValue }
    }

    /// The most fingers that count; the largest 32-bit number by default, as on the system.
    @objc var maximumNumberOfTouches: UInt {
        get { pan.maximum }
        set { pan.maximum = newValue }
    }

    /// The scroll kinds that drive the pan; none at first.
    @objc var allowedScrollTypesMask: UIScrollTypeMask {
        get { pan.scrollTypes }
        set { pan.scrollTypes = newValue }
    }

    /// The distance the fingers have gone since the pan began, in a view's coordinates, or the window's if nil.
    @objc(translationInView:) func translation(in view: UIView?) -> CGPoint {
        vector(windowTranslation, in: view)
    }

    /// Makes the translation read as the given one from now on. With no finger down and no scroll going on it changes nothing.
    @objc(setTranslation:inView:) func setTranslation(_ translation: CGPoint, in view: UIView?) {
        guard numberOfTouches > 0 || state != .possible else { return }
        let wanted = windowVector(translation, in: view)
        pan.adjust = CGPoint(x: wanted.x - (record.lastCentroid.x - pan.start.x), y: wanted.y - (record.lastCentroid.y - pan.start.y))
    }

    /// How fast the fingers were going at the last report, in points a second.
    @objc(velocityInView:) func velocity(in view: UIView?) -> CGPoint {
        vector(pan.velocity, in: view)
    }

    /// The baseline is where the fingers are before the pan begins; too many fingers fail it.
    @objc(touchesBegan:withEvent:) public override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        guard state == .possible else { return }
        if numberOfTouches > pan.maximum { state = .failed; return }
        pan.start = location(in: nil)
        record.lastCentroid = pan.start
        pan.sample = (pan.start, touches.map(\.timestamp).max() ?? 0)
    }

    /// Moving a few points begins the pan; moving after that changes it.
    @objc(touchesMoved:withEvent:) public override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        let here = location(in: nil)
        let time = touches.map(\.timestamp).max() ?? 0
        record.lastCentroid = here
        switch state {
        case .possible:
            let count = numberOfTouches
            guard count >= pan.minimum, count <= pan.maximum else { return }
            guard hypot(here.x - pan.start.x, here.y - pan.start.y) >= PanRecord.threshold else { return }
            pan.sample = (here, time)
            state = .began
        case .began, .changed:
            if let sample = pan.sample, time > sample.time {
                let span = CGFloat(time - sample.time)
                pan.velocity = CGPoint(x: (here.x - sample.point.x) / span, y: (here.y - sample.point.y) / span)
            }
            pan.sample = (here, time)
            state = .changed
        default:
            break
        }
    }

    /// Lifting the last finger ends a pan, and fails one that never began.
    @objc(touchesEnded:withEvent:) public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        guard Int(numberOfTouches) == touches.count else { return }
        record.lastCentroid = location(in: nil)
        state = (state == .began || state == .changed) ? .ended : .failed
    }

    /// A cancelled touch cancels a pan that began and fails one that did not.
    @objc(touchesCancelled:withEvent:) public override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        state = (state == .began || state == .changed) ? .cancelled : .failed
    }

    /// Forgets the movement.
    @objc public override func reset() { pan.clear() }
}

extension UIPanGestureRecognizer {
    /// Starts following a scroll, which stays at the pointer's location in the window.
    @nonobjc func scrollBegan(at location: CGPoint) {
        guard state == .possible else { return }
        pan.clear()
        pan.start = location
        record.lastCentroid = location
    }

    /// Goes on by a step of the scroll. Unlike fingers, the first step already begins the pan.
    @nonobjc func scrollMoved(by delta: CGPoint, velocity: CGPoint) {
        pan.adjust.x += delta.x
        pan.adjust.y += delta.y
        pan.velocity = velocity
        switch state {
        case .possible where delta != .zero: state = .began
        case .began, .changed: state = .changed
        default: break
        }
    }

    /// The scroll is over.
    @nonobjc func scrollEnded(cancelled: Bool) {
        state = state == .began || state == .changed ? (cancelled ? .cancelled : .ended) : .failed
    }

    /// The translation in window coordinates.
    @nonobjc fileprivate var windowTranslation: CGPoint {
        CGPoint(x: record.lastCentroid.x - pan.start.x + pan.adjust.x, y: record.lastCentroid.y - pan.start.y + pan.adjust.y)
    }

    /// A window-space vector in a view's space: the difference of two converted points.
    @nonobjc fileprivate func vector(_ vector: CGPoint, in view: UIView?) -> CGPoint {
        guard let view, view.window != nil else { return vector }
        let origin = view.convert(pan.start, from: nil)
        let tip = view.convert(CGPoint(x: pan.start.x + vector.x, y: pan.start.y + vector.y), from: nil)
        return CGPoint(x: tip.x - origin.x, y: tip.y - origin.y)
    }

    /// A view-space vector in the window's space.
    @nonobjc fileprivate func windowVector(_ vector: CGPoint, in view: UIView?) -> CGPoint {
        guard let view, view.window != nil else { return vector }
        let startInView = view.convert(pan.start, from: nil)
        let origin = view.convert(startInView, to: nil)
        let tip = view.convert(CGPoint(x: startInView.x + vector.x, y: startInView.y + vector.y), to: nil)
        return CGPoint(x: tip.x - origin.x, y: tip.y - origin.y)
    }
}

/// A pan recognizer's values, in an object of their own.
final class PanRecord {
    var scrollTypes: UIScrollTypeMask = []
    /// How far, in points, the fingers go before a pan begins.
    static let threshold: CGFloat = 10

    var minimum: UInt = 1
    var maximum = UInt(UInt32.max)
    var start = CGPoint.zero
    var adjust = CGPoint.zero
    var velocity = CGPoint.zero
    var sample: (point: CGPoint, time: TimeInterval)?

    func clear() {
        start = .zero
        adjust = .zero
        velocity = .zero
        sample = nil
    }
}
