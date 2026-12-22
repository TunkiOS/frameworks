import Foundation

// Text blocks and tables keep their sizes, widths, colors and cells so they
// read back, and give the rectangles the text system asks for: the content
// inside the padding, border and margin. The defaults were checked on Mac
// Catalyst 27.0 and are pinned by TextKitTests; the archive form was read
// from AppKit's blocks (macOS 27.0.1).

/// A value and whether it is in points or a percentage.
private struct BlockValue {
    var value: CGFloat
    var type: NSTextBlock.ValueType
}

@objc @implementation
extension NSTextBlock {
    @nonobjc private var dimensions: [Int: BlockValue] = [:]
    @nonobjc private var widths: [Int: BlockValue] = [:]
    @nonobjc private var borderColors: [Int: UIColor] = [:]
    private var background: UIColor?
    private var alignment = NSTextBlock.VerticalAlignment.top

    /// A block with nothing set.
    @objc override init() { super.init() }

    // Archives, in the form AppKit's blocks take (macOS 27.0.1): each value
    // set is NSParam<n>, n being the dimension's number for sizes and
    // 12 + 4 × layer + edge for widths; NSValueTypes has bit n set for a
    // percentage and the vertical alignment in bits 30 and 31; the border
    // colors are an array of four, a null for an edge with none.

    /// The archive number of a width.
    @nonobjc private static func archiveIndex(width key: Int) -> Int { key + 8 }

    /// Reads the sizes, widths, alignment and colors.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        let types = coder.decodeInteger(forKey: "NSValueTypes")
        func read(_ index: Int) -> BlockValue? {
            let name = "NSParam\(index)"
            guard coder.containsValue(forKey: name) else { return nil }
            return BlockValue(value: CGFloat(coder.decodeDouble(forKey: name)), type: types & (1 << index) != 0 ? .percentage : .absolute)
        }
        for dimension in 0..<8 { if let value = read(dimension) { dimensions[dimension] = value } }
        for key in 0..<12 { if let value = read(NSTextBlock.archiveIndex(width: key)) { widths[key] = value } }
        alignment = NSTextBlock.VerticalAlignment(rawValue: (types >> 30) & 3) ?? .top
        background = coder.decodeObject(of: UIColor.self, forKey: "NSBackgroundColor")
        if let colors = coder.decodeObject(of: [NSArray.self, UIColor.self, NSNull.self], forKey: "NSBorderColors") as? [Any] {
            for (edge, color) in colors.prefix(4).enumerated() { if let color = color as? UIColor { borderColors[edge] = color } }
        }
        super.init()
    }

    /// Writes what is set.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        var types = Int(alignment.rawValue) << 30
        func write(_ value: BlockValue, at index: Int) {
            coder.encode(Double(value.value), forKey: "NSParam\(index)")
            if value.type == .percentage { types |= 1 << index }
        }
        for (dimension, value) in dimensions { write(value, at: dimension) }
        for (key, value) in widths { write(value, at: NSTextBlock.archiveIndex(width: key)) }
        coder.encode(types, forKey: "NSValueTypes")
        if let background { coder.encode(background, forKey: "NSBackgroundColor") }
        if !borderColors.isEmpty {
            coder.encode((0..<4).map { borderColors[$0] ?? NSNull() } as NSArray, forKey: "NSBorderColors")
        }
    }

    /// Blocks archive securely.
    @objc class var supportsSecureCoding: Bool { true }

    @nonobjc private final func key(_ layer: NSTextBlock.Layer, _ edge: Int) -> Int { (layer.rawValue + 1) * 4 + edge }

    @objc(setValue:type:forDimension:) func setValue(_ value: CGFloat, type: NSTextBlock.ValueType, for dimension: NSTextBlock.Dimension) {
        dimensions[dimension.rawValue] = BlockValue(value: value, type: type)
    }
    @objc(valueForDimension:) func value(for dimension: NSTextBlock.Dimension) -> CGFloat { dimensions[dimension.rawValue]?.value ?? 0 }
    @objc(valueTypeForDimension:) func valueType(for dimension: NSTextBlock.Dimension) -> NSTextBlock.ValueType {
        dimensions[dimension.rawValue]?.type ?? .absolute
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
        widths[key(layer, Int(rectEdge.rawValue))]?.type ?? .absolute
    }

    @objc var verticalAlignment: NSTextBlock.VerticalAlignment { get { alignment } set { alignment = newValue } }
    @objc var backgroundColor: UIColor? { get { background } set { background = newValue } }

    @objc(setBorderColor:) func setBorderColor(_ color: UIColor?) { for edge in 0..<4 { borderColors[edge] = color } }
    @objc(setBorderColor:rectEdge:) func setBorderColor(_ borderColor: UIColor?, rectEdge: CGRectEdge) { borderColors[Int(rectEdge.rawValue)] = borderColor }
    @objc(borderColorForRectEdge:) func borderColor(for rectEdge: CGRectEdge) -> UIColor? { borderColors[Int(rectEdge.rawValue)] }

    /// The width of a layer on an edge in points: a percentage is of the width of the rectangle.
    @nonobjc final func points(_ layer: NSTextBlock.Layer, _ edge: Int, of whole: CGFloat) -> CGFloat {
        guard let width = widths[key(layer, edge)] else { return 0 }
        return width.type == .percentage ? width.value * whole / 100 : width.value
    }

    /// The total of padding, border and margin on an edge.
    @nonobjc final func inset(_ edge: Int, of whole: CGFloat) -> CGFloat {
        points(.padding, edge, of: whole) + points(.border, edge, of: whole) + points(.margin, edge, of: whole)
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

    /// Reads the table and the cell's place, then the block's settings.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        guard let table = coder.decodeObject(of: NSTextTable.self, forKey: "NSTable") else { return nil }
        owner = table
        row = coder.decodeInteger(forKey: "NSRowNum")
        rows = coder.decodeInteger(forKey: "NSRowSpan")
        column = coder.decodeInteger(forKey: "NSColNum")
        columns = coder.decodeInteger(forKey: "NSColSpan")
        super.init(coder: coder)
    }

    /// Writes the block's settings, then the table and the cell's place.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(owner, forKey: "NSTable")
        coder.encode(row, forKey: "NSRowNum")
        coder.encode(rows, forKey: "NSRowSpan")
        coder.encode(column, forKey: "NSColNum")
        coder.encode(columns, forKey: "NSColSpan")
    }

    /// Cells archive securely.
    @objc public override class var supportsSecureCoding: Bool { true }

    @objc var table: NSTextTable { owner }
    @objc var startingRow: Int { row }
    @objc var rowSpan: Int { rows }
    @objc var startingColumn: Int { column }
    @objc var columnSpan: Int { columns }
}

@objc @implementation
extension NSTextTable {
    private var columnCount = 0
    private var algorithm = NSTextTable.LayoutAlgorithm.automatic
    private var collapses = false
    private var hidesEmpty = false

    /// A table with no columns.
    @objc public override init() { super.init() }

    /// Reads the block's settings, the column count and the flags: 1 collapses borders, 2 hides empty cells, 4 is the fixed layout, as AppKit's table writes them (macOS 27.0.1).
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        columnCount = coder.decodeInteger(forKey: "NSNumCols")
        let flags = coder.decodeInteger(forKey: "NSTableFlags")
        collapses = flags & 1 != 0
        hidesEmpty = flags & 2 != 0
        algorithm = flags & 4 != 0 ? .fixed : .automatic
        super.init(coder: coder)
    }

    /// Writes the block's settings, the column count and the flags.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(columnCount, forKey: "NSNumCols")
        coder.encode((collapses ? 1 : 0) | (hidesEmpty ? 2 : 0) | (algorithm == .fixed ? 4 : 0), forKey: "NSTableFlags")
    }

    /// Tables archive securely.
    @objc public override class var supportsSecureCoding: Bool { true }

    @objc var numberOfColumns: Int { get { columnCount } set { columnCount = newValue } }
    @objc var layoutAlgorithm: NSTextTable.LayoutAlgorithm { get { algorithm } set { algorithm = newValue } }
    @objc var collapsesBorders: Bool { get { collapses } set { collapses = newValue } }
    @objc var hidesEmptyCells: Bool { get { hidesEmpty } set { hidesEmpty = newValue } }

}
