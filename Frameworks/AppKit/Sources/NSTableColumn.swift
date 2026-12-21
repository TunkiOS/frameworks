#if os(macOS)
import Foundation

// A column of a table. Its width stays between its limits; a table's rects
// follow the widths.

@objc @implementation
extension NSTableColumn {
    private var columnIdentifier = NSUserInterfaceItemIdentifier("")
    @objc weak var tableView: NSTableView?
    private var columnWidth: CGFloat = 100
    private var columnMin: CGFloat = 10
    private var columnMax = CGFloat(Float.greatestFiniteMagnitude)
    private var columnTitle = "Field"
    private var columnEditable = true
    private var columnHidden = false
    private var columnResizing = NSTableColumn.ResizingOptions([.autoresizingMask, .userResizingMask])
    private var columnTip: String?
    private var columnSort: NSSortDescriptor?

    /// Makes a column with the identifier.
    @objc(initWithIdentifier:) init(identifier: NSUserInterfaceItemIdentifier) {
        super.init()
        columnIdentifier = identifier
    }

    /// Makes a column with an empty identifier.
    @objc override init() { super.init() }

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
            columnWidth = min(max(newValue, columnMin), columnMax)
            tableView?.needsDisplay = true
        }
    }

    /// The least width; a narrower column grows to it.
    @objc var minWidth: CGFloat {
        get { columnMin }
        set { columnMin = newValue; if columnWidth < newValue { columnWidth = newValue } }
    }

    /// The greatest width; a wider column shrinks to it.
    @objc var maxWidth: CGFloat {
        get { columnMax }
        set { columnMax = newValue; if columnWidth > newValue { columnWidth = newValue } }
    }

    /// The header title.
    @objc var title: String {
        get { columnTitle }
        set { columnTitle = newValue }
    }

    /// Whether cells may be edited.
    @objc(editable) var isEditable: Bool {
        @objc(isEditable) get { columnEditable }
        set { columnEditable = newValue }
    }

    /// Whether the column is left out.
    @objc(hidden) var isHidden: Bool {
        @objc(isHidden) get { columnHidden }
        set { columnHidden = newValue; tableView?.needsDisplay = true }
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
#endif
