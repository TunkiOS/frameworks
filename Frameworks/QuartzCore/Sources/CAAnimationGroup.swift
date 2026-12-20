import Foundation
import QuartzCorePrivate

@objc @implementation
extension CAAnimationGroup {
    /// Makes an animation with the default settings.
    @objc override init() { super.init() }

    /// Makes the animation from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Archiving is secure.
    @objc public override class var supportsSecureCoding: Bool { true }

    /// The animations in the group.
    @objc var animations: [CAAnimation]? {
        get { state.animations as? [CAAnimation] }
        set {
            state.animations = newValue
            state.childStates = newValue?.map(\.state)
        }
    }
}
