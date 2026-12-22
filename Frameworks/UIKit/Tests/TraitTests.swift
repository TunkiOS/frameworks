import Foundation
import UIKit

// Trait collections, the trait classes, dynamic and system colors, and image
// configurations. Expected values were recorded from the system's UIKit on
// Mac Catalyst 27.0.

func runTraitTests() {
    let dark = UITraitCollection(userInterfaceStyle: .dark)
    let light = UITraitCollection(userInterfaceStyle: .light)
    let scale2 = UITraitCollection(displayScale: 2)

    // Getters and defaults.
    check(dark.userInterfaceStyle == .dark, "a style trait reads back")
    check(UITraitCollection().userInterfaceStyle == .unspecified, "an empty collection has no style")
    check(UITraitCollection().userInterfaceIdiom == .unspecified, "an empty collection has no idiom")
    check(UITraitCollection().displayScale == 0, "an empty collection has scale 0")
    check(UITraitCollection().preferredContentSizeCategory == .unspecified, "an empty collection has no content size")
    check(UITraitDisplayScale.defaultValue == 0, "the scale trait's default is 0")
    check(UITraitUserInterfaceIdiom.defaultValue == .unspecified, "the idiom trait's default is unspecified")
    check(UITraitUserInterfaceStyle.identifier == "UITraitUserInterfaceStyle", "a trait's identifier is its class name")
    check(UITraitUserInterfaceStyle.name == "UserInterfaceStyle", "a trait's name drops the prefix")
    check(UITraitUserInterfaceStyle.affectsColorAppearance, "the style affects colors")
    check(!UITraitDisplayScale.affectsColorAppearance, "the scale does not")

    // Combining and comparing.
    let both = UITraitCollection(traitsFrom: [dark, scale2])
    check(both.userInterfaceStyle == .dark && both.displayScale == 2, "merged collections keep both traits")
    check(UITraitCollection(traitsFrom: [dark, light]).userInterfaceStyle == .light, "the later collection wins")
    check(both.containsTraits(in: dark), "a collection contains a part of itself")
    check(!dark.containsTraits(in: light), "a different value is not contained")
    check(dark.containsTraits(in: nil) && dark.containsTraits(in: UITraitCollection()), "nil and empty are contained")
    check(dark == UITraitCollection(userInterfaceStyle: .dark), "equal values make equal collections")
    check(dark.hash == UITraitCollection(userInterfaceStyle: .dark).hash, "equal collections hash alike")
    check((dark.copy() as AnyObject) === dark, "a copy is the collection itself")
    check(dark.hasDifferentColorAppearance(comparedTo: light), "dark and light differ in color appearance")
    check(!UITraitCollection(displayScale: 3).hasDifferentColorAppearance(comparedTo: scale2), "the scale does not change colors")
    check(dark.hasDifferentColorAppearance(comparedTo: nil), "anything differs from nil")
    let changed = both.changedTraits(from: dark)
    check(changed.count == 1, "only the scale changed")
    check(both.changedTraits(from: nil).count == 2, "against nil every trait given changed")

    let modified = dark.modifyingTraits { $0.displayScale = 3; $0.horizontalSizeClass = .compact }
    check(modified.displayScale == 3 && modified.horizontalSizeClass == .compact && modified.userInterfaceStyle == .dark,
          "modifying keeps the old traits and adds the new")
    let built = UITraitCollection { $0.userInterfaceLevel = .elevated }
    check(built.userInterfaceLevel == .elevated, "a collection can be built from mutations")

    // Descriptions follow the system's order and spellings.
    check(dark.description.hasSuffix("; UserInterfaceStyle = Dark>"), "the description names the style")
    check(UITraitCollection().description.hasSuffix("; >"), "an empty collection describes nothing")
    let three = UITraitCollection(traitsFrom: [dark, scale2, UITraitCollection(horizontalSizeClass: .compact)])
    check(three.description.hasSuffix("; DisplayScale = 2, HorizontalSizeClass = Compact, UserInterfaceStyle = Dark>"),
          "traits are described in the system's order")

    // The current collection.
    var seen: UIUserInterfaceStyle = .unspecified
    dark.performAsCurrent { seen = UITraitCollection.current.userInterfaceStyle }
    check(seen == .dark, "a collection is current while its block runs")
    check(UITraitCollection.current.userInterfaceStyle != .dark, "the previous collection is current again")

    // Content size categories.
    check(__UIContentSizeCategoryIsAccessibilityCategory(.accessibilityLarge), "accessibility sizes are known")
    check(!__UIContentSizeCategoryIsAccessibilityCategory(.large), "large is not an accessibility size")
    check(__UIContentSizeCategoryCompareToCategory(.small, .large) == .orderedAscending, "sizes are ordered")
    check(__UIContentSizeCategoryCompareToCategory(.large, .large) == .orderedSame, "a size is the same as itself")

    // Dynamic and system colors.
    var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
    let label = UIColor.label
    check(label.resolvedColor(with: light).getRed(&r, green: &g, blue: &b, alpha: &a) && r == 0 && abs(a - 216.0 / 255) < 1e-9,
          "the label is translucent black in light")
    check(label.resolvedColor(with: dark).getRed(&r, green: &g, blue: &b, alpha: &a) && r == 1 && abs(a - 216.0 / 255) < 1e-9,
          "the label is translucent white in dark")
    let darkContrast = UITraitCollection(traitsFrom: [dark, UITraitCollection(accessibilityContrast: .high)])
    check(label.resolvedColor(with: darkContrast).getRed(&r, green: &g, blue: &b, alpha: &a) && a == 1, "the label is opaque at high contrast")
    check(UIColor.systemBackground.resolvedColor(with: dark).getRed(&r, green: &g, blue: &b, alpha: &a) && abs(r - 30.0 / 255) < 1e-9,
          "the dark background is dark gray")
    check(UIColor.systemBlue.resolvedColor(with: dark).getRed(&r, green: &g, blue: &b, alpha: &a) && abs(g - 145.0 / 255) < 1e-9,
          "system blue has its dark value")
    check(UIColor.systemBlue == UIColor.systemBlue, "a system color equals itself made again")
    check(UIColor.systemBlue != UIColor.systemRed, "different system colors differ")
    let custom = UIColor { $0.userInterfaceStyle == .dark ? .white : .black }
    check(custom.resolvedColor(with: dark) == .white && custom.resolvedColor(with: light) == .black, "a provider gives the value")
    check(UIColor.red.resolvedColor(with: dark) === UIColor.red || UIColor.red.resolvedColor(with: dark) == .red, "a fixed color resolves to itself")
    var inDark = false
    dark.performAsCurrent { inDark = custom.getWhite(&r, alpha: &a) && r == 1 }
    check(inDark, "a dynamic color reads the current traits")

    // Named and pattern colors.
    check(UIColor(named: "AppAccent") == nil, "an unknown name has no color")
    UIColor._compatRegister(.orange, named: "AppAccent")
    check(UIColor(named: "AppAccent") == .orange, "a registered name gives its color")
    UIColor._compatRegister(nil, named: "AppAccent")
    let tile = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2)).image { _ in UIColor.red.setFill(); UIRectFill(CGRect(x: 0, y: 0, width: 2, height: 2)) }
    let pattern = UIColor(patternImage: tile)
    check(!pattern.getRed(&r, green: &g, blue: &b, alpha: &a), "a pattern has no single color")
    check(pattern.cgColor.pattern != nil, "a pattern color's Core Graphics color is a pattern")

    // Image configurations.
    let traitsConfig = UIImage.Configuration(traitCollection: dark)
    check(traitsConfig.traitCollection == dark, "a configuration keeps its traits")
    check(dark.imageConfiguration.traitCollection == dark, "a collection's image configuration has its traits")
    let symbol = UIImage.SymbolConfiguration(pointSize: 20, weight: .bold)
    check(symbol.isEqual(to: UIImage.SymbolConfiguration(pointSize: 20, weight: .bold)), "equal symbol values are equal")
    check(!symbol.isEqual(to: symbol.configurationWithoutWeight()), "removing the weight changes it")
    check(symbol.configurationWithoutPointSizeAndWeight().isEqual(to: .unspecified), "removing both leaves nothing")
    let applied = symbol.applying(UIImage.SymbolConfiguration(scale: .large))
    check(applied.isEqual(to: UIImage.SymbolConfiguration(pointSize: 20, weight: .bold, scale: .large)), "applying adds the scale")
}
