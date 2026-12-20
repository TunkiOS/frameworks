import CoreGraphics
import Foundation
import QuartzCorePrivate

// What the layer subclasses share: changing a value they keep in the way a
// layer changes its own, and a few values every one of them starts from.

extension CALayer {
    /// Makes a change to a property of a subclass: the action for the key
    /// is asked before the change (unless the transaction turns actions
    /// off) and run after it, and a key the class says needs display marks
    /// the layer for display.
    final func applyChange(_ key: String, _ change: () -> Void) {
        let pending = CATransaction.disableActions() ? nil : action(forKey: key)
        change()
        if type(of: self).needsDisplay(forKey: key) { setNeedsDisplay() }
        pending?.run(forKey: key, object: self, arguments: nil)
    }

    /// Sets a value kept in a state object, through `applyChange`; a value
    /// equal to the current one changes nothing and asks nothing.
    final func updateValue<State: AnyObject, Value>(_ key: String, in state: State, _ path: ReferenceWritableKeyPath<State, Value>,
                                                    to value: Value, equal: (Value, Value) -> Bool) {
        guard !equal(state[keyPath: path], value) else { return }
        applyChange(key) { state[keyPath: path] = value }
    }

    /// `updateValue` for values that compare with `==`.
    final func updateValue<State: AnyObject, Value: Equatable>(_ key: String, in state: State,
                                                               _ path: ReferenceWritableKeyPath<State, Value>, to value: Value) {
        updateValue(key, in: state, path, to: value, equal: { $0 == $1 })
    }
}

/// The identity as a 3D transform.
func identityTransform() -> CATransform3D { CATransform3DMakeTranslation(0, 0, 0) }
