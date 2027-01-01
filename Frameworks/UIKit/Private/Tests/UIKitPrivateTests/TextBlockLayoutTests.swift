import Testing
@testable import UIKitPrivate

// The layout of blocks and tables with lines that are ten points high, one for each ten letters' width of
// text. The numbers are those the system's layout manager gives for such texts, which
// Tests/TextBlockLayoutTests.swift of the framework records with real lines.

/// Lines of a paragraph of a number of letters, ten points wide and ten high.
private struct Lines: TextBlockLineMaker {
    var letters: [Int]
    /// The spacing after each paragraph.
    var spacing = 0.0
    var pageHeight = Double.infinity
    var page = 0
    var room = (left: 0.0, width: 200.0)
    var tops: [Int: Double] = [:]
    var pages: [Int: Int] = [:]

    init(_ letters: [Int], pageHeight: Double = .infinity) { (self.letters, self.pageHeight) = (letters, pageHeight) }

    mutating func layParagraph(_ index: Int, left: Double, width: Double, top: Double) -> (end: Double, lastLine: Double) {
        (tops[index], pages[index]) = (top, page)
        let inLine = max((width / 10).rounded(.down), 1)
        let bottom = top + (Double(letters[index]) / inLine).rounded(.up) * 10
        return (bottom + spacing, bottom)
    }

    mutating func moveParagraphs(_ range: Range<Int>, by distance: Double) { for index in range { tops[index]? += distance } }

    mutating func startPage(insteadOf top: Double) -> Bool {
        guard top > 0, tops.contains(where: { pages[$0.key] == page && $0.value >= pageHeight }) else { return false }
        page += 1
        return true
    }
}

private func layers(_ padding: Double, _ border: Double, _ margin: Double, width: Double? = nil, height: Double? = nil, alignment: TextBlockStyle.Alignment = .top) -> TextBlockStyle {
    TextBlockStyle(width: width.map { TextBlockLength($0) }, height: height.map { TextBlockLength($0) }, padding: .init(all: .init(padding)), border: .init(all: .init(border)), margin: .init(all: .init(margin)), alignment: alignment)
}

private func cell(_ row: Int, _ column: Int, rows: Int = 1, columns: Int = 1, _ style: TextBlockStyle = TextBlockStyle()) -> TextBlockEntry {
    TextBlockEntry(style: style, cell: .init(table: 0, row: row, rowSpan: rows, column: column, columnSpan: columns))
}

@Test func blockHasItsLayersAroundItsLines() {
    var layout = TextBlockLayout(blocks: [0: TextBlockEntry(style: layers(2, 3, 5, width: 50))], tables: [:], paragraphs: [[0]])
    var lines = Lines([8])
    #expect(layout.layOut(0..<1, top: 11, lines: &lines) == 51)
    #expect(lines.tops[0] == 21)
    #expect(layout.frames.count == 1)
    #expect(layout.frames[0].bounds == TextBlockRect(x: 0, y: 11, width: 70, height: 40))
    #expect(layout.frames[0].borderBox == TextBlockRect(x: 5, y: 16, width: 60, height: 30))
    #expect(layout.frames[0].borderStrips.left == TextBlockRect(x: 5, y: 16, width: 3, height: 30))
    #expect(layout.frames[0].borderStrips.bottom == TextBlockRect(x: 5, y: 43, width: 60, height: 3))
}

@Test func spacingAfterAParagraphIsInTheLayersOfItsBlock() {
    for (spacing, end) in [(4.0, 30.0), (15, 35)] {
        var layout = TextBlockLayout(blocks: [0: TextBlockEntry(style: layers(10, 0, 0, width: 50))], tables: [:], paragraphs: [[0]])
        var lines = Lines([1])
        lines.spacing = spacing
        #expect(layout.layOut(0..<1, top: 0, lines: &lines) == end)
        #expect(layout.frames[0].bounds.height == 30)
    }
}

@Test func percentagesAreOfTheRoom() {
    let style = TextBlockStyle(width: TextBlockLength(50, isPercentage: true), padding: .init(all: TextBlockLength(10, isPercentage: true)))
    var layout = TextBlockLayout(blocks: [0: TextBlockEntry(style: style)], tables: [:], paragraphs: [[0]])
    var lines = Lines([1])
    #expect(layout.layOut(0..<1, top: 0, lines: &lines) == 50)
    #expect(layout.frames[0].bounds == TextBlockRect(x: 0, y: 0, width: 140, height: 50))
}

@Test func tallBlockKeepsItsTextWhereItSays() {
    for (alignment, top) in [(TextBlockStyle.Alignment.top, 2.0), (.middle, 22), (.bottom, 42)] {
        var layout = TextBlockLayout(blocks: [0: TextBlockEntry(style: layers(2, 0, 0, width: 50, height: 50, alignment: alignment))], tables: [:], paragraphs: [[0]])
        var lines = Lines([1])
        #expect(layout.layOut(0..<1, top: 0, lines: &lines) == 54)
        #expect(lines.tops[0] == top)
    }
}

@Test func blocksInABlockAreMeasuredFromTheLines() {
    var layout = TextBlockLayout(blocks: [0: TextBlockEntry(style: layers(4, 0, 0, width: 100)), 1: TextBlockEntry(style: layers(0, 2, 0, width: 50))], tables: [:], paragraphs: [[0], [0, 1]])
    var lines = Lines([1, 1])
    #expect(layout.layOut(0..<2, top: 0, lines: &lines) == 30)
    #expect(lines.tops == [0: 4, 1: 16])
    #expect(layout.frames.map(\.depth) == [0, 1])
    #expect(layout.frames[0].bounds == TextBlockRect(x: 0, y: 0, width: 108, height: 30))
    #expect(layout.frames[1].bounds == TextBlockRect(x: 4, y: 14, width: 54, height: 14))
}

@Test func widthsAreSharedInARow() {
    #expect(TextBlockLayout.columnWidths([(nil, 1), (nil, 1)], width: 290) == [145, 145])
    #expect(TextBlockLayout.columnWidths([(54, 1), (nil, 1), (72.5, 1)], width: 290) == [54, 163, 72])
    #expect(TextBlockLayout.columnWidths([(300, 1), (100, 1), (nil, 1)], width: 290) == [216, 72, 1])
    #expect(TextBlockLayout.columnWidths([(nil, 1), (nil, 2)], width: 290) == [96, 193])
}

@Test func rowsAreAsTallAsTheirTallestCell() {
    var layout = TextBlockLayout(blocks: [0: cell(0, 0, layers(0, 0, 0, alignment: .bottom)), 1: cell(0, 1), 2: cell(1, 0), 3: cell(1, 1)], tables: [0: TextTableStyle()], paragraphs: [[0], [1], [2], [3]])
    var lines = Lines([1, 25, 1, 1])
    #expect(layout.layOut(0..<4, top: 0, lines: &lines) == 40)
    #expect(lines.tops == [0: 20, 1: 0, 2: 30, 3: 30])
    #expect(layout.frames[0].owner == .table(0) && layout.frames[0].bounds == TextBlockRect(x: 0, y: 0, width: 200, height: 40))
    #expect(layout.frames[2].bounds == TextBlockRect(x: 100, y: 0, width: 100, height: 30))
}

@Test func cellOfTwoRowsMakesTheLastTaller() {
    var layout = TextBlockLayout(blocks: [0: cell(0, 0, rows: 2), 1: cell(0, 1), 2: cell(1, 1)], tables: [0: TextTableStyle()], paragraphs: [[0], [1], [2]])
    var lines = Lines([40, 1, 1])
    #expect(layout.layOut(0..<3, top: 0, lines: &lines) == 40)
    #expect(lines.tops == [0: 0, 1: 0, 2: 10])
    #expect(layout.frames.last?.bounds == TextBlockRect(x: 100, y: 10, width: 100, height: 30))
}

@Test func cellOfMoreRowsThanItsTableReachesBelowIt() {
    var layout = TextBlockLayout(blocks: [0: cell(0, 0, rows: 3), 1: cell(0, 1)], tables: [0: TextTableStyle()], paragraphs: [[0], [1]])
    var lines = Lines([40, 1])
    #expect(layout.layOut(0..<2, top: 0, lines: &lines) == 10)
    #expect(lines.tops == [0: 0, 1: 0])
}

@Test func lowerLayersOfATableDoNotMoveTheTextAfterIt() {
    var layout = TextBlockLayout(blocks: [0: cell(0, 0)], tables: [0: TextTableStyle(block: layers(1, 2, 4))], paragraphs: [[0]])
    var lines = Lines([1])
    #expect(layout.layOut(0..<1, top: 0, lines: &lines) == 17)
    #expect(layout.frames[0].bounds == TextBlockRect(x: 0, y: 0, width: 200, height: 24))
}

@Test func sharedBordersAreHalfInEachCell() {
    let style = layers(0, 2, 9)
    var layout = TextBlockLayout(blocks: [0: cell(0, 0, style), 1: cell(0, 1, style)], tables: [0: TextTableStyle(collapsesBorders: true)], paragraphs: [[0], [1]])
    var lines = Lines([1, 1])
    #expect(layout.layOut(0..<2, top: 0, lines: &lines) == 12.5)
    #expect(lines.tops == [0: 1.5, 1: 1.5])
    #expect(layout.frames[1].borderBox == TextBlockRect(x: -0.5, y: -0.5, width: 102, height: 14))
}

@Test func blocksAndRowsMoveToThePageThatHoldsThem() {
    var block = TextBlockLayout(blocks: [0: TextBlockEntry(style: layers(2, 0, 0, width: 100))], tables: [:], paragraphs: [[0]])
    var lines = Lines([1], pageHeight: 12)
    #expect(block.layOut(0..<1, top: 10, lines: &lines) == 14)
    #expect(lines.pages == [0: 1] && lines.tops == [0: 2] && block.frames.map(\.page) == [1])

    var table = TextBlockLayout(blocks: [0: cell(0, 0), 1: cell(1, 0), 2: cell(2, 0)], tables: [0: TextTableStyle()], paragraphs: [[0], [1], [2]])
    lines = Lines([1, 1, 1], pageHeight: 20)
    #expect(table.layOut(0..<3, top: 0, lines: &lines) == 10)
    #expect(lines.pages == [0: 0, 1: 0, 2: 1])
    #expect(table.frames.filter { $0.owner == .table(0) }.map(\.page) == [0, 1])
}

@Test func linesArePlacedByTheirInk() {
    func place(_ width: Double, _ ink: Double, _ flush: Double, indent: Double = 0, tail: Double = 0, turned: Bool = false) -> TextLinePlacement {
        TextLinePlacement(width: width, ink: ink, fragment: 110, padding: 5, indent: indent, tailIndent: tail, flush: flush, rightToLeft: turned)
    }
    #expect(place(60, 40, 0) == place(60, 40, 0, tail: 100))
    let right = place(60, 40, 1)
    #expect((right.origin, right.usedStart, right.usedWidth) == (65, 60, 50))
    let center = place(60, 40, 0.5)
    #expect((center.origin, center.usedStart, center.usedWidth) == (35, 30, 70))
    let indented = place(30, 30, 0, indent: 20, tail: -10)
    #expect((indented.origin, indented.usedStart, indented.usedWidth) == (25, 20, 40))
    // From the right, with the white space of the line's end on the left of the text.
    let turned = place(60, 40, 1, indent: 20, tail: -10, turned: true)
    #expect((turned.origin, turned.usedStart, turned.usedWidth) == (45, 20, 70))
}

@Test func tokenChipHasRoomAroundItsParts() {
    let named = SearchTokenChip(iconWidth: nil, textWidth: 25.29)
    #expect((named.width, named.textX, named.advance(beforeText: false)) == (33.5, 4, 36.5))
    let both = SearchTokenChip(iconWidth: 10, textWidth: 8.43)
    #expect((both.width, both.iconX, both.textX, both.advance(beforeText: true)) == (30.5, 4, 18, 35))
}
