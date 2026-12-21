#if os(macOS)
import Foundation

// Text blocks and tables keep their sizes, widths, colors and cells so they
// read back, and give the rectangles the text system asks for: the content
// inside the padding, border and margin. The defaults were read from the
// system's AppKit (macOS 27.0.1) and are pinned by TextBlockTests.

/// A value and whether it is in points or a percentage.
private struct BlockValue {
    var value: CGFloat
    var type: NSTextBlock.ValueType
}

@objc @implementation
extension NSTextBlock {
    @nonobjc private var dimensions: [Int: BlockValue] = [:]
    @nonobjc private var widths: [Int: BlockValue] = [:]
    @nonobjc private var borderColors: [Int: NSColor] = [:]
    private var background: NSColor?
    private var alignment = NSTextBlock.VerticalAlignment.topAlignment

    /// A block with nothing set.
    @objc override init() { super.init() }

    @nonobjc private final func key(_ layer: NSTextBlock.Layer, _ edge: Int) -> Int { (layer.rawValue + 1) * 4 + edge }

    @objc(setValue:type:forDimension:) func setValue(_ value: CGFloat, type: NSTextBlock.ValueType, for dimension: NSTextBlock.Dimension) {
        dimensions[dimension.rawValue] = BlockValue(value: value, type: type)
    }
    @objc(valueForDimension:) func value(for dimension: NSTextBlock.Dimension) -> CGFloat { dimensions[dimension.rawValue]?.value ?? 0 }
    @objc(valueTypeForDimension:) func valueType(for dimension: NSTextBlock.Dimension) -> NSTextBlock.ValueType {
        dimensions[dimension.rawValue]?.type ?? .absoluteValueType
    }

    /// The content width is the width dimension.
    @objc(setContentWidth:type:) func setContentWidth(_ contentWidth: CGFloat, type: NSTextBlock.ValueType) { setValue(contentWidth, type: type, for: .width) }
    @objc var contentWidth: CGFloat { value(for: .width) }
    @objc var contentWidthValueType: NSTextBlock.ValueType { valueType(for: .width) }

    @objc(setWidth:type:forLayer:) func setWidth(_ width: CGFloat, type: NSTextBlock.ValueType, for layer: NSTextBlock.Layer) {
        for edge in 0..<4 { widths[key(layer, edge)] = BlockValue(value: width, type: type) }
    }
    @objc(setWidth:type:forLayer:rectEdge:) func setWidth(_ width: CGFloat, type: NSTextBlock.ValueType, for layer: NSTextBlock.Layer, rectEdge: CGRectEdge) {
        widths[key(layer, Int(rectEdge.rawValue))] = BlockValue(value: width, type: type)
    }
    @objc(widthForLayer:rectEdge:) func width(for layer: NSTextBlock.Layer, rectEdge: CGRectEdge) -> CGFloat { widths[key(layer, Int(rectEdge.rawValue))]?.value ?? 0 }
    @objc(widthValueTypeForLayer:rectEdge:) func widthValueType(for layer: NSTextBlock.Layer, rectEdge: CGRectEdge) -> NSTextBlock.ValueType {
        widths[key(layer, Int(rectEdge.rawValue))]?.type ?? .absoluteValueType
    }
    @objc(widthForLayer:edge:) func width(for layer: NSTextBlock.Layer, edge: NSRectEdge) -> CGFloat { widths[key(layer, Int(edge.rawValue))]?.value ?? 0 }
    @objc(setWidth:type:forLayer:edge:) func setWidth(_ val: CGFloat, type: NSTextBlock.ValueType, for layer: NSTextBlock.Layer, edge: NSRectEdge) {
        widths[key(layer, Int(edge.rawValue))] = BlockValue(value: val, type: type)
    }
    @objc(widthValueTypeForLayer:edge:) func widthValueType(for layer: NSTextBlock.Layer, edge: NSRectEdge) -> NSTextBlock.ValueType {
        widths[key(layer, Int(edge.rawValue))]?.type ?? .absoluteValueType
    }

    @objc var verticalAlignment: NSTextBlock.VerticalAlignment { get { alignment } set { alignment = newValue } }
    @objc var backgroundColor: NSColor? { get { background } set { background = newValue } }

    @objc(setBorderColor:) func setBorderColor(_ color: NSColor?) { for edge in 0..<4 { borderColors[edge] = color } }
    @objc(setBorderColor:rectEdge:) func setBorderColor(_ borderColor: NSColor?, rectEdge: CGRectEdge) { borderColors[Int(rectEdge.rawValue)] = borderColor }
    @objc(borderColorForRectEdge:) func borderColor(for rectEdge: CGRectEdge) -> NSColor? { borderColors[Int(rectEdge.rawValue)] }
    @objc(setBorderColor:forEdge:) func setBorderColor(_ color: NSColor?, for edge: NSRectEdge) { borderColors[Int(edge.rawValue)] = color }
    @objc(borderColorForEdge:) func borderColor(for edge: NSRectEdge) -> NSColor? { borderColors[Int(edge.rawValue)] }

    /// The width of a layer on an edge in points: a percentage is of the width of the rectangle.
    @nonobjc final func points(_ layer: NSTextBlock.Layer, _ edge: Int, of whole: CGFloat) -> CGFloat {
        guard let width = widths[key(layer, edge)] else { return 0 }
        return width.type == .percentageValueType ? width.value * whole / 100 : width.value
    }

    /// The total of padding, border and margin on an edge.
    @nonobjc final func inset(_ edge: Int, of whole: CGFloat) -> CGFloat {
        points(.padding, edge, of: whole) + points(.border, edge, of: whole) + points(.margin, edge, of: whole)
    }

    /// The content rectangle: from the starting point to the far edges of the rectangle, inside the layers, as wide as the content width when one is set.
    @objc(rectForLayoutAtPoint:inRect:textContainer:characterRange:) func rectForLayout(at startingPoint: NSPoint, in rect: NSRect, textContainer: NSTextContainer, characterRange charRange: NSRange) -> NSRect {
        let whole = rect.width
        let x = startingPoint.x + inset(0, of: whole)
        let y = startingPoint.y + inset(1, of: whole)
        var width = max(0, rect.maxX - inset(2, of: whole) - x)
        if let content = dimensions[NSTextBlock.Dimension.width.rawValue] {
            width = content.type == .percentageValueType ? content.value * whole / 100 : content.value
        }
        return NSRect(x: x, y: y, width: width, height: max(0, rect.maxY - inset(3, of: whole) - y))
    }

    /// The content rectangle grown by the layers on each edge.
    @objc(boundsRectForContentRect:inRect:textContainer:characterRange:) func boundsRect(forContentRect contentRect: NSRect, in rect: NSRect, textContainer: NSTextContainer, characterRange charRange: NSRange) -> NSRect {
        let whole = rect.width
        let (left, top, right, bottom) = (inset(0, of: whole), inset(1, of: whole), inset(2, of: whole), inset(3, of: whole))
        return NSRect(x: contentRect.minX - left, y: contentRect.minY - top, width: contentRect.width + left + right, height: contentRect.height + top + bottom)
    }

    /// Fills the area inside the margin with the background, then each border with its color.
    @objc(drawBackgroundWithFrame:inView:characterRange:layoutManager:) func drawBackground(withFrame frameRect: NSRect, in controlView: NSView?, characterRange charRange: NSRange, layoutManager: NSLayoutManager) {
        let whole = frameRect.width
        let box = NSRect(x: frameRect.minX + points(.margin, 0, of: whole), y: frameRect.minY + points(.margin, 1, of: whole),
                         width: frameRect.width - points(.margin, 0, of: whole) - points(.margin, 2, of: whole),
                         height: frameRect.height - points(.margin, 1, of: whole) - points(.margin, 3, of: whole))
        if let background {
            background.setFill()
            NSBezierPath.fill(box)
        }
        let edges: [(Int, NSRect)] = [
            (0, NSRect(x: box.minX, y: box.minY, width: points(.border, 0, of: whole), height: box.height)),
            (1, NSRect(x: box.minX, y: box.minY, width: box.width, height: points(.border, 1, of: whole))),
            (2, NSRect(x: box.maxX - points(.border, 2, of: whole), y: box.minY, width: points(.border, 2, of: whole), height: box.height)),
            (3, NSRect(x: box.minX, y: box.maxY - points(.border, 3, of: whole), width: box.width, height: points(.border, 3, of: whole))),
        ]
        for (edge, strip) in edges where strip.width > 0 && strip.height > 0 {
            guard let color = borderColors[edge] else { continue }
            color.setFill()
            NSBezierPath.fill(strip)
        }
    }

    /// Blocks are compared by identity, so a copy is the block itself.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }
}

@objc @implementation
extension NSTextTableBlock {
    private var owner: NSTextTable
    private var row: Int
    private var rows: Int
    private var column: Int
    private var columns: Int

    /// A cell of the table at the row and column, with its spans.
    @objc(initWithTable:startingRow:rowSpan:startingColumn:columnSpan:) init(table: NSTextTable, startingRow row: Int, rowSpan: Int, startingColumn column: Int, columnSpan: Int) {
        owner = table
        self.row = row
        rows = rowSpan
        self.column = column
        columns = columnSpan
        super.init()
    }

    @objc var table: NSTextTable { owner }
    @objc var startingRow: Int { row }
    @objc var rowSpan: Int { rows }
    @objc var startingColumn: Int { column }
    @objc var columnSpan: Int { columns }

    /// The table lays the cell out.
    @objc(rectForLayoutAtPoint:inRect:textContainer:characterRange:) public override func rectForLayout(at startingPoint: NSPoint, in rect: NSRect, textContainer: NSTextContainer, characterRange charRange: NSRange) -> NSRect {
        owner.rect(for: self, layoutAt: startingPoint, in: rect, textContainer: textContainer, characterRange: charRange)
    }
}

@objc @implementation
extension NSTextTable {
    private var columnCount = 0
    private var algorithm = NSTextTable.LayoutAlgorithm.automaticLayoutAlgorithm
    private var collapses = false
    private var hidesEmpty = false

    @objc var numberOfColumns: Int { get { columnCount } set { columnCount = newValue } }
    @objc var layoutAlgorithm: NSTextTable.LayoutAlgorithm { get { algorithm } set { algorithm = newValue } }
    @objc var collapsesBorders: Bool { get { collapses } set { collapses = newValue } }
    @objc var hidesEmptyCells: Bool { get { hidesEmpty } set { hidesEmpty = newValue } }

    /// A cell's content rectangle: its share of the table's width by columns, inside the cell's own layers.
    @objc(rectForBlock:layoutAtPoint:inRect:textContainer:characterRange:) func rect(for block: NSTextTableBlock, layoutAt startingPoint: NSPoint, in rect: NSRect, textContainer: NSTextContainer, characterRange charRange: NSRange) -> NSRect {
        let count = CGFloat(max(columnCount, block.startingColumn + block.columnSpan, 1))
        let tableWidth = rect.width - inset(0, of: rect.width) - inset(2, of: rect.width)
        let columnWidth = tableWidth / count
        let cellX = rect.minX + inset(0, of: rect.width) + columnWidth * CGFloat(block.startingColumn)
        let cellWidth = columnWidth * CGFloat(max(block.columnSpan, 1))
        let x = cellX + block.inset(0, of: cellWidth)
        let y = startingPoint.y + block.inset(1, of: cellWidth)
        return NSRect(x: x, y: y, width: max(0, cellWidth - block.inset(0, of: cellWidth) - block.inset(2, of: cellWidth)),
                      height: max(0, rect.maxY - y - block.inset(3, of: cellWidth)))
    }

    /// A cell's rectangle around its content.
    @objc(boundsRectForBlock:contentRect:inRect:textContainer:characterRange:) func boundsRect(for block: NSTextTableBlock, contentRect: NSRect, in rect: NSRect, textContainer: NSTextContainer, characterRange charRange: NSRange) -> NSRect {
        block.boundsRect(forContentRect: contentRect, in: rect, textContainer: textContainer, characterRange: charRange)
    }

    /// Draws a cell's background and borders.
    @objc(drawBackgroundForBlock:withFrame:inView:characterRange:layoutManager:) func drawBackground(for block: NSTextTableBlock, withFrame frameRect: NSRect, in controlView: NSView, characterRange charRange: NSRange, layoutManager: NSLayoutManager) {
        block.drawBackground(withFrame: frameRect, in: controlView, characterRange: charRange, layoutManager: layoutManager)
    }
}
#endif
