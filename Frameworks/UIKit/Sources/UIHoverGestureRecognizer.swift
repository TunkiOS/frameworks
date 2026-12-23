import Foundation
import CoreGraphics

@objc @implementation
extension UIHoverGestureRecognizer {
    /// Where the pointer is, in the view's coordinates; nil when it is not over the view.
    @nonobjc final var hoverLocation: CGPoint?

    /// A pointer has no height above the screen.
    @objc var zOffset: CGFloat { 0 }
    /// A pointer has no angle from the screen.
    @objc var altitudeAngle: CGFloat { 0 }
    /// A pointer does not turn.
    @objc var rollAngle: CGFloat { 0 }

    /// A pointer has no direction.
    @objc(azimuthAngleInView:) func azimuthAngle(in view: UIView?) -> CGFloat { 0 }
    /// A pointer has no direction.
    @objc(azimuthUnitVectorInView:) func azimuthUnitVector(in view: UIView?) -> CGVector { CGVector(dx: 0, dy: 0) }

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
    }
}
