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
}
