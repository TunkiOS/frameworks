import Foundation
import CoreGraphics

@objc @implementation
extension UITouch {
    @nonobjc private let state = TouchRecord()

    /// Makes a touch that has just begun at the window's origin.
    ///
    /// QUIRK: it has no taps, no size and lies flat, which no touch that is delivered does; observed on Mac Catalyst 27.0,
    /// pinned by runObjectDefaultTests.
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
        (touch.state.altitude, touch.state.radius, touch.state.radiusTolerance) = (.pi / 2, 20, 5)
        return touch
    }

    /// Moves the touch on to a new phase and location, keeping the old location as the previous one.
    @objc(_compatUpdateWithPhase:windowLocation:timestamp:)
    func _compatUpdate(with phase: UITouch.Phase, windowLocation location: CGPoint, timestamp: TimeInterval) {
        state.previous = state.location
        state.location = location
        state.precisePrevious = state.precise
        state.precise = nil
        state.phase = phase
        state.timestamp = timestamp
    }

    /// Says what makes the touch.
    @objc(_compatSetType:) func _compatSetType(_ type: UITouch.TouchType) { state.type = type }

    /// Sets a pen's pressure and angles, the azimuth being across the window.
    @objc(_compatSetForce:maximumPossibleForce:altitudeAngle:azimuthAngle:rollAngle:)
    func _compatSetForce(_ force: CGFloat, maximumPossibleForce: CGFloat, altitudeAngle: CGFloat, azimuthAngle: CGFloat, rollAngle: CGFloat) {
        state.force = force
        state.maximumForce = maximumPossibleForce
        state.altitude = altitudeAngle
        state.azimuth = azimuthAngle
        state.roll = rollAngle
    }

    /// Sets the size of the contact.
    @objc(_compatSetMajorRadius:tolerance:) func _compatSetMajorRadius(_ majorRadius: CGFloat, tolerance: CGFloat) {
        state.radius = majorRadius
        state.radiusTolerance = tolerance
    }

    /// Sets a finer position than the location, until the touch moves.
    @objc(_compatSetPreciseWindowLocation:) func _compatSetPreciseWindowLocation(_ location: CGPoint) { state.precise = location }

    /// Sets which properties are estimates and which of them will be corrected.
    @objc(_compatSetEstimatedProperties:expectingUpdates:updateIndex:)
    func _compatSetEstimatedProperties(_ properties: UITouch.Properties, expectingUpdates: UITouch.Properties, updateIndex: NSNumber?) {
        state.estimated = properties
        state.expected = expectingUpdates
        state.updateIndex = updateIndex
    }

    /// When the touch last changed.
    @objc var timestamp: TimeInterval { state.timestamp }
    /// The touch's phase.
    @objc var phase: UITouch.Phase { state.phase }
    /// The taps in a row, this one included.
    @objc var tapCount: UInt { UInt(state.tapCount) }
    /// What makes the touch: a finger on the screen unless the event's maker said otherwise.
    @objc var type: UITouch.TouchType { state.type }
    /// How hard a pen presses; a finger reports no pressure.
    @objc var force: CGFloat { state.force }
    /// The hardest the input can press; 0 when it reports no pressure.
    @objc var maximumPossibleForce: CGFloat { state.maximumForce }
    /// The contact radius, in points.
    @objc var majorRadius: CGFloat { state.radius }
    /// The margin of error of the contact radius.
    @objc var majorRadiusTolerance: CGFloat { state.radiusTolerance }
    /// The angle to the screen; a finger stands upright on it.
    @objc var altitudeAngle: CGFloat { state.altitude }
    /// A pen's turn about its own axis.
    @objc var rollAngle: CGFloat { state.roll }
    /// The properties whose values are estimates.
    @objc var estimatedProperties: UITouch.Properties { state.estimated }
    /// The estimates a later event will correct.
    @objc var estimatedPropertiesExpectingUpdates: UITouch.Properties { state.expected }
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
    /// The finer position, or the location when there is none.
    @objc(preciseLocationInView:) func preciseLocation(in view: UIView?) -> CGPoint { place(state.precise ?? state.location, in: view) }
    /// The finer previous position, or the previous location when there is none.
    @objc(precisePreviousLocationInView:) func precisePreviousLocation(in view: UIView?) -> CGPoint {
        place(state.precisePrevious ?? state.previous, in: view)
    }
    /// Where a pen points in the view, from its x axis and clockwise.
    @objc(azimuthAngleInView:) func azimuthAngle(in view: UIView?) -> CGFloat {
        let direction = azimuthUnitVector(in: view)
        return direction == CGVector(dx: 0, dy: 0) ? 0 : atan2(direction.dy, direction.dx)
    }
    /// Where a pen points in the view; the zero vector for any other touch.
    @objc(azimuthUnitVectorInView:) func azimuthUnitVector(in view: UIView?) -> CGVector {
        guard state.type == .pencil else { return CGVector(dx: 0, dy: 0) }
        // The view may be turned, so the direction is that between two converted points.
        let origin = place(state.location, in: view)
        let tip = place(CGPoint(x: state.location.x + cos(state.azimuth), y: state.location.y + sin(state.azimuth)), in: view)
        let length = hypot(tip.x - origin.x, tip.y - origin.y)
        return length > 0 ? CGVector(dx: (tip.x - origin.x) / length, dy: (tip.y - origin.y) / length) : CGVector(dx: 0, dy: 0)
    }
    /// The number a later correction of estimates carries too.
    @objc var estimationUpdateIndex: NSNumber? { state.updateIndex }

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
    var tapCount = 0
    var type = UITouch.TouchType.direct
    var force: CGFloat = 0
    var maximumForce: CGFloat = 0
    var altitude: CGFloat = 0
    /// The direction a pen points in, across the window.
    var azimuth: CGFloat = 0
    var roll: CGFloat = 0
    var radius: CGFloat = 0
    var radiusTolerance: CGFloat = 0
    /// The positions finer than the locations, when there are such.
    var precise: CGPoint?
    var precisePrevious: CGPoint?
    var estimated: UITouch.Properties = []
    var expected: UITouch.Properties = []
    var updateIndex: NSNumber?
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
