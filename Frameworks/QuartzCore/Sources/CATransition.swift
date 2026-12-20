import Foundation
import QuartzCorePrivate

@objc @implementation
extension CATransition {
    /// Makes an animation with the default settings.
    @objc override init() { super.init() }

    /// Makes the animation from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Archiving is secure.
    @objc public override class var supportsSecureCoding: Bool { true }

    /// The effect.
    @objc var type: CATransitionType {
        get { CATransitionType(rawValue: state.type) }
        set { state.type = newValue.rawValue }
    }

    /// The side the effect comes from.
    @objc var subtype: CATransitionSubtype? {
        get { state.subtype.map { CATransitionSubtype(rawValue: $0) } }
        set { state.subtype = newValue?.rawValue }
    }

    /// How far through the effect it begins.
    @objc var startProgress: Float {
        get { state.startProgress }
        set { state.startProgress = newValue }
    }

    /// How far through the effect it ends.
    @objc var endProgress: Float {
        get { state.endProgress }
        set { state.endProgress = newValue }
    }

    /// A filter the transition applies.
    @objc var filter: Any? {
        get { state.transitionFilter }
        set { state.transitionFilter = newValue }
    }
}
