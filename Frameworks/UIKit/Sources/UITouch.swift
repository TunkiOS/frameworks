import Foundation
import CoreGraphics

@objc @implementation
extension UITouch {
    @nonobjc private let state = TouchRecord()

    /// Makes a touch that has just begun at the window's origin.
    @objc override init() { super.init() }

    /// Makes a touch in a phase, at a window location.
    @objc(_compatTouchWithPhase:windowLocation:timestamp:tapCount:)
    class func _compatTouch(with phase: UITouch.Phase, windowLocation location: CGPoint, timestamp: TimeInterval, tapCount: UInt) -> UITouch {
        let touch = UITouch()
        touch.state.phase = phase
        touch.state.location = location
        touch.state.previous = location
        touch.state.timestamp = timestamp
        touch.state.tapCount = Int(tapCount)
        return touch
    }

    /// Moves the touch on to a new phase and location, keeping the old location as the previous one.
    @objc(_compatUpdateWithPhase:windowLocation:timestamp:)
    func _compatUpdate(with phase: UITouch.Phase, windowLocation location: CGPoint, timestamp: TimeInterval) {
        state.previous = state.location
        state.location = location
        state.phase = phase
        state.timestamp = timestamp
    }

    /// When the touch last changed.
    @objc var timestamp: TimeInterval { state.timestamp }
    /// The touch's phase.
    @objc var phase: UITouch.Phase { state.phase }
    /// The taps in a row, this one included.
    @objc var tapCount: UInt { UInt(state.tapCount) }
    /// Always a finger on the screen for now.
    @objc var type: UITouch.TouchType { .direct }
    /// A finger reports no pressure.
    @objc var force: CGFloat { 0 }
    /// A finger reports no pressure.
    @objc var maximumPossibleForce: CGFloat { 0 }
    /// A finger's contact radius, in points.
    @objc var majorRadius: CGFloat { 20 }
    /// The margin of error of the contact radius.
    @objc var majorRadiusTolerance: CGFloat { 5 }
    /// A finger stands upright on the screen.
    @objc var altitudeAngle: CGFloat { .pi / 2 }
    /// A finger has no roll.
    @objc var rollAngle: CGFloat { 0 }
    /// Nothing is estimated.
    @objc var estimatedProperties: UITouch.Properties { [] }
    /// Nothing is awaiting an update.
    @objc var estimatedPropertiesExpectingUpdates: UITouch.Properties { [] }
    /// The window the touch began in.
    @objc var window: UIWindow? { state.window }
    /// The view the touch began in.
    @objc var view: UIView? { state.view }

    /// Ties the touch to a window and the view it hit.
    @objc(_compatAttachToWindow:view:)
    func _compatAttach(to window: UIWindow?, view: UIView?) {
        state.window = window
        state.view = view
    }

    /// The location in a view's coordinates; the window's if there is no view, and the window's coordinates
    /// themselves if the touch has no window.
    @objc(locationInView:) func location(in view: UIView?) -> CGPoint { place(state.location, in: view) }
    /// The previous location in a view's coordinates.
    @objc(previousLocationInView:) func previousLocation(in view: UIView?) -> CGPoint { place(state.previous, in: view) }
    /// No finer position than the location is known.
    @objc(preciseLocationInView:) func preciseLocation(in view: UIView?) -> CGPoint { location(in: view) }
    /// No finer position than the previous location is known.
    @objc(precisePreviousLocationInView:) func precisePreviousLocation(in view: UIView?) -> CGPoint { previousLocation(in: view) }
    /// Only a pen points somewhere, and no touch here is a pen's.
    @objc(azimuthAngleInView:) func azimuthAngle(in view: UIView?) -> CGFloat { 0 }
    /// The zero vector: no touch here is a pen's.
    @objc(azimuthUnitVectorInView:) func azimuthUnitVector(in view: UIView?) -> CGVector { CGVector(dx: 0, dy: 0) }
    /// Nothing is estimated, so there is nothing to match updates to.
    @objc var estimationUpdateIndex: NSNumber? { nil }

    /// The recognizers the touch goes to; nil until the window has found them.
    @objc var gestureRecognizers: [UIGestureRecognizer]? { state.recognizersFound ? state.gesture.recognizers : nil }
    /// Sets the recognizers the touch goes to.
    @objc(_compatSetGestureRecognizers:) func _compatSetGestureRecognizers(_ recognizers: [UIGestureRecognizer]) {
        state.gesture.recognizers = recognizers
        state.recognizersFound = true
    }

    /// The location in window coordinates.
    @objc var windowLocation: CGPoint { state.location }
    /// The location before the latest move.
    @objc var previousWindowLocation: CGPoint { state.previous }
}

/// The mutable values of a touch, kept in an object of their own.
final class TouchRecord {
    var phase: UITouch.Phase = .began
    var location = CGPoint.zero
    var previous = CGPoint.zero
    var timestamp: TimeInterval = 0
    var tapCount = 1
    var window: UIWindow?
    var view: UIView?
    let gesture = GestureTouchState()
    /// Whether the window has found the recognizers the touch goes to.
    var recognizersFound = false
}

extension UITouch {
    /// What the gesture engine keeps about the touch.
    @nonobjc var gestureState: GestureTouchState { state.gesture }

    @nonobjc func place(_ point: CGPoint, in view: UIView?) -> CGPoint {
        guard let window = state.window, let view else { return point }
        return window.convert(point, to: view)
    }
}
