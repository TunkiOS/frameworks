import Foundation
import CoreGraphics
import UIFoundation

// Shadows, as the system's on macOS 27.0 and Mac Catalyst 27.0. Neither AppKit nor UIKit is loaded when this
// framework is tested, so the tests have a color class of their own under the name this framework looks for.
// Against the system's frameworks (SYSTEM_FRAMEWORKS) the colors are the system's own.

#if SYSTEM_FRAMEWORKS
/// One of the system's named colors, `NSColor`'s under AppKit and `UIColor`'s under UIKit.
private func color(_ name: String) -> NSObject? {
    let type = (NSClassFromString(ProcessInfo.processInfo.isMacCatalystApp ? "UIColor" : "NSColor") as? NSObject.Type)
    return type?.perform(NSSelectorFromString(name + "Color"))?.takeUnretainedValue() as? NSObject
}
#else
/// A color for the tests: a gray, or a named one.
@objc(UIColor) final class TestColor: NSObject, NSCopying, NSSecureCoding {
    let name: String
    init(_ name: String) { self.name = name }
    @objc(colorWithWhite:alpha:) class func gray(white: CGFloat, alpha: CGFloat) -> TestColor { TestColor("gray \(white) \(alpha)") }
    static var supportsSecureCoding: Bool { true }
    init?(coder: NSCoder) { name = coder.decodeObject(of: NSString.self, forKey: "name") as String? ?? "" }
    func encode(with coder: NSCoder) { coder.encode(name, forKey: "name") }
    func copy(with zone: NSZone?) -> Any { self }
    override func isEqual(_ object: Any?) -> Bool { (object as? TestColor)?.name == name }
    override var hash: Int { name.hashValue }
    override var description: String { name }
}

private func color(_ name: String) -> NSObject? { TestColor(name) }
#endif

func runShadowTests() {
    let shadow = NSShadow()
    check(shadow.shadowOffset == .zero && shadow.shadowBlurRadius == 0 && shadow.shadowColor != nil, "a new shadow has no offset, no blur and a color")
    #if !SYSTEM_FRAMEWORKS
    check((shadow.shadowColor as? TestColor)?.name == "gray 0.0 \(1.0 / 3.0)", "the default color is black at a third of full opacity: \(String(describing: shadow.shadowColor))")
    #endif
    check(shadow.description == "NSShadow {0, 0}", "a new shadow describes its offset: \(shadow.description)")
    check(shadow.hash == 0, "a new shadow's hash is 0")
    check(archived(shadow).isEmpty, "a new shadow writes nothing: \(archived(shadow).keys.sorted())")
    check(roundTrip(shadow)?.isEqual(shadow) == true && roundTrip(shadow)?.shadowColor != nil, "a new shadow reads back with its color")

    let none = NSShadow()
    none.shadowColor = nil
    check(none.shadowColor == nil, "a color set to nil reads back as nil")
    check(none.description == "NSShadow {0, 0} color = {(null)}", "a shadow with no color says so: \(none.description)")
    check(archived(none)["NSShadowColor"] is NSNull && archived(none).count == 1, "a shadow with no color writes that it has none")
    check(roundTrip(none)?.shadowColor == nil, "a shadow with no color reads back with none")
    check(none.isEqual(shadow) && shadow.isEqual(none), "a shadow with no color equals one with the default color")

    let red = color("red")
    shadow.shadowOffset = CGSize(width: 1.5, height: -2)
    shadow.shadowBlurRadius = 3
    shadow.shadowColor = red
    check(shadow.description == "NSShadow {1.5, -2} blur = 3 color = {\(red?.description ?? "")}", "a shadow describes its offset, blur and color: \(shadow.description)")
    let keys = archived(shadow)
    check(Set(keys.keys) == ["NSShadowHoriz", "NSShadowVert", "NSShadowBlurRadius", "NSShadowColor"] && keys["NSShadowHoriz"] as? Double == 1.5
            && keys["NSShadowVert"] as? Double == -2 && keys["NSShadowBlurRadius"] as? Double == 3, "a shadow writes its offset, blur and color: \(keys.keys.sorted())")
    let back = roundTrip(shadow)
    check(back?.shadowOffset == CGSize(width: 1.5, height: -2) && back?.shadowBlurRadius == 3 && (back?.shadowColor as? NSObject)?.isEqual(red) == true && back?.isEqual(shadow) == true,
          "a shadow reads back equal")
    let copy = shadow.copy() as? NSShadow
    check(copy !== shadow && copy?.isEqual(shadow) == true && copy?.hash == shadow.hash, "a copy is another shadow, equal, with the same hash")
    copy?.shadowBlurRadius = 4
    check(copy?.isEqual(shadow) == false, "shadows that differ in blur are not equal")
    let other = NSShadow()
    other.shadowColor = red
    check(!other.isEqual(NSShadow()) && !other.isEqual(none), "a red shadow equals neither a new one nor one with no color")
    other.shadowColor = color("blue")
    let third = NSShadow()
    third.shadowColor = red
    check(!other.isEqual(third), "shadows that differ in color are not equal")
    other.shadowColor = color("red")
    check(other.isEqual(third) && !other.isEqual("x"), "shadows with equal colors are equal, and a shadow equals no string")

    // The offset is written with up to seventeen significant digits and the blur with up to six.
    for (width, height, blur, text) in [(0, 0, 1.123456789, "NSShadow {0, 0} blur = 1.12346"), (0, 0, 100000.5, "NSShadow {0, 0} blur = 100000"),
                                        (0, -0.0, 0, "NSShadow {0, -0}"), (-0.0, 0, -0.0, "NSShadow {-0, 0}"), (0, 0, -1.5, "NSShadow {0, 0} blur = -1.5"),
                                        (1.123456789, 100000.5, 1e7, "NSShadow {1.123456789, 100000.5} blur = 1e+07"),
                                        (1e20, 1e-7, 1e-7, "NSShadow {1e+20, 9.9999999999999995e-08} blur = 1e-07"),
                                        (1234567.5, 0.1, 0.1, "NSShadow {1234567.5, 0.10000000000000001} blur = 0.1"),
                                        (1e15, 1e16, 123456789, "NSShadow {1000000000000000, 10000000000000000} blur = 1.23457e+08"),
                                        (0.30000000000000004, 1.0 / 3.0, 1.0 / 3.0, "NSShadow {0.30000000000000004, 0.33333333333333331} blur = 0.333333")] as [(CGFloat, CGFloat, CGFloat, String)] {
        let numbered = NSShadow()
        numbered.shadowOffset = CGSize(width: width, height: height)
        numbered.shadowBlurRadius = blur
        check(numbered.description == text, "a shadow's numbers are written as \(text): \(numbered.description)")
    }

    let old = unarchived(NSShadow.self) {
        $0.encode(5.0, forKey: "UIShadowOffsetWidth")
        $0.encode(6.0, forKey: "UIShadowOffsetHeight")
        $0.encode(7.0, forKey: "UIShadowBlurRadius")
    }
    check(old?.shadowOffset == .zero && old?.shadowBlurRadius == 0, "the offset and the blur have one set of keys only")
}
