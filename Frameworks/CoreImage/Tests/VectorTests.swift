import CoreImage
import Foundation

/// `CIVector`: construction, the accessors, text, equality and archiving.
func runVectorTests() {
    let v = CIVector(x: 1, y: 2, z: 3, w: 4)
    check(v.count == 4 && v.x == 1 && v.y == 2 && v.z == 3 && v.w == 4, "four values read back")
    check(v.value(at: 3) == 4 && v.value(at: 4) == 0 && v.value(at: 100) == 0, "values past the end are 0")
    check(CIVector(x: 5).count == 1 && CIVector(x: 5).y == 0, "one value")
    check(CIVector(x: 1, y: 2).count == 2 && CIVector(x: 1, y: 2, z: 3).count == 3, "two and three values")
    check(CIVector(x: 1, y: 2).stringRepresentation == "[1 2]", "text of two values")
    check(CIVector(x: 1.5, y: 2).stringRepresentation == "[1.5 2]", "text keeps fractions")
    let many: [CGFloat] = [1, 2, 3, 4, 5]
    check(CIVector(values: many, count: 5).count == 5 && CIVector(values: many, count: 5).value(at: 4) == 5, "five values")
    check(CIVector(values: many, count: 5).stringRepresentation == "[1 2 3 4 5]", "text of five")
    check(CIVector(values: many, count: 0).count == 0 && CIVector(values: many, count: 0).stringRepresentation == "[]", "empty vector")

    check(CIVector(string: "[1 2 3]").count == 3 && CIVector(string: "[1 2 3]").w == 0, "text parses")
    check(CIVector(string: "4, 5").y == 5, "commas parse")
    check(CIVector(string: "zzz").count == 0, "words are skipped")

    let p = CIVector(cgPoint: CGPoint(x: 3, y: 4))
    check(p.count == 2 && p.cgPointValue == CGPoint(x: 3, y: 4), "point round trip")
    let r = CIVector(cgRect: CGRect(x: 1, y: 2, width: 3, height: 4))
    check(r.count == 4 && r.cgRectValue == CGRect(x: 1, y: 2, width: 3, height: 4), "rectangle round trip")
    let t = CGAffineTransform(a: 1, b: 2, c: 3, d: 4, tx: 5, ty: 6)
    check(CIVector(cgAffineTransform: t).count == 6 && CIVector(cgAffineTransform: t).cgAffineTransformValue == t, "transform round trip")
    check(CIVector(x: 1).cgPointValue == CGPoint(x: 1, y: 0), "a short vector reads missing values as 0")

    check(CIVector.vector(x: 1, y: 2).stringRepresentation == "[1 2]", "factory with two values")
    check(CIVector.vector(values: many, count: 3).count == 3, "factory with a pointer")
    check(CIVector.vector(string: "[7 8]").x == 7, "factory with text")
    check(CIVector.vector(cgRect: CGRect(x: 0, y: 0, width: 1, height: 1)).count == 4, "factory with a rectangle")

    check(CIVector(x: 1, y: 2) == CIVector(x: 1, y: 2) && CIVector(x: 1, y: 2) != CIVector(x: 1, y: 3), "equality compares values")
    check(CIVector(x: 1, y: 2).hash == CIVector(x: 1, y: 2).hash, "equal vectors hash alike")
    check((v.copy() as AnyObject) === v, "a copy is the vector")
    check(CIVector.supportsSecureCoding, "vectors adopt secure coding")

    let back = roundTrip(v)
    check(back == v, "an archived vector comes back equal")
    check(roundTrip(CIVector(values: many, count: 0))?.count == 0, "an empty vector archives")
}
