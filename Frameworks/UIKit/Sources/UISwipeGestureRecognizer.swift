import Foundation
import CoreGraphics

@objc @implementation
extension UISwipeGestureRecognizer {
    @nonobjc private let swipe = SwipeRecord()

    /// The directions that count.
    @objc var direction: UISwipeGestureRecognizer.Direction {
        get { swipe.direction }
        set { swipe.direction = newValue }
    }

    /// Fingers that must swipe together.
    @objc var numberOfTouchesRequired: UInt {
        get { swipe.touchesRequired }
        set { swipe.touchesRequired = newValue }
    }

    /// Notes where the fingers are once as many as required are down; more fingers than that fail the swipe.
    @objc(touchesBegan:withEvent:) public override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        guard state == .possible else { return }
        let count = Int(numberOfTouches)
        let required = max(Int(swipe.touchesRequired), 1)
        if count > required { state = .failed; return }
        if count == required { swipe.start = location(in: nil) }
    }

    /// Going far enough in one of the directions, mostly along it, completes the swipe.
    @objc(touchesMoved:withEvent:) public override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        guard state == .possible, let start = swipe.start, Int(numberOfTouches) == max(Int(swipe.touchesRequired), 1) else { return }
        let here = location(in: nil)
        let dx = here.x - start.x, dy = here.y - start.y
        let wanted = swipe.direction
        let matches = (wanted.contains(.right) && dx >= SwipeRecord.distance && abs(dy) <= dx)
            || (wanted.contains(.left) && -dx >= SwipeRecord.distance && abs(dy) <= -dx)
            || (wanted.contains(.down) && dy >= SwipeRecord.distance && abs(dx) <= dy)
            || (wanted.contains(.up) && -dy >= SwipeRecord.distance && abs(dx) <= -dy)
        if matches { state = .ended }
    }

    /// Fingers lifted before the swipe went far enough make no swipe.
    @objc(touchesEnded:withEvent:) public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        if state == .possible && Int(numberOfTouches) == touches.count { state = .failed }
    }

    /// A cancelled touch ends the attempt.
    @objc(touchesCancelled:withEvent:) public override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        if state == .possible { state = .failed }
    }

    /// Forgets where the swipe started.
    @objc public override func reset() { swipe.start = nil }
}

/// A swipe recognizer's values, in an object of their own.
final class SwipeRecord {
    /// How far, in points, the fingers must go.
    static let distance: CGFloat = 50

    var direction: UISwipeGestureRecognizer.Direction = .right
    var touchesRequired: UInt = 1
    var start: CGPoint?
}
