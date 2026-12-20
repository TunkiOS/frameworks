import CoreGraphics
import Foundation

/// Which class of animation a state belongs to, so that evaluating one
/// does not need the class itself.
public enum AnimationKind: Sendable {
    /// A plain animation, which changes nothing by itself.
    case base
    /// A property animation with no from, to or keyframes of its own.
    case property
    /// A basic animation: from, to and by.
    case basic
    /// A keyframe animation.
    case keyframe
    /// A spring animation.
    case spring
    /// A transition.
    case transition
    /// A group of animations.
    case group

    /// Whether the animation changes the value of a key path.
    public var isProperty: Bool {
        switch self {
        case .property, .basic, .keyframe, .spring: return true
        default: return false
        }
    }
}

/// Everything an animation of any class holds, in one object so that a
/// copy is one step and the classes of the hierarchy share it. Each
/// class's properties read and write the fields that concern it.
public final class AnimationState {
    public init(kind: AnimationKind = .base) { self.kind = kind }

    public var kind: AnimationKind
    // Timing and pacing: every animation.
    public var timing = AnimationTiming()
    /// The timing function object, as its class keeps it.
    public var timingFunction: AnyObject?
    /// What the timing function does to a fraction of a pass.
    public var easing: ((Double) -> Double)?
    /// The delegate object.
    public var delegate: AnyObject?
    public var removedOnCompletion = true

    // A property animation.
    public var keyPath: String?
    public var additive = false
    public var cumulative = false
    /// The value function object, and the transform it makes of numbers.
    public var valueFunction: AnyObject?
    public var valueTransform: (([Double]) -> [Double])?
    public var fromValue: Any?
    public var toValue: Any?
    public var byValue: Any?

    // A keyframe animation.
    public var values: [Any]?
    public var path: CGPath?
    public var keyTimes: [NSNumber]?
    /// The timing function objects of the stretches, and what each does.
    public var timingFunctions: [AnyObject]?
    public var easings: [(Double) -> Double] = []
    public var calculationMode = "linear"
    public var tensionValues: [NSNumber]?
    public var continuityValues: [NSNumber]?
    public var biasValues: [NSNumber]?
    public var rotationMode: String?

    // A spring animation.
    public var mass = 1.0
    public var stiffness = 100.0
    public var damping = 10.0
    public var initialVelocity = 0.0
    public var allowsOverdamping = false

    // A transition.
    public var type = "fade"
    public var subtype: String?
    public var startProgress: Float = 0
    public var endProgress: Float = 1
    /// The filter a transition applies, as the class keeps it.
    public var transitionFilter: Any?

    /// The lowest, highest and preferred frame rates the animation asks for; 0 for no preference.
    public var frameRate: (minimum: Float, maximum: Float, preferred: Float) = (0, 0, 0)

    // A group.
    /// The animations as the group's class keeps them, and their states.
    public var animations: [AnyObject]?
    public var childStates: [AnimationState]?

    /// Takes on every setting of another state.
    public func assign(from other: AnimationState) {
        timing = other.timing
        transitionFilter = other.transitionFilter
        frameRate = other.frameRate
        kind = other.kind
        timingFunction = other.timingFunction
        easing = other.easing
        delegate = other.delegate
        removedOnCompletion = other.removedOnCompletion
        keyPath = other.keyPath
        additive = other.additive
        cumulative = other.cumulative
        valueFunction = other.valueFunction
        valueTransform = other.valueTransform
        fromValue = other.fromValue
        toValue = other.toValue
        byValue = other.byValue
        values = other.values
        path = other.path
        keyTimes = other.keyTimes
        timingFunctions = other.timingFunctions
        easings = other.easings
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
        childStates = other.childStates
    }

    /// Another object with the same settings.
    /// Set while the animation runs on a layer: whether its delegate has
    /// been told it began, and whether it has been told it stopped. A copy
    /// starts with neither.
    public var started = false
    public var stopped = false
    /// The transaction whose completion the animation holds until it ends.
    public var transactionHold: Int?

    public func copy() -> AnimationState {
        let other = AnimationState(kind: kind)
        other.assign(from: self)
        return other
    }

    /// The spring the settings describe.
    public var spring: SpringSolver {
        SpringSolver(mass: mass, stiffness: stiffness, damping: damping, velocity: initialVelocity, allowsOverdamping: allowsOverdamping)
    }
}
