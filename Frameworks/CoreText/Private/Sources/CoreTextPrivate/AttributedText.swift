import SwiftText

/// A shaped text and what is made of it, by the names the framework has for them.
public typealias AttributedText = SwiftText.AttributedText
public typealias TextLine = SwiftText.TextLine
public typealias TextMetrics = SwiftText.LineMetrics
public typealias Ruby = SwiftText.Ruby
public typealias PlacedRuby = SwiftText.PlacedRuby
public typealias Box = SwiftText.Box

extension SizedFont {
    /// How much higher than its ascent a font's lines are.
    // QUIRK: lines of the Mac's oldest fonts are a fifth taller than the fonts say. Observed on macOS 27.0.1 in the bounds of
    // lines of 14 fonts at three sizes, and in how far apart a frame puts them; TextLineTests.boundsOfOldFonts pins it.
    public var addedAscent: Double {
        guard systemRole == nil, typeface.facts.hasTallLines else { return 0 }
        return (ascent + descent) * 0.2
    }

    /// The font as text is laid out in it.
    var layout: Font {
        var font = drawn
        font.lineMetrics = LineMetrics(ascent: ascent, descent: descent, leading: leading)
        font.addedAscent = addedAscent
        font.tracking = tracking
        // What stands in for letters of the system's font is tracked, though its own aren't where they are all as wide.
        font.tracksFallbacks = typeface.facts.isInterface
        font.fixedAdvance = fixedAdvance
        return font
    }
}

extension AttributedText.Attributes {
    /// Attributes of a font alone.
    public init(font: SizedFont) {
        self.init(font: font.layout)
        features = FontFeatures.shaping(font.features)
    }

    /// Sets which ligatures are used, by Core Text's numbers: none 0, the usual ones 1, all 2.
    // QUIRK: tracked text has no ligatures but those asked for. Observed on macOS 27.0.1 with seven fonts, each number and four amounts of tracking;
    // checkTrackedLigatures pins it.
    public mutating func setLigatures(_ number: Int?) {
        let number = number ?? (tracking ?? 0 == 0 ? 1 : 0)
        ligatures = number == 0 ? Ligatures.none : number == 2 ? .all : nil
    }

    /// Sets what parts beside it are shaped with it, by its superscript and its ligatures.
    // QUIRK: letters of the system's font aren't kerned to those with other ligatures or another superscript, even one of 0, as those of other fonts are.
    // Observed on macOS 27.0.1 with each two of 12 attributes; checkKerningBetweenParts pins it.
    public mutating func setGroup(superscript: Int?, in font: SizedFont) {
        guard font.isSystemFont else { return }
        group = (superscript.map { $0 &+ 1000 } ?? 0) &* 4 &+ (ligatures == Ligatures.none ? 1 : ligatures == .all ? 2 : 0)
    }

    /// Sets the way it runs, by Core Text's numbers: left to right 0 or right to left 1, apart from what is around it, and with 2 more each of its characters
    /// too, whatever it is.
    public mutating func setDirection(_ number: Int) { direction = Direction(isRightToLeft: number & 1 != 0, isOverride: number & 2 != 0) }

    /// Has its tabs go to the stops of a paragraph without a style.
    public mutating func setStandardTabs() { tabs = Paragraph.standardTabs }

    /// Sets the style of its paragraph.
    public mutating func setParagraph(_ style: Paragraph) { (paragraph, tabs, paragraphDirection) = (style.style, style.tabStops, style.writingDirection) }
}

extension AttributedText {
    /// Shapes with what was shaped before kept, for all texts.
    private static let shaper = TextShaper(fallback: Fallback())
    /// Shapes each text anew, for those whose lines are kept by whoever asks for them.
    private static let plainShaper = TextShaper(fallback: Fallback(), cacheLimit: 0)

    /// Shapes a text.
    ///
    /// - Parameters:
    ///   - units: Its UTF-16 units.
    ///   - pieces: Its parts, from its start on.
    ///   - fonts: Fonts of those, whose own lists say what to try for characters they haven't.
    ///   - level: If not nil, everything runs left to right (0) or right to left (1).
    ///   - keepsShapes: Whether what it is shaped to is kept for the next text with the same words in it.
    public convenience init(_ units: [UInt16], pieces: [Piece], fonts: [SizedFont] = [], level: UInt8? = nil, keepsShapes: Bool = true) {
        var cascades: [FontFace: [Typeface]] = [:]
        for font in fonts where !font.cascade.isEmpty { cascades[font.typeface.face] = font.cascade }
        self.init(utf16: units, pieces: pieces, level: level, shaper: cascades.isEmpty ? keepsShapes ? Self.shaper : Self.plainShaper : TextShaper(fallback: Fallback(cascades: cascades)), words: Words.starts)
    }

    /// The characters from a place on: as many as `length` says, or to the end for 0.
    public func characters(_ location: Int, _ length: Int) -> Range<Int> {
        let first = min(max(location, 0), count)
        return first ..< (length > 0 ? first + min(length, count - first) : count)
    }

    /// How many characters from a place on make a line of a width, which is broken between words, or anywhere.
    public func lineLength(from start: Int, width: Double, offset: Double = 0, anywhere: Bool = false) -> Int {
        let start = max(start, 0)
        return start < count ? lineBreak(from: start, width: width, offset: offset, anywhere: anywhere) - start : 0
    }
}

extension TextLine {
    /// The line with what doesn't fit a width left out at its start 0, its end 1 or its middle 2, and a token in place of that.
    public func truncated(width: Double, at place: UInt32, token: TextLine?) -> TextLine? {
        truncated(width: width, at: place == 0 ? .start : place == 2 ? .middle : .end, token: token)
    }
}

/// Finds the fonts for characters that a text's own hasn't.
private struct Fallback: FontFallback {
    /// What fonts' own lists say to try first.
    var cascades: [FontFace: [Typeface]] = [:]

    func face(for character: Character, insteadOf face: FontFace, language: String?) -> FontFace? {
        if let first = cascades[face]?.first(where: { $0.face.covers(character) }) { return first.face }
        return Typeface.of(face).flatMap { FontCatalog.shared.fallback(for: character, insteadOf: $0, language: language) }?.face
    }

    func upright(_ face: FontFace, insteadOf own: FontFace) -> FontFace {
        guard let found = Typeface.of(face), let own = Typeface.of(own) else { return face }
        return FontCatalog.shared.upright(found, insteadOf: own).face
    }

    func adjusted(_ font: Font) -> Font { Typeface.of(font.face).map { SizedFont($0, size: font.size, matrix: font.matrix).layout } ?? font }

    /// The answers are those of the catalog, which change when fonts are added to it or taken from it.
    var changeCount: Int? { FontCatalog.shared.changeCount }
}
