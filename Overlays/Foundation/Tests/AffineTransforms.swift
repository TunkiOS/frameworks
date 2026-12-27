// AffineTransform: what macOS 27.0.1's Foundation gives for the same calls.
import Foundation

func check(_ holds: Bool, _ what: String) {
    if !holds { print("FAIL: \(what)"); exit(1) }
}
func numbers(_ t: AffineTransform) -> [CGFloat] { [t.m11, t.m12, t.m21, t.m22, t.tX, t.tY] }
func expect(_ t: AffineTransform?, _ wanted: [CGFloat], _ what: String) {
    check(t.map { zip(numbers($0), wanted).allSatisfy { abs($0 - $1) <= 1e-12 } } ?? false, "\(what): \(t as Any)")
}

let t = AffineTransform(m11: 2, m12: 3, m21: 5, m22: 7, tX: 11, tY: 13)
check(t.description == "{m11:2.0, m12:3.0, m21:5.0, m22:7.0, tX:11.0, tY:13.0}" && t.debugDescription == t.description, "description")
check(AffineTransform() == .identity, "identity")
expect(.identity, [1, 0, 0, 1, 0, 0], "identity")
expect(.init(translationByX: 3, byY: 4), [1, 0, 0, 1, 3, 4], "translation")
expect(.init(scale: 3), [3, 0, 0, 3, 0, 0], "scale")
expect(.init(scaleByX: 3, byY: 4), [3, 0, 0, 4, 0, 0], "scale each way")
expect(.init(rotationByDegrees: 30), [0.8660254037844387, 0.5, -0.5, 0.8660254037844387, 0, 0], "degrees")
expect(.init(rotationByRadians: 0.5), [0.8775825618903728, 0.479425538604203, -0.479425538604203, 0.8775825618903728, 0, 0], "radians")

func changed(_ change: (inout AffineTransform) -> Void) -> AffineTransform { var copy = t; change(&copy); return copy }
let other = AffineTransform(m11: 1, m12: -2, m21: 3, m22: 5, tX: -7, tY: 4)
expect(changed { $0.translate(x: 17, y: 19) }, [2, 3, 5, 7, 140, 197], "translate")
expect(changed { $0.scale(3) }, [6, 9, 15, 21, 11, 13], "scale(_:)")
expect(changed { $0.scale(x: 3, y: 4) }, [6, 9, 20, 28, 11, 13], "scale(x:y:)")
expect(changed { $0.rotate(byDegrees: 90) }, [5, 7, -2, -3, 11, 13], "rotate(byDegrees:)")
expect(changed { $0.rotate(byRadians: 0.5) },
       [4.1522928168017605, 5.988726455900539, 3.429061732243458, 4.70480131742, 11, 13], "rotate(byRadians:)")
expect(changed { $0.append(other) }, [11, 11, 26, 25, 43, 47], "append")
expect(changed { $0.prepend(other) }, [-8, -11, 31, 44, 17, 20], "prepend")
expect(t.inverted(), [-7, 3, 5, -2, 12, -7], "inverted")
expect(changed { $0.invert() }, [-7, 3, 5, -2, 12, -7], "invert")
check(AffineTransform(m11: 1, m12: 2, m21: 2, m22: 4, tX: 1, tY: 1).inverted() == nil, "no inverse")

// Below a fixed area there is no inverse, whatever the size of the numbers.
func hasInverse(_ x: CGFloat, _ y: CGFloat) -> Bool { AffineTransform(scaleByX: x, byY: y).inverted() != nil }
check(!hasInverse(2.22045e-16, 1) && hasInverse(2.2205e-16, 1) && hasInverse(-2.2205e-16, 1), "the smallest area")
check(!hasInverse(1e-10, 1e-10) && hasInverse(1e-7, 1e-7) && hasInverse(1e20, 1e-30), "a small area of small numbers")
check(AffineTransform(scale: .nan).inverted()?.m11.isNaN == true, "not a number")

// Infinities and NaNs. Moving and scaling keep them where they are, where a product of the two transforms spreads them.
func same(_ transform: AffineTransform, _ wanted: [CGFloat], _ what: String) {
    check(zip(numbers(transform), wanted).allSatisfy { $0 == $1 || $0.isNaN && $1.isNaN }, "\(what): \(transform)")
}
let endless = AffineTransform(scaleByX: .infinity, byY: 2)
func after(_ change: (inout AffineTransform) -> Void, _ start: AffineTransform = endless) -> AffineTransform { var copy = start; change(&copy); return copy }
same(after { $0.scale(x: 0.1, y: 0.5) }, [.infinity, 0, 0, 1, 0, 0], "scale(x:y:) of an infinity")
same(after { $0.scale(3) }, [.infinity, 0, 0, 6, 0, 0], "scale(_:) of an infinity")
same(after { $0.scale(0) }, [.nan, 0, 0, 0, 0, 0], "an infinity by zero")
same(after { $0.prepend(.init(scaleByX: 2, byY: 3)) }, [.infinity, 0, .nan, 6, .nan, 0], "scale prepended to an infinity")
same(after { $0.append(.init(scaleByX: 2, byY: 3)) }, [.infinity, .nan, 0, 6, 0, 0], "scale appended to an infinity")
same(after { $0.translate(x: 7.5, y: 0.5) }, [.infinity, 0, 0, 2, .infinity, 1], "translate of an infinity")
same(after { $0.translate(x: 0, y: 0) }, [.infinity, 0, 0, 2, .nan, 0], "no translation of an infinity")
same(after { $0.prepend(.init(translationByX: 1, byY: 0)) }, [.infinity, 0, .nan, 2, .infinity, 0], "translation prepended to an infinity")
same(after { $0.rotate(byDegrees: 0) }, [.infinity, 0, .nan, 2, .nan, 0], "no rotation of an infinity")
same(after({ $0.scale(x: .infinity, y: 1) }, .identity), [.infinity, .nan, 0, 1, 0, 0], "scale by an infinity")
same(after({ $0.scale(x: .nan, y: 1) }, t), [.nan, .nan, 5, 7, 11, 13], "scale by a NaN")
same(after({ $0.translate(x: .infinity, y: 0) }, .identity), [1, 0, 0, 1, .infinity, .nan], "translate by an infinity")
same(after { $0.scale(x: 0.1, y: 0.3); $0.translate(x: 7.7, y: 0.1); $0.scale(3) }, [.infinity, 0, 0, 0.6 * 3, .infinity, 0.6 * 0.1], "one after the other")

let point = t.transform(NSPoint(x: 1, y: 2)), size = t.transform(NSSize(width: 1, height: 2))
check(point.x == 23 && point.y == 30, "point")
check(size.width == 12 && size.height == 17, "size")

let written = try JSONEncoder().encode(t)
check(String(decoding: written, as: UTF8.self) == "[2,3,5,7,11,13]", "encoded")
check(try JSONDecoder().decode(AffineTransform.self, from: written) == t, "decoded")
check((try? JSONDecoder().decode(AffineTransform.self, from: Data("[1,2,3,4,5]".utf8))) == nil, "too few numbers")

let object = t as NSAffineTransform
check(object.transformStruct.m21 == 5 && object.transformStruct.tY == 13, "bridged")
check((object as AffineTransform) == t && (object as Any) as? AffineTransform == t, "bridged back")
check(object._toCustomAnyHashable() == AnyHashable(t), "one key for both")
print("PASS: affine transforms")
