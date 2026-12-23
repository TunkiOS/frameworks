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

/// Which of the system's fonts a font is; those have names of their own.
public enum SystemRole: Hashable, Sendable {
    /// The fonts of user interfaces.
    case regular, emphasized, italic, emphasizedItalic
    /// The font of user interfaces in a weight that was asked for.
    case weight(SystemWeight, isItalic: Bool)
    /// The font whose letters are all as wide.
    case monospaced(SystemWeight, isItalic: Bool)

    /// The role of the font of user interfaces in a weight; the regular one is that of the font itself.
    public init(_ weight: SystemWeight, isItalic: Bool) {
        self = weight != .regular ? .weight(weight, isItalic: isItalic) : isItalic ? .italic : .regular
    }

    /// Its weight.
    public var weight: SystemWeight {
        switch self {
        case .regular, .italic: .regular
        case .emphasized, .emphasizedItalic: .bold
        case .weight(let weight, _), .monospaced(let weight, _): weight
        }
    }

    /// Whether it is slanted.
    public var isItalic: Bool {
        switch self {
        case .regular, .emphasized: false
        case .italic, .emphasizedItalic: true
        case .weight(_, let isItalic), .monospaced(_, let isItalic): isItalic
        }
    }

    /// Whether its letters are all as wide.
    public var isMonospaced: Bool { if case .monospaced = self { true } else { false } }

    // MARK: Names

    /// What the names that fonts are asked for by begin with, and that of the monospaced ones.
    static let prefix = ".AppleSystemUIFont", monospacedPrefix = ".AppleSystemUIFontMonospaced"
    /// The weights the monospaced font has.
    static let monospacedWeights: [SystemWeight] = [.light, .regular, .medium, .semibold, .bold, .heavy]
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

    /// The role of the font that a family of the system's has where nothing else is asked for; nil for any other family.
    /// QUIRK: that of the monospaced one is its lightest. Observed on macOS 27.0.1 with CTFontCreateWithFontDescriptor; checkSystemWeights and
    /// checkMonospacedSystemFonts pin it.
    public init?(family: String) {
        switch family {
        case SystemRole.prefix: self = .regular
        case SystemRole.monospacedPrefix: self = .monospaced(.light, isItalic: false)
        default: return nil
        }
    }

    /// The weight's name with the slant's, joined by something.
    private func face(_ separator: String) -> String { weight.rawValue + (isItalic ? separator + "Italic" : "") }

    /// The PostScript name of its font.
    var fontName: String { (isMonospaced ? SystemRole.monospacedPrefix : ".SFNS") + "-" + face("") }
    /// Its font's family.
    var family: String { isMonospaced ? SystemRole.monospacedPrefix : SystemRole.prefix }
    /// Its font's style.
    var style: String { weight == .ultralight ? isItalic ? "UltraLight Italic" : "UltraLight" : face(" ") }
    /// Its font's family with its style.
    /// QUIRK: a slanted one has the regular one's style too. Observed on macOS 27.0.1 with CTFontCopyFullName; checkSystemWeights pins it.
    var fullName: String { isMonospaced ? fontName : isItalic ? "System Font Regular Italic " + face(" ") : "System Font " + face(" ") }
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
        case .monospaced: fontName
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

    /// The role with some symbolic traits set as they are in others; nil where there is none like that.
    func changing(traits value: UInt32, mask: UInt32) -> SystemRole? {
        guard mask & value & (FontTraits.condensed | FontTraits.expanded | (isMonospaced ? 0 : FontTraits.monoSpace)) == 0 else { return nil }
        let isItalic = mask & FontTraits.italic != 0 ? value & FontTraits.italic != 0 : isItalic
        var weight = weight
        if mask & FontTraits.bold != 0, (weight.trait >= FontTraits.boldWeight) != (value & FontTraits.bold != 0) {
            // QUIRK: only the regular weight is made bold, which the monospaced font is by less; others are left as they are. Observed on
            // macOS 27.0.1 with CTFontCreateCopyWithSymbolicTraits; checkSystemWeights and checkMonospacedSystemFonts pin it.
            if value & FontTraits.bold == 0 { weight = .regular } else if weight == .regular { weight = isMonospaced ? .semibold : .bold }
        }
        if isMonospaced { return .monospaced(weight, isItalic: isItalic) }
        switch self {
        case .weight: return SystemRole(weight, isItalic: isItalic)
        default: return weight == .bold ? isItalic ? .emphasizedItalic : .emphasized : isItalic ? .italic : .regular
        }
    }
}

extension SizedFont {
    /// One of the system's fonts; nil where there is none.
    public init?(system role: SystemRole, size: Double, in catalog: FontCatalog = .shared) {
        guard let face = SizedFont.systemFace(role, catalog) else { return nil }
        self.init(face, size: size)
        typeface = SizedFont.set(face, for: self.size)
        systemRole = role
    }

    private static func systemFace(_ role: SystemRole, _ catalog: FontCatalog) -> Typeface? {
        guard let regular = role.isMonospaced ? catalog.typeface(named: ".SFNSMono-Light") ?? catalog.monospacedTypeface : catalog.systemTypeface else { return nil }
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

    /// The font of user interfaces in another weight, from -1 to 1; nil for any other font.
    /// QUIRK: a weight between two that have names is as far between them on the axis, and those past the last are the last. Observed on
    /// macOS 27.0.1 with CTFontCreateCopyWithAttributes; checkSystemWeights pins it.
    public func weighing(_ trait: Double, in catalog: FontCatalog = .shared) -> SizedFont? {
        guard let role = systemRole, !role.isMonospaced else { return nil }
        let trait = min(max(trait, SystemWeight.ultralight.trait), SystemWeight.black.trait), all = SystemWeight.allCases
        if let weight = SystemWeight(trait: trait) { return SizedFont(system: SystemRole(weight, isItalic: role.isItalic), size: size, in: catalog).map(taking) }
        guard let above = all.firstIndex(where: { $0.trait > trait }), let face = SizedFont.systemFace(SystemRole(.regular, isItalic: role.isItalic), catalog) else { return nil }
        let end = role.isItalic ? "Italic" : "", low = all[above - 1], high = all[above], factor = (trait - low.trait) / (high.trait - low.trait)
        guard let from = face.tables.location(named: low.rawValue + end), let to = face.tables.location(named: high.rawValue + end) else {
            return SizedFont(system: SystemRole(factor < 0.5 ? low : high, isItalic: role.isItalic), size: size, in: catalog).map(taking)
        }
        let font = SizedFont(face.varied(from.merging(to) { $0 + ($1 - $0) * factor }), size: size)
        return taking(font).resized(to: size, in: catalog)
    }

    /// The font at another size: one of the system's is drawn differently at each.
    public func resized(to size: Double, in catalog: FontCatalog = .shared) -> SizedFont {
        guard systemRole != nil || isTracked else { return with(size: size) }
        var font = with(size: size)
        font.typeface = SizedFont.set(typeface, for: size)
        return font
    }

    private func with(size: Double) -> SizedFont {
        var font = self
        font.size = size
        return font
    }

    func with(matrix: FontMatrix) -> SizedFont {
        var font = self
        font.matrix = matrix
        return font
    }

    /// Another font with what goes with this one.
    private func taking(_ other: SizedFont) -> SizedFont {
        var font = self
        (font.typeface, font.systemRole) = (other.typeface, other.systemRole)
        return font
    }

    // MARK: Places without names

    /// Whether it is the font of user interfaces at a place on its axes that has no name.
    /// QUIRK: such a one has names of its own that tell nothing of its place, and is made again by its name alone. Observed on macOS 27.0.1 with
    /// CTFontCreateCopyWithAttributes; checkSystemWeights pins it.
    public var isAtUnnamedPlace: Bool { systemRole == nil && isTracked && systemFaceName == nil }

    /// The traits of such a place, whose weight is as far between two that have names as the place is.
    var placeTraits: FontTraits? {
        guard isAtUnnamedPlace, let place = typeface.location.variations[FontFile.tag("wght")] else { return nil }
        let isItalic = typeface.traits.symbolic & FontTraits.italic != 0
        let known = SystemWeight.allCases.compactMap { weight in
            typeface.tables.location(named: weight.rawValue + (isItalic ? "Italic" : ""))?[FontFile.tag("wght")].map { (place: $0, trait: weight.trait) }
        }
        guard let above = known.firstIndex(where: { $0.place >= place }), above > 0 else { return nil }
        let (low, high) = (known[above - 1], known[above])
        var traits = typeface.traits
        traits.weight = low.trait + (high.trait - low.trait) * (place - low.place) / (high.place - low.place)
        traits.symbolic = traits.symbolic & ~FontTraits.bold | (traits.weight >= FontTraits.boldWeight ? FontTraits.bold : 0)
        return traits
    }

    // MARK: Tracking

    /// Whether its letters are set closer or further apart by its size.
    /// QUIRK: only the font of user interfaces is, though others have the table for it. Observed on macOS 27.0.1, where the advances of Hoefler
    /// Text and Apple Chancery grow with their sizes; checkTracking pins it.
    private var isTracked: Bool { typeface.tables.postScriptName?.hasPrefix(".SFNS-") == true }

    /// How much further every letter moves the pen at this size than its glyph says, in points.
    var tracking: Double { isTracked ? typeface.tables.tracking(at: size) * scale * matrix.a : 0 }
}
