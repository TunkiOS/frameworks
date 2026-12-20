import Foundation
import QuartzCorePrivate

@objc @implementation
extension CASpringAnimation {
    /// Makes an animation with the default settings.
    @objc override init() { super.init() }

    /// Makes the animation from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Archiving is secure.
    @objc public override class var supportsSecureCoding: Bool { true }

    /// Makes a spring that swings in about the given time with the given bounce, and lasts until it settles.
    @objc(initWithPerceptualDuration:bounce:)
    init(perceptualDuration: CFTimeInterval, bounce: CGFloat) {
        super.init()
        let spring = SpringSolver.perceptual(duration: perceptualDuration, bounce: Double(bounce))
        state.mass = spring.mass
        state.stiffness = spring.stiffness
        state.damping = spring.damping
        state.allowsOverdamping = true
        state.timing.duration = spring.settlingDuration
    }

    /// The mass on the spring.
    @objc var mass: CGFloat {
        get { CGFloat(state.mass) }
        set { state.mass = Double(newValue) }
    }

    /// How hard the spring pulls.
    @objc var stiffness: CGFloat {
        get { CGFloat(state.stiffness) }
        set { state.stiffness = Double(newValue) }
    }

    /// How strongly motion is resisted.
    @objc var damping: CGFloat {
        get { CGFloat(state.damping) }
        set { state.damping = Double(newValue) }
    }

    /// The speed at the start.
    @objc var initialVelocity: CGFloat {
        get { CGFloat(state.initialVelocity) }
        set { state.initialVelocity = Double(newValue) }
    }

    /// Whether a damping past critical is used as it is.
    @objc var allowsOverdamping: Bool {
        get { state.allowsOverdamping }
        set { state.allowsOverdamping = newValue }
    }

    /// How long until the spring stays within a thousandth of its end.
    @objc var settlingDuration: CFTimeInterval { state.spring.settlingDuration }

    /// Seconds of one swing with no damping.
    @objc var perceptualDuration: CFTimeInterval { state.spring.perceptualDuration }

    /// 0 at critical damping, positive when it overshoots, negative when overdamped.
    @objc var bounce: CGFloat { CGFloat(state.spring.bounce) }

    /// How far from the start to the end the spring has got.
    @objc(_compatProgressAtElapsedTime:)
    func _compatProgress(atElapsedTime time: CFTimeInterval) -> Double { state.spring.progress(at: time) }
}
