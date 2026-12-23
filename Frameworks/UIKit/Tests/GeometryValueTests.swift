import Foundation
import UIKit

// Geometry boxed in NSValue. The encodings and the reading of a value of
// another type of the same size were recorded from the system's library on
// Mac Catalyst (Darwin 27.0); a value of another size raises there, which a
// test cannot catch from Swift, so it is not run.

func runGeometryValueTests() {
    let point = NSValue(cgPoint: CGPoint(x: 1, y: 2))
    check(String(cString: point.objCType) == "{CGPoint=dd}" && point.cgPointValue == CGPoint(x: 1, y: 2), "a point in a value")
    let rect = NSValue(cgRect: CGRect(x: 1, y: 2, width: 3, height: 4))
    check(String(cString: rect.objCType) == "{CGRect={CGPoint=dd}{CGSize=dd}}" && rect.cgRectValue == CGRect(x: 1, y: 2, width: 3, height: 4), "a rectangle in a value")
    check(String(cString: NSValue(cgSize: CGSize(width: 3, height: 4)).objCType) == "{CGSize=dd}", "a size's encoding")
    check(NSValue(cgSize: CGSize(width: 3, height: 4)).cgSizeValue == CGSize(width: 3, height: 4), "a size in a value")
    check(String(cString: NSValue(cgVector: CGVector(dx: 3, dy: 4)).objCType) == "{CGVector=dd}", "a vector's encoding")
    check(NSValue(cgVector: CGVector(dx: 3, dy: 4)).cgVectorValue == CGVector(dx: 3, dy: 4), "a vector in a value")
    let transform = CGAffineTransform(a: 1, b: 2, c: 3, d: 4, tx: 5, ty: 6)
    check(String(cString: NSValue(cgAffineTransform: transform).objCType) == "{CGAffineTransform=dddddd}", "a transform's encoding")
    check(NSValue(cgAffineTransform: transform).cgAffineTransformValue == transform, "a transform in a value")
    let insets = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    let boxedInsets = NSValue(uiEdgeInsets: insets)
    check(String(cString: boxedInsets.objCType) == "{UIEdgeInsets=dddd}" && boxedInsets.uiEdgeInsetsValue == insets, "insets in a value")
    let directional = NSDirectionalEdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4)
    let boxedDirectional = NSValue(directionalEdgeInsets: directional)
    check(String(cString: boxedDirectional.objCType) == "{NSDirectionalEdgeInsets=dddd}" && boxedDirectional.directionalEdgeInsetsValue == directional, "directional insets in a value")
    let offset = NSValue(uiOffset: UIOffset(horizontal: 1, vertical: 2))
    check(String(cString: offset.objCType) == "{UIOffset=dd}" && offset.uiOffsetValue == UIOffset(horizontal: 1, vertical: 2), "an offset in a value")

    // The type is not checked, only the size.
    let other = NSValue(cgPoint: CGPoint(x: 5, y: 6))
    check(other.cgSizeValue == CGSize(width: 5, height: 6) && other.cgVectorValue == CGVector(dx: 5, dy: 6), "a point read as a size or a vector")
    check(other.uiOffsetValue == UIOffset(horizontal: 5, vertical: 6), "a point read as an offset")
    check(boxedInsets.directionalEdgeInsetsValue == directional, "insets read as directional insets")
    check(NSValue(cgPoint: CGPoint(x: 1, y: 2)) == point, "equal points make equal values")
    check(!NSValue(cgPoint: CGPoint(x: 1, y: 2)).isEqual(NSValue(cgSize: CGSize(width: 1, height: 2))), "a point and a size are not equal values")
    check(boxedInsets.description == "UIEdgeInsets: {1, 2, 3, 4}", "a value's description")
}
