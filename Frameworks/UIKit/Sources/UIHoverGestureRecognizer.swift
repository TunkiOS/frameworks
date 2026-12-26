import Foundation
import CoreGraphics

@objc @implementation
extension UIHoverGestureRecognizer {
    /// Where the pointer is, in the view's coordinates; nil when it is not over the view.
    @nonobjc final var hoverLocation: CGPoint?

    /// The pen that hovers, nil for a pointer, and its height above the screen.
    @nonobjc final var pen: UITouch?
    @nonobjc final var penHeight: CGFloat = 0

    /// How high the pen is above the screen; a pointer has no height.
    @objc var zOffset: CGFloat { pen == nil ? 0 : penHeight }
    /// The pen's angle from the screen; a pointer has none.
    @objc var altitudeAngle: CGFloat { pen?.altitudeAngle ?? 0 }
    /// The pen's turn about its own axis; a pointer has none.
    @objc var rollAngle: CGFloat { pen?.rollAngle ?? 0 }

    /// Where the pen points in the view; a pointer has no direction.
    @objc(azimuthAngleInView:) func azimuthAngle(in view: UIView?) -> CGFloat { pen?.azimuthAngle(in: view) ?? 0 }
    /// Where the pen points in the view; a pointer has no direction.
    @objc(azimuthUnitVectorInView:) func azimuthUnitVector(in view: UIView?) -> CGVector {
        pen?.azimuthUnitVector(in: view) ?? CGVector(dx: 0, dy: 0)
    }

    /// Hovering goes on next to any other gesture.
    @objc(canPreventGestureRecognizer:) public override func canPrevent(_ preventedGestureRecognizer: UIGestureRecognizer) -> Bool { false }
    /// No other gesture stops hovering.
    @objc(canBePreventedByGestureRecognizer:) public override func canBePrevented(by preventingGestureRecognizer: UIGestureRecognizer) -> Bool { false }

    /// Where the pointer is, in the view's coordinates (the window's for nil).
    @objc(locationInView:) public override func location(in view: UIView?) -> CGPoint {
        guard let hoverLocation, let own = self.view else { return super.location(in: view) }
        return own.convert(hoverLocation, to: view)
    }

    /// Begins when the pointer comes over the view, then changes as it moves.
    @objc(_compatHoverAtLocation:) func _compatHover(atLocation location: CGPoint) {
        guard isEnabled, view != nil else { return }
        hoverLocation = location
        switch state {
        case .began, .changed: state = .changed
        default: state = .began
        }
    }

    /// Ends when the pointer leaves the view.
    @objc func _compatHoverEnded() {
        guard state == .began || state == .changed else { return }
        state = .ended
        hoverLocation = nil
    }

    /// Forgets the pointer.
    @objc public override func reset() {
        super.reset()
        hoverLocation = nil
        pen = nil
    }
}
