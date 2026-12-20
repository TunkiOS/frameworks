import CoreGraphics
import Foundation

// Small helpers the layers and animations share.

/// Whether two optional objects are both absent or equal by `isEqual`.
public func sameObject(_ a: Any?, _ b: Any?) -> Bool {
    switch (a, b) {
    case (nil, nil): return true
    case (let a?, let b?): return (a as AnyObject).isEqual(b)
    default: return false
    }
}

/// An opaque color in the sRGB space, the form the layers' color defaults take.
public func sRGBColor(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: red, green: green, blue: blue, alpha: alpha)
}

/// A point as the object a default-value lookup answers with: an `NSValue`.
public func boxedValue(_ point: CGPoint) -> NSValue {
    var value = point
    return NSValue(bytes: &value, objCType: "{CGPoint=dd}")
}

/// A size as an `NSValue`.
public func boxedValue(_ size: CGSize) -> NSValue {
    var value = size
    return NSValue(bytes: &value, objCType: "{CGSize=dd}")
}

/// A rectangle as an `NSValue`.
public func boxedValue(_ rect: CGRect) -> NSValue {
    var value = rect
    return NSValue(bytes: &value, objCType: "{CGRect={CGPoint=dd}{CGSize=dd}}")
}
