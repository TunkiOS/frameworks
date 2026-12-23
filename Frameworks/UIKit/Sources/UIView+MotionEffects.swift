import Foundation
import ObjectiveC

@objc(UIViewMotionEffects) @implementation
extension UIView {
    /// Adds an effect once; with no device motion, it changes nothing.
    @objc(addMotionEffect:) func addMotionEffect(_ effect: UIMotionEffect) {
        var effects = motionEffects
        guard !effects.contains(where: { $0 === effect }) else { return }
        effects.append(effect)
        motionEffects = effects
    }

    /// Takes an effect out.
    @objc(removeMotionEffect:) func removeMotionEffect(_ effect: UIMotionEffect) {
        motionEffects = motionEffects.filter { $0 !== effect }
    }

    /// The effects, kept with the view.
    @objc var motionEffects: [UIMotionEffect] {
        get { objc_getAssociatedObject(self, &MotionEffectStorage.key) as? [UIMotionEffect] ?? [] }
        set { objc_setAssociatedObject(self, &MotionEffectStorage.key, newValue as NSArray, .OBJC_ASSOCIATION_COPY_NONATOMIC) }
    }
}

/// The key a view's motion effects are kept under.
enum MotionEffectStorage {
    nonisolated(unsafe) static var key: UInt8 = 0
}
