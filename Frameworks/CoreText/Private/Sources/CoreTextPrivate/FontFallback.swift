import Foundation
import SwiftTextCatalog
import SwiftTextFont

// QUIRK: which fonts stand in for a font's missing characters depends on what kind of letters it has, and those for languages that share
// characters are in the order of the languages asked for, or else of those the user prefers. Each is in the weight nearest the font's own.
// The system's own font has others than the rest, made for it. Observed on macOS 27.0.1 with CTFontCreateForStringWithLanguage and
// CTFontCopyDefaultCascadeListForLanguages for 40 fonts and 12 lists of languages; checkFallback and checkFallbackLanguages pin it.

/// The kinds of fonts that have their own list of fonts to stand in for them.
enum FallbackKind: Hashable {
    /// Letters without serifs, with them, all as wide, as if written by hand, or made for show.
    case plain, serif, monospaced, script, ornamental
    /// The fonts of user interfaces.
    case system, systemMonospaced

    /// A face's kind.
    init(_ face: Typeface) {
        let name = face.tables.postScriptName ?? "", symbolic = face.traits.symbolic
        switch symbolic >> 28 {
        case _ where name.hasPrefix(".SFNSMono"): self = .systemMonospaced
        case _ where name.hasPrefix(".SFNS") || name == Typeface.interfaceEmojiName: self = .system
        case _ where symbolic & FontTraits.monoSpace != 0: self = .monospaced
        case 1 ... 5, 7: self = .serif
        case 9: self = .ornamental
        case 10: self = .script
        default: self = .plain
        }
    }

    /// Whether its fonts stand in for those of user interfaces.
    var isOfSystem: Bool { self == .system || self == .systemMonospaced }
}

/// A font that stands in for others, by the name of its regular weight.
struct FallbackFont: ExpressibleByStringLiteral {
    /// Its name.
    let name: String
    /// What it is only used for; nil for all it has.
    let characters: [ClosedRange<UInt32>]?

    init(_ name: String, for characters: [ClosedRange<UInt32>]? = nil) { (self.name, self.characters) = (name, characters) }
    init(stringLiteral name: String) { self.init(name) }

    /// Whether it is used for a character, if it has it.
    func isFor(_ character: Unicode.Scalar?) -> Bool { characters.map { ranges in ranges.contains { $0.contains(character?.value ?? 0) } } ?? true }
}

/// A part of a list of fonts that stand in for others.
private enum FallbackPart {
    /// Fonts that are where they are in every language.
    case fonts([FallbackFont])
    /// The fonts of some languages, whose order is that of the languages.
    case languages([(language: String, fonts: [FallbackFont])])
}

private extension FallbackKind {
    /// The names of the fonts tried, in their regular weights.
    var parts: [FallbackPart] {
        #if canImport(Darwin)
        // Symbols come from these before the fonts of any language.
        let symbols = [FallbackFont("AppleSymbols", for: [0x2200 ... 0x22EE, 0x22F0 ... 0x22FF, 0x2610 ... 0x2612, 0x27C0 ... 0x27EF, 0x2980 ... 0x29FF, 0x2A00 ... 0x2AFF]),
                       FallbackFont("ZapfDingbatsITC", for: [0x2700 ... 0x2705, 0x270A ... 0x27BF]),
                       FallbackFont("AppleBraille", for: [0x2800 ... 0x28FF])]
        let last: [FallbackFont] = ["NotoSansArmenian-Regular", "EuphemiaUCAS", "Helvetica", "Menlo-Regular", "AppleSymbols", "STIXTwoMath-Regular", "Galvji", "KefaIII-Regular"]
        let emoji = [FallbackFont(isOfSystem ? Typeface.interfaceEmojiName : Typeface.emojiName)]
        let plainIndic: [FallbackFont] = ["KohinoorDevanagari-Regular", "Kailasa", "KohinoorBangla-Regular", "KohinoorGujarati-Regular", "MuktaMahee-Regular", "NotoSansKannada-Regular", "KhmerSangamMN",
                          "LaoSangamMN", "MalayalamSangamMN", "NotoSansOriya", "SinhalaSangamMN", "TamilSangamMN", "KohinoorTelugu-Regular"]
        let plainLanguages: [(String, [FallbackFont])] = [
            ("zh-Hans", ["PingFangSC-Regular", "PingFangTC-Regular"]), ("zh-Hant", ["PingFangTC-Regular", "PingFangSC-Regular"]),
            ("zh-HK", ["PingFangHK-Regular", "PingFangSC-Regular"]), ("zh-MO", ["PingFangMO-Regular", "PingFangSC-Regular"]),
            ("ja", ["HiraginoSans-W3", "HiraginoSansGB-W3"]), ("ko", ["AppleSDGothicNeo-Regular"]), ("ar", ["GeezaPro"]), ("ur", ["NotoNastaliqUrdu"]),
        ]
        let serifLanguages: [FallbackPart] = [
            .languages([("ar", ["GeezaPro"]), ("ur", ["NotoNastaliqUrdu"])]), .fonts(["Kokonor"]),
            .languages([("zh-Hans", ["STSongti-SC-Regular"]), ("zh-Hant", ["STSongti-TC-Regular"]), ("zh-HK", ["STSongti-TC-Regular"]), ("zh-MO", ["STSongti-TC-Regular"]),
                        ("ja", ["HiraMinProN-W3"]), ("ko", ["AppleMyungjo"])]),
            .fonts(["NotoSerifMyanmar-Regular", "NotoSansZawgyi-Regular", "Thonburi"]),
        ]
        let serifIndic: [FallbackFont] = ["KohinoorBangla-Regular", "KohinoorGujarati-Regular", "MuktaMahee-Regular", "KannadaMN", "KhmerMN", "LaoMN", "MalayalamMN", "OriyaMN", "SinhalaMN", "TamilSangamMN",
                          "KohinoorTelugu-Regular"]
        let systemLanguages: [FallbackPart] = [
            .languages([("ar", [".SFArabic-Regular"]), ("ur", [".NotoNastaliqUrduUI"])]), .fonts([".GeezaProInterface"]),
            .languages([("zh-Hans", [".PingFangUITextSC-Regular", ".CJKSymbolsFallbackSC-Regular"]), ("zh-Hant", [".PingFangUITextTC-Regular", ".CJKSymbolsFallbackTC-Regular"]),
                        ("zh-HK", [".PingFangUITextHK-Regular", ".CJKSymbolsFallbackHK-Regular"]), ("zh-MO", [".PingFangUITextMO-Regular", ".CJKSymbolsFallbackMO-Regular"]),
                        ("ja", [".HiraKakuInterface-W4"]), ("ko", [".AppleSDGothicNeoI-Regular"])]),
            .fonts(["NotoSansMyanmar-Regular", "NotoSansZawgyi-Regular"]),
        ]
        let systemIndic: [FallbackFont] = [".SFDevanagari-Regular", ".SFBangla-Regular", ".SFGujarati-Regular", ".SFGurmukhi-Regular", ".SFKannada-Regular", ".SFMalayalam-Regular", ".SFOdia-Regular",
                           ".SFTamil-Regular", ".SFTelugu-Regular", "KohinoorDevanagari-Regular"]
        switch self {
        case .plain:
            return [.fonts(["Helvetica", "LucidaGrande"] + symbols), .languages(plainLanguages), .fonts(["NotoSansMyanmar-Regular", "NotoSansZawgyi-Regular", "Thonburi"] + plainIndic + last + emoji)]
        case .monospaced:
            return [.fonts(["Menlo-Regular", "Monaco"] + symbols + ["CourierNewPSMT", "Helvetica", "LucidaGrande"]), .languages(plainLanguages),
                    .fonts(["NotoSansMyanmar-Regular", "NotoSansZawgyi-Regular", "Ayuthaya"] + plainIndic + last + emoji)]
        case .serif:
            // Its Arabic letters are left to the font of those.
            let latin = FallbackFont("TimesNewRomanPSMT", for: [0 ... 0x5FF, 0x780 ... 0xFB4F, 0xFE00 ... 0xFE6F, 0xFF00 ... 0x10FFFF])
            return [.fonts([latin] + symbols + ["LucidaGrande"])] + serifLanguages + [.fonts(["ITFDevanagari-Book"] + serifIndic + last + emoji)]
        case .script: return [.fonts(["Apple-Chancery", "SnellRoundhand"] + symbols)] + serifLanguages + [.fonts(["KohinoorDevanagari-Regular"] + serifIndic + last + emoji)]
        case .ornamental: return [.fonts(["Zapfino"] + symbols)] + serifLanguages + [.fonts(["KohinoorDevanagari-Regular"] + serifIndic + last + emoji)]
        case .system:
            return [.fonts([".SFNS-Regular", ".SFGeorgian-Regular", "HelveticaNeue"] + symbols)] + systemLanguages
                + [.fonts([".SFHebrew-Regular", ".ThonburiUI-Regular"] + systemIndic + ["Kokonor"] + plainIndic.dropFirst(2) + [".SFArmenian-Regular", ".LucidaGrandeUI"] + last + emoji)]
        case .systemMonospaced:
            return [.fonts(["Menlo-Regular", "Monaco"] + symbols + ["CourierNewPSMT", "Helvetica"])] + systemLanguages
                + [.fonts([".SFHebrew-Regular", "Ayuthaya"] + systemIndic + plainIndic.dropFirst() + ["LucidaGrande"] + last + emoji)]
        }
        #else
        let isSerif = self == .serif
        func ideographs(_ region: String) -> [FallbackFont] { (isSerif ? [FallbackFont("NotoSerifCJK\(region)-Regular")] : []) + [FallbackFont("NotoSansCJK\(region)-Regular")] }
        let first: [FallbackFont] = switch self {
        case .serif: ["LiberationSerif", "NotoSerif-Regular", "DejaVuSerif"]
        case .monospaced, .systemMonospaced: ["LiberationMono", "DejaVuSansMono"]
        default: ["LiberationSans", "NotoSans-Regular"]
        }
        return [.fonts(first), .languages([("zh-Hans", ideographs("sc")), ("zh-Hant", ideographs("tc")), ("zh-HK", ideographs("hk")), ("ja", ideographs("jp")), ("ko", ideographs("kr"))]),
                .fonts(["DejaVuSans", "NotoColorEmoji"])]
        #endif
    }

    /// The fonts tried, with those for some languages before others.
    func fonts(_ languages: [String]) -> [FallbackFont] {
        parts.flatMap { part -> [FallbackFont] in
            switch part {
            case .fonts(let fonts): return fonts
            case .languages(let groups):
                func rank(_ index: Int) -> (Int, Int) { (languages.firstIndex(of: groups[index].language) ?? languages.count, index) }
                return groups.indices.sorted { rank($0) < rank($1) }.flatMap { groups[$0].fonts }
            }
        }
    }
}

extension FontCatalog {
    /// What a character is drawn in depends on.
    private struct FallbackKey: Hashable {
        /// Most are of one scalar, for which no list is made. Selectors count: one of them asks for a picture, and another for none.
        enum Characters: Hashable { case one(Unicode.Scalar), some([Unicode.Scalar]) }

        var catalog: ObjectIdentifier, face: Typeface, characters: Characters, language: String?
    }

    /// The fonts found so far that stand in for others, among the fonts there were after some changes to them.
    private static let foundFallbacks = Guarded<(changes: Int, faces: [FallbackKey: Typeface?])>((0, [:]))

    /// The language whose fonts a language tag asks for: all Chinese that isn't of another place is simplified.
    static func fallbackLanguage(_ tag: String) -> String {
        let parts = tag.replacingOccurrences(of: "_", with: "-").split(separator: "-").map(String.init)
        guard parts.first?.lowercased() == "zh" else { return parts.first?.lowercased() ?? tag }
        for place in ["HK", "MO"] where parts.contains(place) && !parts.contains("Hans") { return "zh-" + place }
        return parts.contains("Hant") || parts.contains("TW") ? "zh-Hant" : "zh-Hans"
    }

    /// The fonts that stand in for a font's missing characters, in the order they are tried, with those for some languages first; without any, those the
    /// user prefers.
    public func fallbacks(for face: Typeface, languages: [String]? = nil) -> [Typeface] { fallbacks(for: face, languages) { $0.characters == nil || $0.name.hasPrefix("Times") } }

    private func fallbacks(for face: Typeface, _ languages: [String]?, where isWanted: (FallbackFont) -> Bool) -> [Typeface] {
        let languages = (languages ?? Locale.preferredLanguages).map(FontCatalog.fallbackLanguage)
        return FallbackKind(face).fonts(languages).filter(isWanted).compactMap { fallback(named: $0.name, like: face) }.filter { $0 != face && $0.family != face.family }
    }

    /// A font in the weight and slant of its family nearest another's, and made for the same size.
    private func fallback(named name: String, like face: Typeface) -> Typeface? {
        let size = face.tables.position("opsz")
        var name = name
        // Large text of user interfaces has ideographs of its own.
        if let size, size >= 20 { name = name.replacingOccurrences(of: "PingFangUIText", with: "PingFangUIDisplay") }
        guard let regular = entry(named: name) else { return nil }
        // Some families have others beside them, whose names begin with something else.
        let base = name.firstIndex(of: "-").map { name[...$0] } ?? ""
        let family = entries(ofFamily: regular.family).filter { $0.name.hasPrefix(base) }
        guard var found = Typeface.open((FontCatalog.best(family, like: face.traits) ?? regular).location) else { return nil }
        // QUIRK: a font that leans a little is stood in for by upright ones: by those of each family whose slanted font leans further
        // from it than an upright one does. Observed on macOS 27.0.1 with CTFontCopyDefaultCascadeListForLanguages for twelve fonts that
        // lean by 0 to 30 degrees; `checkFallbackSlants` pins it.
        var traits = face.traits
        if traits.slant > 0, found.traits.slant > 0, traits.slant <= abs(found.traits.slant - traits.slant) {
            traits.slant = 0
            found = FontCatalog.best(family, like: traits).flatMap { Typeface.open($0.location) } ?? found
        }
        // Those of a collection are the same at all sizes.
        guard let size, let axis = found.tables.axes.first(where: { $0.tag == FontFile.tag("opsz") }), !found.tables.isInCollection else { return found }
        return found.varied([axis.tag: min(max(size, axis.minimum), axis.maximum)])
    }

    // QUIRK: a font of a collection that stands in for one made for a size is made for that size too in vertical text, and is as
    // it is at every size in text that goes across. Observed on macOS 27.0.1 in the fonts and advances of runs of kana in the
    // system font at eight sizes; `checkVerticalStandIns` pins it.
    /// The font that stands in for another in vertical text, if it isn't the one that does so in text that goes across.
    public func upright(_ found: Typeface, insteadOf face: Typeface) -> Typeface {
        guard found.tables.isInCollection, let size = face.tables.position("opsz"),
              let axis = found.tables.axes.first(where: { $0.tag == FontFile.tag("opsz") }) else { return found }
        return found.varied([axis.tag: min(max(size, axis.minimum), axis.maximum)])
    }

    /// The font to draw a character in that a font hasn't; nil if none has it.
    public func fallback(for character: Character, insteadOf face: Typeface, language: String? = nil) -> Typeface? {
        let scalars = character.unicodeScalars, first = scalars.first!, isOne = scalars.index(after: scalars.startIndex) == scalars.endIndex
        let key = FallbackKey(catalog: ObjectIdentifier(self), face: face, characters: isOne ? .one(first) : .some(Array(scalars)), language: language)
        let changes = changeCount
        let known = FontCatalog.foundFallbacks { found -> Typeface?? in
            if found.changes != changes { found = (changes, [:]) }
            return found.faces[key]
        }
        if let known { return known }
        // Joiners and variation selectors need no glyph of their own.
        let shown = Array(scalars).filter { !$0.properties.isDefaultIgnorableCodePoint && $0.value >= 0x20 }, needed = shown.isEmpty ? Array(scalars) : shown
        // A letter with a mark that is one character isn't taken from a font that only has the two.
        func covers(_ face: Typeface) -> Bool { FontCatalog.covers(face, character) }
        // An emoji is drawn as a picture where there is a font of those.
        let isPicture = needed.first?.properties.isEmojiPresentation == true || character.unicodeScalars.contains("\u{FE0F}")
        let pictures = isPicture ? [FallbackKind(face).isOfSystem ? Typeface.interfaceEmojiName : Typeface.emojiName, "NotoColorEmoji"].compactMap(typeface(named:)) : []
        var found = pictures.first(where: covers)
        // QUIRK: a character before a selector of pictures that no font of pictures has is drawn in the first of the fonts that stand in for its own, but
        // stays in its own where that is Times New Roman or the system's font, which are the first of theirs. Helvetica and Menlo are the first of theirs
        // too, and their letters go to the next. So does an accent that its font has, after a letter of another font. Observed on macOS 27.0.1 with 17
        // texts in six fonts and three in 16 more, and with 12 of accents in six; checkSelectorFonts and checkAccentFonts pin it.
        let kind = FallbackKind(face)
        let isAccent = isOne && (first.properties.generalCategory == .nonspacingMark || first.properties.generalCategory == .enclosingMark)
        let isOwn = found == nil && (scalars.last == "\u{FE0F}" || isAccent) && (kind == .serif || kind == .system) && covers(face)
            && kind.fonts([]).first.flatMap { entry(named: $0.name) }?.family == face.family
        if !isOwn { found = found ?? fallbacks(for: face, language.map { [$0] }, where: { $0.isFor(needed.first) }).first(where: covers) ?? search(needed, for: character) }
        FontCatalog.foundFallbacks { if $0.changes == changes { $0.faces[key] = .some(found) } }
        return found
    }

    /// Whether a font has a character, or all that it is made of.
    private static func covers(_ face: Typeface, _ character: Character) -> Bool {
        let scalars = character.unicodeScalars
        return scalars.count == 1 ? face.glyph(for: scalars.first!) != 0 : face.face.covers(character)
    }

    /// A font that has some characters, of all there are.
    // QUIRK: it is the first by name, which puts hidden fonts before others, but that a Noto font, which is made for a single script, comes before all for
    // what is in the blocks of that script, and after all for what is in those of others. Its regular face is used for bold and slanted text too. At last
    // there is a font with a box for every character. Observed on macOS 27.0.1 with each character up to U+1FFFF in two fonts, and 28 in ten; checkFallback
    // pins it.
    private func search(_ characters: [Unicode.Scalar], for character: Character) -> Typeface? {
        let last = "LastResort", names = FontCatalog.names(having: characters)
        let value = characters.first?.value ?? 0
        let isShared = [0 ... 0x58F, 0x1D00 ... 0x2BFF, 0x2E00 ... 0x33FF, 0xA640 ... 0xA7FF, 0xFE00 ... 0xFFFF, 0x1D000 ... 0x1FFFF].contains { $0.contains(value) }
        // Two marks of one script's block are used in others too.
        let own = 0x1735 ... 0x1736 ~= value ? "NotoSansHanunoo" : value == 0xA9CF ? "NotoSansJavanese" : "Noto"
        func rank(_ entry: Entry) -> Int { entry.name.hasPrefix("Noto") ? isShared ? 4 : entry.name.hasPrefix(own) ? 0 : 1 : entry.name.hasPrefix("..") ? 3 : 2 }
        // The characters of this one aren't in what its file says to other readers.
        let found = entries.filter { (names.contains($0.name) || $0.name == ".PingFangHK-Regular") && $0.name != last }
        for entry in found.sorted(by: { (rank($0), $0.name) < (rank($1), $1.name) }) {
            // The regular one, whatever the font's own weight and slant are.
            let family = found.filter { $0.family == entry.family }, regular = family.min { (abs($0.traits.weight), $0.traits.slant) < (abs($1.traits.weight), $1.traits.slant) }
            if let face = Typeface.open((regular ?? entry).location), FontCatalog.covers(face, character) { return face }
        }
        return typeface(named: last)
    }
}
