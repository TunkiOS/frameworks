import UIKit

// Colors made from Core Graphics colors, gray levels and alphas out of range. Every value was recorded with UIKit on Mac Catalyst 27.0.

private func number(_ value: CGFloat) -> String { String(format: "%g", (Double(value) * 100).rounded() / 100 + 0) }
private func expect(_ name: String, _ got: String, _ wanted: String) { check(got == wanted, "QUIRK: \(name) is\n\(got)\nand not\n\(wanted)") }
private func values(_ color: UIColor) -> String {
    var (r, g, b, a, w, wa) = (CGFloat(9), CGFloat(9), CGFloat(9), CGFloat(9), CGFloat(9), CGFloat(9))
    let hasRGB = color.getRed(&r, green: &g, blue: &b, alpha: &a), hasWhite = color.getWhite(&w, alpha: &wa)
    return "\(hasRGB) " + [r, g, b, a].map(number).joined(separator: " ") + " gray \(hasWhite) \(number(w)) \(number(wa))"
}
private func raw(_ color: UIColor) -> String {
    "\(color.cgColor.colorSpace?.name as String? ?? "none") " + (color.cgColor.components ?? []).map(number).joined(separator: " ")
}

func runGivenColorTests() {
    func made(_ space: CFString, _ parts: [CGFloat]) -> CGColor { CGColor(colorSpace: CGColorSpace(name: space)!, components: parts)! }
    let rgb: [CGFloat] = [0.2, 0.4, 0.6, 0.5]
    func look(_ given: CGColor) -> String {
        let color = UIColor(cgColor: given), faded = color.withAlphaComponent(0.25)
        return "\(values(color)) | \(raw(color)) | \(raw(faded)) | \(color == UIColor(cgColor: given)) \(color == UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.5)) | \(color)"
    }
    expect("a linear color", look(made(CGColorSpace.linearSRGB, rgb)), "true 0.48 0.67 0.8 0.5 gray true 0.64 0.5 | kCGColorSpaceLinearSRGB 0.2 0.4 0.6 0.5 | kCGColorSpaceLinearSRGB 0.2 0.4 0.6 0.25 | true false | kCGColorSpaceModelRGB 0.2 0.4 0.6 0.5")
    expect("a Display P3 color", look(made(CGColorSpace.displayP3, rgb)), "true 0.1 0.41 0.62 0.5 gray true 0.38 0.5 | kCGColorSpaceDisplayP3 0.2 0.4 0.6 0.5 | kCGColorSpaceDisplayP3 0.2 0.4 0.6 0.25 | true false | kCGColorSpaceModelRGB 0.2 0.4 0.6 0.5")
    expect("an sRGB color", look(made(CGColorSpace.sRGB, rgb)), "true 0.2 0.4 0.6 0.5 gray true 0.38 0.5 | kCGColorSpaceSRGB 0.2 0.4 0.6 0.5 | kCGColorSpaceSRGB 0.2 0.4 0.6 0.25 | true false | kCGColorSpaceModelRGB 0.2 0.4 0.6 0.5")
    expect("a color past the edge", look(made(CGColorSpace.extendedSRGB, [1.2, 0.4, -0.6, 0.5])), "true 1.2 0.4 -0.6 0.5 gray true 0.68 0.5 | kCGColorSpaceExtendedSRGB 1.2 0.4 -0.6 0.5 | kCGColorSpaceExtendedSRGB 1.2 0.4 -0.6 0.25 | true false | UIExtendedSRGBColorSpace 1.2 0.4 -0.6 0.5")
    expect("a generic gray", look(made(CGColorSpace.genericGrayGamma2_2, [0.5, 0.5])), "true 0.5 0.5 0.5 0.5 gray true 0.5 0.5 | kCGColorSpaceGenericGrayGamma2_2 0.5 0.5 | kCGColorSpaceGenericGrayGamma2_2 0.5 0.25 | true false | kCGColorSpaceModelMonochrome 0.5 0.5")
    expect("a linear gray", look(made(CGColorSpace.linearGray, [0.5, 0.5])), "true 0.74 0.74 0.74 0.5 gray true 0.74 0.5 | kCGColorSpaceLinearGray 0.5 0.5 | kCGColorSpaceLinearGray 0.5 0.25 | true false | kCGColorSpaceModelMonochrome 0.5 0.5")
    expect("an extended gray", look(made(CGColorSpace.extendedGray, [1.5, 0.5])), "true 1.5 1.5 1.5 0.5 gray true 1.5 0.5 | kCGColorSpaceExtendedGray 1.5 0.5 | kCGColorSpaceExtendedGray 1.5 0.25 | true false | UIExtendedGrayColorSpace 1.5 0.5")
    expect("a Lab color", look(made(CGColorSpace.genericLab, [50, 20, 30, 1])), "true 0.63 0.41 0.27 1 gray true 0.47 1 | kCGColorSpaceGenericLab 50 20 30 1 | kCGColorSpaceGenericLab 50 20 30 0.25 | true false | kCGColorSpaceModelLab 50 20 30 1")

    expect("an alpha above 1", values(UIColor(red: 0.1, green: 0.2, blue: 0.3, alpha: 1.5)), "true 0.1 0.2 0.3 1 gray true 0.19 1")
    expect("an alpha below 0", values(UIColor(white: 0.2, alpha: -1)), "true 0.2 0.2 0.2 0 gray true 0.2 0")
    expect("one above 1 of a hue", values(UIColor(hue: 0.1, saturation: 0.2, brightness: 0.3, alpha: 3)), "true 0.3 0.28 0.24 1 gray true 0.28 1")
    expect("one given later", values(UIColor.red.withAlphaComponent(4)), "true 1 0 0 1 gray true 0.51 1")
    expect("red", "\(values(.red)) \(raw(.red))", "true 1 0 0 1 gray true 0.51 1 kCGColorSpaceExtendedSRGB 1 0 0 1")
    expect("a level past 1", values(UIColor(white: 1.5, alpha: 1)), "true 1.5 1.5 1.5 1 gray true 1.5 1")
}
