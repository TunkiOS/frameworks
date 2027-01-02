/// One of the system's fonts: a design, a weight, and whether it is upright.
///
/// The system names each by its use (`CTFontEmphasizedUsage`, `CTFontSystemUISerifBoldItalic`) and by its face
/// (`.AppleSystemUIFontEmphasized`, `.AppleSystemUIFontSerif-BoldItalic`).
///
/// QUIRK: which font stands for which choice of traits is odd in places: the regular font made bold is the emphasized one,
/// the semibold and heavier ones made anything but bold are the regular one, while the lighter ones cannot be made bold;
/// narrow italics are upright. Read from the descriptors of the 36 fonts with nine weights and four designs with sixteen
/// choices of traits on Mac Catalyst 27.0; pinned by SystemFontFormTests and runFontFormTests.
public struct SystemFontForm: Hashable, Sendable {
    public enum Design: String, Sendable, CaseIterable {
        case text = "", narrow = "Condensed", compact = "Alternate", rounded = "Rounded", serif = "Serif", fixed = "Monospaced"

        /// The design that a descriptor's design trait names, such as `NSCTFontUIFontDesignSerif`; the text's for any other.
        public init(trait: String) {
            self = [.rounded, .serif, .fixed].first { trait.hasSuffix("FontDesign" + $0.rawValue) } ?? .text
        }
    }

    public enum Weight: Int, Sendable, CaseIterable, Comparable {
        case ultralight, thin, light, regular, medium, semibold, bold, heavy, black

        public static func < (a: Weight, b: Weight) -> Bool { a.rawValue < b.rawValue }

        /// The weight nearest to a value on the scale of -1 to 1 where 0 is regular.
        public init(value: Double) {
            let limits = [-0.7, -0.5, -0.2, 0.115, 0.265, 0.35, 0.48, 0.59]
            self = Weight(rawValue: limits.firstIndex { value < $0 } ?? 8) ?? .black
        }

        var word: String { ["Ultralight", "Thin", "Light", "Regular", "Medium", "Semibold", "Bold", "Heavy", "Black"][rawValue] }
    }

    public var design: Design
    public var weight: Weight
    public var isItalic: Bool
    /// The regular font made bold, which is a bold font with a name of its own.
    public var isEmphasized = false

    public init(_ design: Design = .text, weight: Weight = .regular, isItalic: Bool = false) {
        self.design = design
        // The serif font has no weights under regular, and the fixed-width one goes from light to heavy.
        self.weight = design == .serif ? max(weight, .regular) : design == .fixed ? min(max(weight, .light), .heavy) : weight
        self.isItalic = isItalic
    }

    /// The word for the weight, as the names of each design spell it.
    private func word(inUsage: Bool) -> String {
        switch (design, weight) {
        case (.text, .ultralight), (.narrow, .ultralight): return "UltraLight"
        case (.text, .semibold): return "Demi"
        case (.narrow, .semibold) where inUsage: return "SemiBold"
        default: return weight.word
        }
    }

    /// The name of the font's use.
    public var usage: String {
        if design == .text {
            if isEmphasized { return isItalic ? "CTFontEmphasizedObliqueUsage" : "CTFontEmphasizedUsage" }
            if weight == .regular && isItalic { return "CTFontObliqueUsage" }
            return "CTFont\(word(inUsage: true))\(isItalic ? "Italic" : "")Usage"
        }
        return "CTFontSystemUI" + design.rawValue + ending(inUsage: true)
    }

    /// The name of the font's face.
    public var faceName: String {
        let system = ".AppleSystemUIFont"
        switch design {
        case .text:
            let word = isEmphasized ? "Emphasized" : weight == .regular ? "" : word(inUsage: false)
            return system + word + (isItalic ? "Italic" : "")
        case .compact: return system + "Compact-" + ending(inUsage: false)
        default: return system + design.rawValue + "-" + ending(inUsage: false)
        }
    }

    /// The weight and the slant at the end of a name. The narrow and rounded fonts have no slant, and a few leave out
    /// that they are regular where they are italic.
    private func ending(inUsage: Bool) -> String {
        guard isItalic, !isItalicByTrait else { return word(inUsage: inUsage) }
        return weight == .regular && design != .fixed ? "Italic" : word(inUsage: inUsage) + "Italic"
    }

    /// Whether the name leaves out that the form is italic, which a trait then says.
    public var isItalicByTrait: Bool { isItalic && (design == .narrow || design == .rounded) }

    /// Every font there is a name for, by the name of its use.
    private static let known: [String: SystemFontForm] = {
        var known: [String: SystemFontForm] = [:]
        for design in Design.allCases {
            for weight in Weight.allCases {
                for italic in [false, true] {
                    let form = SystemFontForm(design, weight: weight, isItalic: italic)
                    if !form.isItalicByTrait { known[form.usage] = form }
                }
            }
        }
        for italic in [false, true] {
            var form = SystemFontForm(weight: .bold, isItalic: italic)
            form.isEmphasized = true
            known[form.usage] = form
        }
        return known
    }()

    /// The font of a use; nil for one that is not among these.
    public init?(usage: String) {
        guard let form = Self.known[usage] else { return nil }
        self = form
    }

    /// The font that has the symbolic traits, and not the others of the bold, italic, narrow and fixed-width ones; nil
    /// where nothing was seen to stand for them.
    public func with(traits: UInt32) -> SystemFontForm? {
        let bold = traits & 2 != 0, italic = traits & 1 != 0, narrow = traits & 0x40 != 0, fixed = traits & 0x400 != 0
        let isHeavier = weight >= .semibold
        if fixed && narrow { return self }
        if fixed || design == .fixed {
            var base: Weight
            if bold {
                base = weight <= .semibold ? .semibold : weight == .bold ? .bold : .heavy
            } else if weight <= .light {
                base = .light
            } else {
                base = weight == .regular || design == .fixed ? .regular : .medium
            }
            if isEmphasized { base = bold ? .bold : .medium }
            return SystemFontForm(.fixed, weight: base, isItalic: italic)
        }
        switch design {
        case .rounded:
            return SystemFontForm(.rounded, weight: bold ? max(weight, .semibold) : weight, isItalic: italic)
        case .serif:
            return SystemFontForm(.serif, weight: bold ? max(weight, .semibold) : .regular, isItalic: italic)
        default:
            break
        }
        if narrow || design == .narrow {
            // The slanted and the emphasized font have another narrow one, with two weights of no name.
            if isItalic || isEmphasized { return bold ? nil : SystemFontForm(.compact, isItalic: italic) }
            let isBoldOne = weight == .regular || weight == .bold
            return SystemFontForm(.narrow, weight: isBoldOne ? (bold ? .bold : .regular) : weight, isItalic: italic)
        }
        if !isHeavier && weight != .regular { return SystemFontForm(weight: weight, isItalic: italic) }
        guard bold else { return SystemFontForm(isItalic: italic) }
        var form = SystemFontForm(weight: isHeavier ? weight : .bold, isItalic: italic)
        form.isEmphasized = isEmphasized || !isHeavier
        return form
    }
}
