#if os(macOS)
import AppKitPrivate
import Foundation

// A column of a table. Its width stays between its limits; a table's rects
// follow the widths. Its header cell holds the title, and its data cell
// draws the rows of a cell-based table.

@objc @implementation
extension NSTableColumn {
    private var columnIdentifier = NSUserInterfaceItemIdentifier("")
    @objc weak var tableView: NSTableView?
    private var columnWidth: CGFloat = 100
    private var columnMin: CGFloat = 10
    private var columnMax = CGFloat(Float.greatestFiniteMagnitude)
    private var columnEditable = true
    private var columnHidden = false
    private var columnResizing = NSTableColumn.ResizingOptions([.autoresizingMask, .userResizingMask])
    private var columnTip: String?
    private var columnSort: NSSortDescriptor?
    private var columnHeaderCell = NSTableColumn.makeHeaderCell()
    private var columnDataCell: Any = NSTableColumn.makeDataCell()

    /// Makes a column with the identifier.
    @objc(initWithIdentifier:) init(identifier: NSUserInterfaceItemIdentifier) {
        super.init()
        columnIdentifier = identifier
    }

    /// Makes a column with an empty identifier.
    @objc override init() { super.init() }

    /// Makes a column from an archive; anything missing keeps a new column's value.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init()
        if let identifier = coder.decodeObject(forKey: "NSIdentifier") as? String { columnIdentifier = NSUserInterfaceItemIdentifier(identifier) }
        if coder.containsValue(forKey: "NSWidth") { columnWidth = CGFloat(coder.decodeDouble(forKey: "NSWidth")) }
        if coder.containsValue(forKey: "NSMinWidth") { columnMin = CGFloat(coder.decodeDouble(forKey: "NSMinWidth")) }
        if coder.containsValue(forKey: "NSMaxWidth") { columnMax = CGFloat(coder.decodeDouble(forKey: "NSMaxWidth")) }
        if let header = coder.decodeObject(forKey: "NSHeaderCell") as? NSTableHeaderCell { columnHeaderCell = header }
        if let data = coder.decodeObject(forKey: "NSDataCell") as? NSCell { columnDataCell = data }
        if coder.containsValue(forKey: "NSResizingMask") { columnResizing = NSTableColumn.ResizingOptions(rawValue: UInt(coder.decodeInteger(forKey: "NSResizingMask"))) }
        columnHidden = coder.decodeBool(forKey: "NSHidden")
        columnEditable = coder.decodeBool(forKey: "NSIsEditable")
        columnSort = coder.decodeObject(forKey: "NSSortDescriptorPrototype") as? NSSortDescriptor
        columnTip = coder.decodeObject(forKey: "NSHeaderToolTip") as? String
        tableView = coder.decodeObject(forKey: "NSTableView") as? NSTableView
    }

    /// Archives the column under the keys the initializer above reads.
    ///
    /// QUIRK: the hidden flag, the editable flag, the tool tip and the sort prototype are written only
    /// when set, and NSIsResizeable is written while the column resizes at all; observed on macOS
    /// 27.0.1 by archiving NSTableColumn with NSKeyedArchiver, pinned by ListControlTests.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(columnIdentifier.rawValue, forKey: "NSIdentifier")
        coder.encode(Double(columnWidth), forKey: "NSWidth")
        coder.encode(Double(columnMin), forKey: "NSMinWidth")
        coder.encode(Double(columnMax), forKey: "NSMaxWidth")
        coder.encode(headerCell, forKey: "NSHeaderCell")
        coder.encode(dataCell, forKey: "NSDataCell")
        coder.encode(Int(columnResizing.rawValue), forKey: "NSResizingMask")
        if !columnResizing.isEmpty { coder.encode(true, forKey: "NSIsResizeable") }
        if columnHidden { coder.encode(true, forKey: "NSHidden") }
        if columnEditable { coder.encode(true, forKey: "NSIsEditable") }
        if let columnTip { coder.encode(columnTip, forKey: "NSHeaderToolTip") }
        if let columnSort { coder.encode(columnSort, forKey: "NSSortDescriptorPrototype") }
        if let tableView { coder.encodeConditionalObject(tableView, forKey: "NSTableView") }
    }

    /// The identifier.
    @objc var identifier: NSUserInterfaceItemIdentifier {
        get { columnIdentifier }
        set { columnIdentifier = newValue }
    }

    /// The width, between the limits.
    /// QUIRK: a new column is 100 wide between 10 and the largest float, titled "Field", editable, and resizes both with the table and by the user; observed on macOS 27.0.1 through NSTableColumn, pinned by TableTests.
    @objc var width: CGFloat {
        get { columnWidth }
        set {
            let width = min(max(newValue, columnMin), columnMax)
            guard width != columnWidth else { return }
            columnWidth = width
            tableView?.columnResized()
        }
    }

    /// The least width; a narrower column grows to it.
    @objc var minWidth: CGFloat {
        get { columnMin }
        set { columnMin = newValue; if columnWidth < newValue { width = newValue } }
    }

    /// The greatest width; a wider column shrinks to it.
    @objc var maxWidth: CGFloat {
        get { columnMax }
        set { columnMax = newValue; if columnWidth > newValue { width = newValue } }
    }

    /// The header title: the header cell's string.
    @objc var title: String {
        get { columnHeaderCell.stringValue }
        set {
            columnHeaderCell.stringValue = newValue
            tableView?.headerView?.needsDisplay = true
        }
    }

    /// The header cell.
    /// QUIRK: a new column's header cell is an NSTableHeaderCell titled "Field" in the 11 point system font, and its data cell an NSTextFieldCell holding "Field"; observed on macOS 27.0.1 through NSTableColumn.headerCell and dataCell, pinned by TableTests.
    @objc var headerCell: NSTableHeaderCell {
        get { columnHeaderCell }
        set { columnHeaderCell = newValue; tableView?.headerView?.needsDisplay = true }
    }

    /// The data cell.
    @objc var dataCell: Any {
        get { columnDataCell }
        set { columnDataCell = newValue; tableView?.needsDisplay = true }
    }

    /// The data cell, for every row.
    @objc(dataCellForRow:) func dataCell(forRow row: Int) -> Any { columnDataCell }

    /// Makes the column as wide as its header's title, inside the limits.
    @objc func sizeToFit() { width = columnHeaderCell.cellSize.width }

    /// Whether cells may be edited.
    @objc(editable) var isEditable: Bool {
        @objc(isEditable) get { columnEditable }
        set { columnEditable = newValue }
    }

    /// Whether the column is left out.
    @objc(hidden) var isHidden: Bool {
        @objc(isHidden) get { columnHidden }
        set { columnHidden = newValue; tableView?.tile() }
    }

    /// How the width may change.
    @objc var resizingMask: NSTableColumn.ResizingOptions {
        get { columnResizing }
        set { columnResizing = newValue }
    }

    /// The header's tool tip.
    @objc var headerToolTip: String? {
        get { columnTip }
        set { columnTip = newValue }
    }

    /// The sort an action on the header applies.
    @objc var sortDescriptorPrototype: NSSortDescriptor? {
        get { columnSort }
        set { columnSort = newValue }
    }
}

extension NSTableColumn {
    /// A new column's header cell: "Field" in the 11 point system font.
    @nonobjc static func makeHeaderCell() -> NSTableHeaderCell {
        let cell = NSTableHeaderCell(textCell: "Field")
        cell.font = NSFont.systemFont(ofSize: 11)
        return cell
    }

    /// A new column's data cell: a text cell holding "Field" that draws no bezel or background.
    @nonobjc static func makeDataCell() -> NSTextFieldCell {
        let cell = NSTextFieldCell(textCell: "Field")
        cell.isEditable = false
        cell.isBezeled = false
        cell.drawsBackground = false
        return cell
    }
}
#endif
