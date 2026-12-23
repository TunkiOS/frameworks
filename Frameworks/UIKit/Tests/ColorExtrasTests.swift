import Foundation
import UIKit
import CoreImage

// UIColor's other spaces, exposures, prominence, spoken names and archives,
// as the system's Mac Catalyst 27.0 UIKit gives them.

private func rgba(_ color: UIColor) -> [CGFloat] {
    var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
    _ = color.getRed(&r, green: &g, blue: &b, alpha: &a)
    return [r, g, b, a]
}

private func near(_ a: [CGFloat], _ b: [CGFloat], _ tolerance: CGFloat = 1e-4) -> Bool {
    a.count == b.count && zip(a, b).allSatisfy { abs($0 - $1) < tolerance }
}

private func roundTrip(_ color: UIColor) -> UIColor? {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: color, requiringSecureCoding: true) else { return nil }
    return try? NSKeyedUnarchiver.unarchivedObject(ofClass: UIColor.self, from: data)
}

@available(iOS 26.0, macCatalyst 26.0, *)
func runColorExtrasTests() {
    let p3 = UIColor(displayP3Red: 1, green: 0, blue: 0, alpha: 1)
    check(near(rgba(p3), [1.0930909, -0.2268403, -0.1500796, 1]), "Display P3 red is outside sRGB")
    check(p3.description == "UIDisplayP3ColorSpace 1 0 0 1", "a P3 color prints its P3 components")

    let exposed = UIColor(red: 1, green: 0.5, blue: 0, alpha: 1, linearExposure: 2)
    check(near(rgba(exposed), [1.353241, 0.685822, 0, 1]), "exposure scales the components in linear light")
    check(exposed.linearExposure == 2 && UIColor.red.linearExposure == 1, "the exposure is kept")
    // The system rounds the components through 32-bit floats, so only their first digits are compared.
    check(exposed.description.hasPrefix("kCGColorSpaceModelRGB 1.353") && exposed.description.hasSuffix(" 0 1 contentHeadroom=2"),
          "an exposed color prints its headroom")
    check(near(rgba(UIColor(red: 1, green: 0.5, blue: 0, alpha: 1, exposure: 1)), rgba(exposed)), "one stop is a linear exposure of 2")
    check(near(rgba(exposed.standardDynamicRange), [1, 0.5, 0, 1]), "the ordinary color comes back")
    check(UIColor.red.standardDynamicRange === UIColor.red || UIColor.red.standardDynamicRange == .red, "an ordinary color is its own")
    check(near(rgba(exposed.applyingContentHeadroom(1.5)), rgba(exposed)), "a new headroom keeps the components")

    let plain = UIColor.red
    check(plain.prominence == .primary && plain.withProminence(.primary) === plain, "primary is the color itself")
    let factors: [UIColor.Prominence: CGFloat] = [.secondary: 0.5, .tertiary: 0.25, .quaternary: 0.18]
    for (prominence, factor) in factors {
        check(near(rgba(UIColor.red.withProminence(prominence)), [1, 0, 0, factor]), "red at prominence \(prominence.rawValue)")
        check(UIColor.red.withProminence(prominence).prominence == prominence, "the prominence is kept")
    }
    check(near(rgba(UIColor.red.withProminence(.secondary).withProminence(.tertiary)), [1, 0, 0, 0.25]), "a new prominence replaces the old")
    check(near(rgba(UIColor.label.withProminence(.secondary)), rgba(.secondaryLabel)), "the label color's secondary form is the secondary label color")
    check(near(rgba(UIColor.label.withProminence(.quaternary)), rgba(.quaternaryLabel)), "and so on")
    check(UIColor.red.withProminence(.secondary).description.hasPrefix("<UIDynamicModifiedColor: "), "a fainter color is a modified dynamic color")

    let names: [(UIColor, String)] = [(.red, "dark red"), (.blue, "very dark blue"), (.white, "white"), (.clear, "transparent"),
                                      (.orange, "orange"), (.systemBlue, "azure"), (UIColor(red: 0.2, green: 0.4, blue: 0.9, alpha: 1), "blue")]
    for (color, name) in names { check(color.accessibilityName == name, "\(color) is spoken as \(name)") }

    let legacy: [(String, [CGFloat])] = [("scrollViewTexturedBackgroundColor", [111, 113, 121]),
                                         ("underPageBackgroundColor", [181, 183, 189]),
                                         ("viewFlipsideBackgroundColor", [31, 33, 36])]
    for (selector, steps) in legacy {
        let color = UIColor.perform(NSSelectorFromString(selector))?.takeUnretainedValue() as? UIColor
        check(color.map { near(rgba($0), steps.map { $0 / 255 } + [1]) } ?? false, "\(selector) is a flat color")
    }

    let ci = CIColor(red: 0.1, green: 0.2, blue: 0.3)
    let fromCI = UIColor(ciColor: ci)
    check(near(rgba(fromCI), [0.1, 0.2, 0.3, 1]) && fromCI.ciColor === ci, "a color from Core Image keeps its color")
    check(fromCI.description == "CIColor 0.1 0.2 0.3 1", "and prints as it")

    check(roundTrip(.red) == .red, "an RGB color survives archiving")
    check(roundTrip(UIColor(white: 0.25, alpha: 0.5)) == UIColor(white: 0.25, alpha: 0.5), "a gray stays a gray")
    check(roundTrip(UIColor(red: 0.1, green: 0.2, blue: 0.3, alpha: 0.4)) == UIColor(red: 0.1, green: 0.2, blue: 0.3, alpha: 0.4), "components keep their precision")
    check(roundTrip(.systemBlue) == .systemBlue, "a system color reads back as itself")
    check(UIColor.readableTypeIdentifiersForItemProvider == ["com.apple.uikit.color"]
          && UIColor.writableTypeIdentifiersForItemProvider == ["com.apple.uikit.color"], "colors travel as UIKit colors")

    check(UILabel().textColor == .label, "a label's text is the label color")
}
