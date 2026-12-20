import CoreImage
import Foundation

/// `CIColor`: construction, components, text, the named colors, equality and archiving.
func runColorTests() {
    let c = CIColor(red: 1, green: 0.5, blue: 0.25)
    check(c.red == 1 && c.green == 0.5 && c.blue == 0.25 && c.alpha == 1, "components read back, alpha defaults to 1")
    check(c.numberOfComponents == 4 && c.components[0] == 1 && c.components[2] == 0.25 && c.components[3] == 1, "the component array")
    check(c.stringRepresentation == "1 0.5 0.25 1", "text of a color")
    check(CIColor(red: 0.1, green: 0.2, blue: 0.3, alpha: 0.4).alpha == 0.4, "alpha is kept")
    check(c.colorSpace.name == CGColorSpace.sRGB, "colors are in sRGB")

    let parsed = CIColor(string: "1 0 0 0.5")
    check(parsed.red == 1 && parsed.alpha == 0.5, "text parses")
    check(CIColor(string: "garbage").stringRepresentation == "0 0 0 1", "text with no numbers is black")
    check(CIColor(string: "0.5").stringRepresentation == "0.5 0.5 0.5 1", "one number is a gray")
    check(CIColor(string: "0.5 0.25").stringRepresentation == "0.5 0.5 0.5 0.25", "two numbers are gray and alpha")
    check(CIColor(string: "1 0 0").alpha == 1, "three numbers are a color")

    let cg = CIColor(cgColor: CGColor(srgbRed: 0.2, green: 0.4, blue: 0.6, alpha: 0.8))
    check(abs(cg.red - 0.2) < 1e-6 && abs(cg.blue - 0.6) < 1e-6 && abs(cg.alpha - 0.8) < 1e-6, "from a CGColor")
    let gray = CIColor(cgColor: CGColor(gray: 0.5, alpha: 1))
    check(gray.red == gray.green && gray.green == gray.blue && gray.red > 0.5 && gray.red < 0.6, "a gray CGColor is converted to sRGB")

    let p3 = CGColorSpace(name: CGColorSpace.displayP3)!
    let wide = CIColor(red: 0.5, green: 0.25, blue: 0.75, alpha: 1, colorSpace: p3)
    check(wide != nil && wide?.colorSpace.name == CGColorSpace.displayP3 && wide?.green == 0.25, "components in another RGB space")
    check(CIColor(red: 1, green: 1, blue: 1, colorSpace: p3)?.alpha == 1, "opaque with a space")
    check(CIColor(red: 1, green: 1, blue: 1, alpha: 1, colorSpace: CGColorSpaceCreateDeviceGray()) == nil, "a gray space is refused")
    check(CIColor(red: 1, green: 1, blue: 1, colorSpace: CGColorSpaceCreateDeviceCMYK()) == nil, "a CMYK space is refused")

    check(CIColor.black.stringRepresentation == "0 0 0 1" && CIColor.white.stringRepresentation == "1 1 1 1", "black and white")
    check(CIColor.gray.stringRepresentation == "0.5 0.5 0.5 1", "gray")
    check(CIColor.red.stringRepresentation == "1 0 0 1" && CIColor.green.stringRepresentation == "0 1 0 1" &&
          CIColor.blue.stringRepresentation == "0 0 1 1", "primaries")
    check(CIColor.cyan.stringRepresentation == "0 1 1 1" && CIColor.magenta.stringRepresentation == "1 0 1 1" &&
          CIColor.yellow.stringRepresentation == "1 1 0 1", "secondaries")
    check(CIColor.clear.stringRepresentation == "0 0 0 0", "clear")

    check(CIColor.color(red: 1, green: 0, blue: 0, alpha: 1) == CIColor.red, "factory with alpha")
    check(CIColor.color(red: 1, green: 0, blue: 0) == CIColor.red, "factory without alpha")
    check(CIColor.color(string: "0 0 1 1") == CIColor.blue, "factory with text")
    check(CIColor.color(cgColor: CGColor(srgbRed: 0, green: 1, blue: 0, alpha: 1)) == CIColor.green, "factory with a CGColor")
    check(CIColor(red: 1, green: 0, blue: 0) != CIColor(red: 0, green: 1, blue: 0), "different colors differ")
    check(CIColor.red.hash == CIColor(red: 1, green: 0, blue: 0).hash, "equal colors hash alike")
    check((CIColor.red.copy() as AnyObject) === CIColor.red || (CIColor.red.copy() as? CIColor) == CIColor.red, "a copy is equal")
    check(CIColor.supportsSecureCoding, "colors adopt secure coding")

    let source = CIColor(red: 0.1, green: 0.2, blue: 0.3, alpha: 0.4)
    let back = roundTrip(source)
    check(back == source && back?.colorSpace.name == CGColorSpace.sRGB, "an archived color comes back equal")
    let wideBack = roundTrip(wide!)
    check(wideBack == wide && wideBack?.colorSpace.name == CGColorSpace.displayP3, "the color space is archived by name")
}
