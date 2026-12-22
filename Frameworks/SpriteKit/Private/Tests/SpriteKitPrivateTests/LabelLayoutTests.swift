import SpriteCore
import SpriteGraph
import Testing
@testable import SpriteKitPrivate

// Alignment codes follow the SDK's declaration order; unknown codes fall back to the defaults.
@Test func labelAlignmentCodesMapToTheEngine() {
    var style = LabelStyle()
    #expect(style.horizontalAlignment == .center && style.verticalAlignment == .baseline)
    style.horizontalCode = 1
    style.verticalCode = 1
    #expect(style.horizontalAlignment == .left && style.verticalAlignment == .center)
    style.horizontalCode = 2
    style.verticalCode = 2
    #expect(style.horizontalAlignment == .right && style.verticalAlignment == .top)
    style.verticalCode = 3
    #expect(style.verticalAlignment == .bottom)
    style.horizontalCode = 7
    style.verticalCode = -1
    #expect(style.horizontalAlignment == .center && style.verticalAlignment == .baseline)
}

@Test func labelTintMixesTowardTheColor() {
    var style = LabelStyle()
    style.fontColor = Color(red: 1, green: 1, blue: 1, alpha: 1)
    #expect(style.tint == style.fontColor)
    style.color = Color(red: 0, green: 0, blue: 0, alpha: 1)
    #expect(style.tint == style.fontColor)
    style.colorBlendFactor = 0.5
    #expect(style.tint == Color(red: 0.5, green: 0.5, blue: 0.5, alpha: 1))
    style.colorBlendFactor = 3
    #expect(style.colorBlendFactor == 1)
    #expect(style.tint == Color(red: 0, green: 0, blue: 0, alpha: 1))
    style.colorBlendFactor = -1
    #expect(style.colorBlendFactor == 0)
    style.colorBlendFactor = 1
    style.color = nil
    #expect(style.tint == style.fontColor)
}

// Only labels of more than one line with a width keep paragraphs on one line, and only for
// clipping and the truncating modes.
@Test func paragraphsStayOnOneLineOnlyWithAWidthAndLines() {
    var style = LabelStyle()
    style.preferredMaxLayoutWidth = 100
    #expect(!style.keepsParagraphsOnOneLine(lineBreakCode: 4))
    style.numberOfLines = 0
    #expect(style.keepsParagraphsOnOneLine(lineBreakCode: 4))
    #expect(style.keepsParagraphsOnOneLine(lineBreakCode: 2))
    #expect(!style.keepsParagraphsOnOneLine(lineBreakCode: 0))
    #expect(!style.keepsParagraphsOnOneLine(lineBreakCode: 1))
    style.preferredMaxLayoutWidth = 0
    #expect(!style.keepsParagraphsOnOneLine(lineBreakCode: 4))
}

@MainActor @Test func labelStylesApplyToTheEngineLabel() {
    var style = LabelStyle()
    style.horizontalCode = 2
    style.verticalCode = 2
    style.numberOfLines = 3
    style.preferredMaxLayoutWidth = 80
    style.blendCode = 1
    let label = Label(text: "", font: nil, fontSize: 32)
    style.apply(to: label)
    #expect(label.alignsToGlyphBounds)
    #expect(label.horizontalAlignmentMode == .right && label.verticalAlignmentMode == .top)
    #expect(label.numberOfLines == 3 && label.preferredMaxLayoutWidth == 80)
    #expect(label.blendMode == .add)
}

@Test func blendModeCodesMapToTheEngine() {
    #expect(BlendModeCode.engine(0) == .alpha)
    #expect(BlendModeCode.engine(1) == .add)
    #expect(BlendModeCode.engine(2) == .alpha)
    #expect(BlendModeCode.engine(3) == .multiply)
    #expect(BlendModeCode.engine(4) == .alpha)
    #expect(BlendModeCode.engine(5) == .screen)
    #expect(BlendModeCode.engine(6) == .replace)
    #expect(BlendModeCode.engine(99) == .alpha)
}

@Test func truncationStylesComeFromLineBreakCodes() {
    #expect(TextTruncation.Style(lineBreakCode: 3) == .head)
    #expect(TextTruncation.Style(lineBreakCode: 4) == .tail)
    #expect(TextTruncation.Style(lineBreakCode: 5) == .middle)
    #expect(TextTruncation.Style(lineBreakCode: 2) == nil)
    #expect(TextTruncation.Style.keepsOneLine(lineBreakCode: 2))
    #expect(!TextTruncation.Style.keepsOneLine(lineBreakCode: 0))
}

@Test func truncationCutsKeepCharactersByStyle() {
    let characters = Array("abcdefg")
    #expect(TextTruncation.cut(keeping: 3, of: characters, style: .head) == .init(leading: 0, trailing: 3))
    #expect(TextTruncation.cut(keeping: 3, of: characters, style: .tail) == .init(leading: 3, trailing: 0))
    // The middle style gives the odd character to the right.
    #expect(TextTruncation.cut(keeping: 3, of: characters, style: .middle) == .init(leading: 1, trailing: 2))
    #expect(TextTruncation.cut(keeping: 4, of: characters, style: .middle) == .init(leading: 2, trailing: 2))
    #expect(TextTruncation.cut(keeping: 99, of: characters, style: .head) == .init(leading: 0, trailing: 7))
    #expect(TextTruncation.cut(keeping: -2, of: characters, style: .tail) == .init(leading: 0, trailing: 0))
}

// The tail style drops the spaces it would leave before the ellipsis.
@Test func tailCutsDropDanglingSpaces() {
    let characters = Array("ab  cd")
    #expect(TextTruncation.cut(keeping: 4, of: characters, style: .tail) == .init(leading: 2, trailing: 0))
    #expect(TextTruncation.cut(keeping: 2, of: Array("  x"), style: .tail) == .init(leading: 0, trailing: 0))
}

// Fitting keeps the most characters whose text fits, measuring one unit per kept character
// and one for the ellipsis.
@Test func fittingKeepsTheMostCharactersThatFit() {
    let characters = Array("abcdefghij")
    let width = { (cut: TextTruncation.Cut) in cut.leading + cut.trailing + 1 }
    #expect(TextTruncation.fit(characters, style: .tail, fitsWhole: false) { width($0) <= 5 } == .init(leading: 4, trailing: 0))
    #expect(TextTruncation.fit(characters, style: .middle, fitsWhole: false) { width($0) <= 6 } == .init(leading: 2, trailing: 3))
    #expect(TextTruncation.fit(characters, style: .head, fitsWhole: false) { width($0) <= 2 } == .init(leading: 0, trailing: 1))
    // Nothing fits: only the ellipsis is left.
    #expect(TextTruncation.fit(characters, style: .tail, fitsWhole: false) { _ in false } == .init(leading: 0, trailing: 0))
    // A paragraph that fits, or an empty one, is left alone.
    #expect(TextTruncation.fit(characters, style: .tail, fitsWhole: true) { _ in true } == nil)
    #expect(TextTruncation.fit([], style: .tail, fitsWhole: false) { _ in true } == nil)
}

@Test func paragraphsSplitAtLineFeeds() {
    #expect(TextTruncation.paragraphs(in: "") == [0..<0])
    #expect(TextTruncation.paragraphs(in: "ab\ncd") == [0..<2, 3..<5])
    #expect(TextTruncation.paragraphs(in: "ab\n") == [0..<2, 3..<3])
    #expect(TextTruncation.paragraphs(in: "\n\n") == [0..<0, 1..<1, 2..<2])
    // Offsets count UTF-16 units.
    #expect(TextTruncation.paragraphs(in: "😀\nx") == [0..<2, 3..<4])
    #expect(TextTruncation.utf16Lengths(of: Array("a😀é")) == [1, 2, 1])
}

// Cells are the glyph bounds rounded out with a pixel of room, packed with a pixel between them.
@Test func glyphSheetsLayOutCells() {
    let sheet = GlyphSheet([
        .init(character: "a", advance: 6, bounds: .init(minX: 0.5, minY: -0.5, maxX: 5.2, maxY: 7.1)),
        .init(character: " ", advance: 3, bounds: nil),
        .init(character: "b", advance: 7, bounds: .init(minX: 1, minY: 0, maxX: 6, maxY: 9)),
    ])
    let a = sheet.cells[0], space = sheet.cells[1], b = sheet.cells[2]
    #expect(a.left == -1 && a.top == 9 && a.width == 8 && a.height == 11 && a.x == 0 && a.y == 0)
    #expect(!space.hasInk && space.advance == 3)
    #expect(b.left == 0 && b.top == 10 && b.width == 7 && b.height == 11 && b.x == 9 && b.y == 0)
    #expect(sheet.height == 12)
    #expect(sheet.drawingOrigin(of: b) == Vector2(9, 2))
    let font = sheet.font(texture: Texture(id: TextureID(rawValue: 1), textureSize: Vector2(1024, 12)), ascent: 10, descent: 3, leading: 1, size: 12)
    #expect(font.lineHeight == 14 && font.baseline == 10 && font.descent == 3 && font.size == 12)
    #expect(font.glyphs["b"]?.region == Rect(x: 9, y: 0, width: 7, height: 11))
    #expect(font.glyphs["b"]?.offset == Vector2(0, 0))
    #expect(font.glyphs[" "]?.region == Rect(x: 0, y: 0, width: 0, height: 0))
    #expect(GlyphSheet([]).height == 1)
}

@Test func glyphSheetRowsWrapAtTheSheetWidth() {
    let wide = GlyphSheet.Bounds(minX: 0, minY: 0, maxX: 600, maxY: 10)
    let sheet = GlyphSheet([.init(character: "a", advance: 1, bounds: wide), .init(character: "b", advance: 1, bounds: wide)])
    #expect(sheet.cells[1].x == 0 && sheet.cells[1].y == 13)
    #expect(sheet.height == 26)
}

// A sheet is made again only when a text needs a character it does not have, and grows from it.
@Test func glyphSheetCachesGrowWithTheirText() {
    let cache = GlyphSheetCache()
    var made: [Set<Character>] = []
    func font(_ text: String, size: Double = 12) -> BitmapFont {
        cache.font(named: "Face", size: size, covering: text) { characters in
            made.append(characters)
            return BitmapFont(texture: Texture(id: TextureID(rawValue: UInt32(made.count)), textureSize: Vector2(1, 1)), glyphs: [:], lineHeight: 1, baseline: 1, descent: 0, size: Float(size))
        }
    }
    _ = font("abc\n")
    #expect(made.count == 1 && made[0] == GlyphSheetCache.basicCharacters)
    _ = font("cab")
    #expect(made.count == 1)
    _ = font("é")
    #expect(made.count == 2 && made[1] == GlyphSheetCache.basicCharacters.union(["é"]))
    _ = font("é", size: 13)
    #expect(made.count == 3)
}
