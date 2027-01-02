import SwiftTextFont

/// The weights the system's fonts have, by the names of their places on the axis.
public enum SystemWeight: String, CaseIterable, Sendable {
    /// From the lightest to the heaviest.
    case ultralight = "Ultralight", thin = "Thin", light = "Light", regular = "Regular", medium = "Medium", semibold = "Semibold", bold = "Bold", heavy = "Heavy", black = "Black"

    /// The weight as a trait.
    public var trait: Double {
        switch self {
        case .ultralight: -0.8
        case .thin: -0.6
        case .light: -0.4
        case .regular: 0
        case .medium: 0.23
        case .semibold: 0.3
        case .bold: 0.4
        case .heavy: 0.56
        case .black: 0.62
        }
    }

    /// The weight's class in OS/2 and on a wght axis, for a font that doesn't name its places.
    var fontClass: Double { Double(SystemWeight.allCases.firstIndex(of: self)! + 1) * 100 }

    /// The weight a trait is of; nil for one between two.
    init?(trait: Double) {
        guard let weight = SystemWeight.allCases.first(where: { abs($0.trait - trait) < 0.0005 }) else { return nil }
        self = weight
    }
}

/// The widths the font of user interfaces has, by the names of their places on the axis.
enum SystemWidth: String, CaseIterable {
    /// From the narrowest to the widest.
    case ultraCompressed = "Ultra Compressed", extraCompressed = "Extra Compressed", compressed = "Compressed", condensed = "Condensed", semiCondensed = "Semi Condensed"
    case regular = "", semiExpanded = "Semi Expanded", expanded = "Expanded", extraExpanded = "Extra Expanded"

    /// The width as a trait.
    private var trait: Double { Double(SystemWidth.allCases.firstIndex(of: self)! - 5) / 10 }

    /// The width nearest to a trait.
    /// QUIRK: there are none between those that have names, though a font's trait stays as it was asked for. Observed on macOS 27.0.1 with
    /// CTFontCreateWithFontDescriptor and widths from -1 to 1; checkSystemWidths pins it.
    init(trait: Double) { self = SystemWidth.allCases.reversed().min { abs($0.trait - trait) < abs($1.trait - trait) }! }

    /// Its name in the names of fonts, which have no spaces.
    var part: String { rawValue.filter { $0 != " " } }

    /// The symbolic traits that tell of it.
    var symbolic: UInt32 { self == .regular ? 0 : trait < 0 ? FontTraits.condensed : FontTraits.expanded }
}

/// The size a program asks a font to be drawn for.
public enum OpticalSize: Hashable, Sendable {
    /// The font's own size.
    case automatic
    /// The size the font is made for where nothing is said.
    case none
    /// A size in points.
    case points(Double)

    /// The size in points, where it is one.
    public var points: Double? { if case .points(let points) = self { points } else { nil } }
}

/// Which of the system's fonts a font is; those have names of their own.
public enum SystemRole: Hashable, Sendable {
    /// The fonts of user interfaces.
    case regular, emphasized, italic, emphasizedItalic
    /// The font of user interfaces in a weight that was asked for.
    case weight(SystemWeight, isItalic: Bool)
    /// The font whose letters are all as wide.
    case monospaced(SystemWeight, isItalic: Bool)
    /// The narrower font of user interfaces.
    case condensed(SystemWeight)
    /// The font of small screens, which is narrower by its shapes.
    case compact(SystemWeight, isItalic: Bool)
    /// The font with serifs.
    case serif(SystemWeight, isItalic: Bool)
    /// The font with rounded ends, and the one of small screens like it.
    case rounded(SystemWeight, isCompact: Bool)

    /// The role of the font of user interfaces in a weight; the regular one is that of the font itself.
    public init(_ weight: SystemWeight, isItalic: Bool) {
        self = weight != .regular ? .weight(weight, isItalic: isItalic) : isItalic ? .italic : .regular
    }

    /// Its weight.
    public var weight: SystemWeight {
        switch self {
        case .regular, .italic: .regular
        case .emphasized, .emphasizedItalic: .bold
        case .weight(let weight, _), .monospaced(let weight, _), .condensed(let weight), .compact(let weight, _), .serif(let weight, _), .rounded(let weight, _): weight
        }
    }

    /// Whether it is slanted.
    public var isItalic: Bool {
        switch self {
        case .regular, .emphasized, .condensed, .rounded: false
        case .italic, .emphasizedItalic: true
        case .weight(_, let isItalic), .monospaced(_, let isItalic), .compact(_, let isItalic), .serif(_, let isItalic): isItalic
        }
    }

    /// Whether its letters are all as wide.
    public var isMonospaced: Bool { if case .monospaced = self { true } else { false } }
    /// Whether it is as narrow as a trait makes the font of user interfaces.
    public var isCondensed: Bool { if case .condensed = self { true } else { false } }
    /// Whether it is the font of small screens.
    public var isCompact: Bool { if case .compact = self { true } else { false } }
    /// Whether it is the font with serifs.
    public var isSerif: Bool { if case .serif = self { true } else { false } }
    /// Whether it is one of the fonts with rounded ends.
    public var isRounded: Bool { if case .rounded = self { true } else { false } }
    /// Whether it can be asked for in any width and weight.
    var isAdjustable: Bool { !isMonospaced && !isCondensed && !isCompact && !isSerif && !isRounded }

    // MARK: Names

    /// What the names that fonts are asked for by begin with, and that of the monospaced ones.
    static let prefix = ".AppleSystemUIFont", monospacedPrefix = ".AppleSystemUIFontMonospaced"
    /// The second family of the font of user interfaces, which its second names begin with.
    public static let coreFamily = ".AppleSystemUIFontCore"
    /// The weights the monospaced font has.
    static let monospacedWeights: [SystemWeight] = [.light, .regular, .medium, .semibold, .bold, .heavy]
    /// The weights the font with serifs has.
    public static let serifWeights: [SystemWeight] = [.regular, .medium, .semibold, .bold, .heavy, .black]
    /// The ends of the names of weights that aren't fonts of user interfaces themselves.
    private static let ends: [String: SystemWeight] = ["UltraLight": .ultralight, "Thin": .thin, "Light": .light, "Medium": .medium, "Demi": .semibold, "Heavy": .heavy, "Black": .black]

    /// The role a name such as .AppleSystemUIFontHeavyItalic is of; nil for any other name.
    /// QUIRK: these names are of no font there is, but make the system's. Observed on macOS 27.0.1 with CTFontCreateWithName; checkSystemNames
    /// and checkMonospacedSystemFonts pin it.
    public init?(named name: String) {
        guard name.hasPrefix(SystemRole.prefix) else { return nil }
        let isItalic = name.hasSuffix("Italic"), upright = isItalic ? name.dropLast("Italic".count) : name[...]
        if upright.hasPrefix(SystemRole.monospacedPrefix + "-") {
            guard let weight = SystemWeight(rawValue: String(upright.dropFirst(SystemRole.monospacedPrefix.count + 1))), SystemRole.monospacedWeights.contains(weight) else { return nil }
            self = .monospaced(weight, isItalic: isItalic)
            return
        }
        // QUIRK: the narrower fonts are named by their weights, the lightest with two capitals, and the one for small screens by
        // "Italic" alone where it is slanted and of no other weight. Observed on macOS 27.0.1 with CTFontCreateWithName and 104
        // names; checkDesignNames pins it.
        for (design, isCompact) in [("Compact-", true), ("Condensed-", false), ("CoreCondensed-", false)] where upright.hasPrefix(SystemRole.prefix + design) {
            let end = String(upright.dropFirst(SystemRole.prefix.count + design.count))
            let weight = end.isEmpty && isItalic ? .regular : end == "UltraLight" ? .ultralight : end == "Ultralight" ? nil : SystemWeight(rawValue: end)
            guard let weight, isCompact || !isItalic, !(end == "Regular" && isItalic) else { return nil }
            self = isCompact ? .compact(weight, isItalic: isItalic) : .condensed(weight)
            return
        }
        // QUIRK: the font of user interfaces has a second set of names, spelled as the narrower fonts' are, for every weight and slanted
        // too. Observed on macOS 27.0.1 with CTFontCreateWithName and 26 names; checkCoreNames pins it.
        if upright.hasPrefix(SystemRole.prefix + "Core-") {
            let end = String(upright.dropFirst(SystemRole.prefix.count + 5))
            let weight = end.isEmpty && isItalic ? .regular : end == "UltraLight" ? .ultralight : end == "Ultralight" ? nil : SystemWeight(rawValue: end)
            guard let weight, !(end == "Regular" && isItalic) else { return nil }
            self = SystemRole(weight, isItalic: isItalic)
            return
        }
        // QUIRK: the font with serifs has six weights, and is named by "Italic" alone where it is slanted and regular. Those with
        // rounded ends have every weight and none that is slanted. Observed on macOS 27.0.1 with CTFontCreateWithName and 104
        // names; checkSerifAndRoundedNames pins it.
        if upright.hasPrefix(SystemRole.prefix + "Serif-") {
            let end = String(upright.dropFirst(SystemRole.prefix.count + 6))
            guard let weight = end.isEmpty && isItalic ? .regular : SystemWeight(rawValue: end), SystemRole.serifWeights.contains(weight), !(end == "Regular" && isItalic) else { return nil }
            self = .serif(weight, isItalic: isItalic)
            return
        }
        for (design, isCompact) in [("Rounded-", false), ("CompactRounded-", true)] where name.hasPrefix(SystemRole.prefix + design) {
            guard let weight = SystemWeight(rawValue: String(name.dropFirst(SystemRole.prefix.count + design.count))) else { return nil }
            self = .rounded(weight, isCompact: isCompact)
            return
        }
        switch name.dropFirst(SystemRole.prefix.count) {
        case "": self = .regular
        case "Bold", "Emphasized": self = .emphasized
        case "Italic": self = .italic
        case "BoldItalic": self = .emphasizedItalic
        default:
            guard let weight = SystemRole.ends[String(upright.dropFirst(SystemRole.prefix.count))] else { return nil }
            self = .weight(weight, isItalic: isItalic)
        }
    }

    /// What comes after the second family in the name of its font there, but for the hyphen; nil for a font of another design.
    public var coreEnd: String? {
        let spelled = weight == .ultralight ? "UltraLight" : weight.rawValue
        if isCondensed { return "Condensed" + spelled }
        guard isAdjustable else { return nil }
        return isItalic ? (weight == .regular ? "" : spelled) + "Italic" : spelled
    }

    /// The role of the font of the second family whose name ends so; nil if it has none.
    public init?(coreEnd end: String) {
        let name = end.hasPrefix("Condensed") ? SystemRole.coreFamily + "Condensed-" + end.dropFirst("Condensed".count) : SystemRole.coreFamily + "-" + end
        self.init(named: name)
    }

    /// The role of the font that a family of the system's has where nothing else is asked for; nil for any other family.
    /// QUIRK: that of the monospaced one is its lightest. Observed on macOS 27.0.1 with CTFontCreateWithFontDescriptor; checkSystemWeights and
    /// checkMonospacedSystemFonts pin it.
    public init?(family: String) {
        switch family {
        case SystemRole.prefix, SystemRole.coreFamily: self = .regular
        case SystemRole.monospacedPrefix: self = .monospaced(.light, isItalic: false)
        default: return nil
        }
    }

    /// The weight's name with the slant's, joined by something.
    private func face(_ separator: String) -> String { weight.rawValue + (isItalic ? separator + "Italic" : "") }

    /// The PostScript name of its font.
    var fontName: String {
        switch self {
        case .serif: ".NewYork-" + face("")
        case .rounded: family + "-" + weight.rawValue
        default: (isMonospaced ? SystemRole.monospacedPrefix : isCompact ? ".SFCompact" : ".SFNS") + "-" + face("")
        }
    }
    /// Its font's family.
    var family: String {
        switch self {
        case .serif: SystemRole.prefix + "Serif"
        case .rounded(_, let isCompact): SystemRole.prefix + (isCompact ? "CompactRounded" : "Rounded")
        default: isMonospaced ? SystemRole.monospacedPrefix : isCompact ? SystemRole.prefix + "Compact" : SystemRole.prefix
        }
    }
    /// Its font's style.
    var style: String { (isCondensed ? "Condensed " : "") + (weight == .ultralight ? isItalic ? "UltraLight Italic" : "UltraLight" : face(" ")) }
    /// Its font's family with its style.
    /// QUIRK: a slanted one has the regular one's style too. Observed on macOS 27.0.1 with CTFontCopyFullName; checkSystemWeights pins it.
    var fullName: String {
        if isMonospaced || isRounded { return fontName }
        if isCompact { return ".SF Compact " + face(" ") }
        if isSerif { return (isItalic ? ".New York Italic " : ".New York ") + face(" ") }
        return isItalic ? "System Font Regular Italic " + face(" ") : "System Font " + face(" ")
    }
    /// The name people are shown.
    /// QUIRK: those of the emphasized and thin slanted ones are ones they could be asked for by. Observed on macOS 27.0.1 with CTFontCopyDisplayName;
    /// checkSystemWeights pins it.
    var displayName: String {
        switch self {
        case .regular: "System Font Regular"
        case .emphasized: "System Font Emphasized"
        case .italic: "System Font Italic"
        case .emphasizedItalic: SystemRole.prefix + "EmphasizedItalic"
        case .weight(.thin, isItalic: true): SystemRole.prefix + "ThinItalic"
        case .weight: "System Font " + face(" ")
        case .monospaced, .compact, .serif: fullName
        case .rounded(let weight, let isCompact): (isCompact ? ".SF Compact Rounded " : ".SF NS Rounded ") + weight.rawValue
        case .condensed(let weight): SystemRole.prefix + "Condensed-" + (weight == .ultralight ? "UltraLight" : weight.rawValue)
        }
    }

    // MARK: Traits

    /// How far the system's slanted fonts lean, as a trait.
    static let slant = 12.5 / 180

    /// Its font's traits.
    /// QUIRK: only the monospaced font is composite by its symbolic traits themselves. Observed on macOS 27.0.1 with CTFontGetSymbolicTraits;
    /// checkMonospacedSystemFonts pins it.
    var traits: FontTraits {
        FontTraits(symbolic: (weight.trait >= FontTraits.boldWeight ? FontTraits.bold : 0) | (isItalic ? FontTraits.italic : 0) | (isMonospaced ? FontTraits.monoSpace | FontTraits.composite : 0),
                   weight: weight.trait, slant: isItalic ? SystemRole.slant : 0)
    }

    /// The role and width with some symbolic traits set as they are in others.
    /// QUIRK: there is one for any traits, though it may not have them. Observed on macOS 27.0.1 with CTFontCreateCopyWithSymbolicTraits;
    /// checkSystemTraits pins that and what the parts of this say.
    func changing(traits value: UInt32, mask: UInt32, width: Double = 0) -> (role: SystemRole, width: Double) {
        let given = value & mask, wasBold = weight.trait >= FontTraits.boldWeight
        let isItalic = mask & FontTraits.italic != 0 ? given & FontTraits.italic != 0 : isItalic
        let isBold = mask & FontTraits.bold != 0 ? given & FontTraits.bold != 0 : wasBold
        let isNarrowed = given & FontTraits.condensed != 0, plain = isBold ? SystemWeight.bold : .regular
        // Only a font as wide as the regular one has a monospaced one beside it.
        if given & FontTraits.monoSpace != 0, isCompact || isSerif || isRounded || isAdjustable && width == 0 {
            // One that is narrower too is none, and leaves the font as it is.
            if isNarrowed, isAdjustable { return (self, width) }
            let weight = isBold == wasBold ? weight : isBold ? .semibold : .medium
            return (.monospaced(weight.trait < SystemWeight.light.trait ? .light : weight == .black ? .heavy : weight, isItalic: isItalic), 0)
        }
        switch self {
        case .condensed(let weight):
            // Slanted, it is the font of user interfaces, upright and even narrower.
            if given & FontTraits.italic != 0 { return (.regular, isNarrowed ? 0 : SystemRole.condensedWidth) }
            if mask & ~value & FontTraits.condensed != 0 { return (SystemRole(mask & FontTraits.bold != 0 ? plain : weight, isItalic: false), 0) }
            // It has two weights once anything else is asked for.
            return (mask & FontTraits.bold != 0 || given & FontTraits.expanded != 0 ? .condensed(plain) : self, width)
        case .compact:
            return (.compact(isBold == wasBold ? weight : plain, isItalic: isItalic), 0)
        case .serif:
            // It is made bold by less, and is regular once it isn't to be bold, from any weight.
            return (.serif(mask & FontTraits.bold == 0 || isBold && wasBold ? weight : isBold ? .semibold : .regular, isItalic: isItalic), 0)
        case .rounded(_, let isCompact):
            // It is made bold by less, and never lighter.
            return (.rounded(isBold && !wasBold ? .semibold : weight, isCompact: isCompact), 0)
        case .monospaced:
            // It is made bold by less, from any weight.
            let weight = isBold == wasBold ? weight : isBold ? .semibold : .regular
            return (.monospaced(weight, isItalic: isItalic), 0)
        case .regular, .emphasized, .italic, .emphasizedItalic, .weight:
            var isWeighed = false
            if case .weight = self { isWeighed = true }
            if isNarrowed {
                // The upright fonts have narrower ones, but none that is slanted. For the others the font of small screens is narrow enough.
                if self == .regular || isWeighed && !self.isItalic { return given & FontTraits.italic != 0 ? (self, 0) : (.condensed(isWeighed ? weight : plain), SystemRole.condensedWidth) }
                return (.compact(plain, isItalic: isItalic), 0)
            }
            // A width goes with the trait that tells of it, or for the other one, and stays with any other. None is made wider.
            let isWidthGone = width < 0 && mask & FontTraits.condensed != 0 || width > 0 && mask & ~value & FontTraits.expanded != 0 || width < 0 && given & FontTraits.expanded != 0
            // Only the regular weight is made bold; others are left as they are.
            let weight = isBold == wasBold ? weight : !isBold ? .regular : weight == .regular ? .bold : weight
            let role = isWeighed ? SystemRole(weight, isItalic: isItalic) : weight == .bold ? isItalic ? .emphasizedItalic : .emphasized : isItalic ? .italic : .regular
            return (role, isWidthGone ? 0 : width)
        }
    }

    /// How wide the narrower font of user interfaces is, as a trait.
    static let condensedWidth = -0.2
}

extension SizedFont {
    /// One of the system's fonts, as wide as a trait says; nil where there is none.
    public init?(system role: SystemRole, size: Double, width: Double = 0, in catalog: FontCatalog = .shared) {
        // Only the font of user interfaces has more than one width.
        let width = role.isCondensed ? SystemRole.condensedWidth : role.isAdjustable ? width : 0
        guard let face = SizedFont.systemFace(role, SizedFont.namedWidth(role, width), catalog) else { return nil }
        self.init(face, size: size)
        typeface = SizedFont.set(face, for: self.size)
        (systemRole, systemWidth) = (role, width)
    }

    /// Which of the widths that have names it has.
    private var namedWidth: SystemWidth { SizedFont.namedWidth(systemRole, systemWidth) }
    /// QUIRK: the font that a trait makes narrower is only half as narrow as its width says. Observed on macOS 27.0.1 with
    /// CTFontCreateCopyWithSymbolicTraits, CTFontCopyTraits and advances; checkSystemTraits pins it.
    private static func namedWidth(_ role: SystemRole?, _ width: Double) -> SystemWidth { role?.isCondensed == true ? .semiCondensed : SystemWidth(trait: width) }

    /// The font's PostScript name, if it is one of the system's.
    var systemName: String? {
        guard let systemRole else { return nil }
        return namedWidth == .regular ? systemRole.fontName : ".SFNS-" + namedWidth.part + systemRole.weight.rawValue
    }

    /// The font's family with its style, if it is one of the system's.
    /// QUIRK: that and the PostScript name tell the width, and then not the slant; its style and the name people are shown tell the slant and not
    /// the width. Observed on macOS 27.0.1 with the functions that copy them; checkSystemWidths pins it.
    var systemFullName: String? {
        guard let systemRole else { return nil }
        return namedWidth == .regular ? systemRole.fullName : "System Font \(namedWidth.rawValue) \(systemRole.weight.rawValue)"
    }

    /// The font's traits, if it is one of the system's.
    var systemTraits: FontTraits? {
        guard var traits = systemRole?.traits else { return nil }
        (traits.width, traits.symbolic) = (systemWidth, traits.symbolic | namedWidth.symbolic)
        return traits
    }

    private static func systemFace(_ role: SystemRole, _ width: SystemWidth, _ catalog: FontCatalog) -> Typeface? {
        if role.isCompact, let compact = catalog.typeface(named: role.isItalic ? ".SFCompact-RegularItalic" : ".SFCompact-Regular") {
            return compact.tables.location(named: role.weight.rawValue + (role.isItalic ? "Italic" : "")).map(compact.varied) ?? compact
        }
        if role.isSerif, let serif = catalog.typeface(named: role.isItalic ? ".NewYork-RegularItalic" : ".NewYork-Regular") {
            return serif.tables.location(named: role.weight.rawValue + (role.isItalic ? "Italic" : "")).map(serif.varied) ?? serif
        }
        if case .rounded(let weight, let isCompact) = role, let rounded = catalog.typeface(named: isCompact ? ".SFCompactRounded-Regular" : ".SFNSRounded-Regular") {
            return rounded.tables.location(named: weight.rawValue).map(rounded.varied) ?? rounded
        }
        guard let regular = role.isMonospaced ? catalog.typeface(named: ".SFNSMono-Light") ?? catalog.monospacedTypeface : catalog.systemTypeface else { return nil }
        // QUIRK: a slanted font of another width is drawn upright. Observed on macOS 27.0.1 in its advances and variation; checkSystemWidths pins it.
        if width != .regular, let place = regular.tables.location(named: width.part + role.weight.rawValue) { return regular.varied(place) }
        let face = role.isItalic ? slanted(regular, catalog) : regular
        guard role.isMonospaced || role.weight != .regular else { return face }
        // The weights are places that the font's own file names.
        if let place = face.tables.location(named: role.weight.rawValue + (role.isItalic ? "Italic" : "")) { return face.varied(place) }
        let axis = FontFile.tag("wght")
        if face.tables.axes.contains(where: { $0.tag == axis }) { return face.varied([axis: role.weight.fontClass]) }
        guard role.weight.trait >= FontTraits.boldWeight else { return face }
        return catalog.face(ofFamily: face.family, like: face.traits, setting: FontTraits.bold, in: FontTraits.bold).flatMap { Typeface.open($0.location) } ?? face
    }

    private static func slanted(_ face: Typeface, _ catalog: FontCatalog) -> Typeface {
        // The system's fonts are hidden, so their families aren't searched.
        let name = [".SFNS-Regular": ".SFNS-RegularItalic", ".SFNSMono-Light": ".SFNSMono-LightItalic"][face.tables.postScriptName ?? ""]
        if let name, let slanted = catalog.typeface(named: name) { return slanted }
        return catalog.face(ofFamily: face.family, like: face.traits, setting: FontTraits.italic, in: FontTraits.italic).flatMap { Typeface.open($0.location) } ?? face
    }

    /// A face made to be read at any size, set for this one.
    private static func set(_ face: Typeface, for size: Double) -> Typeface {
        guard let axis = face.tables.axes.first(where: { $0.tag == FontFile.tag("opsz") }) else { return face }
        return face.varied([axis.tag: min(max(size, axis.minimum), axis.maximum)])
    }

    /// The font with its face made to be read at its size, if it has an axis for that and is where the axis starts.
    /// QUIRK: only there, so that the font keeps any other size a program put it at. Observed on macOS 27.0.1 with New York and the system's
    /// fonts, opened from their files; checkOpticalSizes pins it.
    public func settingForSize() -> SizedFont {
        guard systemRole == nil, let axis = typeface.tables.axes.first(where: { $0.tag == FontFile.tag("opsz") }) else { return self }
        guard isSetForSize || typeface.tables.position("opsz") == axis.defaultValue else { return self }
        var font = self
        (font.typeface, font.isSetForSize) = (SizedFont.set(typeface, for: size), true)
        return font
    }

    /// The font drawn for a size a program asks for, whatever its own size is.
    /// QUIRK: a size outside those the font is made for is the nearest of them, and the font that has none is as it was and still
    /// says what it was asked. Observed on macOS 27.0.1 with descriptors of five fonts, 13 values and three sizes;
    /// checkAskedOpticalSizes pins it.
    public func drawn(for optical: OpticalSize) -> SizedFont {
        var font = self
        font.opticalSize = optical
        let tag = FontFile.tag("opsz")
        guard optical != .automatic, let axis = typeface.tables.axes.first(where: { $0.tag == tag }) else { return font }
        let place = optical.points.map { min(max($0, axis.minimum), axis.maximum) } ?? axis.defaultValue
        (font.typeface, font.isSetForSize) = (typeface.varied([tag: place]), false)
        return font
    }

    /// The size its letters are spaced for; nil where they are only as far apart as its glyphs say.
    /// QUIRK: a font asked to be drawn for no size has no spacing of its own, and one asked for a size that isn't above 0 has that of
    /// 12 points. Observed on macOS 27.0.1 in the advances of the system's font and New York; checkAskedOpticalSizes pins it.
    var spacedSize: Double? {
        switch opticalSize {
        case .some(.none): nil
        case .points(let points): points > 0 ? points : SizedFont.defaultSize
        default: size
        }
    }

    /// Where the font was put on its axes, without what goes with its size.
    public var chosenLocation: Typeface.Location {
        var location = typeface.location
        if isSetForSize { location.variations[FontFile.tag("opsz")] = nil }
        return location
    }

    /// The font of user interfaces in another width, from -1 to 1; nil for any other font.
    public func widening(_ trait: Double, in catalog: FontCatalog = .shared) -> SizedFont? {
        guard let role = systemRole, role.isAdjustable else { return nil }
        return SizedFont(system: role, size: size, width: trait, in: catalog).map(taking)
    }

    /// The font of user interfaces in another weight, from -1 to 1; nil for any other font.
    /// QUIRK: a weight between two that have names is as far between them on the axis, and those past the last are the last. Observed on
    /// macOS 27.0.1 with CTFontCreateCopyWithAttributes; checkSystemWeights pins it.
    public func weighing(_ trait: Double, in catalog: FontCatalog = .shared) -> SizedFont? {
        guard let role = systemRole, role.isAdjustable else { return nil }
        let trait = min(max(trait, SystemWeight.ultralight.trait), SystemWeight.black.trait), all = SystemWeight.allCases
        if let weight = SystemWeight(trait: trait) { return SizedFont(system: SystemRole(weight, isItalic: role.isItalic), size: size, width: systemWidth, in: catalog).map(taking) }
        guard let above = all.firstIndex(where: { $0.trait > trait }), let face = SizedFont.systemFace(SystemRole(.regular, isItalic: role.isItalic), namedWidth, catalog) else { return nil }
        let isWide = namedWidth != .regular, end = role.isItalic && !isWide ? "Italic" : "", low = all[above - 1], high = all[above], factor = (trait - low.trait) / (high.trait - low.trait)
        guard let from = face.tables.location(named: namedWidth.part + low.rawValue + end), let to = face.tables.location(named: namedWidth.part + high.rawValue + end) else {
            return SizedFont(system: SystemRole(factor < 0.5 ? low : high, isItalic: role.isItalic), size: size, width: systemWidth, in: catalog).map(taking)
        }
        var font = taking(SizedFont(face.varied(from.merging(to) { $0 + ($1 - $0) * factor }), size: size))
        font.isSetForSize = true
        return font.settingForSize()
    }

    /// The font at another size: one of the system's is drawn differently at each.
    public func resized(to size: Double, in catalog: FontCatalog = .shared) -> SizedFont {
        if let opticalSize, opticalSize != .automatic { return with(size: size) }
        if isSetForSize { return with(size: size).settingForSize() }
        guard systemRole != nil else { return with(size: size) }
        var font = with(size: size)
        font.typeface = SizedFont.set(typeface, for: size)
        return font
    }

    private func with(size: Double) -> SizedFont {
        var font = self
        font.size = size
        return font
    }

    /// The font with another matrix.
    public func with(matrix: FontMatrix) -> SizedFont {
        var font = self
        font.matrix = matrix
        return font
    }

    /// Another font with what goes with this one.
    private func taking(_ other: SizedFont) -> SizedFont {
        var font = self
        (font.typeface, font.systemRole, font.systemWidth) = (other.typeface, other.systemRole, other.systemWidth)
        return font
    }

    // MARK: Places without names

    /// Whether it is the font of user interfaces at a place on its axes that has no name.
    /// QUIRK: such a one has names of its own that tell nothing of its place, and is made again by its name alone. Observed on macOS 27.0.1 with
    /// CTFontCreateCopyWithAttributes; checkSystemWeights pins it.
    public var isAtUnnamedPlace: Bool { systemRole == nil && systemFaceName == nil && typeface.tables.postScriptName?.hasPrefix(".SFNS-") == true }

    /// The traits of such a place, whose weight is as far between two that have names as the place is.
    var placeTraits: FontTraits? {
        guard isAtUnnamedPlace, let place = typeface.location.variations[FontFile.tag("wght")] else { return nil }
        let axis = FontFile.tag("wdth"), across = typeface.location.variations[axis]
        let width = SystemWidth.allCases.first { across != nil && typeface.tables.location(named: $0.part + "Regular")?[axis] == across } ?? .regular
        let isItalic = typeface.traits.symbolic & FontTraits.italic != 0
        let known = SystemWeight.allCases.compactMap { weight in
            typeface.tables.location(named: width.part + weight.rawValue + (isItalic ? "Italic" : ""))?[FontFile.tag("wght")].map { (place: $0, trait: weight.trait) }
        }
        guard let above = known.firstIndex(where: { $0.place >= place }), above > 0 else { return nil }
        let (low, high) = (known[above - 1], known[above])
        var traits = typeface.traits
        traits.weight = low.trait + (high.trait - low.trait) * (place - low.place) / (high.place - low.place)
        traits.symbolic = traits.symbolic & ~FontTraits.bold | (traits.weight >= FontTraits.boldWeight ? FontTraits.bold : 0)
        return traits
    }

    // MARK: Tracking

    /// How much further every letter moves the pen at this size than its glyph says, in points.
    var tracking: Double {
        // An emoji is laid out as large as the text, and is wider.
        if let emoji { return ((emoji.side + emoji.room) * matrix.a).rounded() - size * matrix.a }
        guard typeface.facts.isTracked, let spacedSize else { return 0 }
        return typeface.tables.tracking(at: spacedSize) * scale * matrix.a
    }
}
