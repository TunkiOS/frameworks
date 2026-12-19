import CoreGraphics
import Foundation
import QuartzCorePrivate

/// Everything an animation of any class holds, in one object so that a
/// copy is one step and the classes of the hierarchy share it. Each
/// class's properties read and write the fields that concern it.
final class AnimationState {
    // Timing and pacing: every animation.
    var timing = AnimationTiming()
    var timingFunction: CAMediaTimingFunction?
    var delegate: (any CAAnimationDelegate)?
    var removedOnCompletion = true

    // A property animation.
    var keyPath: String?
    var additive = false
    var cumulative = false
    var valueFunction: CAValueFunction?
    var fromValue: Any?
    var toValue: Any?
    var byValue: Any?

    // A keyframe animation.
    var values: [Any]?
    var path: CGPath?
    var keyTimes: [NSNumber]?
    var timingFunctions: [CAMediaTimingFunction]?
    var calculationMode = "linear"
    var tensionValues: [NSNumber]?
    var continuityValues: [NSNumber]?
    var biasValues: [NSNumber]?
    var rotationMode: String?

    // A spring animation.
    var mass = 1.0
    var stiffness = 100.0
    var damping = 10.0
    var initialVelocity = 0.0
    var allowsOverdamping = false

    // A transition.
    var type = "fade"
    var subtype: String?
    var startProgress: Float = 0
    var endProgress: Float = 1

    // A group.
    var animations: [CAAnimation]?

    /// Takes on every setting of another state.
    func assign(from other: AnimationState) {
        timing = other.timing
        timingFunction = other.timingFunction
        delegate = other.delegate
        removedOnCompletion = other.removedOnCompletion
        keyPath = other.keyPath
        additive = other.additive
        cumulative = other.cumulative
        valueFunction = other.valueFunction
        fromValue = other.fromValue
        toValue = other.toValue
        byValue = other.byValue
        values = other.values
        path = other.path
        keyTimes = other.keyTimes
        timingFunctions = other.timingFunctions
        calculationMode = other.calculationMode
        tensionValues = other.tensionValues
        continuityValues = other.continuityValues
        biasValues = other.biasValues
        rotationMode = other.rotationMode
        mass = other.mass
        stiffness = other.stiffness
        damping = other.damping
        initialVelocity = other.initialVelocity
        allowsOverdamping = other.allowsOverdamping
        type = other.type
        subtype = other.subtype
        startProgress = other.startProgress
        endProgress = other.endProgress
        animations = other.animations
    }

    /// Another object with the same settings.
    /// Set while the animation runs on a layer: whether its delegate has
    /// been told it began, and whether it has been told it stopped. A copy
    /// starts with neither.
    var started = false
    var stopped = false
    /// The transaction whose completion the animation holds until it ends.
    var transactionHold: Int?

    func copy() -> AnimationState {
        let other = AnimationState()
        other.assign(from: self)
        return other
    }

    /// The spring the settings describe.
    var spring: SpringSolver {
        SpringSolver(mass: mass, stiffness: stiffness, damping: damping, velocity: initialVelocity, allowsOverdamping: allowsOverdamping)
    }
}
