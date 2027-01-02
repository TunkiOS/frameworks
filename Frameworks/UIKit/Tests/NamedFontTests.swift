import CoreText
import UIKit

// Fonts by name, and the forms of the system's fonts, as Mac Catalyst 27.0 has them. What a Mac calls `.SFNS` is `.SFUI` here,
// as on a phone.

private func name(_ font: UIFont?) -> String {
    guard let font else { return "nil" }
    return font.fontName.replacingOccurrences(of: ".SFNS", with: ".SFUI")
}

private func named(_ descriptor: UIFontDescriptor?) -> String { descriptor.map { name(UIFont(descriptor: $0, size: 0)) } ?? "nil" }

private let usage = UIFontDescriptor.AttributeName(rawValue: "NSCTFontUIUsageAttribute")
private let traitsKey = UIFontDescriptor.AttributeName(rawValue: "NSCTFontTraitsAttribute")
private let weightKey = UIFontDescriptor.TraitKey(rawValue: "NSCTFontWeightTrait")

private func use(_ descriptor: UIFontDescriptor?) -> String {
    (descriptor?.fontAttributes[usage] as? String ?? "-").replacingOccurrences(of: "UICTFontTextStyle", with: "").replacingOccurrences(of: "CTFont", with: "")
}

private func near(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) < 0.001 }

@MainActor private func archived(_ font: UIFont) -> UIFont? {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: font, requiringSecureCoding: true) else { return nil }
    return try? NSKeyedUnarchiver.unarchivedObject(ofClass: UIFont.self, from: data)
}

@MainActor func runNamedFontTests() {
    // QUIRK: a name that begins with a dot gives Times New Roman, unless it is one of the system font's faces.
    let times = [".SFNS-Regular", ".SFNS-Bold", ".SFUI-Regular", ".SFUI-Semibold", ".SFNSMono-Regular", ".SFNS-Nope", ".Nope", ".", ".applesystemuifont", ".AppleSystemUI"]
    for dotted in times { check(name(UIFont(name: dotted, size: 12)) == "TimesNewRomanPSMT", "QUIRK: \(dotted) gives \(name(UIFont(name: dotted, size: 12)))") }
    let names = [
        ".AppleSystemUIFont": ".SFUI-Regular", ".AppleSystemUIFontBold": ".SFUI-Bold", ".AppleSystemUIFontEmphasized": ".SFUI-Bold",
        ".AppleSystemUIFontItalic": ".SFUI-RegularItalic", ".AppleSystemUIFontDemi": ".SFUI-Semibold", ".AppleSystemUIFontUltraLight": ".SFUI-Ultralight",
        ".AppleSystemUIFontMonospaced": ".AppleSystemUIFontMonospaced-Regular", ".AppleSystemUIFontRounded-Bold": ".AppleSystemUIFontRounded-Bold",
        ".AppleSystemUIFontSerif": ".NewYork-Regular", ".AppleSystemUIFontNope": "nil", ".AppleSystemUIFont-Bold": "nil", ".AppleSystemUIFontSemibold": "nil",
        // A family's name, a full name, and any letters.
        "Helvetica": "Helvetica", "Helvetica Neue": "HelveticaNeue", "Arial Bold": "Arial-BoldMT", "HELVETICA-BOLD": "Helvetica-Bold", "Times": "Times-Roman",
        "Georgia-Italic": "Georgia-Italic", "Nope": "nil", "": "nil", " Helvetica": "nil", "Helvetica ": "nil",
    ]
    for (asked, given) in names.sorted(by: { $0.key < $1.key }) { check(name(UIFont(name: asked, size: 12)) == given, "the name \(asked): \(name(UIFont(name: asked, size: 12)))") }

    // A descriptor always gives a font: Helvetica for a name nobody knows, and the same for one with a dot.
    check(named(UIFontDescriptor(name: "Nope", size: 13)) == "Helvetica", "a descriptor of no font: \(named(UIFontDescriptor(name: "Nope", size: 13)))")
    check(named(UIFontDescriptor(name: ".SFNS-Bold", size: 13)) == "TimesNewRomanPSMT", "of a dotted name: \(named(UIFontDescriptor(name: ".SFNS-Bold", size: 13)))")
    check(named(UIFontDescriptor(name: ".AppleSystemUIFont", size: 13)) == ".SFUI-Regular", "of the system font's name")

    // Sizes: none is none for a font by name, and a negative one is 12 points.
    check(UIFont(name: "Helvetica", size: 0)?.pointSize == 0 || UIFont(name: "Helvetica", size: 0)?.pointSize == 12, "no size")
    check(UIFont(name: "Helvetica", size: -3)?.pointSize == 12, "a negative size: \(UIFont(name: "Helvetica", size: -3)?.pointSize ?? -1)")

    // Families.
    let families = UIFont.familyNames
    check(families.contains("Helvetica Neue") && families.contains("Georgia") && !families.contains { $0.hasPrefix(".") }, "families: \(families.count)")
    check(Set(UIFont.fontNames(forFamilyName: "Helvetica")) == ["Helvetica", "Helvetica-Bold", "Helvetica-Oblique", "Helvetica-BoldOblique", "Helvetica-Light",
                                                                "Helvetica-LightOblique"], "Helvetica's fonts: \(UIFont.fontNames(forFamilyName: "Helvetica"))")
    check(UIFont.fontNames(forFamilyName: "Nope").isEmpty, "a family nobody knows")
    check(UIFont.systemFont(ofSize: 12).familyName == ".AppleSystemUIFont", "the system font's family: \(UIFont.systemFont(ofSize: 12).familyName)")

    // The system's fonts are still found where one is described, compared or archived.
    let fonts: [(String, UIFont)] = [
        ("the system font", .systemFont(ofSize: 15)), ("bold", .boldSystemFont(ofSize: 15)), ("italic", .italicSystemFont(ofSize: 15)),
        ("semibold", .systemFont(ofSize: 15, weight: .semibold)), ("fixed-width", .monospacedSystemFont(ofSize: 15, weight: .medium)),
        ("even digits", .monospacedDigitSystemFont(ofSize: 15, weight: .regular)), ("wide", .systemFont(ofSize: 15, weight: .bold, width: .expanded)),
        ("the body's", .preferredFont(forTextStyle: .body)), ("the headline's", .preferredFont(forTextStyle: .headline)),
        ("Georgia", UIFont(name: "Georgia-Bold", size: 15)!),
    ]
    for (kind, font) in fonts {
        check(UIFont(descriptor: font.fontDescriptor, size: 0) == font, "\(kind) from its descriptor: \(named(font.fontDescriptor))")
        check(archived(font) == font, "\(kind) from an archive: \(name(archived(font)))")
        check(name(font.withSize(40)) == name(font) && font.withSize(40).pointSize == 40, "\(kind) at another size")
    }
    for (a, b) in [(0, 1), (0, 5), (7, 0), (1, 3)] { check(fonts[a].1 != fonts[b].1, "\(fonts[a].0) is not \(fonts[b].0)") }
    check(UIFont.preferredFont(forTextStyle: .headline) != UIFont.systemFont(ofSize: 17, weight: .semibold), "a style's font is not the system's")
    check(UIFont(name: ".AppleSystemUIFont", size: 15) == fonts[0].1, "the system font by its name")

    // Digits that are all as wide, and the widths of the system font.
    func width(_ text: String, _ font: UIFont) -> CGFloat { NSAttributedString(string: text, attributes: [.font: font]).size().width }
    let even = UIFont.monospacedDigitSystemFont(ofSize: 30, weight: .regular)
    check(near(width("1111111111", even), width("0000000000", even)) && abs(width("1111111111", even) - 185.303) < 0.01, "even digits: \(width("1111111111", even))")
    check(width("1111111111", .systemFont(ofSize: 30)) < 140, "the system font's are not: \(width("1111111111", .systemFont(ofSize: 30)))")
    for (wide, expected) in [(-0.3, 78.557), (-0.2, 93.171), (0, 119.854), (0.1, 135.822), (0.2, 151.452)] {
        let found = width("Hamburg", .systemFont(ofSize: 30, weight: .regular, width: UIFont.Width(rawValue: wide)))
        check(abs(found - expected) < 0.01, "a width of \(wide): \(found)")
    }
}

@MainActor func runFontFormTests() {
    func form(_ font: UIFont, _ traits: UInt32) -> UIFontDescriptor? { font.fontDescriptor.withSymbolicTraits(.init(rawValue: traits)) }
    // The system font: made bold, italic, both and neither.
    let forms: [(String, UIFont, [UInt32: String])] = [
        ("regular", .systemFont(ofSize: 15), [0: "RegularUsage .SFUI-Regular", 1: "ObliqueUsage .SFUI-RegularItalic", 2: "EmphasizedUsage .SFUI-Bold",
                                              3: "EmphasizedObliqueUsage .SFUI-BoldItalic", 0x40: "SystemUICondensedRegular .SFUI-SemiCondensedRegular",
                                              0x400: "SystemUIMonospacedRegular .AppleSystemUIFontMonospaced-Regular"]),
        ("light", .systemFont(ofSize: 15, weight: .light), [1: "LightItalicUsage .SFUI-LightItalic", 2: "LightUsage .SFUI-Light",
                                                            0x402: "SystemUIMonospacedSemibold .AppleSystemUIFontMonospaced-Semibold"]),
        ("heavy", .systemFont(ofSize: 15, weight: .heavy), [0: "RegularUsage .SFUI-Regular", 1: "ObliqueUsage .SFUI-RegularItalic", 2: "HeavyUsage .SFUI-Heavy",
                                                            3: "HeavyItalicUsage .SFUI-HeavyItalic"]),
        ("italic", .italicSystemFont(ofSize: 15), [0: "RegularUsage .SFUI-Regular", 0x40: "SystemUIAlternateRegular .SFCompact-Regular"]),
    ]
    for (kind, font, results) in forms {
        for (traits, expected) in results {
            let changed = form(font, traits), found = "\(use(changed)) \(named(changed))"
            check(found == expected, "QUIRK: the \(kind) system font with traits \(traits): \(found)")
            check(changed?.pointSize == 15, "keeps its size")
        }
    }
    // Its designs, alone and with a weight and a slant.
    let designs: [(UIFontDescriptor.SystemDesign, String, String, String)] = [
        (.rounded, ".AppleSystemUIFontRounded-Regular", ".AppleSystemUIFontRounded-Semibold", ".AppleSystemUIFontRounded-Regular"),
        (.serif, ".NewYork-Regular", ".NewYork-Semibold", ".NewYork-RegularItalic"),
        (.monospaced, ".AppleSystemUIFontMonospaced-Regular", ".AppleSystemUIFontMonospaced-Semibold", ".AppleSystemUIFontMonospaced-RegularItalic"),
        (.default, ".SFUI-Regular", ".SFUI-Bold", ".SFUI-RegularItalic"),
    ]
    for (design, plain, bold, italic) in designs {
        let descriptor = UIFont.systemFont(ofSize: 15).fontDescriptor.withDesign(design)
        let found = [named(descriptor), named(descriptor?.withSymbolicTraits(.traitBold)), named(descriptor?.withSymbolicTraits(.traitItalic))]
        check(found == [plain, bold, italic], "the \(design.rawValue) system font: \(found)")
    }
    check(UIFont(name: "Georgia", size: 15)?.fontDescriptor.withDesign(.serif) == nil, "a named font has no designs")
    let georgia = UIFont(name: "Georgia", size: 15)!.fontDescriptor
    check(named(georgia.withSymbolicTraits([.traitBold, .traitItalic])) == "Georgia-BoldItalic", "a named font's bold italic")

    // A text style's font is its forms' too: what it is used for, the name, and the lines, 2 points closer or looser.
    let styles: [(UIFont.TextStyle, UInt32, String, CGFloat)] = [
        (.body, 0, "Body .SFUI-Regular", 1.979), (.body, 1, "ItalicBody .SFUI-RegularItalic", 1.979), (.body, 2, "EmphasizedBody .SFUI-Semibold", 1.979),
        (.body, 3, "EmphasizedItalicBody .SFUI-SemiboldItalic", 1.979), (.body, 0x40, "CondensedBody .SFUI-SemiCondensedRegular", 1.979),
        (.body, 0x8000, "ShortBody .SFUI-Regular", -0.021), (.body, 0x1_0000, "TallBody .SFUI-Regular", 3.979),
        (.largeTitle, 3, "EmphasizedTitle0 .SFUI-BoldItalic", 0.957), (.title3, 2, "EmphasizedTitle3 .SFUI-Semibold", 1.445),
        (.subheadline, 0x1_0000, "Subhead .SFUI-Regular", 2.334), (.footnote, 0x8002, "ShortEmphasizedFootnote .SFUI-Semibold", 0.689),
        (.body, 0x400, "SystemUIMonospacedRegular .AppleSystemUIFontMonospaced-Regular", 0),
    ]
    for (style, traits, expected, leading) in styles {
        let changed = form(.preferredFont(forTextStyle: style), traits)!, font = UIFont(descriptor: changed, size: 0)
        check("\(use(changed)) \(name(font))" == expected, "QUIRK: \(style.rawValue) with traits \(traits): \(use(changed)) \(name(font))")
        check(near(font.leading, leading), "\(expected) has a leading of \(font.leading)")
        check(use(font.fontDescriptor) == use(changed) && archived(font) == font, "and keeps its use: \(use(font.fontDescriptor))")
    }
    let body = UIFontDescriptor.preferredFontDescriptor(withTextStyle: .body)
    check(body.withSymbolicTraits(.traitTightLeading)?.symbolicTraits.contains(.traitTightLeading) == true, "closer lines are a trait")
    for (weight, expected) in [(UIFont.Weight.bold, ".SFUI-Bold"), (.light, ".SFUI-Light"), (.medium, ".SFUI-Medium")] {
        let font = UIFont(descriptor: body.addingAttributes([traitsKey: [weightKey: weight]]), size: 0)
        check(name(font) == expected && use(font.fontDescriptor) == "Body" && near(font.leading, 1.979), "the body's font with a weight: \(name(font)) \(font.leading)")
    }
    for (design, expected) in [(UIFontDescriptor.SystemDesign.rounded, ".SFUIRounded-Regular"), (.serif, ".NewYork-Regular"), (.monospaced, ".SFUIMono-Regular")] {
        let font = UIFont(descriptor: body.withDesign(design)!, size: 0)
        check(name(font) == expected && use(font.fontDescriptor) == "Body", "the body's font in a design: \(name(font)) \(use(font.fontDescriptor))")
    }
    check(named(body.withFamily("Georgia")) == ".SFUI-Regular", "QUIRK: a text style goes before a family: \(named(body.withFamily("Georgia")))")
}
