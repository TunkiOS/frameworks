// The layout of text blocks and tables: which paragraphs share a block or a
// cell, how wide each is, and where its lines and its frame go. The lines
// themselves are laid out by whoever has the text, through
// `TextBlockLineMaker`. All of the rules were read from the lines and the
// painted rectangles the system's layout manager gives on Mac Catalyst 27.0;
// TextBlockLayoutTests of the framework's tests records them, against both.

/// A length in points, or a percentage of the width there is.
public struct TextBlockLength: Equatable, Sendable {
    /// The points, or the percentage.
    public var value: Double
    /// Whether the value is a percentage.
    public var isPercentage: Bool

    /// A length of some points, or of a percentage.
    public init(_ value: Double, isPercentage: Bool = false) {
        self.value = value
        self.isPercentage = isPercentage
    }

    /// The length in points where the whole is so wide.
    public func points(of whole: Double) -> Double { isPercentage ? value * whole / 100 : value }
}

/// Four amounts, one for each edge.
public struct TextBlockEdges<Amount> {
    /// The amounts at the four edges.
    public var left, top, right, bottom: Amount

    /// Amounts for the left, top, right and bottom edges.
    public init(left: Amount, top: Amount, right: Amount, bottom: Amount) {
        (self.left, self.top, self.right, self.bottom) = (left, top, right, bottom)
    }

    /// The same amount at every edge.
    public init(all amount: Amount) { self.init(left: amount, top: amount, right: amount, bottom: amount) }

    /// Four amounts made of these.
    public func map<Other>(_ change: (Amount) -> Other) -> TextBlockEdges<Other> {
        TextBlockEdges<Other>(left: change(left), top: change(top), right: change(right), bottom: change(bottom))
    }
}

extension TextBlockEdges: Equatable where Amount: Equatable {}
extension TextBlockEdges: Sendable where Amount: Sendable {}

/// A rectangle.
public struct TextBlockRect: Equatable, Sendable {
    /// The corner nearest the start, and the size.
    public var x, y, width, height: Double

    /// A rectangle from its corner and size.
    public init(x: Double, y: Double, width: Double, height: Double) { (self.x, self.y, self.width, self.height) = (x, y, width, height) }

    /// The right edge.
    public var maxX: Double { x + width }
    /// The bottom edge.
    public var maxY: Double { y + height }

    /// The rectangle with each edge moved inward.
    public func inset(by edges: TextBlockEdges<Double>) -> TextBlockRect {
        TextBlockRect(x: x + edges.left, y: y + edges.top, width: width - edges.left - edges.right, height: height - edges.top - edges.bottom)
    }

    /// The smallest rectangle around the two.
    public func union(_ other: TextBlockRect) -> TextBlockRect {
        let left = min(x, other.x), top = min(y, other.y)
        return TextBlockRect(x: left, y: top, width: max(maxX, other.maxX) - left, height: max(maxY, other.maxY) - top)
    }
}

/// The sizes a block is laid out by.
public struct TextBlockStyle: Equatable, Sendable {
    /// Where the text stands in a block that is taller than it.
    public enum Alignment: Sendable { case top, middle, bottom }

    /// The width of the content; nil or 0 is none set.
    public var width: TextBlockLength?
    /// The least height of the content.
    public var height: TextBlockLength?
    /// The layers around the content, from the inside out.
    public var padding, border, margin: TextBlockEdges<TextBlockLength>
    /// Where the text stands.
    public var alignment: Alignment

    /// A block with the sizes given and no layers around it where none are.
    public init(width: TextBlockLength? = nil, height: TextBlockLength? = nil, padding: TextBlockEdges<TextBlockLength> = .init(all: .init(0)),
                border: TextBlockEdges<TextBlockLength> = .init(all: .init(0)), margin: TextBlockEdges<TextBlockLength> = .init(all: .init(0)),
                alignment: Alignment = .top) {
        (self.width, self.height, self.padding, self.border, self.margin, self.alignment) = (width, height, padding, border, margin, alignment)
    }

    /// The width set, in points, taken up to a whole one.
    func setWidth(of whole: Double) -> Double? {
        guard let width, width.value > 0 else { return nil }
        return width.points(of: whole).rounded(.up)
    }
}

/// A table's sizes.
public struct TextTableStyle: Equatable, Sendable {
    /// The table's own width and layers.
    public var block: TextBlockStyle
    /// Whether cells next to each other share their borders.
    public var collapsesBorders: Bool

    /// A table with the sizes given.
    public init(block: TextBlockStyle = TextBlockStyle(), collapsesBorders: Bool = false) { (self.block, self.collapsesBorders) = (block, collapsesBorders) }
}

/// A block, or a cell of a table, that paragraphs are in.
public struct TextBlockEntry: Equatable, Sendable {
    /// A cell's place in its table.
    public struct Cell: Equatable, Sendable {
        /// The number the table goes by.
        public var table: Int
        /// The first row and column, and how many of each the cell takes.
        public var row, rowSpan, column, columnSpan: Int

        /// A cell of a table.
        public init(table: Int, row: Int, rowSpan: Int = 1, column: Int, columnSpan: Int = 1) {
            (self.table, self.row, self.rowSpan, self.column, self.columnSpan) = (table, row, max(rowSpan, 1), column, max(columnSpan, 1))
        }
    }

    /// The block's sizes.
    public var style: TextBlockStyle
    /// The place in a table, for a cell.
    public var cell: Cell?

    /// A block, or a cell when it has a place in a table.
    public init(style: TextBlockStyle, cell: Cell? = nil) { (self.style, self.cell) = (style, cell) }
}

/// Where a block, a cell or a table is painted.
public struct TextBlockFrame: Equatable, Sendable {
    /// What the frame is of.
    public enum Owner: Equatable, Sendable {
        case block(Int)
        case table(Int)
    }

    /// The block or table.
    public var owner: Owner
    /// The paragraphs inside.
    public var paragraphs: Range<Int>
    /// The page, counted by `TextBlockLineMaker.startPage`, the frame is on.
    public var page: Int
    /// How many blocks and tables the frame is inside.
    public var depth: Int
    /// The whole room of the block, its margin included.
    public var bounds: TextBlockRect
    /// The outer edge of the border, and the border's widths.
    public var borderBox: TextBlockRect
    public var border: TextBlockEdges<Double>

    /// The four borders, in the order they are painted: top, bottom, left, right.
    /// The ones at the sides are as tall as the box, and cover the corners.
    public var borderStrips: TextBlockEdges<TextBlockRect> {
        let box = borderBox
        return TextBlockEdges(left: TextBlockRect(x: box.x, y: box.y, width: border.left, height: box.height),
                              top: TextBlockRect(x: box.x, y: box.y, width: box.width, height: border.top),
                              right: TextBlockRect(x: box.maxX - border.right, y: box.y, width: border.right, height: box.height),
                              bottom: TextBlockRect(x: box.x, y: box.maxY - border.bottom, width: box.width, height: border.bottom))
    }

    /// Moves the frame down.
    mutating func move(by distance: Double) {
        bounds.y += distance
        borderBox.y += distance
    }
}

/// What lays out the lines of the paragraphs inside blocks.
public protocol TextBlockLineMaker {
    /// Lays the lines of a paragraph out in a width from a point down, in place of any it had, and gives the point under them
    /// and the one under the last line without the spacing after the paragraph.
    mutating func layParagraph(_ index: Int, left: Double, width: Double, top: Double) -> (end: Double, lastLine: Double)
    /// Moves the lines of some paragraphs down.
    mutating func moveParagraphs(_ range: Range<Int>, by distance: Double)
    /// Whether what was laid out from a height on has to go to another page. When it does, the page is the next one from here on.
    mutating func startPage(insteadOf top: Double) -> Bool
    /// The left edge and the width of the page text is laid out in now.
    var room: (left: Double, width: Double) { get }
    /// The number of that page.
    var page: Int { get }
}

/// The layout of the paragraphs that are in blocks.
public struct TextBlockLayout {
    /// The blocks and the tables, by number.
    public var blocks: [Int: TextBlockEntry]
    public var tables: [Int: TextTableStyle]
    /// The numbers of the blocks each paragraph is in, the outermost first.
    public var paragraphs: [[Int]]
    /// The frames laid out so far, each before those inside it.
    public private(set) var frames: [TextBlockFrame] = []

    /// A layout of paragraphs in blocks.
    public init(blocks: [Int: TextBlockEntry], tables: [Int: TextTableStyle], paragraphs: [[Int]]) {
        (self.blocks, self.tables, self.paragraphs) = (blocks, tables, paragraphs)
    }

    /// What was laid out: the point the next text starts at, and the top of the first line and the bottom of the last,
    /// from which the blocks around them are measured.
    private struct Extent {
        var end: Double
        var firstLine: Double
        var lastLine: Double
    }

    /// The layers around a block's content in points.
    private struct Layers {
        var padding, border, margin: TextBlockEdges<Double>
        var total: TextBlockEdges<Double> {
            TextBlockEdges(left: padding.left + border.left + margin.left, top: padding.top + border.top + margin.top,
                           right: padding.right + border.right + margin.right, bottom: padding.bottom + border.bottom + margin.bottom)
        }

        /// A percentage is of the width of the whole, at the top and the bottom too.
        init(_ style: TextBlockStyle, of whole: Double) {
            padding = style.padding.map { $0.points(of: whole) }
            border = style.border.map { $0.points(of: whole) }
            margin = style.margin.map { $0.points(of: whole) }
        }
    }

    /// Lays out paragraphs that are all in blocks, one after the other from a point down, and gives the point the text after them starts at.
    public mutating func layOut<Lines: TextBlockLineMaker>(_ range: Range<Int>, top: Double, lines: inout Lines) -> Double {
        group(range, depth: 0, left: lines.room.left, width: lines.room.width, top: top, lines: &lines).end
    }

    /// The block a paragraph is in at a depth.
    private func entry(_ paragraph: Int, _ depth: Int) -> (id: Int, entry: TextBlockEntry)? {
        guard depth < paragraphs[paragraph].count, let found = blocks[paragraphs[paragraph][depth]] else { return nil }
        return (paragraphs[paragraph][depth], found)
    }

    /// The end of the paragraphs from one on that agree with it.
    private func end(from start: Int, to limit: Int, _ agrees: (Int) -> Bool) -> Int {
        var end = start + 1
        while end < limit, agrees(end) { end += 1 }
        return end
    }

    private mutating func group<Lines: TextBlockLineMaker>(_ range: Range<Int>, depth: Int, left: Double, width: Double, top: Double,
                                                         lines: inout Lines) -> Extent {
        var extent: Extent?
        var y = top
        var (left, width) = (left, width)
        var at = range.lowerBound
        while at < range.upperBound {
            let next: Int
            var made: Extent
            if let (id, block) = entry(at, depth) {
                if let table = block.cell?.table {
                    next = end(from: at, to: range.upperBound) { entry($0, depth)?.entry.cell?.table == table }
                    made = layTable(table, at..<next, depth: depth, left: left, width: width, top: y, lines: &lines)
                } else {
                    next = end(from: at, to: range.upperBound) { entry($0, depth)?.id == id }
                    let kept = frames.count
                    made = layBlock(id, block.style, at..<next, depth: depth, left: left, width: width, top: y, lines: &lines)
                    // A block goes to the next page as a whole.
                    if depth == 0, lines.startPage(insteadOf: y) {
                        frames.removeSubrange(kept...)
                        made = layBlock(id, block.style, at..<next, depth: depth, left: lines.room.left, width: lines.room.width, top: 0, lines: &lines)
                    }
                }
                if depth == 0 { (left, width) = lines.room }
            } else {
                next = at + 1
                let laid = lines.layParagraph(at, left: left, width: width, top: y)
                made = Extent(end: laid.end, firstLine: y, lastLine: laid.lastLine)
            }
            y = made.end
            extent = Extent(end: made.end, firstLine: extent?.firstLine ?? made.firstLine, lastLine: made.lastLine)
            at = next
        }
        return extent ?? Extent(end: top, firstLine: top, lastLine: top)
    }

    /// Moves what is in a block down.
    private mutating func move<Lines: TextBlockLineMaker>(_ range: Range<Int>, framesFrom first: Int, by distance: Double, lines: inout Lines) {
        guard distance != 0 else { return }
        lines.moveParagraphs(range, by: distance)
        for index in first..<frames.count where range.contains(frames[index].paragraphs.lowerBound) { frames[index].move(by: distance) }
    }

    private func slack(_ free: Double, _ alignment: TextBlockStyle.Alignment) -> Double {
        switch alignment {
        case .top: return 0
        case .middle: return free / 2
        case .bottom: return free
        }
    }

    /// Lays out a block that is no cell.
    /// QUIRK: a block with no width set has none: its lines hold one character each. A width is never more than the
    /// room there is. The least and greatest widths and heights change nothing. The top layers of blocks inside each
    /// other add up, but at the end the text after them starts below the block that reaches furthest from their last
    /// line, and every block's frame is measured from its first and last lines, not from the blocks inside it.
    /// Observed with `NSLayoutManager` on Mac Catalyst 27.0, pinned by runTextBlockLayoutTests.
    private mutating func layBlock<Lines: TextBlockLineMaker>(_ id: Int, _ style: TextBlockStyle, _ range: Range<Int>, depth: Int, left: Double, width: Double,
                                                            top: Double, lines: inout Lines) -> Extent {
        let layers = Layers(style, of: width), around = layers.total
        let content = max(min(style.setWidth(of: width) ?? 0, width - around.left - around.right), 0)
        let place = frames.count
        frames.append(TextBlockFrame(owner: .block(id), paragraphs: range, page: lines.page, depth: depth, bounds: TextBlockRect(x: 0, y: 0, width: 0, height: 0),
                                     borderBox: TextBlockRect(x: 0, y: 0, width: 0, height: 0), border: layers.border))
        var inside = group(range, depth: depth + 1, left: left + around.left, width: content, top: top + around.top, lines: &lines)
        let natural = inside.lastLine - inside.firstLine
        let height = max(natural, style.height?.points(of: width) ?? 0)
        let bounds = TextBlockRect(x: left, y: inside.firstLine - around.top, width: content + around.left + around.right, height: height + around.top + around.bottom)
        move(range, framesFrom: place + 1, by: slack(height - natural, style.alignment), lines: &lines)
        frames[place].bounds = bounds
        frames[place].borderBox = bounds.inset(by: layers.margin)
        inside.lastLine = inside.firstLine + height
        inside.end = max(inside.end, bounds.maxY)
        return inside
    }

    /// A cell while its table is laid out.
    private struct Placed {
        var id: Int
        var style: TextBlockStyle
        var cell: TextBlockEntry.Cell
        var range: Range<Int>
        /// The cell's place across the table.
        var left = 0.0, width = 0.0
        var layers: TextBlockEdges<Double>
        /// The rows still to come that the cell goes on in.
        var rowsLeft: Int
        var firstLine = 0.0, lastLine = 0.0
        /// The cell's frame, and the end of those inside it.
        var frame = 0, framesEnd = 0
    }

    /// The widths of the cells of a row. Cells with a width have it with their layers, and the others share what is
    /// left by the columns they span; where the widths set are too much, they shrink together. All are whole points.
    /// QUIRK: only the cells of the row count, not the table's number of columns nor the widths in other rows, and a
    /// cell with no width keeps at least a point for each column; observed with `NSLayoutManager` on Mac Catalyst 27.0,
    /// pinned by runTextBlockLayoutTests.
    public static func columnWidths(_ cells: [(set: Double?, span: Int)], width: Double) -> [Double] {
        let set = cells.reduce(0) { $0 + ($1.set ?? 0) }
        let open = Double(cells.reduce(0) { $0 + ($1.set == nil ? $1.span : 0) })
        let room = max(width - open, 0)
        let scale = set > room ? room / set : 1
        let share = open > 0 ? max(width - set * scale, open) / open : 0
        return cells.map { ($0.set.map { $0 * scale } ?? share * Double($0.span)).rounded(.down) }
    }

    /// Lays out a table: its rows from the top, each as tall as its tallest cell. A cell of several rows makes the
    /// last of them taller where it needs to.
    /// QUIRK: cells stand in the order of the text, whatever columns they name, and the text after a table starts
    /// right below its last row, over the table's own lower layers. Observed with `NSLayoutManager` on Mac Catalyst
    /// 27.0, pinned by runTextBlockLayoutTests.
    /// QUIRK: with shared borders each cell keeps half its own border on each side, without a margin, the table keeps no
    /// padding, and everything is half a point further right and down; the borders themselves are drawn whole, half of
    /// each outside the cell. Observed for widths of 1 to 6 points on Mac Catalyst 27.0, pinned by runTextBlockLayoutTests.
    private mutating func layTable<Lines: TextBlockLineMaker>(_ id: Int, _ range: Range<Int>, depth: Int, left: Double, width: Double, top: Double,
                                                            lines: inout Lines) -> Extent {
        let table = tables[id] ?? TextTableStyle()
        let collapses = table.collapsesBorders
        var left = left, width = width
        var rows: [Range<Int>] = []
        var at = range.lowerBound
        while at < range.upperBound {
            let row = entry(at, depth)?.entry.cell?.row
            let next = end(from: at, to: range.upperBound) { entry($0, depth)?.entry.cell?.row == row }
            rows.append(at..<next)
            at = next
        }
        var y = top, extent: Extent?
        var open: [Placed] = []
        /// The table's frame on the page it is being laid out on, and what its cells there reach.
        var tableFrame = -1, reach: TextBlockRect?
        var layers = Layers(table.block, of: width)

        func begin(at top: Double, _ layout: inout TextBlockLayout, _ page: Int) -> Double {
            layers = Layers(table.block, of: width)
            if collapses { layers.padding = TextBlockEdges(all: 0) }
            tableFrame = layout.frames.count
            reach = nil
            layout.frames.append(TextBlockFrame(owner: .table(id), paragraphs: range, page: page, depth: depth, bounds: TextBlockRect(x: left, y: top, width: 0, height: 0),
                                                borderBox: TextBlockRect(x: left, y: top, width: 0, height: 0), border: layers.border))
            return top + layers.total.top + (collapses ? 0.5 : 0)
        }
        func finish(_ layout: inout TextBlockLayout) {
            guard let reach else { return }
            let around = layers.total
            let bounds = reach.inset(by: around.map { -$0 })
            layout.frames[tableFrame].bounds = bounds
            layout.frames[tableFrame].borderBox = bounds.inset(by: layers.margin)
        }

        y = begin(at: y, &self, lines.page)
        for (number, row) in rows.enumerated() {
            let isLast = number == rows.count - 1
            let kept = frames.count
            var laid = layRow(row, open: open, isLast: isLast, collapses: collapses, depth: depth, left: left, width: width, around: layers.total,
                              style: table.block, top: y, lines: &lines)
            // A row that does not fit goes to the next page, unless a cell from above goes on in it.
            if depth == 0, open.isEmpty, lines.startPage(insteadOf: number == 0 ? top : y) {
                frames.removeSubrange(kept...)
                if number == 0 { frames.removeLast() } else { finish(&self) }
                (left, width) = lines.room
                y = begin(at: 0, &self, lines.page)
                laid = layRow(row, open: open, isLast: isLast, collapses: collapses, depth: depth, left: left, width: width, around: layers.total,
                              style: table.block, top: y, lines: &lines)
            }
            open = laid.open
            if let here = laid.reach { reach = reach?.union(here) ?? here }
            y = laid.bottom
            extent = Extent(end: y, firstLine: extent?.firstLine ?? laid.firstLine, lastLine: laid.lastLine)
        }
        finish(&self)
        return extent ?? Extent(end: top, firstLine: top, lastLine: top)
    }

    private mutating func layRow<Lines: TextBlockLineMaker>(_ row: Range<Int>, open: [Placed], isLast: Bool, collapses: Bool, depth: Int, left: Double, width: Double,
                                                          around: TextBlockEdges<Double>, style: TextBlockStyle, top: Double, lines: inout Lines)
        -> (open: [Placed], bottom: Double, firstLine: Double, lastLine: Double, reach: TextBlockRect?) {
        let inner = max((style.setWidth(of: width).map { min($0, width) } ?? width) - around.left - around.right, 0)
        var cells: [Placed] = [], waiting = open
        var at = row.lowerBound
        while at < row.upperBound {
            guard let (id, block) = entry(at, depth), let cell = block.cell else { break }
            let next = end(from: at, to: row.upperBound) { entry($0, depth)?.id == id }
            // The cells of the rows above that go on in this one keep their places.
            while let first = waiting.first, first.cell.column < cell.column { cells.append(waiting.removeFirst()) }
            var layers = Layers(block.style, of: inner)
            if collapses { (layers.border, layers.margin) = (layers.border.map { $0 / 2 }, TextBlockEdges(all: 0)) }
            cells.append(Placed(id: id, style: block.style, cell: cell, range: at..<next, layers: layers.total, rowsLeft: cell.rowSpan))
            at = next
        }
        cells += waiting
        let widths = TextBlockLayout.columnWidths(cells.map { cell in
            (cell.style.setWidth(of: inner).map { $0 + cell.layers.left + cell.layers.right }, cell.cell.columnSpan)
        }, width: inner)
        // QUIRK: the last row is as tall as those of its cells that ask for as many more rows as its last cell in the text does:
        // none, in a table whose cells name the rows it has. Any other cell there has its own height, and runs into the text
        // under the table where that is more. Observed for seventeen tables with `NSLayoutManager` on Mac Catalyst 27.0,
        // pinned by runTableRowSpanTests.
        let missing = isLast ? cells.last { row.contains($0.range.lowerBound) }.map { $0.rowsLeft - 1 } ?? 0 : 0
        var x = left + around.left + (collapses ? 0.5 : 0), rowTop = top
        var firstLine: Double?, bottom = top
        for index in cells.indices {
            let isNew = row.contains(cells[index].range.lowerBound)
            if isNew {
                var cell = cells[index]
                (cell.left, cell.width) = (x, widths[index])
                cell.frame = frames.count
                frames.append(TextBlockFrame(owner: .block(cell.id), paragraphs: cell.range, page: lines.page, depth: depth + 1, bounds: TextBlockRect(x: x, y: rowTop, width: cell.width, height: 0),
                                             borderBox: TextBlockRect(x: x, y: rowTop, width: cell.width, height: 0), border: cell.style.border.map { $0.points(of: inner) }))
                let content = max(cell.width - cell.layers.left - cell.layers.right, 0)
                let inside = group(cell.range, depth: depth + 1, left: x + cell.layers.left, width: content, top: rowTop + cell.layers.top, lines: &lines)
                (cell.firstLine, cell.lastLine) = (inside.firstLine, inside.lastLine)
                cell.framesEnd = frames.count
                // QUIRK: a cell is measured from its first line, so blocks inside the first cell move the whole row down;
                // observed with `NSLayoutManager` on Mac Catalyst 27.0, pinned by runTextBlockLayoutTests.
                if firstLine == nil { rowTop = inside.firstLine - cell.layers.top }
                firstLine = firstLine ?? inside.firstLine
                cells[index] = cell
            }
            x += widths[index]
            cells[index].rowsLeft -= 1
            let cell = cells[index]
            let height = max(cell.lastLine - cell.firstLine, cell.style.height?.points(of: inner) ?? 0)
            if cell.rowsLeft == missing { bottom = max(bottom, cell.firstLine + height + cell.layers.bottom) }
        }
        var reach: TextBlockRect?, lastLine = bottom
        for cell in cells where cell.rowsLeft == 0 || isLast {
            let setsRow = cell.rowsLeft == missing
            let height = setsRow ? bottom - cell.layers.bottom - cell.firstLine : max(cell.lastLine - cell.firstLine, cell.style.height?.points(of: inner) ?? 0)
            let down = slack(height - (cell.lastLine - cell.firstLine), cell.style.alignment)
            lines.moveParagraphs(cell.range, by: down)
            for index in (cell.frame + 1)..<max(cell.framesEnd, cell.frame + 1) { frames[index].move(by: down) }
            let y = cell.firstLine - cell.layers.top
            let bounds = TextBlockRect(x: cell.left, y: y, width: cell.width, height: cell.firstLine + height + cell.layers.bottom - y)
            frames[cell.frame].bounds = bounds
            let margin = cell.style.margin.map { $0.points(of: inner) }
            frames[cell.frame].borderBox = bounds.inset(by: collapses ? cell.style.border.map { -$0.points(of: inner) / 2 } : margin)
            reach = reach?.union(bounds) ?? bounds
            if setsRow { lastLine = min(lastLine, bottom - cell.layers.bottom) }
        }
        return (cells.filter { $0.rowsLeft > 0 && !isLast }, bottom, firstLine ?? top, lastLine, reach)
    }
}
