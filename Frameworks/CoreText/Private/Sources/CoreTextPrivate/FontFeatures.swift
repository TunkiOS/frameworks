import SwiftText

/// The typographic features fonts have, OpenType's under the type and selector numbers AAT fonts use
/// for the same ones, and the settings that turn them on and off.
public enum FontFeatures {
    /// One of the ways a feature type can be set.
    public struct Selector: Hashable, Sendable {
        /// Its number; nil for one known by its tag alone.
        public var identifier: Int?
        /// What people are shown.
        public var name: String
        /// The OpenType feature it sets.
        public var tag: String?
        /// What it sets the feature to.
        public var value = 1
        /// Whether it is as fonts are without settings.
        public var isDefault = false
    }

    /// Features that go together.
    public struct FeatureType: Hashable, Sendable {
        /// Its number; nil for one known by its tag alone.
        public var identifier: Int?
        /// What people are shown.
        public var name: String
        /// Whether only one of its selectors is on at once.
        public var isExclusive = false
        /// The ways it can be set.
        public var selectors: [Selector]
    }

    /// A choice of a feature: by a type and selector, by an OpenType tag, or by both.
    public struct Setting: Hashable, Sendable {
        /// The numbers of the type and selector.
        public var type: Int?, selector: Int?
        /// The feature's tag, and what it is set to: 0 for off.
        public var tag: String?, value: Int

        /// A setting; nil for one that names no feature.
        public init?(type: Int? = nil, selector: Int? = nil, tag: String? = nil, value: Int = 1) {
            guard tag != nil || type != nil && selector != nil else { return nil }
            (self.type, self.selector, self.tag, self.value) = (type, selector, tag, value)
        }
    }

    private static func type(_ identifier: Int, _ name: String, exclusive: (Int, String)? = nil, _ selectors: [(Int, String, String)],
                             on: Set<String> = []) -> FeatureType {
        var all = selectors.map { Selector(identifier: $0.0, name: $0.1, tag: $0.2, isDefault: on.contains($0.2)) }
        if let exclusive { all.append(Selector(identifier: exclusive.0, name: exclusive.1, tag: nil, isDefault: true)) }
        return FeatureType(identifier: identifier, name: name, isExclusive: exclusive != nil,
                           selectors: all.sorted { $0.identifier! < $1.identifier! })
    }

    /// Every type with a number, as Core Text lists them.
    private static let numbered: [FeatureType] = [
        FeatureType(identifier: 0, name: "All Typographic Features", selectors: [Selector(identifier: 0, name: "On", tag: nil, isDefault: true)]),
        type(1, "Ligatures", [(2, "Common Ligatures", "liga"), (4, "Rare Ligatures", "dlig"), (18, "Contextual Ligatures", "clig"),
                              (22, "Historical Ligatures", "hlig")], on: ["liga", "clig"]),
        type(3, "Letter Case", [(14, "Unicase", "unic")]),
        type(4, "Vertical Substitution Forms", [(0, "On", "vert")], on: ["vert"]),
        type(6, "Number Spacing", exclusive: (4, "Default"), [(0, "Monospaced Numbers", "tnum"), (1, "Proportional Numbers", "pnum")]),
        type(10, "Vertical Position", exclusive: (0, "Normal Vertical Position"),
             [(1, "Superiors/Superscripts", "sups"), (2, "Inferiors/Subscripts", "subs"), (3, "Ordinals", "ordn"), (4, "Scientific Inferiors", "sinf")]),
        type(11, "Contextual Fractional Forms", exclusive: (0, "No Fractional Forms"), [(1, "Vertical", "afrc"), (2, "Diagonal", "frac")]),
        type(14, "Typographic Extras", [(4, "Slashed Zero", "zero")]),
        type(15, "Mathematical Extras", [(10, "Mathematical Greek Letter Forms", "mgrk")]),
        type(17, "Alternates", exclusive: (0, "No Alternates"), [(1, "Alternate 1", "aalt")]),
        type(19, "Style Options", exclusive: (0, "No Style Options"), [(4, "Titling Capitals", "titl")]),
        type(20, "Character Shape", exclusive: (16, "Default"),
             [(0, "Traditional Forms", "trad"), (1, "Simplified Forms", "smpl"), (2, "JIS1978 Forms", "jp78"), (3, "JIS1983 Forms", "jp83"),
              (4, "JIS1990 Forms", "jp90"), (10, "Expert Forms", "expt"), (11, "JIS2004 Forms", "jp04"), (12, "Hojo Kanji Forms", "hojo"),
              (13, "NLC Kanji Forms", "nlck"), (14, "Traditional Name Forms", "tnam")]),
        type(21, "Number Case", exclusive: (2, "Default"), [(0, "Old-Style Figures", "onum"), (1, "Lining Figures", "lnum")]),
        type(22, "Text Spacing", exclusive: (7, "Default"),
             [(0, "Proportional Widths", "pkna"), (1, "Full Width", "fwid"), (2, "Half Width", "hwid"), (3, "Third Width", "twid"),
              (4, "Quarter Width", "qwid"), (5, "Alternate Proportional Widths", "palt"), (6, "Alternate Half Width", "halt"), (8, "No Kerning", "kern")]),
        type(23, "Transliteration", exclusive: (0, "None"), [(1, "Hanja to Hangul", "hngl")]),
        type(28, "Ruby Glyphs", [(2, "On", "ruby")]),
        type(32, "Italics", [(2, "On", "ital")]),
        type(33, "Case-Sensitive Layout", [(0, "Capital Forms", "case"), (2, "Capital Spacing", "cpsp")]),
        type(34, "Optimized Kana Alternates", [(0, "Horizontal Alternates", "hkna"), (2, "Vertical Alternates", "vkna")]),
        type(35, "Alternative Stylistic Sets", (1 ... 20).map { ($0 * 2, "Stylistic Set \($0)", ($0 < 10 ? "ss0" : "ss") + "\($0)") }),
        type(36, "Contextual Alternates", [(0, "Contextual Alternates", "calt"), (2, "Swash Alternates", "swsh"),
                                           (4, "Contextual Swash Alternates", "cswh")], on: ["calt"]),
        type(37, "Lower Case", exclusive: (0, "Default"), [(1, "Small Capitals", "smcp"), (2, "Petite Capitals", "pcap")]),
        type(38, "Upper Case", exclusive: (0, "Default"), [(1, "Small Capitals", "c2sc"), (2, "Petite Capitals", "c2pc")]),
        type(40, "Historical Forms", [(0, "On", "hist")]),
    ]

    /// Those that are told of by their tags alone.
    private static let tagged: [String: String] = [
        "cpct": "'cpct'", "dnom": "Denominators", "dtls": "'dtls'", "flac": "'flac'", "jalt": "Justification Alternates", "lfbd": "Left Bounds",
        "nalt": "Alternate Annotation Forms", "numr": "Numerators", "opbd": "'opbd'", "ornm": "Ornaments", "rand": "'rand'", "rtbd": "Right Bounds",
        "salt": "Stylistic Alternates", "ssty": "'ssty'", "stch": "'stch'",
    ]

    private static func taggedName(_ tag: String) -> String? {
        if let name = tagged[tag] { return name }
        return tag.hasPrefix("cv") ? Int(tag.dropFirst(2)).map { "Character Variant \($0)" } : nil
    }

    /// The types a face has features of: those its own table lists, else those of its OpenType features.
    public static func types(_ tables: FontTables) -> [FeatureType] {
        let own = tables.featureTypes
        if !own.isEmpty { return own }
        let features = tables.layoutFeatures
        var types: [FeatureType] = numbered.compactMap { type in
            var type = type
            type.selectors = type.selectors.compactMap { selector in
                guard let tag = selector.tag else { return selector }
                guard let own = features[tag] else { return nil }
                var selector = selector
                if let own { selector.name = own }
                return selector
            }
            return type.identifier == 0 || type.selectors.contains { $0.tag != nil } ? type : nil
        }
        for tag in features.keys.sorted() {
            guard let name = taggedName(tag) else { continue }
            types.append(FeatureType(identifier: nil, name: (features[tag] ?? nil) ?? name, isExclusive: true,
                                     selectors: [Selector(name: "Off", tag: tag, value: 0, isDefault: true), Selector(name: "On", tag: tag)]))
        }
        return types
    }

    /// The tags for text that goes down whose settings have the numbers of others.
    private static let downwards = ["vpal": "palt", "vhal": "halt", "vrt2": "vert"]

    /// What some settings come to in a face: those that change something it has, later ones in place of
    /// earlier ones, in the order of their types.
    ///
    /// QUIRK: those of one type are in the opposite order to the one they are wanted in. Observed on macOS 27.0.1 with those of types 22 and 34;
    /// `FontFeaturesTests` pins it.
    public static func settings(_ wanted: [Setting], in tables: FontTables) -> [Setting] {
        if wanted.isEmpty { return [] }
        let types = types(tables)
        var kept: [(key: String, order: Int, setting: Setting)] = []
        for var setting in wanted {
            let type: FeatureType, selector: Selector, isOn: Bool
            if let own = setting.tag {
                // QUIRK: the tag for kerning is left out, whatever it is set to. Observed on macOS 27.0.1 in 162 fonts; `FontFeaturesTests` pins it.
                if own == "kern" { continue }
                // Those for text that goes down are the same settings as those for text across.
                guard let tag = downwards[own].map({ own != "vrt2" && tables.layoutFeatures[own] == nil ? nil : $0 }) ?? own else { continue }
                // A font that numbers its features has the ones tags name under the same numbers.
                let numbers = numbered.lazy.compactMap { type in type.selectors.first { $0.tag == tag && $0.value != 0 }.map { (type.identifier, $0.identifier) } }.first
                func isTagged(_ type: FeatureType, _ selector: Selector) -> Bool {
                    selector.tag.map { $0 == tag && selector.value != 0 } ?? numbers.map { type.identifier == $0.0 && selector.identifier == $0.1 } ?? false
                }
                guard let found = types.first(where: { type in type.selectors.contains { isTagged(type, $0) } }),
                      let on = found.selectors.first(where: { isTagged(found, $0) }) else { continue }
                (type, selector, isOn) = (found, on, setting.value != 0)
                if let identifier = type.identifier, let on = selector.identifier {
                    (setting.type, setting.selector) = (identifier, isOn ? on : type.isExclusive ? nil : on + 1)
                }
            } else {
                // The selector after one that isn't exclusive turns it off.
                guard let found = types.first(where: { $0.identifier == setting.type }), let wanted = setting.selector else { continue }
                if let on = found.selectors.first(where: { $0.identifier == wanted }) {
                    (type, selector, isOn) = (found, on, true)
                } else if !found.isExclusive, let on = found.selectors.first(where: { $0.identifier == wanted - 1 }) {
                    (type, selector, isOn) = (found, on, false)
                } else {
                    continue
                }
            }
            let number = type.identifier.map(String.init) ?? ""
            // "No Kerning" can be beside the others of its type.
            let key = type.identifier != nil && type.isExclusive && selector.tag != "kern" ? number : number + "/" + (selector.tag ?? selector.identifier.map(String.init) ?? "")
            kept.removeAll { $0.key == key }
            let isDefault = type.isExclusive && type.identifier != nil ? selector.isDefault || !isOn : selector.isDefault == isOn
            if type.identifier == nil ? isOn : !isDefault { kept.append((key, type.identifier ?? Int.max, setting)) }
        }
        return kept.enumerated().sorted { ($0.element.order, $1.offset) < ($1.element.order, $0.offset) }.map(\.element.setting)
    }

    /// What some settings ask of shaping.
    static func shaping(_ settings: [Setting]) -> [FontFeature] {
        settings.compactMap { setting in
            if let tag = setting.tag { return FontFeature(tag == "vrt2" ? "vert" : tag, setting.value) }
            guard let selectors = numbered.first(where: { $0.identifier == setting.type })?.selectors, let wanted = setting.selector else { return nil }
            if let tag = selectors.first(where: { $0.identifier == wanted })?.tag {
                // QUIRK: "No Kerning" is among a font's settings but changes nothing; only the attribute of a text turns kerning off. Observed on
                // macOS 27.0.1 in the widths of lines in five fonts; `FontFeaturesTests` pins it.
                return tag == "kern" ? nil : FontFeature(tag)
            }
            return selectors.first { $0.identifier == wanted - 1 }?.tag.map { FontFeature($0, 0) }
        }
    }
}
