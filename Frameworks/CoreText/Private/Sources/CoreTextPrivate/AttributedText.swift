import SwiftText

/// How far something goes above and below its baseline, and the room asked for after it.
public struct TextMetrics: Hashable, Sendable {
    /// The three, in points and all positive where they are most often.
    public var ascent: Double, descent: Double, leading: Double

    /// Metrics of those values.
    public init(ascent: Double = 0, descent: Double = 0, leading: Double = 0) { (self.ascent, self.descent, self.leading) = (ascent, descent, leading) }

    mutating func cover(_ other: TextMetrics) {
        (ascent, descent, leading) = (max(ascent, other.ascent), max(descent, other.descent), max(leading, other.leading))
    }
}

extension SizedFont {
    var metrics: TextMetrics { TextMetrics(ascent: ascent, descent: descent, leading: leading) }

    /// How much higher than its ascent a font's lines are.
    // QUIRK: lines of the Mac's oldest fonts are a fifth taller than the fonts say. Observed on macOS 27.0.1 in the bounds of
    // lines of 14 fonts at three sizes, and in how far apart a frame puts them; TextLineTests.boundsOfOldFonts pins it.
    var addedAscent: Double {
        guard systemRole == nil, typeface.location.isOfSystem, ["Helvetica", "Times", "Courier", "Palatino", "Symbol"].contains(typeface.family) else { return 0 }
        return (ascent + descent) * 0.2
    }
}

/// A text with what each part of it is drawn like, shaped: what lines are cut from.
public final class AttributedText: Sendable {
    /// What a part of a text is drawn like.
    public struct Attributes: Hashable, Sendable {
        /// Its font.
        public var font: SizedFont
        /// Points added after each character, in place of the font's kerning if 0.
        public var kerning: Double?
        /// The same, but beside the font's kerning, and in place of `kerning`.
        public var tracking: Double?
        /// Which ligatures are used: none 0, the usual ones 1, all 2.
        public var ligatures: Int?
        /// The language it is in.
        public var language: String?
        /// The way its characters run, whatever they are: left to right 0, right to left 1; nil for each one's own.
        public var forcedDirection: Int?
        /// The glyph drawn in place of all of it.
        public var glyph: UInt16?
        /// The room each of its characters takes, in place of its font's.
        public var box: (width: Double, metrics: TextMetrics)? {
            get { boxWidth.map { ($0, boxMetrics) } }
            set { (boxWidth, boxMetrics) = (newValue?.width, newValue?.metrics ?? TextMetrics()) }
        }
        private var boxWidth: Double?
        private var boxMetrics = TextMetrics()
        /// How far above the line's baseline its own is.
        public var baselineOffset = 0.0
        /// The style of its paragraph.
        public var paragraph = Paragraph()

        /// Attributes of a font alone.
        public init(font: SizedFont) { self.font = font }

        var metrics: TextMetrics { boxWidth == nil ? font.metrics : boxMetrics }
    }

    /// Each part's attributes; a run's `piece` is an index of these.
    public let pieces: [Attributes]
    /// Where each part starts.
    private let starts: [Int]
    /// The text's length in UTF-16 units.
    public let count: Int

    let typesetter: Typesetter

    /// Shapes a text.
    ///
    /// - Parameters:
    ///   - units: Its UTF-16 units.
    ///   - pieces: Its parts, from its start on, each by where it ends.
    ///   - level: If not nil, everything runs left to right (0) or right to left (1).
    public init(_ units: [UInt16], pieces: [(end: Int, attributes: Attributes)], level: UInt8? = nil) {
        var kept: [Attributes] = [], starts: [Int] = [], runs: [StyleRun] = [], cascades: [FontFace: [Typeface]] = [:], start = 0
        for (end, attributes) in pieces where end > start {
            var style = Self.style(attributes)
            style.tag = kept.count
            Faces.keep(attributes.font.typeface)
            if !attributes.font.cascade.isEmpty { cascades[style.font.face] = attributes.font.cascade }
            if let glyph = attributes.glyph {
                // One glyph, where its string starts; the rest takes no room.
                style.box = Box(width: attributes.font.advance(glyph), ascent: attributes.metrics.ascent, descent: attributes.metrics.descent)
                let first = start + (UTF16.isLeadSurrogate(units[start]) && start + 1 < end ? 2 : 1)
                runs.append(StyleRun(range: start ..< first, style: style))
                style.box?.width = 0
                if first < end { runs.append(StyleRun(range: first ..< end, style: style)) }
            } else {
                runs += Self.tracked(StyleRun(range: start ..< end, style: style), by: attributes.font.layoutTracking, units)
            }
            kept.append(attributes)
            starts.append(start)
            start = end
        }
        (self.pieces, self.starts, count) = (kept, starts, units.count)
        let forced = Set(kept.map(\.forcedDirection)), level = level ?? (forced.count == 1 ? forced.first?.flatMap { UInt8($0 & 1) } : nil)
        typesetter = Typesetter(StyledText(utf16: units, runs: runs), direction: kept.first?.paragraph.writingDirection ?? .natural, level: level,
                                shaper: cascades.isEmpty ? Self.shaper : TextShaper(fallback: Fallback(cascades: cascades)), words: Words.starts)
    }

    /// Shapes with what was shaped before kept, for all texts.
    private static let shaper = TextShaper(fallback: Fallback())

    private static func style(_ attributes: Attributes) -> TextStyle {
        let font = attributes.font
        var style = TextStyle(font: Font(face: font.typeface.face, size: font.layoutSize), language: attributes.language, features: FontFeatures.shaping(font.features))
        style.tabs = attributes.paragraph.tabStops
        style.kerning = attributes.kerning
        // No tracking leaves the font's own kerning as it is.
        if let tracking = attributes.tracking {
            style.kerning = tracking == 0 ? nil : tracking
            // QUIRK: kerning of 0 is still none of the font's own. Observed on macOS 27.0.1 in the widths of lines; checkTracking pins it.
            if attributes.kerning == 0 { style.features.append(FontFeature("kern", 0)) }
        }
        switch attributes.ligatures {
        case 0: style.features += [FontFeature("liga", 0), FontFeature("clig", 0)]
        case 2: style.features += [FontFeature("dlig"), FontFeature("hlig")]
        default: break
        }
        if let (width, metrics) = attributes.box { style.box = Box(width: width, ascent: metrics.ascent, descent: metrics.descent) }
        else if let width = font.fixedAdvance { style.box = Box(width: width, ascent: font.ascent, descent: font.descent) }
        return style
    }

    /// A run with the tracking of its font added after each character the font itself draws, which is all of it if there is none.
    private static func tracked(_ run: StyleRun, by tracking: Double, _ units: [UInt16]) -> [StyleRun] {
        guard tracking != 0, run.style.box == nil else { return [run] }
        var tracked = run.style
        // Kerning of 0 stands for none of the font's own.
        if tracked.kerning == 0 { tracked.features.append(FontFeature("kern", 0)) }
        let sum = (tracked.kerning ?? 0) + tracking
        tracked.kerning = sum == 0 ? nil : sum
        var runs: [StyleRun] = [], start = run.range.lowerBound, end = start, isTracked = false
        for character in String(decoding: units[run.range], as: UTF16.self).flatMap(withoutJoiners) {
            let isOwn = character.unicodeScalars.contains(where: shows) && run.style.font.face.covers(character)
            if isOwn != isTracked, end > start {
                runs.append(StyleRun(range: start ..< end, style: isTracked ? tracked : run.style))
                start = end
            }
            isTracked = isOwn
            end += character.utf16.count
        }
        if end > start { runs.append(StyleRun(range: start ..< end, style: isTracked ? tracked : run.style)) }
        return runs
    }

    /// A character, and what joins it to the next on its own, since that has no room to add to.
    private static func withoutJoiners(_ character: Character) -> [Character] {
        let scalars = character.unicodeScalars
        guard scalars.count > 1, let last = scalars.last, !shows(last), let shown = scalars.lastIndex(where: shows) else { return [character] }
        return [Character(String(scalars[...shown])), Character(String(scalars[scalars.index(after: shown)...]))]
    }

    /// Whether a character takes room, as a line's end or a joiner doesn't.
    private static func shows(_ scalar: Unicode.Scalar) -> Bool {
        if scalar.value >= 0x20, scalar.value < 0x7F { return true }
        return !scalar.properties.isDefaultIgnorableCodePoint && ![.control, .lineSeparator, .paragraphSeparator].contains(scalar.properties.generalCategory)
    }

    /// The attributes of the character at a place; the last ones' at the end, and nil for an empty text.
    func attributes(at index: Int) -> Attributes? {
        starts.lastIndex { $0 <= index }.map { pieces[$0] }
    }

    /// The characters from a place on: as many as `length` says, or to the end for 0.
    public func characters(_ location: Int, _ length: Int) -> Range<Int> {
        let first = min(max(location, 0), count)
        return first ..< (length > 0 ? first + min(length, count - first) : count)
    }

    /// How many characters from a place on make a line of a width, which is broken between words, or anywhere.
    ///
    /// - Parameter offset: How far from where tab stops are measured the line starts.
    public func lineBreak(from start: Int, width: Double, offset: Double = 0, anywhere: Bool = false) -> Int {
        let start = max(start, 0)
        guard start < count else { return 0 }
        return (anywhere ? typesetter.clusterBreak(from: start, width: width, offset: offset) : typesetter.lineBreak(from: start, width: width, offset: offset)) - start
    }

    /// A line of some of the text.
    public func line(_ range: Range<Int>? = nil, offset: Double = 0) -> TextLine {
        let range = range ?? 0 ..< count
        return TextLine(text: self, range: range, offset: offset, line: typesetter.line(range, offset: offset))
    }
}

extension SizedFont {
    /// The size it is shaped in: with how much wider its matrix makes it.
    var layoutSize: Double { matrix.a > 0 ? size * matrix.a : size }
    /// The tracking of letters laid out at that size.
    var layoutTracking: Double { matrix.a > 0 ? tracking : with(matrix: .identity).tracking }
}

/// The typefaces of the faces that texts were shaped in.
enum Faces {
    private static let known = Guarded<[FontFace: Typeface]>([:])

    static func keep(_ typeface: Typeface) { known { $0[typeface.face] = typeface } }
    static func typeface(of face: FontFace) -> Typeface? { known { $0[face] } }
}

/// Finds the fonts for characters that a text's own hasn't.
private struct Fallback: FontFallback {
    /// What fonts' own lists say to try first.
    var cascades: [FontFace: [Typeface]] = [:]

    func face(for character: Character, insteadOf face: FontFace, language: String?) -> FontFace? {
        guard let typeface = Faces.typeface(of: face) else { return nil }
        let found = cascades[face]?.first { $0.face.covers(character) } ?? FontCatalog.shared.fallback(for: character, insteadOf: typeface, language: language)
        found.map(Faces.keep)
        return found?.face
    }
}
