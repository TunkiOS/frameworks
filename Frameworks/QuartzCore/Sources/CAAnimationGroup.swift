import Foundation
import QuartzCorePrivate

@objc @implementation
extension CAAnimationGroup {
    /// Makes an animation with the default settings.
    @objc override init() { super.init() }

    /// The animations in the group.
    @objc var animations: [CAAnimation]? {
        get { state.animations as? [CAAnimation] }
        set {
            state.animations = newValue
            state.childStates = newValue?.map(\.state)
        }
    }
}
