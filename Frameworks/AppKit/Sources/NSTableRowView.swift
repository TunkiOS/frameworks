#if os(macOS)
import AppKitPrivate
import Foundation

// A row of a view-based table: its cell views side by side, and the
// selection behind them.

/// What a row view knows of its table: the table, its row and its cell views.
final class RowViewState {
    weak var tableView: NSTableView?
    var row = -1
    var cellViews: [NSView] = []
    var nextSelected: Bool?
    var previousSelected: Bool?
}

@objc @implementation
extension NSTableRowView {
    private final var rowState = RowViewState()
    private var rowHighlight = NSTableView.SelectionHighlightStyle.regular
    private var rowEmphasized = false
    private var rowGroup = false
    private var rowSelected = false
    private var rowFloating = false
    private var rowDropTarget = false
    private var rowDropIndentation: CGFloat = 0
    private var rowBackground: NSColor?
    private var rowFeedback = NSTableView.DraggingDestinationFeedbackStyle.regular

    /// A row is laid out from the top.
    @objc(flipped) public override var isFlipped: Bool { @objc(isFlipped) get { true } }

    /// The table's highlight style, or the row's own outside a table.
    @objc var selectionHighlightStyle: NSTableView.SelectionHighlightStyle {
        get { rowState.tableView?.selectionHighlightStyle ?? rowHighlight }
        set { rowHighlight = newValue; needsDisplay = true }
    }
    /// Whether the selection is emphasized.
    /// QUIRK: a new row view is not emphasized, and its interior is drawn normally until it is both selected and emphasized; observed on macOS 27.0.1 through NSTableRowView.isEmphasized and interiorBackgroundStyle, pinned by TableTests.
    @objc(emphasized) var isEmphasized: Bool {
        @objc(isEmphasized) get { rowEmphasized }
        set { rowEmphasized = newValue; updateBackgroundStyle(); needsDisplay = true }
    }
    /// Whether the row is a group row.
    @objc(groupRowStyle) var isGroupRowStyle: Bool {
        @objc(isGroupRowStyle) get { rowGroup }
        set { rowGroup = newValue; needsDisplay = true }
    }
    /// Whether the row is selected.
    @objc(selected) var isSelected: Bool {
        @objc(isSelected) get { rowSelected }
        set { rowSelected = newValue; updateBackgroundStyle(); needsDisplay = true }
    }
    /// Whether the row above is selected: as set, else as the table says.
    @objc(previousRowSelected) var isPreviousRowSelected: Bool {
        @objc(isPreviousRowSelected) get { rowState.previousSelected ?? rowState.tableView?.isRowSelected(rowState.row - 1) ?? false }
        set { rowState.previousSelected = newValue; needsDisplay = true }
    }
    /// Whether the row below is selected: as set, else as the table says.
    @objc(nextRowSelected) var isNextRowSelected: Bool {
        @objc(isNextRowSelected) get { rowState.nextSelected ?? rowState.tableView?.isRowSelected(rowState.row + 1) ?? false }
        set { rowState.nextSelected = newValue; needsDisplay = true }
    }
    /// Whether the row floats.
    @objc(floating) var isFloating: Bool {
        @objc(isFloating) get { rowFloating }
        set { rowFloating = newValue }
    }
    /// Whether the row is a drop target.
    @objc(targetForDropOperation) var isTargetForDropOperation: Bool {
        @objc(isTargetForDropOperation) get { rowDropTarget }
        set { rowDropTarget = newValue; needsDisplay = true }
    }
    /// The drop indicator's indentation.
    @objc var indentationForDropOperation: CGFloat {
        get { rowDropIndentation }
        set { rowDropIndentation = newValue }
    }
    /// Emphasized on an emphasized selection, else normal.
    @objc var interiorBackgroundStyle: NSView.BackgroundStyle {
        TableRowStyle.interiorIsEmphasized(selected: rowSelected, emphasized: rowEmphasized, highlightStyle: selectionHighlightStyle.rawValue) ? .emphasized : .normal
    }
    /// The background color.
    /// QUIRK: a new row view's background color is nil; observed on macOS 27.0.1 through NSTableRowView.backgroundColor, pinned by TableTests.
    @objc var backgroundColor: NSColor? {
        get { rowBackground }
        set { rowBackground = newValue; needsDisplay = true }
    }

    /// How the row shows that it is the target of a drop.
    /// QUIRK: a new row view's style is regular whatever its table's style; observed on macOS 27.0.1 through NSTableRowView.draggingDestinationFeedbackStyle, pinned by ListControlTests.
    @objc var draggingDestinationFeedbackStyle: NSTableView.DraggingDestinationFeedbackStyle {
        get { rowFeedback }
        set { rowFeedback = newValue; needsDisplay = true }
    }

    /// The cell view of a column.
    @objc(viewAtColumn:) func view(atColumn column: Int) -> Any? {
        rowState.cellViews.indices.contains(column) ? rowState.cellViews[column] : nil
    }
    /// The number of cell views.
    @objc var numberOfColumns: Int { rowState.cellViews.count }

    /// The background, the selection, and an outline's disclosure triangle.
    @objc(drawRect:) public override func draw(_ dirtyRect: NSRect) {
        drawBackground(in: dirtyRect)
        if rowSelected, selectionHighlightStyle != .none { drawSelection(in: dirtyRect) }
        rowState.tableView?.tableModel.queries.drawTriangle(row: rowState.row, in: NSRect(origin: .zero, size: frame.size), light: rowSelected && rowEmphasized)
    }

    /// The background color, or a band behind a group row outside a sidebar.
    @objc(drawBackgroundInRect:) func drawBackground(in dirtyRect: NSRect) {
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        if let rowBackground {
            rowBackground.setFill()
            dirtyRect.fill()
        } else if rowGroup, rowState.tableView?.isSourceList != true {
            NSColor(white: 0.95, alpha: 1).setFill()
            bounds.fill()
        }
    }

    /// The selection: across the row, or in a sidebar a rounded bar inside it.
    @objc(drawSelectionInRect:) func drawSelection(in dirtyRect: NSRect) {
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        (rowEmphasized ? NSColor.selectedContentBackgroundColor : NSColor.unemphasizedSelectedContentBackgroundColor).setFill()
        let sidebar = rowState.tableView?.isSourceList == true
        let rect = sidebar ? bounds.insetBy(dx: 10, dy: 1) : bounds
        NSBezierPath(roundedRect: rect, xRadius: sidebar ? 5 : 0, yRadius: sidebar ? 5 : 0).fill()
    }

    /// No separator is drawn.
    @objc(drawSeparatorInRect:) func drawSeparator(in dirtyRect: NSRect) {}
    /// No drop feedback is drawn.
    @objc(drawDraggingDestinationFeedbackInRect:) func drawDraggingDestinationFeedback(in dirtyRect: NSRect) {}
}

extension NSTableRowView {
    /// The table the row is in.
    @nonobjc var tableView: NSTableView? {
        get { rowState.tableView }
        set { rowState.tableView = newValue }
    }
    /// The row.
    @nonobjc var row: Int {
        get { rowState.row }
        set { rowState.row = newValue }
    }
    /// The cell views, by shown column.
    @nonobjc var cellViews: [NSView] {
        get { rowState.cellViews }
        set { rowState.cellViews = newValue }
    }

    /// The cell views draw light text on an emphasized selection, which the table's focus decides.
    @nonobjc func updateBackgroundStyle() {
        if let tableView = rowState.tableView { rowEmphasized = tableView.drawsEmphasized }
        let style = interiorBackgroundStyle
        for cell in rowState.cellViews {
            if let cellView = cell as? NSTableCellView {
                cellView.backgroundStyle = style
            } else if let control = cell as? NSControl {
                control.cell?.backgroundStyle = style
            }
        }
    }
}

extension NSTableView {
    /// Whether the table draws as a sidebar: the source list style, or its highlight.
    @nonobjc var isSourceList: Bool { effectiveStyle == .sourceList || selectionHighlightStyle == .sourceList }
}
#endif
