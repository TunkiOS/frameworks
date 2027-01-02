import CoreText
import Foundation

/// The font that a character is drawn in where another hasn't it.
private func fallback(_ text: String, _ font: CTFont, _ language: String? = nil) -> CTFont {
    CTFontCreateForStringWithLanguage(font, text as CFString, CFRange(location: 0, length: text.utf16.count), language as CFString?)
}

/// A part of a line in a font with a list of its own has what that lists for a character it lacks.
func checkListedFontsInLines() {
    let plain = font("Helvetica", 12)
    let own = CTFontDescriptorCreateWithAttributes([kCTFontCascadeListAttribute: [CTFontDescriptorCreateWithNameAndSize("HiraMinProN-W3" as CFString, 0)]] as CFDictionary)
    let listed = CTFontCreateCopyWithAttributes(plain, 12, nil, own)
    let string = NSMutableAttributedString(string: "a日", attributes: [NSAttributedString.Key(kCTFontAttributeName as String): listed])
    string.append(NSAttributedString(string: "b日", attributes: [NSAttributedString.Key(kCTFontAttributeName as String): plain]))
    let names = runs(CTLineCreateWithAttributedString(string)).map { run -> String in
        (CTRunGetAttributes(run) as NSDictionary)[kCTFontAttributeName].flatMap { name($0 as! CTFont) } ?? ""
    }
    // The part in the font without a list has what stands in for any font on the system, and here what the other's list has: the README says so.
    check(names.count == 4 && names.prefix(3) == ["Helvetica", "HiraMinProN-W3", "Helvetica"] && !["Helvetica", ""].contains(names[3]), "\(names)")
}

/// Which fonts stand in for others, by the text, the font and the language.
func checkFallbackLanguages() {
    let plain = font("Helvetica", 13), serif = font("Times-Roman", 13)
    let ideographs = [("ja", "HiraginoSans-W3", "HiraMinProN-W3"), ("zh-Hans", "PingFangSC-Regular", "STSongti-SC-Regular"), ("zh-Hant", "PingFangTC-Regular", "STSongti-TC-Regular"),
                      ("zh-TW", "PingFangTC-Regular", "STSongti-TC-Regular"), ("zh-HK", "PingFangHK-Regular", "STSongti-TC-Regular"), ("ko", "AppleSDGothicNeo-Regular", "AppleMyungjo")]
    for (language, first, second) in ideographs {
        let found = [name(fallback("日", plain, language)), name(fallback("日", serif, language))]
        check(found == [first, second], "\(language): \(found)")
    }
    // A text's own language chooses too.
    for (language, expected) in [("ja", "HiraginoSans-W3"), ("zh-Hant", "PingFangTC-Regular")] {
        let run = runs(line("日", [kCTFontAttributeName: plain, kCTLanguageAttributeName: language]))[0]
        let found = (CTRunGetAttributes(run) as NSDictionary)[kCTFontAttributeName].map { name(($0 as! CTFont)) }
        check(found == expected, "\(language): \(String(describing: found))")
    }
    // The nearest weight is taken.
    check(name(fallback("日", font("Helvetica-Bold", 13), "zh-Hans")) == "PingFangSC-Semibold" && name(fallback("日", font("Times-Bold", 13), "ja")) == "HiraMinProN-W6")
    // Other scripts, and symbols.
    for (text, expected) in [("क", "KohinoorDevanagari-Regular"), ("ب", "GeezaPro"), ("ก", "Thonburi"), ("\u{2801}", "AppleBraille"), ("✂", "ZapfDingbatsITC"), ("∀", "AppleSymbols"),
                             ("\u{102A0}", "NotoSansCarian-Regular"), ("\u{10FFFE}", "LastResort")] {
        check(name(fallback(text, plain)) == expected, "\(text): \(String(describing: name(fallback(text, plain))))")
    }
    // A symbol is a picture only where the character after it asks for one, whatever was asked for before.
    for (text, expected) in [("❤\u{FE0F}", "AppleColorEmoji"), ("❤", "ZapfDingbatsITC"), ("❤\u{FE0E}", "ZapfDingbatsITC"), ("☎", "HiraginoSans-W3"), ("☎\u{FE0F}", "AppleColorEmoji")] {
        check(name(fallback(text, plain, "ja")) == expected, "\(text): \(String(describing: name(fallback(text, plain, "ja"))))")
    }
    // One that no list has is the first by name, hidden or not, in its regular weight, but that a font of one script is only for its own blocks.
    if #available(macOS 27.0, *) {
        let bold = font("Helvetica-Bold", 13), times = font("TimesNewRomanPSMT", 13)
        let found = [("\u{5A2}", bold, ".ArialHebrewDeskInterface"), ("\u{524}", bold, ".NewYork-Regular"), ("\u{1D70}", plain, ".SFCompact-Regular"), ("\u{3E2}", bold, "ArialMT"),
                     ("\u{487}", plain, "BradleyHandITCTT-Bold"), ("\u{2E28}", plain, "Geneva"), ("\u{A490}", bold, "NotoSansYi-Regular"), ("\u{1735}", plain, "NotoSansHanunoo-Regular"),
                     ("\u{A9CF}", plain, "NotoSansJavanese-Regular"), ("\u{31A0}", times, ".CJKSymbolsFallbackHK-Regular"), ("\u{312A}", times, ".HiraginoSansGBInterface-W3"),
                     ("\u{31E3}", times, ".PingFangHK-Regular"),
                     // Some symbols, of the fonts that have them.
                     ("\u{2612}", plain, "AppleSymbols"), ("\u{29BF}", plain, "AppleSymbols"), ("\u{27E8}", times, "AppleSymbols"), ("\u{2706}", plain, "Menlo-Regular"),
                     ("\u{22EF}", times, "STSongti-SC-Regular"),
                     // Those that a font has in two parts, but not as one, and what shows nothing.
                     ("\u{226E}", plain, "AppleSymbols"), ("\u{219A}", times, "Menlo-Regular"), ("\u{2066}", plain, "LastResort"), ("\u{180B}", plain, "NotoSansMongolian-Regular"),
                     ("\u{61C}", plain, "NotoNastaliqUrdu")].filter { name(fallback($0.0, $0.1, "zh-Hans")) != $0.2 }
        check(found.isEmpty, "\(found.map { ($0.2, name(fallback($0.0, $0.1, "zh-Hans"))) })")
    }
    let serifs = [("क", "ITFDevanagari-Book"), ("ب", "GeezaPro"), ("ا", "GeezaPro")].filter { name(fallback($0.0, serif)) != $0.1 }
    check(serifs.isEmpty, "\(serifs)")
}

/// Fonts made for show have a list of their own, and a font that leans only a little has upright fonts stand in for it.
func checkFallbackSlants() {
    func names(_ name: String) -> [String] {
        (CTFontCopyDefaultCascadeListForLanguages(font(name, 13), nil) as! [CTFontDescriptor]).compactMap { CTFontDescriptorCopyAttribute($0, kCTFontNameAttribute) as? String }
    }
    func standIns(_ name: String) -> [String] { names(name).filter { ["Euphemia", "Helvetica", "Menlo", "Galvji"].contains(where: $0.hasPrefix) } }
    guard name(font("Herculanum", 13)) == "Herculanum", name(font("Apple-Chancery", 13)) == "Apple-Chancery" else { return }
    let ornamental = names("Herculanum").filter { !$0.hasPrefix(".") }
    check(ornamental.prefix(4) == ["Zapfino", "GeezaPro", "NotoNastaliqUrdu", "Kokonor"], "\(ornamental.prefix(4))")
    check(name(fallback("\u{41F}", font("Herculanum", 13))) == "STSongti-SC-Regular" && name(fallback("\u{915}", font("Herculanum", 13))) == "KohinoorDevanagari-Regular")
    // It leans by 3 degrees, Apple Chancery by 6 and Zapfino by 26; the slanted fonts of the four families lean by 10 to 12.
    for (name, expected) in [("Herculanum", ["EuphemiaUCAS", "Helvetica", "Menlo-Regular", "Galvji"]), ("Apple-Chancery", ["EuphemiaUCAS-Italic", "Helvetica", "Menlo-Italic", "Galvji"]),
                             ("Zapfino", ["EuphemiaUCAS-Italic", "Helvetica-Oblique", "Menlo-Italic", "Galvji-Oblique"]), ("Kokonor", ["EuphemiaUCAS", "Helvetica", "Menlo-Regular", "Galvji"]),
                             ("Helvetica-Oblique", ["EuphemiaUCAS-Italic", "Menlo-Italic", "Galvji-Oblique"])] {
        check(standIns(name) == expected, "\(name): \(standIns(name))")
    }
}

/// The fonts that stand in for that of user interfaces, which are made for it.
@available(macOS 27.0, *)
func checkSystemFallback() {
    func system(_ size: CGFloat) -> CTFont { CTFontCreateUIFontForLanguage(.system, size, nil)! }
    // Large ideographs have others.
    check(name(fallback("骨", system(12), "zh-Hans")) == ".PingFangUITextSC-Regular" && name(fallback("骨", system(20), "zh-Hans")) == ".PingFangUIDisplaySC-Regular")
    for (text, expected) in [("ب", ".SFArabic-Regular"), ("א", ".SFHebrew-Regular"), ("क", ".SFDevanagari-Regular"), ("한", ".AppleSDGothicNeoI-Regular"), ("ก", ".ThonburiUI-Regular")] {
        check(name(fallback(text, system(13))) == expected, "\(text): \(String(describing: name(fallback(text, system(13)))))")
    }
    // They are as high as it is, but for some.
    for (text, ascent, descent, leading) in [("骨", 8.701, 1.898, 0), ("ب", 9.009, 2.171, 0), ("क", 9.747, 4.059, 0), ("ก", 9.735, 2.053, 0.601)] {
        let found = fallback(text, system(9), "zh-Hans")
        check(isNear(CTFontGetAscent(found), ascent) && isNear(CTFontGetDescent(found), descent) && isNear(CTFontGetLeading(found), leading), "\(text): \(CTFontGetAscent(found)) \(CTFontGetDescent(found)) \(CTFontGetLeading(found))")
    }
    // They are set closer or further apart by their size, as it is.
    for (text, size, expected) in [("骨骨", 9.0, 17.895), ("骨骨", 21, 40.105), ("骨骨", 33, 62.526)] {
        let width = CTLineGetTypographicBounds(line(text, [kCTFontAttributeName: system(size), kCTLanguageAttributeName: "zh-Hans"]), nil, nil, nil)
        check(isNear(width, expected), "\(text) \(size): \(width)")
    }
    // Those that stand in for other fonts aren't.
    check(isNear(CTLineGetTypographicBounds(line("骨骨", [kCTFontAttributeName: font("Helvetica", 20), kCTLanguageAttributeName: "zh-Hans"]), nil, nil, nil), 40))
}

/// How the system's fonts differ from others of their families, by its word and not their files'.
func checkTraitsOfSystemFonts() {
    let expected: [(String, UInt32, Double, Double)] = [("Times-Roman", 1, 0, 0), ("Didot", 3, 0, 0), ("Helvetica", 8, 0, 0), ("SnellRoundhand", 10, 0, 30.0 / 180), ("Symbol", 12, 0, 0),
                                                        ("HiraginoSans-W3", 8, 0, 0), ("HiraginoSans-W6", 8, 0.4, 0), ("Avenir-Black", 8, 0.62, 0), ("Impact", 8, 0.62, 0)]
    for (name, number, weight, slant) in expected {
        let traits = CTFontCopyTraits(font(name)) as NSDictionary
        let found = (CTFontGetSymbolicTraits(font(name)).rawValue >> 28, traits[kCTFontWeightTrait] as! Double, traits[kCTFontSlantTrait] as! Double)
        check(found.0 == number && isNear(found.1, weight) && isNear(found.2, slant), "\(name): \(found)")
    }
}
