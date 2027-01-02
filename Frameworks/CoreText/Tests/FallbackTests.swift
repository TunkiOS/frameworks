import CoreText
import Foundation

/// The font that a character is drawn in where another hasn't it.
private func fallback(_ text: String, _ font: CTFont, _ language: String? = nil) -> CTFont {
    CTFontCreateForStringWithLanguage(font, text as CFString, CFRange(location: 0, length: text.utf16.count), language as CFString?)
}

/// A part of a line in a font with a list of its own has what that lists for a character it lacks, and a part in the same face without one has
/// what stands in for any font.
func checkListedFontsInLines() {
    let plain = font("Helvetica", 12)
    let own = CTFontDescriptorCreateWithAttributes([kCTFontCascadeListAttribute: [CTFontDescriptorCreateWithNameAndSize("HiraMinProN-W3" as CFString, 0)]] as CFDictionary)
    let listed = CTFontCreateCopyWithAttributes(plain, 12, nil, own)
    let string = NSMutableAttributedString(string: "a日", attributes: [NSAttributedString.Key(kCTFontAttributeName as String): listed])
    string.append(NSAttributedString(string: "b日", attributes: [NSAttributedString.Key(kCTFontAttributeName as String): plain]))
    let names = runs(CTLineCreateWithAttributedString(string)).map { run -> String in
        (CTRunGetAttributes(run) as NSDictionary)[kCTFontAttributeName].flatMap { name($0 as! CTFont) } ?? ""
    }
    // Which font stands in for any other goes by the languages of the user.
    check(names.count == 4 && names.prefix(3) == ["Helvetica", "HiraMinProN-W3", "Helvetica"] && !["Helvetica", "HiraMinProN-W3", ""].contains(names[3]), "\(names)")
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

/// The fonts of characters before a selector of pictures, which their own fonts have. Observed on macOS 27.0.1.
func checkSelectorFonts() {
    func fonts(_ text: String, _ font: CTFont) -> [String] {
        (CTLineGetGlyphRuns(line(text, [kCTFontAttributeName: font])) as! [CTRun]).compactMap { run in
            name(((CTRunGetAttributes(run) as NSDictionary)[kCTFontAttributeName] as! CTFont?))
        }
    }
    let emoji = "AppleColorEmoji"
    // What the font of pictures has is its own, and a letter is the first other font's.
    for (text, expected) in [("1\u{FE0F}", [emoji]), ("\u{A9}\u{FE0F}", [emoji]), (" \u{FE0F}", [emoji]), ("#\u{FE0F}x", [emoji, "Helvetica"]), ("a\u{FE0F}", ["LucidaGrande"]),
                             ("\u{3A9}\u{FE0F}", ["LucidaGrande"]), ("a\u{FE0F}b", ["LucidaGrande", "Helvetica"]), ("Z\u{FE0E}", ["Helvetica"]), ("a\u{FE00}b", ["Helvetica"])] {
        check(fonts(text, font("Helvetica", 20)) == expected, "\(text.unicodeScalars.map { String($0.value, radix: 16) }): \(fonts(text, font("Helvetica", 20)))")
    }
    for (own, expected) in [("Helvetica-Bold", "LucidaGrande-Bold"), ("ArialMT", "Helvetica"), ("LucidaGrande", "Helvetica"), ("Menlo-Regular", "Monaco"), ("Monaco", "Menlo-Regular"),
                            ("Courier", "Menlo-Regular"), ("Georgia", "TimesNewRomanPSMT"), ("Palatino-Roman", "TimesNewRomanPSMT"), ("HelveticaNeue", "Helvetica"),
                            // These keep it.
                            ("TimesNewRomanPSMT", "TimesNewRomanPSMT"), ("TimesNewRomanPS-BoldMT", "TimesNewRomanPS-BoldMT")] {
        check(fonts("a\u{FE0F}", font(own, 20)) == [expected], "\(own): \(fonts("a\u{FE0F}", font(own, 20)))")
        check(fonts("1\u{FE0F}", font(own, 20)) == [emoji], "\(own): \(fonts("1\u{FE0F}", font(own, 20)))")
    }
    let system = CTFontCreateUIFontForLanguage(.system, 20, nil)!
    check(fonts("a\u{FE0F}", system) == [".SFNS-Regular"], "\(fonts("a\u{FE0F}", system))")
}

/// The fonts and places of accents on a letter that another font draws. Observed on macOS 27.0.1.
func checkAccentFonts() {
    /// Each glyph's font and where it is, in hundredths of a point.
    func glyphs(_ text: String, _ font: CTFont) -> [String] {
        (CTLineGetGlyphRuns(line(text, [kCTFontAttributeName: font, kCTLanguageAttributeName: "zh-Hans"])) as! [CTRun]).flatMap { run -> [String] in
            let count = CTRunGetGlyphCount(run), own = name(((CTRunGetAttributes(run) as NSDictionary)[kCTFontAttributeName] as! CTFont?)) ?? ""
            var places = [CGPoint](repeating: .zero, count: count)
            CTRunGetPositions(run, CFRange(), &places)
            return places.map { "\(own) \(Int(($0.x * 100).rounded())) \(Int(($0.y * 100).rounded()))" }
        }
    }
    let ideographs = "PingFangSC-Regular"
    for (own, text, expected) in [
        // The letter is the font's that has it, and an accent the first other font's, over the letter's middle and above it.
        ("Helvetica", "\u{9AA8}\u{301}", ["\(ideographs) 0 0", "LucidaGrande 1530 498"]),
        ("Helvetica", "\u{4E00}\u{308}x", ["\(ideographs) 0 0", "LucidaGrande 1614 -235", "Helvetica 2000 0"]),
        ("Helvetica", "a\u{9AA8}\u{323}", ["Helvetica 0 0", "\(ideographs) 1112 0", "LucidaGrande 2400 76"]),
        ("Helvetica", "\u{9AA8}\u{301}\u{323}", ["\(ideographs) 0 0", "LucidaGrande 1530 498", "LucidaGrande 1288 76"]),
        // A circle has the letter in its middle.
        ("Helvetica", "\u{9AA8}\u{20DD}", ["\(ideographs) 294 0", "LucidaGrande 2135 -55"]),
        ("Menlo-Regular", "\u{9AA8}\u{301}", ["\(ideographs) 0 0", "Monaco 1599 502"]),
        ("HelveticaNeue", "\u{9AA8}\u{301}", ["\(ideographs) 0 0", "Helvetica 1556 565"]),
        // One font that has both draws both.
        ("Helvetica", "\u{9AA8}\u{3099}", ["HiraginoSans-W3 0 0", "HiraginoSans-W3 1842 -146"]),
        ("Helvetica", "\u{D55C}\u{20DD}", ["AppleSDGothicNeo-Regular 0 0", "AppleSDGothicNeo-Regular 11 -23"]),
    ] {
        check(glyphs(text, font(own, 20)) == expected, "\(own) \(text.unicodeScalars.map { String($0.value, radix: 16) }): \(glyphs(text, font(own, 20)))")
    }
    // The system's font keeps its accents.
    let system = glyphs("\u{9AA8}\u{301}\u{323}", CTFontCreateUIFontForLanguage(.system, 20, nil)!)
    check(system.map { $0.split(separator: " ")[0] } == [".PingFangUIDisplaySC-Regular", ".SFNS-Regular", ".SFNS-Regular"], "\(system)")
    // A kana mark for voiced sounds starts at the lower right corner of the letter's box.
    let voiced = glyphs("\u{9AA8}\u{3099}", CTFontCreateUIFontForLanguage(.system, 20, nil)!)
    check(voiced == [".PingFangUIDisplaySC-Regular 0 0", ".CJKSymbolsFallbackSC-Regular 1711 -190"], "\(voiced)")
    // No caret is inside such a character: at the line's end it is at the start.
    let last = line("a\u{9AA8}\u{323}", [kCTFontAttributeName: font("Helvetica", 20)])
    check(CTLineGetOffsetForStringIndex(last, 2, nil) == 0 && isNear(CTLineGetOffsetForStringIndex(last, 3, nil), 31.123), "\(CTLineGetOffsetForStringIndex(last, 2, nil))")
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
