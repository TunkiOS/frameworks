import Foundation
import CoreGraphics

// Text blocks and tables keep their sizes, widths, colors and cells so they
// read back, and give the rectangles AppKit's text system asks for: the
// content inside the padding, border and margin. The defaults and the
// archives were read from the system's on macOS 27.0.1 and Mac Catalyst 27.0,
// which are alike but for the color class, and are pinned by TextTableTests.

/// A value and whether it is a percentage rather than points.
private struct BlockValue {
    var value: CGFloat
    var type: Int
    var isPercentage: Bool { type == 1 }
    /// The value in points, a percentage being of the whole.
    func points(of whole: CGFloat) -> CGFloat { isPercentage ? value * whole / 100 : value }
}

/// The layers around a block's content, by their numbers, and its edges by theirs.
private enum Layer { static let padding = -1, border = 0, margin = 1 }
private enum Edge { static let left = 0, top = 1, right = 2, bottom = 3 }

@objc @implementation
extension NSTextBlock {
    @nonobjc private var dimensions: [Int: BlockValue] = [:]
    /// The widths of the layers, twelve numbered by layer and then edge.
    @nonobjc private var widths: [Int: BlockValue] = [:]
    @nonobjc private var borderColors: [Int: AnyObject] = [:]
    @nonobjc private var background: AnyObject?
    @nonobjc private var alignment = 0

    @objc override init() { super.init() }

    // The archive: each value that is not 0 is NSParam<n>, n being the
    // dimension's number for a size and 12 + 4 * layer + edge for a width;
    // NSValueTypes has bit n set for a percentage and the vertical alignment
    // in bits 30 and 31; the border colors are an array of four, a null for an
    // edge with none. A block with nothing set writes no key at all.

    /// The number in the archive of the first width.
    @nonobjc private static let firstWidth = 8

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        let types = coder.decodeInteger(forKey: "NSValueTypes")
        func read(_ index: Int) -> BlockValue? {
            let name = "NSParam\(index)", isPercentage = types & (1 << index) != 0
            guard isPercentage || coder.containsValue(forKey: name) else { return nil }
            return BlockValue(value: CGFloat(coder.decodeDouble(forKey: name)), type: isPercentage ? 1 : 0)
        }
        for dimension in 0..<NSTextBlock.firstWidth { dimensions[dimension] = read(dimension) }
        for key in 0..<12 { widths[key] = read(NSTextBlock.firstWidth + key) }
        alignment = (types >> 30) & 3
        let colors = Kit.classes(named: ["NSColor", "UIColor"])
        background = coder.decodeObject(of: colors, forKey: "NSBackgroundColor") as AnyObject?
        if let edges = coder.decodeObject(of: [NSArray.self, NSNull.self] + colors, forKey: "NSBorderColors") as? [AnyObject] {
            for (edge, color) in edges.prefix(4).enumerated() where !(color is NSNull) { borderColors[edge] = color }
        }
        super.init()
    }

    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        var types = alignment << 30
        func write(_ value: BlockValue, at index: Int) {
            if value.value != 0 { coder.encode(Double(value.value), forKey: "NSParam\(index)") }
            if value.isPercentage { types |= 1 << index }
        }
        for (dimension, value) in dimensions { write(value, at: dimension) }
        for (key, value) in widths { write(value, at: NSTextBlock.firstWidth + key) }
        if types != 0 { coder.encode(types, forKey: "NSValueTypes") }
        if let background { coder.encode(background, forKey: "NSBackgroundColor") }
        if !borderColors.isEmpty {
            coder.encode((0..<4).map { borderColors[$0] ?? NSNull() } as NSArray, forKey: "NSBorderColors")
        }
    }

    @objc class var supportsSecureCoding: Bool { true }

    @nonobjc private final func key(_ layer: Int, _ edge: Int) -> Int { (layer + 1) * 4 + edge }

    // MARK: Sizes

    @objc(setValue:type:forDimension:) func setValue(_ value: CGFloat, type: Int, forDimension dimension: Int) {
        dimensions[dimension] = BlockValue(value: value, type: type)
    }
    @objc(valueForDimension:) func value(forDimension dimension: Int) -> CGFloat { dimensions[dimension]?.value ?? 0 }
    @objc(valueTypeForDimension:) func valueType(forDimension dimension: Int) -> Int { dimensions[dimension]?.type ?? 0 }

    // The content width is the first dimension, the width.
    @objc(setContentWidth:type:) func setContentWidth(_ contentWidth: CGFloat, type: Int) { setValue(contentWidth, type: type, forDimension: 0) }
    @objc var contentWidth: CGFloat { value(forDimension: 0) }
    @objc var contentWidthValueType: Int { valueType(forDimension: 0) }

    @objc(setWidth:type:forLayer:) func setWidth(_ width: CGFloat, type: Int, forLayer layer: Int) {
        for edge in 0..<4 { widths[key(layer, edge)] = BlockValue(value: width, type: type) }
    }
    @objc(setWidth:type:forLayer:rectEdge:) func setWidth(_ width: CGFloat, type: Int, forLayer layer: Int, rectEdge: CGRectEdge) {
        widths[key(layer, Int(rectEdge.rawValue))] = BlockValue(value: width, type: type)
    }
    @objc(widthForLayer:rectEdge:) func width(forLayer layer: Int, rectEdge: CGRectEdge) -> CGFloat { widths[key(layer, Int(rectEdge.rawValue))]?.value ?? 0 }
    @objc(widthValueTypeForLayer:rectEdge:) func widthValueType(forLayer layer: Int, rectEdge: CGRectEdge) -> Int { widths[key(layer, Int(rectEdge.rawValue))]?.type ?? 0 }
    @objc(setWidth:type:forLayer:edge:) func setWidth(_ val: CGFloat, type: Int, forLayer layer: Int, edge: UInt) {
        widths[key(layer, Int(edge))] = BlockValue(value: val, type: type)
    }
    @objc(widthForLayer:edge:) func width(forLayer layer: Int, edge: UInt) -> CGFloat { widths[key(layer, Int(edge))]?.value ?? 0 }
    @objc(widthValueTypeForLayer:edge:) func widthValueType(forLayer layer: Int, edge: UInt) -> Int { widths[key(layer, Int(edge))]?.type ?? 0 }

    @objc var verticalAlignment: Int {
        get { alignment }
        set { alignment = newValue }
    }

    // MARK: Colors

    @objc var backgroundColor: Any? {
        get { background }
        set { background = (newValue as? NSObject)?.copy() as AnyObject? }
    }
    @objc(setBorderColor:) func setBorderColor(_ color: Any?) { for edge in 0..<4 { borderColors[edge] = color as AnyObject? } }
    @objc(setBorderColor:rectEdge:) func setBorderColor(_ borderColor: Any?, rectEdge: CGRectEdge) { borderColors[Int(rectEdge.rawValue)] = borderColor as AnyObject? }
    @objc(borderColorForRectEdge:) func borderColor(for rectEdge: CGRectEdge) -> Any? { borderColors[Int(rectEdge.rawValue)] }
    @objc(setBorderColor:forEdge:) func setBorderColor(_ color: Any?, forEdge edge: UInt) { borderColors[Int(edge)] = color as AnyObject? }
    @objc(borderColorForEdge:) func borderColor(forEdge edge: UInt) -> Any? { borderColors[Int(edge)] }

    // MARK: Layout

    /// The width of a layer on an edge in points; a percentage is of the width of the rectangle.
    @nonobjc private final func points(_ layer: Int, _ edge: Int, of whole: CGFloat) -> CGFloat {
        widths[key(layer, edge)]?.points(of: whole) ?? 0
    }

    /// The total of padding, border and margin on an edge.
    @nonobjc fileprivate final func inset(_ edge: Int, of whole: CGFloat) -> CGFloat {
        points(Layer.padding, edge, of: whole) + points(Layer.border, edge, of: whole) + points(Layer.margin, edge, of: whole)
    }

    /// The content rectangle: from the starting point to the far edges of the rectangle, inside the layers, as wide as the content width when one is set.
    @objc(rectForLayoutAtPoint:inRect:textContainer:characterRange:) func rectForLayout(at startingPoint: CGPoint, in rect: CGRect, textContainer: Any, characterRange charRange: NSRange) -> CGRect {
        let whole = rect.width
        let x = startingPoint.x + inset(Edge.left, of: whole), y = startingPoint.y + inset(Edge.top, of: whole)
        let width = dimensions[0]?.points(of: whole) ?? max(0, rect.maxX - inset(Edge.right, of: whole) - x)
        return CGRect(x: x, y: y, width: width, height: max(0, rect.maxY - inset(Edge.bottom, of: whole) - y))
    }

    /// The content rectangle grown by the layers on each edge.
    @objc(boundsRectForContentRect:inRect:textContainer:characterRange:) func boundsRect(forContentRect contentRect: CGRect, in rect: CGRect, textContainer: Any, characterRange charRange: NSRange) -> CGRect {
        let whole = rect.width, left = inset(Edge.left, of: whole), top = inset(Edge.top, of: whole)
        return CGRect(x: contentRect.minX - left, y: contentRect.minY - top, width: contentRect.width + left + inset(Edge.right, of: whole),
                      height: contentRect.height + top + inset(Edge.bottom, of: whole))
    }

    /// Fills the area inside the margin with the background, then each border with its color.
    @objc(drawBackgroundWithFrame:inView:characterRange:layoutManager:) func drawBackground(withFrame frameRect: CGRect, inView controlView: Any?, characterRange charRange: NSRange, layoutManager: Any) {
        guard let context = Kit.appKitContext else { return }
        let whole = frameRect.width
        let margins = (0..<4).map { points(Layer.margin, $0, of: whole) }, borders = (0..<4).map { points(Layer.border, $0, of: whole) }
        let box = CGRect(x: frameRect.minX + margins[Edge.left], y: frameRect.minY + margins[Edge.top],
                         width: frameRect.width - margins[Edge.left] - margins[Edge.right], height: frameRect.height - margins[Edge.top] - margins[Edge.bottom])
        let strips = [CGRect(x: box.minX, y: box.minY, width: borders[Edge.left], height: box.height),
                      CGRect(x: box.minX, y: box.minY, width: box.width, height: borders[Edge.top]),
                      CGRect(x: box.maxX - borders[Edge.right], y: box.minY, width: borders[Edge.right], height: box.height),
                      CGRect(x: box.minX, y: box.maxY - borders[Edge.bottom], width: box.width, height: borders[Edge.bottom])]
        context.saveGState()
        defer { context.restoreGState() }
        if let color = Kit.cgColor(of: background) {
            context.setFillColor(color)
            context.fill(box)
        }
        for (edge, strip) in strips.enumerated() where strip.width > 0 && strip.height > 0 {
            guard let color = Kit.cgColor(of: borderColors[edge]) else { continue }
            context.setFillColor(color)
            context.fill(strip)
        }
    }

    // MARK: Copying

    /// Takes another block's sizes, widths, colors and alignment.
    @nonobjc fileprivate final func takeSettings(of other: NSTextBlock) {
        dimensions = other.dimensions
        widths = other.widths
        borderColors = other.borderColors
        background = other.background
        alignment = other.alignment
    }

    /// A block with the same settings. The two are not equal: blocks are compared by identity.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = NSTextBlock()
        made.takeSettings(of: self)
        return made
    }
}

@objc @implementation
extension NSTextTableBlock {
    @nonobjc private var owner: NSTextTable
    @nonobjc private var rows: (first: Int, count: Int)
    @nonobjc private var columns: (first: Int, count: Int)

    @objc(initWithTable:startingRow:rowSpan:startingColumn:columnSpan:) init(table: NSTextTable, startingRow row: Int, rowSpan: Int, startingColumn column: Int, columnSpan: Int) {
        owner = table
        rows = (row, rowSpan)
        columns = (column, columnSpan)
        super.init()
    }

    /// Reads the table and the cell's place, then the block's settings.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        guard let table = coder.decodeObject(of: NSTextTable.self, forKey: "NSTable") else { return nil }
        owner = table
        rows = (coder.decodeInteger(forKey: "NSRowNum"), coder.decodeInteger(forKey: "NSRowSpan"))
        columns = (coder.decodeInteger(forKey: "NSColNum"), coder.decodeInteger(forKey: "NSColSpan"))
        super.init(coder: coder)
    }

    /// Writes the block's settings, then the table and the cell's place.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(owner, forKey: "NSTable")
        coder.encode(rows.first, forKey: "NSRowNum")
        coder.encode(rows.count, forKey: "NSRowSpan")
        coder.encode(columns.first, forKey: "NSColNum")
        coder.encode(columns.count, forKey: "NSColSpan")
    }

    @objc public override class var supportsSecureCoding: Bool { true }

    @objc var table: NSTextTable { owner }
    @objc var startingRow: Int { rows.first }
    @objc var rowSpan: Int { rows.count }
    @objc var startingColumn: Int { columns.first }
    @objc var columnSpan: Int { columns.count }

    /// The table lays the cell out.
    @objc(rectForLayoutAtPoint:inRect:textContainer:characterRange:) public override func rectForLayout(at startingPoint: CGPoint, in rect: CGRect, textContainer: Any, characterRange charRange: NSRange) -> CGRect {
        owner.rect(for: self, layoutAt: startingPoint, in: rect, textContainer: textContainer, characterRange: charRange)
    }

    /// A cell of the same table with the same place and settings.
    @objc(copyWithZone:) public override func copy(with zone: NSZone?) -> Any {
        let made = NSTextTableBlock(table: owner, startingRow: rows.first, rowSpan: rows.count, startingColumn: columns.first, columnSpan: columns.count)
        made.takeSettings(of: self)
        return made
    }
}

@objc @implementation
extension NSTextTable {
    @nonobjc private var columnCount = 0
    @nonobjc private var algorithm = 0
    @nonobjc private var collapses = false
    @nonobjc private var hidesEmpty = false

    @objc public override init() { super.init() }

    /// Reads the block's settings, the column count and the flags: 1 collapses borders, 2 hides empty cells, 4 is the fixed layout.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        columnCount = coder.decodeInteger(forKey: "NSNumCols")
        let flags = coder.decodeInteger(forKey: "NSTableFlags")
        collapses = flags & 1 != 0
        hidesEmpty = flags & 2 != 0
        algorithm = flags & 4 != 0 ? 1 : 0
        super.init(coder: coder)
    }

    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(columnCount, forKey: "NSNumCols")
        coder.encode((collapses ? 1 : 0) | (hidesEmpty ? 2 : 0) | (algorithm == 1 ? 4 : 0), forKey: "NSTableFlags")
    }

    @objc public override class var supportsSecureCoding: Bool { true }

    @objc var numberOfColumns: Int {
        get { columnCount }
        set { columnCount = newValue }
    }
    @objc var layoutAlgorithm: Int {
        get { algorithm }
        set { algorithm = newValue }
    }
    @objc var collapsesBorders: Bool {
        get { collapses }
        set { collapses = newValue }
    }
    @objc var hidesEmptyCells: Bool {
        get { hidesEmpty }
        set { hidesEmpty = newValue }
    }

    /// A cell's content rectangle: its share of the table's width by columns, inside the cell's own layers.
    @objc(rectForBlock:layoutAtPoint:inRect:textContainer:characterRange:) func rect(for block: NSTextTableBlock, layoutAt startingPoint: CGPoint, in rect: CGRect, textContainer: Any, characterRange charRange: NSRange) -> CGRect {
        let left = inset(Edge.left, of: rect.width), tableWidth = rect.width - left - inset(Edge.right, of: rect.width)
        let columnWidth = tableWidth / CGFloat(max(columnCount, block.startingColumn + block.columnSpan, 1))
        let cellWidth = columnWidth * CGFloat(max(block.columnSpan, 1))
        let x = rect.minX + left + columnWidth * CGFloat(block.startingColumn) + block.inset(Edge.left, of: cellWidth)
        let y = startingPoint.y + block.inset(Edge.top, of: cellWidth)
        return CGRect(x: x, y: y, width: max(0, cellWidth - block.inset(Edge.left, of: cellWidth) - block.inset(Edge.right, of: cellWidth)),
                      height: max(0, rect.maxY - y - block.inset(Edge.bottom, of: cellWidth)))
    }

    @objc(boundsRectForBlock:contentRect:inRect:textContainer:characterRange:) func boundsRect(for block: NSTextTableBlock, contentRect: CGRect, in rect: CGRect, textContainer: Any, characterRange charRange: NSRange) -> CGRect {
        block.boundsRect(forContentRect: contentRect, in: rect, textContainer: textContainer, characterRange: charRange)
    }

    @objc(drawBackgroundForBlock:withFrame:inView:characterRange:layoutManager:) func drawBackground(for block: NSTextTableBlock, withFrame frameRect: CGRect, inView controlView: Any, characterRange charRange: NSRange, layoutManager: Any) {
        block.drawBackground(withFrame: frameRect, inView: controlView, characterRange: charRange, layoutManager: layoutManager)
    }

    /// A table with the same settings; the cells of the first stay its own.
    @objc(copyWithZone:) public override func copy(with zone: NSZone?) -> Any {
        let made = NSTextTable()
        made.takeSettings(of: self)
        made.columnCount = columnCount
        made.algorithm = algorithm
        made.collapses = collapses
        made.hidesEmpty = hidesEmpty
        return made
    }
}
