/// What the system says of its own fonts that their files don't.
// QUIRK: the system has its own word for the traits of some fonts it comes with, which text's fonts are chosen by. Observed on macOS 27.0.1 with
// CTFontCopyTraits and CTFontGetSymbolicTraits for every font that CTFontManagerCopyAvailablePostScriptNames lists, against the tables of their
// files; checkTraitsOfSystemFonts pins it.
enum KnownFonts {
    /// The families of each class, and one font that isn't of its family's: serifs of five kinds 1 to 5 and 7, none 8, ornaments 9, written by hand 10, and symbols 12.
    private static let families: [UInt32: [String]] = [
        1: ["Academy Engraved LET", "AppleMyungjo", "Athelas", "Cochin", "Hoefler Text", "ITF Devanagari", "ITF Devanagari Marathi", "Kannada MN", "Khmer MN", "Lao MN", "Malayalam MN",
            "Mshtakan", "Myanmar MN", "Oriya MN", "Palatino", "Party LET", "Plantagenet Cherokee", "STIX Two Math", "STIX Two Text", "STSong", "Savoye LET",
            "Sinhala MN", "Songti SC", "Songti TC", "Tamil MN", "Telugu MN", "Times"],
        2: ["Big Caslon", "Devanagari MT", "Gujarati MT"],
        3: ["Bodoni 72", "Bodoni 72 Oldstyle", "Bodoni 72 Smallcaps", "Didot"],
        5: ["Copperplate", "Courier"],
        7: ["Raanana"],
        8: ["Andale Mono", "Apple SD Gothic Neo", "AppleGothic", "Avenir", "Avenir Next", "Avenir Next Condensed", "Ayuthaya", "Bangla Sangam MN",
            "DIN Alternate", "DIN Condensed", "Devanagari Sangam MN", "Gill Sans", "Grantha Sangam MN", "Gurmukhi MT", "Heiti SC", "Heiti TC", "Helvetica",
            "Helvetica Neue", "InaiMathi", "Khmer Sangam MN", "Kohinoor Bangla", "Kohinoor Devanagari", "Kohinoor Gujarati", "Kohinoor Telugu", "Krungthep",
            "Lao Sangam MN", "Menlo", "Monaco", "Mukta Mahee", "Myanmar Sangam MN", "Noto Sans Kannada", "Noto Sans Oriya", "Noto Sans Syriac", "Optima",
            "Phosphate", "Sathu", "Seravek", "Shree Devanagari 714", "Silom", "Sukhumvit Set", "Tamil Sangam MN", "Telugu Sangam MN", "Thonburi"],
        9: ["Herculanum"],
        10: ["Apple Chancery", "Bradley Hand", "Chalkboard", "Chalkboard SE", "Kokonor", "Luminari", "Marker Felt", "Noteworthy", "SignPainter",
            "Snell Roundhand"],
        12: ["Apple Braille", "Bodoni Ornaments", "HoeflerText-Ornaments", "Symbol"],
    ]
    private static let classes = Dictionary(uniqueKeysWithValues: families.flatMap { number, names in names.map { ($0, number) } })

    /// The scripts whose Noto Sans is of no class, as those of others are of 8.
    private static let scriptsWithoutClass: Set<String> = [
        "Adlam", "Bassa Vah", "Bhaiksuki", "Caucasian Albanian", "Duployan", "Elbasan", "Hanifi Rohingya", "Hatran", "Javanese", "Khojki", "Khudawadi",
        "Linear A", "Mahajani", "Manichaean", "Marchen", "Mende Kikakui", "Meroitic", "Miao", "Modi", "Mro", "Multani", "Nabataean", "Nag Mundari", "Newa",
        "Old Hungarian", "Old North Arabian", "Old Permic", "Osage", "Pahawh Hmong", "Palmyrene", "Pau Cin Hau", "Psalter Pahlavi", "Sharada", "Siddham",
        "Sora Sompeng", "Takri", "Tirhuta", "Wancho", "Warang Citi",
    ]

    /// Each font's name, the bits of its traits in hexadecimal, and its weight and width, and the degrees it leans.
    private static let traits: [Substring: FontTraits] = {
        var known: [Substring: FontTraits] = [:]
        for line in list.split(separator: "\n") {
            let parts = line.split(separator: " ")
            if parts.count == 5, let bits = UInt32(parts[1], radix: 16), let weight = Double(parts[2]), let width = Double(parts[3]), let slant = Double(parts[4]) {
                known[parts[0]] = FontTraits(symbolic: bits, weight: weight, width: width, slant: slant / 180)
            }
        }
        return known
    }()

    /// The traits of one of the system's fonts, where its file gives some.
    static func traits(_ traits: FontTraits, ofFont name: String, family: String) -> FontTraits {
        var found = traits
        if let known = KnownFonts.traits[name[...]] {
            found = known
            // What draws its glyphs, and its class, are told by its file.
            found.symbolic |= traits.symbolic & (0xF << 28 | FontTraits.colorGlyphs)
        }
        // QUIRK: its width axis, which goes from 0.62 to 1.3, counts as a hundredth of what it is meant to be where it is on its axes, so all its faces but
        // the plain one are condensed. Observed on macOS 27.0.1 in CTFontCopyTraits; checkTraitsOnAxes pins it.
        if name.hasPrefix("Skia-Regular_") {
            found.width = -0.5
            found.symbolic = found.symbolic & ~FontTraits.expanded | FontTraits.condensed
        }
        if [".SF", ".PingFangUI", ".CJKSymbols"].contains(where: name.hasPrefix), let weight = SystemWeight(ofFont: name) {
            // A hidden font's name says its weight, whatever its place on the axis is.
            found.weight = weight.trait
            found.symbolic = found.symbolic & ~FontTraits.bold | (weight.trait >= FontTraits.boldWeight ? FontTraits.bold : 0)
        }
        if let number = classes[name] ?? classes[family] ?? (family.hasPrefix("Noto Sans") ? scriptsWithoutClass.contains(String(family.dropFirst("Noto Sans ".count))) ? 0 : 8 : nil) { found.symbolic = found.symbolic & 0xFFF_FFFF | number << 28 }
        return found
    }

    private static let list = """
        .AppleSDGothicNeoI-Heavy 2 0.56 0 0
        .HiraKakuInterface-W2 0 -0.4 0 0
        .HiraKakuInterface-W5 2 0.23 0 0
        .HiraKakuInterface-W6 2 0.4 0 0
        .HiraKakuInterface-W7 2 0.56 0 0
        .HiraKakuInterface-W8 2 0.62 0 0
        Apple-Chancery 0 0 0 6
        AppleGothic 0 -0.4 0 0
        AppleSDGothicNeo-Heavy 2 0.56 0 0
        ArialNarrow 0 0 0 0
        ArialNarrow-Bold 2 0.4 0 0
        ArialNarrow-BoldItalic 3 0.4 0 12
        ArialNarrow-Italic 1 0 0 12
        Athelas-BoldItalic 3 0.4 0 9
        Athelas-Italic 1 0 0 9
        Avenir-Black 2 0.62 0 0
        Avenir-BlackOblique 3 0.62 0 8
        Avenir-Heavy 2 0.56 0 0
        Avenir-HeavyOblique 3 0.56 0 8
        AvenirNext-BoldItalic 3 0.4 0 10
        AvenirNext-DemiBoldItalic 3 0.3 0 9
        AvenirNext-Heavy 2 0.56 0 0
        AvenirNext-HeavyItalic 3 0.56 0 10
        AvenirNext-Italic 1 0 0 9
        AvenirNext-MediumItalic 1 0.23 0 9
        AvenirNext-UltraLight 0 -0.8 0 0
        AvenirNext-UltraLightItalic 1 -0.8 0 9
        AvenirNextCondensed-BoldItalic 43 0.4 -0.2 10
        AvenirNextCondensed-DemiBoldItalic 43 0.3 -0.2 10
        AvenirNextCondensed-Heavy 42 0.56 -0.2 0
        AvenirNextCondensed-HeavyItalic 43 0.56 -0.2 9
        AvenirNextCondensed-Italic 41 0 -0.2 10
        AvenirNextCondensed-MediumItalic 41 0.23 -0.2 10
        AvenirNextCondensed-UltraLight 40 -0.8 -0.2 0
        AvenirNextCondensed-UltraLightItalic 41 -0.8 -0.2 10
        BanglaMN-Bold 2 0.4 0 0
        Baskerville-SemiBoldItalic 3 0.3 0 16
        BigCaslon-Medium 0 0 0 0
        BodoniSvtyTwoITCTT-BookIta 1 0 0 21
        BodoniSvtyTwoOSITCTT-Bold 0 0 0 0
        BodoniSvtyTwoOSITCTT-BookIt 1 0 0 21
        BradleyHandITCTT-Bold 22 0.4 0.2 0
        BrushScriptMT 0 0 0 12
        ChalkboardSE-Light 0 -0.4 0 0
        Charter-BlackItalic 3 0.62 0 10
        Charter-BoldItalic 3 0.4 0 10
        Cochin 0 0 0 0
        Cochin-BoldItalic 3 0.4 0 18
        Cochin-Italic 1 0 0 17
        CorsivaHebrew 0 0 0 11
        CorsivaHebrew-Bold 2 0.4 0 11
        Courier 400 0 0 0
        Courier-Bold 402 0.4 0 0
        Courier-BoldOblique 403 0.4 0 12
        Courier-Oblique 401 0 0 12
        DamascusLight 0 -0.4 0 0
        Didot-Italic 1 0 0 15
        EuphemiaUCAS-Italic 1 0 0 10
        Futura-CondensedExtraBold 42 0.62 -0.2 0
        Georgia-BoldItalic 3 0.4 0 12
        Georgia-Italic 1 0 0 12
        GillSans-BoldItalic 3 0.4 0 9
        GillSans-Italic 1 0 0 9
        GillSans-SemiBoldItalic 3 0.3 0 9
        Helvetica-LightOblique 1 -0.4 0 12
        HelveticaNeue-BoldItalic 3 0.4 0 11
        HelveticaNeue-LightItalic 1 -0.4 0 13
        HelveticaNeue-MediumItalic 1 0.23 0 12
        HelveticaNeue-ThinItalic 1 -0.6 0 12
        HelveticaNeue-UltraLightItalic 1 -0.8 0 12
        Herculanum 0 0 0 3
        HiraKakuPro-W3 0 0 0 0
        HiraKakuPro-W6 2 0.4 0 0
        HiraKakuProN-W3 0 0 0 0
        HiraKakuProN-W6 2 0.4 0 0
        HiraKakuStd-W8 2 0.62 0 0
        HiraKakuStdN-W8 2 0.62 0 0
        HiraMinPro-W3 0 0 0 0
        HiraMinPro-W6 2 0.4 0 0
        HiraMinProN-W3 0 0 0 0
        HiraMinProN-W6 2 0.4 0 0
        HiraginoSans-W2 0 -0.4 0 0
        HiraginoSans-W3 0 0 0 0
        HiraginoSans-W4 0 0.23 0 0
        HiraginoSans-W5 2 0.3 0 0
        HiraginoSans-W6 2 0.4 0 0
        HiraginoSans-W7 2 0.56 0 0
        HiraginoSans-W8 2 0.62 0 0
        HiraginoSansGB-W3 0 0 0 0
        HiraginoSansGB-W6 2 0.4 0 0
        .HiraginoSansGBInterface-W3 0 0 0 0
        .HiraginoSansGBInterface-W6 2 0.4 0 0
        HoeflerText-BlackItalic 3 0.4 0 16
        HoeflerText-Italic 1 0 0 16
        Impact 42 0.62 -0.2 0
        InaiMathi 0 -0.4 0 0
        IowanOldStyle-BlackItalic 3 0.62 0 11
        IowanOldStyle-Italic 1 0 0 9
        Kailasa-Bold 2 0.4 0 0
        KannadaSangamMN-Bold 2 0.4 0 0
        KhmerMN-Bold 2 0.4 0 0
        Krungthep 2 0.4 0 0
        LaoMN-Bold 2 0.4 0 0
        LucidaGrande 0 0 0 0
        LucidaGrande-Bold 2 0.4 0 0
        MalayalamMN-Bold 2 0.4 0 0
        Marion-Italic 1 0 0 8
        MarkerFelt-Thin 0 0 0 4
        Monaco 400 0 0 0
        MonotypeGurmukhi 0 -0.4 0 0
        MuktaMahee-ExtraLight 0 -0.8 0 0
        MyanmarMN-Bold 2 0.4 0 0
        MyanmarSangamMN-Bold 2 0.4 0 0
        NewPeninimMT-Bold 2 0.4 0 0
        NewPeninimMT-BoldInclined 3 0.4 0 16
        NewPeninimMT-Inclined 1 0 0 16
        Noteworthy-Light 0 0 0 0
        Optima-BoldItalic 3 0.4 0 11
        OriyaMN-Bold 2 0.4 0 0
        OriyaSangamMN-Bold 2 0.4 0 0
        PTSerif-BoldItalic 3 0.4 0 8
        PTSerif-Italic 1 0 0 7
        Palatino-BoldItalic 3 0.4 0 10
        Palatino-Italic 1 0 0 9
        RaananaBold 2 0.4 0 0
        STHeitiSC-Light 0 0 0 0
        STHeitiSC-Medium 2 0.4 0 0
        STHeitiTC-Light 0 0 0 0
        STHeitiTC-Medium 2 0.4 0 0
        STIXGeneral-BoldItalic 3 0.4 0 12
        STIXGeneral-Italic 1 0 0 12
        STIXNonUnicode-BoldItalic 3 0.4 0 12
        STIXNonUnicode-Italic 1 0 0 12
        STSong 0 0 0 0
        SavoyeLetPlain 0 -0.4 0 11
        Seravek-ExtraLight 0 -0.8 0 0
        Seravek-ExtraLightItalic 1 -0.8 0 10
        ShreeDev0714-BoldItalic 3 0.4 0 11
        ShreeDev0714-Italic 1 0 0 11
        SignPainter-HouseScript 40 0 -0.2 26
        SignPainter-HouseScriptSemibold 42 0.3 -0.2 26
        Silom 2 0.4 0 0
        SinhalaMN-Bold 2 0.4 0 0
        SinhalaSangamMN-Bold 2 0.4 0 0
        Skia-Regular 0 0.2 0 0
        SnellRoundhand 0 0 0 30
        SnellRoundhand-Black 2 0.62 0 28
        SnellRoundhand-Bold 2 0.4 0 28
        SukhumvitSet-Thin 40 -0.6 -0.2 0
        TeluguMN-Bold 2 0.4 0 0
        TeluguSangamMN-Bold 2 0.4 0 0
        Times-BoldItalic 3 0.4 0 16
        Times-Italic 1 0 0 16
        TimesNewRomanPS-BoldItalicMT 3 0.4 0 12
        TimesNewRomanPS-ItalicMT 1 0 0 12
        Trattatello 0 0 0 9
        Trebuchet-BoldItalic 3 0.4 0 12
        TrebuchetMS-Italic 1 0 0 12
        Zapfino 0 0 0 26
        """
}

private extension SystemWeight {
    /// The weight that the end of a font's name is of; nil for one that names none.
    init?(ofFont name: String) {
        guard let start = name.lastIndex(of: "-") else { return nil }
        let end = name[name.index(after: start)...]
        self.init(rawValue: String(end.hasSuffix("Italic") && end != "Italic" ? end.dropLast("Italic".count) : end))
    }
}
