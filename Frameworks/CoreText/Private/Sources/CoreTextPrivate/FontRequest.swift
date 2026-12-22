/// What is asked of a font: any of its names, and its traits.
public struct FontRequest: Hashable, Sendable {
    /// Its PostScript name, or another it goes by.
    public var name: String?
    /// The name people are shown.
    public var displayName: String?
    /// Its family's name, and its style's.
    public var family: String?, style: String?
    /// Bits of `FontTraits.symbolic` it must have.
    public var symbolicTraits: UInt32?
    /// Its weight, width and slant.
    public var weight: Double?, width: Double?, slant: Double?

    /// A request for a font of a family and style, or of a name.
    public init(name: String? = nil, family: String? = nil, style: String? = nil) { (self.name, self.family, self.style) = (name, family, style) }

    /// Whether it asks for nothing.
    public var isEmpty: Bool { self == FontRequest() }

    /// The traits to be most like.
    var traits: FontTraits {
        let bits = symbolicTraits ?? 0
        var traits = FontTraits(symbolic: bits)
        traits.weight = weight ?? (bits & FontTraits.bold != 0 ? 0.4 : 0)
        traits.width = width ?? (bits & FontTraits.condensed != 0 ? -FontTraits.expandedWidth : bits & FontTraits.expanded != 0 ? FontTraits.expandedWidth : 0)
        traits.slant = slant ?? (bits & FontTraits.italic != 0 ? FontTraits.italicSlant : 0)
        return traits
    }

    /// Whether a font is what it asks for.
    func matches(_ font: FontCatalog.Entry, ignoringTraits: Bool = false) -> Bool {
        func isSame(_ wanted: String?, _ names: String...) -> Bool { wanted.map { wanted in names.contains { $0.caseInsensitively(equals: wanted) } } ?? true }
        // QUIRK: a family's name finds all of its fonts where a font's name is asked for. Observed on macOS 27.0.1
        // with "Arial"; FontCatalogTests.familyNameAsFontName pins it.
        guard isSame(name, font.name, font.fullName, font.family), isSame(displayName, font.fullName), isSame(family, font.family), isSame(style, font.style) else { return false }
        if ignoringTraits { return true }
        if let bits = symbolicTraits, font.traits.symbolic & bits & FontTraits.faceBits != bits & FontTraits.faceBits { return false }
        if let weight, abs(font.traits.weight - weight) > 0.1 { return false }
        if let width, abs(font.traits.width - width) > 0.1 { return false }
        if let slant, (font.traits.slant > 0) != (slant > 0) { return false }
        return true
    }
}

extension String {
    func caseInsensitively(equals other: String) -> Bool { self == other || lowercased() == other.lowercased() }
}

extension FontTraits {
    /// The bits that tell faces of a family apart.
    static let faceBits = italic | bold | expanded | condensed | monoSpace
}
