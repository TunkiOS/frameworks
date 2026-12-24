@testable import CoreTextPrivate
import Testing

/// These need a font, and are of nothing where there is none.
@Suite struct RubyTests {
    private func line(_ text: String, size: Double) -> TextLine? {
        guard let face = FontCatalog.shared.defaultTypeface else { return nil }
        let units = Array(text.utf16), text = AttributedText(units, pieces: [(units.count, AttributedText.Attributes(font: SizedFont(face, size: size)))])
        return text.line(0 ..< units.count, offset: 0)
    }

    /// The room for ruby 40 wider than two characters of 20 points that have others on both sides, which it goes 5 over.
    private func room(alignment: UInt8, overhang: UInt8 = 0, hasPrevious: Bool = true, hasNext: Bool = true) throws -> RubyRoom? {
        guard let line = line("abcdef", size: 10) else { return nil }
        return RubyRoom(Ruby(alignment: alignment, overhang: overhang, texts: [.before: line]), width: line.width - 40, characters: 2, size: 20, isVertical: false, hasPrevious: hasPrevious, hasNext: hasNext)
    }
    private func isNear(_ room: RubyRoom, _ leading: Double, _ gap: Double, _ trailing: Double, _ overhang: Double) -> Bool {
        zip([room.leading, room.gap, room.trailing, room.overhang], [leading, gap, trailing, overhang]).allSatisfy { abs($0 - $1) < 1e-9 }
    }

    @Test(arguments: [(0, 7.5, 15, 7.5, 5), (1, 0, 0, 35, 0), (2, 15, 0, 15, 5), (3, 35, 0, 0, 5), (4, 0, 30, 0, 5), (5, 7.5, 15, 7.5, 5)] as [(UInt8, Double, Double, Double, Double)])
    func roomByAlignment(alignment: UInt8, leading: Double, gap: Double, trailing: Double, overhang: Double) throws {
        guard let room = try room(alignment: alignment) else { return }
        #expect(isNear(room, leading, gap, trailing, overhang), "\(room)")
    }

    @Test func roomWithoutNeighbors() throws {
        guard let none = try room(alignment: 2, overhang: 3), let first = try room(alignment: 2, hasPrevious: false), let last = try room(alignment: 0, hasNext: false) else { return }
        #expect(isNear(none, 20, 0, 20, 0) && isNear(first, 20, 0, 15, 0) && isNear(last, 17.5, 17.5, 0, 5))
        #expect(abs(last.width(characters: 2) + last.overhang - 40) < 1e-9)
    }

    @Test func narrowRubyNeedsNoRoom() throws {
        guard let line = line("ab", size: 10) else { return }
        let ruby = Ruby(alignment: 2, overhang: 0, texts: [.before: line])
        #expect(RubyRoom(ruby, width: line.width + 1, characters: 2, size: 20, isVertical: false, hasPrevious: true, hasNext: true) == RubyRoom())
        // A column is beside text that runs across, and above text that runs down.
        let column = Ruby(alignment: 2, overhang: 0, texts: [.column: line]), across = RubyRoom(column, width: 100, characters: 2, size: 20, isVertical: false, hasPrevious: true, hasNext: true)
        #expect(across.column == line.metrics.ascent + line.metrics.descent && across.last == across.column)
        #expect(RubyRoom(column, width: 100, characters: 2, size: 20, isVertical: true, hasPrevious: true, hasNext: true) == RubyRoom())
    }

    @Test func charactersOfUnits() {
        let starts = CharacterStarts(Array("a😀e\u{301}b".utf16))
        #expect((0 ..< 7).map { starts[$0] } == [0, 1, 1, 3, 3, 5, 6])
    }

    @Test(arguments: [("zh", "zh-Hans"), ("zh_TW", "zh-Hant"), ("zh-Hant-HK", "zh-HK"), ("zh-Hans-HK", "zh-Hans"), ("zh-MO", "zh-MO"), ("JA-jp", "ja"), ("ko", "ko")])
    func languagesOfFallbacks(tag: String, language: String) { #expect(FontCatalog.fallbackLanguage(tag) == language) }

    @Test(arguments: [(-1, "UltraCompressed"), (-0.4, "ExtraCompressed"), (-0.32, "Compressed"), (-0.2, "Condensed"), (-0.05, ""), (0, ""), (0.12, "SemiExpanded"), (0.2, "Expanded"), (9, "ExtraExpanded")])
    func widthsOfTraits(trait: Double, part: String) { #expect(SystemWidth(trait: trait).part == part) }
}
