import SwiftText
import SwiftTextFont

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
        /// Whether its characters are set as those of vertical text.
        public var isVertical = false
        /// Small text beside all of it.
        public var ruby: Ruby?
        /// The style of its paragraph.
        public var paragraph = Paragraph()

        /// Attributes of a font alone.
        public init(font: SizedFont) { self.font = font }

        var metrics: TextMetrics { boxWidth == nil ? isVertical ? font.verticalMetrics : font.metrics : boxMetrics }
    }

    /// Each part's attributes; a run's `piece` is an index of these.
    public let pieces: [Attributes]
    /// Where each part starts.
    private let starts: [Int]
    /// The text's length in UTF-16 units.
    public let count: Int

    let typesetter: Typesetter
    /// The way everything runs, if not each paragraph its own.
    private let level: UInt8?
    /// The room that the ruby of some of the parts has, and how wide and long those are without it.
    let rubies: [Int: (room: RubyRoom, width: Double, characters: Int)]

    /// Shapes a text.
    ///
    /// - Parameters:
    ///   - units: Its UTF-16 units.
    ///   - pieces: Its parts, from its start on, each by where it ends.
    ///   - level: If not nil, everything runs left to right (0) or right to left (1).
    public convenience init(_ units: [UInt16], pieces: [(end: Int, attributes: Attributes)], level: UInt8? = nil) { self.init(units, pieces: pieces, level: level, line: 0 ..< units.count) }

    /// Shapes a text for one of its lines: ruby at its ends has other room there.
    private init(_ units: [UInt16], pieces: [(end: Int, attributes: Attributes)], level: UInt8?, line: Range<Int>) {
        self.level = level
        var rubies: [Int: (room: RubyRoom, width: Double, characters: Int)] = [:]
        let ruled = pieces.map(\.attributes).map(Self.hasRuby)
        var kept: [Attributes] = [], starts: [Int] = [], runs: [StyleRun] = [], cascades: [FontFace: [Typeface]] = [:], start = 0
        for (place, (end, attributes)) in pieces.enumerated() where end > start {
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
                var own = Self.tracked(StyleRun(range: start ..< end, style: style), attributes, Fallback(cascades: cascades), units)
                if let ruby = attributes.ruby, ruled[place] {
                    let characters = Array(String(decoding: units[start ..< end], as: UTF16.self)), first = start
                    let alone = StyledText(utf16: Array(units[start ..< end]), runs: own.map { StyleRun(range: $0.range.lowerBound - first ..< $0.range.upperBound - first, style: $0.style) })
                    let width = Typesetter(alone, shaper: cascades.isEmpty ? Self.shaper : TextShaper(fallback: Fallback(cascades: cascades))).line(0 ..< end - start).width
                    let room = RubyRoom(ruby, width: width, characters: characters.count, size: attributes.font.size, isVertical: attributes.isVertical,
                                        hasPrevious: start > line.lowerBound && !(place > 0 && ruled[place - 1]), hasNext: end < line.upperBound && !(place + 1 < ruled.count && ruled[place + 1]))
                    // A part of it alone has none.
                    let isWhole = line.lowerBound <= start && end <= line.upperBound
                    rubies[kept.count] = (isWhole ? room : RubyRoom(), width, characters.count)
                    if isWhole { own = Self.adding(room, to: own, last: end - (characters.last?.utf16.count ?? 0)) }
                }
                runs += own
            }
            kept.append(attributes)
            starts.append(start)
            start = end
        }
        (self.pieces, self.starts, count, self.rubies) = (kept, starts, units.count, rubies)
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

    /// A run with the tracking of the font that each character is drawn in added after it, which is all of it if there is none.
    private static func tracked(_ run: StyleRun, _ attributes: Attributes, _ fallback: Fallback, _ units: [UInt16]) -> [StyleRun] {
        if attributes.isVertical, run.style.box == nil { return vertical(run, attributes.font, fallback, units) }
        let font = attributes.font, own = font.layoutTracking
        // What stands in for letters all as wide is tracked, though they aren't.
        let isOfSystem = font.typeface.tables.postScriptName?.hasPrefix(".SFNS") == true
        guard run.style.box == nil, own != 0 || isOfSystem || units[run.range].contains(where: mayBeEmoji) else { return [run] }
        func tracking(_ character: Character) -> Double {
            guard character.unicodeScalars.contains(where: shows) else { return 0 }
            if run.style.font.face.covers(character) { return own }
            guard isOfSystem || character.utf16.contains(where: mayBeEmoji), let other = fallback.typeface(for: character, insteadOf: font.typeface, language: attributes.language) else { return 0 }
            return SizedFont(other, size: font.size, matrix: font.matrix).layoutTracking
        }
        var runs: [StyleRun] = [], start = run.range.lowerBound, end = start, last = 0.0
        for character in String(decoding: units[run.range], as: UTF16.self).flatMap(withoutJoiners) {
            let next = tracking(character)
            if next != last, end > start {
                runs.append(StyleRun(range: start ..< end, style: adding(last, to: run.style)))
                start = end
            }
            last = next
            end += character.utf16.count
        }
        if end > start { runs.append(StyleRun(range: start ..< end, style: adding(last, to: run.style))) }
        return runs
    }

    /// A style with room after each character besides its kerning.
    private static func adding(_ room: Double, to style: TextStyle) -> TextStyle {
        var style = style
        guard room != 0 else { return style }
        // Kerning of 0 stands for none of the font's own.
        if style.kerning == 0 { style.features.append(FontFeature("kern", 0)) }
        let sum = (style.kerning ?? 0) + room
        style.kerning = sum == 0 ? nil : sum
        return style
    }

    /// Runs with the room for ruby: between their characters, and after the last also what is before the first.
    private static func adding(_ room: RubyRoom, to runs: [StyleRun], last: Int) -> [StyleRun] {
        runs.flatMap { run -> [StyleRun] in
            let split = min(max(last, run.range.lowerBound), run.range.upperBound)
            return [StyleRun(range: run.range.lowerBound ..< split, style: adding(room.gap, to: run.style)), StyleRun(range: split ..< run.range.upperBound, style: adding(room.last, to: run.style))].filter { !$0.range.isEmpty }
        }
    }

    /// Whether a part has ruby; what only takes room has none.
    private static func hasRuby(_ attributes: Attributes) -> Bool { attributes.ruby.map { !$0.texts.isEmpty } == true && attributes.box == nil && attributes.glyph == nil }

    /// A run of vertical text, in which each character has the room that its glyphs take downwards.
    private static func vertical(_ run: StyleRun, _ font: SizedFont, _ fallback: Fallback, _ units: [UInt16]) -> [StyleRun] {
        let parts = VerticalText.parts(of: run, units, font)
        let rooms = VerticalText.rooms(parts, of: units, font, fallback.cascades.isEmpty ? shaper : TextShaper(fallback: fallback))
        return parts.flatMap { part in
            var runs: [StyleRun] = [], start = part.range.lowerBound, last: Double?
            for index in part.range {
                // A ligature is of its first character.
                guard let room = rooms[index], room != last else { continue }
                if let last, index > start {
                    runs.append(StyleRun(range: start ..< index, style: adding(last, to: part.style)))
                    start = index
                }
                last = room
            }
            return runs + [StyleRun(range: start ..< part.range.upperBound, style: adding(last ?? 0, to: part.style))]
        }
    }

    /// Whether a unit may be of a character that is drawn as a picture.
    private static func mayBeEmoji(_ unit: UInt16) -> Bool { unit >= 0x2000 }

    /// A character, and what joins it to the next on its own, since that has no room to add to.
    private static func withoutJoiners(_ character: Character) -> [Character] {
        let scalars = character.unicodeScalars
        // One that chooses between a picture and an outline is part of what it is after.
        guard scalars.count > 1, let last = scalars.last, !shows(last), !last.properties.isVariationSelector, let shown = scalars.lastIndex(where: shows) else { return [character] }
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
        func end(_ width: Double) -> Int { anywhere ? typesetter.clusterBreak(from: start, width: width, offset: offset) : typesetter.lineBreak(from: start, width: width, offset: offset) }
        guard !rubies.isEmpty else { return end(width) - start }
        // The rest of a text with ruby has none, and not its room.
        if let piece = starts.lastIndex(where: { $0 < start }), start < self.end(piece), let (room, _, characters) = rubies[piece], room.width(characters: characters) != 0 {
            let rest = text(for: start ..< count)
            if rest !== self { return rest.lineBreak(from: start, width: width, offset: offset, anywhere: anywhere) }
        }
        // Ruby has other room at the line's start, but its end isn't known yet.
        var width = width
        if let piece = starts.firstIndex(of: start), let (room, own, characters) = rubies[piece], let ruby = pieces[piece].ruby {
            let first = RubyRoom(ruby, width: own, characters: characters, size: pieces[piece].font.size, isVertical: pieces[piece].isVertical, hasPrevious: false, hasNext: hasNext(piece))
            width -= first.width(characters: characters) - room.width(characters: characters)
        }
        // QUIRK: text with ruby isn't broken unless it is wider than the line, and then after its first character. Observed on macOS 27.0.1 at 20 widths;
        // checkRubyLayout pins it.
        let end = end(width)
        guard let piece = rubies.keys.first(where: { starts[$0] < end && end < self.end($0) }) else { return end - start }
        return starts[piece] > start ? starts[piece] - start : typesetter.clusterBreak(from: start, width: 0, offset: offset) - start
    }

    /// Where a part ends.
    func end(_ piece: Int) -> Int { piece + 1 < starts.count ? starts[piece + 1] : count }
    /// The characters of a part.
    func range(_ piece: Int) -> Range<Int> { starts[piece] ..< end(piece) }

    private func hasNext(_ piece: Int) -> Bool { end(piece) < count && rubies[piece + 1] == nil }

    /// The text as it is shaped for one of its lines.
    private func text(for line: Range<Int>) -> AttributedText {
        let isSame = rubies.allSatisfy { piece, own in
            let range = range(piece)
            guard range.overlaps(line), let ruby = pieces[piece].ruby else { return true }
            guard line.lowerBound <= range.lowerBound, range.upperBound <= line.upperBound else { return own.room.width(characters: own.characters) == 0 }
            return own.room == RubyRoom(ruby, width: own.width, characters: own.characters, size: pieces[piece].font.size, isVertical: pieces[piece].isVertical,
                                        hasPrevious: range.lowerBound > line.lowerBound && rubies[piece - 1] == nil, hasNext: range.upperBound < line.upperBound && hasNext(piece))
        }
        return isSame ? self : AttributedText(typesetter.text.units, pieces: pieces.indices.map { (end($0), pieces[$0]) }, level: level, line: line)
    }

    /// A line of some of the text.
    public func line(_ range: Range<Int>? = nil, offset: Double = 0) -> TextLine {
        let range = range ?? 0 ..< count
        let text = text(for: range)
        return TextLine(text: text, range: range, offset: offset, line: text.typesetter.line(range, offset: offset))
    }
}

extension SizedFont {
    /// The size it is shaped in: with how much wider its matrix makes it.
    var layoutSize: Double { matrix.a > 0 ? size * matrix.a : size }
    /// The tracking of letters laid out at that size.
    var layoutTracking: Double {
        let own = matrix.a > 0 ? tracking : with(matrix: .identity).tracking
        // The shaper, which isn't told the size, adds what a font has for 12 points, but not to those with Apple's own tables for shaping.
        guard typeface.tables.table("morx") == nil else { return own }
        return own - typeface.tables.tracking(at: 12) * layoutSize / Double(typeface.tables.unitsPerEm)
    }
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
        let found = Faces.typeface(of: face).flatMap { typeface(for: character, insteadOf: $0, language: language) }
        found.map(Faces.keep)
        return found?.face
    }

    func typeface(for character: Character, insteadOf typeface: Typeface, language: String?) -> Typeface? {
        cascades[typeface.face]?.first { $0.face.covers(character) } ?? FontCatalog.shared.fallback(for: character, insteadOf: typeface, language: language)
    }
}
