import Foundation
import UIKit

// UIColor's components, conversions and equality.

func runColorTests() {
    var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
    let teal = UIColor(red: 0.1, green: 0.2, blue: 0.3, alpha: 0.4)
    check(teal.getRed(&r, green: &g, blue: &b, alpha: &a) && (r, g, b, a) == (0.1, 0.2, 0.3, 0.4), "RGB components read back")
    var w: CGFloat = 0
    check(teal.getWhite(&w, alpha: &a) && abs(w - 0.1911) < 0.0005 && a == 0.4, "a color made from RGB has the gray level of its luminance: \(w)")
    let gray = UIColor(white: 0.25, alpha: 0.5)
    check(gray.getWhite(&w, alpha: &a) && w == 0.25 && a == 0.5, "a gray reads back its level")
    check(gray.getRed(&r, green: &g, blue: &b, alpha: &a) && r == 0.25 && g == 0.25 && b == 0.25, "a gray has equal RGB components")

    var h: CGFloat = 0, s: CGFloat = 0, v: CGFloat = 0
    let hsb = UIColor(hue: 0.5, saturation: 1, brightness: 1, alpha: 1)
    check(hsb.getRed(&r, green: &g, blue: &b, alpha: &a) && r == 0 && g == 1 && b == 1, "hue 0.5 is cyan")
    check(hsb.getHue(&h, saturation: &s, brightness: &v, alpha: &a) && abs(h - 0.5) < 1e-9 && s == 1 && v == 1, "HSB reads back")
    check(UIColor.red.getHue(&h, saturation: &s, brightness: &v, alpha: &a) && h == 0, "red has hue 0")
    check(UIColor.blue.getHue(&h, saturation: &s, brightness: &v, alpha: &a) && abs(h - 2.0 / 3) < 1e-9, "blue has hue two thirds")
    check(UIColor.white.getHue(&h, saturation: &s, brightness: &v, alpha: &a) && s == 0 && v == 1, "white has no saturation")
    check(UIColor(hue: 1.5, saturation: 1, brightness: 1, alpha: 1) == UIColor(hue: 0.5, saturation: 1, brightness: 1, alpha: 1), "hue wraps around")

    check(UIColor.clear.getWhite(&w, alpha: &a) && a == 0, "clear is transparent")
    check(UIColor.darkGray.getWhite(&w, alpha: &a) && abs(w - 1.0 / 3) < 1e-9, "dark gray is a third")
    check(UIColor.systemBlue.getRed(&r, green: &g, blue: &b, alpha: &a) && b == 1 && abs(g - 136.0 / 255) < 1e-9, "system blue has its light value")

    let faded = UIColor.red.withAlphaComponent(0.5)
    check(faded.getRed(&r, green: &g, blue: &b, alpha: &a) && r == 1 && a == 0.5, "alpha can be replaced")
    check(UIColor.white.withAlphaComponent(0.5).getWhite(&w, alpha: &a) && a == 0.5, "a gray stays a gray")
    // Observed on Mac Catalyst 27.0: a dynamic color with its alpha changed
    // equals another made from an equal color with the same alpha.
    let blue = UIColor.systemBlue
    check(blue.withAlphaComponent(0.75) == blue.withAlphaComponent(0.75), "faded system colors are equal")
    check(blue.withAlphaComponent(0.75).hash == blue.withAlphaComponent(0.75).hash, "and hash alike")
    check(blue.withAlphaComponent(0.75) != blue.withAlphaComponent(0.5) && blue != blue.withAlphaComponent(1), "other alphas differ")
    let provided = UIColor { _ in .red }
    check(provided.withAlphaComponent(0.5) == provided.withAlphaComponent(0.5) && provided != UIColor { _ in .red },
          "a faded dynamic color equals another from the same color")

    check(UIColor.red == UIColor(red: 1, green: 0, blue: 0, alpha: 1), "same values are equal")
    check(UIColor.red.hash == UIColor(red: 1, green: 0, blue: 0, alpha: 1).hash, "equal colors hash alike")
    check(UIColor.red != UIColor.green, "different values differ")
    check(UIColor.white != UIColor(red: 1, green: 1, blue: 1, alpha: 1), "a gray is not an RGB color")
    check(!UIColor.red.isEqual("red"), "a color is not equal to other types")
    let original = UIColor.red
    check((original.copy() as AnyObject) === original, "a copy of an immutable color is the color itself")

    let cg = UIColor(red: 0.5, green: 0.25, blue: 0.75, alpha: 1).cgColor
    check(cg.numberOfComponents == 4 && cg.components?[0] == 0.5 && cg.components?[2] == 0.75, "the CGColor has the components")
    check(UIColor.gray.cgColor.numberOfComponents == 2, "a gray's CGColor has a gray level and alpha")
    let back = UIColor(cgColor: cg)
    check(back.getRed(&r, green: &g, blue: &b, alpha: &a) && g == 0.25, "a color reads a CGColor")
    check(original.cgColor === original.cgColor, "a color keeps its CGColor")

    check(UIColor.red.description == "UIExtendedSRGBColorSpace 1 0 0 1", "description of an RGB color")
    check(UIColor(white: 0.5, alpha: 1).description == "UIExtendedGrayColorSpace 0.5 1", "description of a gray")
}

/// A gray's color space, and what it draws: the components are as they are in the system's.
@MainActor
func runGrayColorTests() {
    let half = UIColor(white: 0.5, alpha: 1)
    check(half.cgColor.colorSpace?.name == CGColorSpace.extendedGray && half.cgColor.components == [0.5, 1], "a gray's space: \(half.cgColor)")
    for (white, level) in [(0, 0), (0.25, 64), (0.5, 128), (0.75, 191), (1, 255)] as [(CGFloat, Int)] {
        let drawn = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2)).image { context in
            UIColor(white: white, alpha: 1).setFill()
            context.fill(CGRect(x: 0, y: 0, width: 2, height: 2))
        }
        check(near(pixel(drawn, 1, 1), [level, level, level, 255], 1), "a gray of \(white) draws \(pixel(drawn, 1, 1))")
    }
}
