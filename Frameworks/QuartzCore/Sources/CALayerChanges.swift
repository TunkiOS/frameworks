import CoreGraphics
import Foundation

// What the layer subclasses share: changing a value they keep in the way a
// layer changes its own, and a few values every one of them starts from.

extension CALayer {
    /// Makes a change to a property of a subclass: the action for the key
    /// is asked before the change (unless the transaction turns actions
    /// off) and run after it, and a key the class says needs display marks
    /// the layer for display.
    final func applyChange(_ key: String, _ change: () -> Void) {
        let pending = CATransaction.disableActions ? nil : action(forKey: key)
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

/// Whether two optional objects are both absent or equal by `isEqual`.
func sameObject(_ a: Any?, _ b: Any?) -> Bool {
    switch (a, b) {
    case (nil, nil): return true
    case (let a?, let b?): return (a as AnyObject).isEqual(b)
    default: return false
    }
}

/// An opaque color in the sRGB space, the form the layers' color defaults take.
func sRGBColor(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: red, green: green, blue: blue, alpha: alpha)
}

/// The identity as a 3D transform.
func identityTransform() -> CATransform3D { CATransform3DMakeTranslation(0, 0, 0) }

/// A point, size or rectangle as the object a default-value lookup answers with.
func boxedValue(_ point: CGPoint) -> NSValue {
    var value = point
    return NSValue(bytes: &value, objCType: "{CGPoint=dd}")
}

func boxedValue(_ size: CGSize) -> NSValue {
    var value = size
    return NSValue(bytes: &value, objCType: "{CGSize=dd}")
}

func boxedValue(_ rect: CGRect) -> NSValue {
    var value = rect
    return NSValue(bytes: &value, objCType: "{CGRect={CGPoint=dd}{CGSize=dd}}")
}
