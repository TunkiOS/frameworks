#if os(macOS)
import AppKitPrivate
import Foundation

// The columns' titles above a table. A click on one tells the delegate,
// sorts the table by the column's prototype (reversing a sort already by
// its key), and tells the delegate of the click.

@objc @implementation
extension NSTableHeaderView {
    @objc weak var tableView: NSTableView?

    /// Makes a header view from an archive, with the table it is of.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        tableView = coder.decodeObject(forKey: "NSTableView") as? NSTableView
    }
    /// Makes a header view with the frame.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) { super.init(frame: frameRect) }
    /// Makes a header view with an empty frame.
    @objc override init() { super.init() }

    /// No column is dragged.
    @objc var draggedColumn: Int { -1 }
    /// Nothing is dragged.
    @objc var draggedDistance: CGFloat { 0 }
    /// No column is resized.
    @objc var resizedColumn: Int { -1 }

    /// A header is laid out from the top.
    @objc(flipped) public override var isFlipped: Bool { @objc(isFlipped) get { true } }

    /// The column's rectangle across, as high as the header.
    /// QUIRK: a column outside the table gives an empty rectangle that keeps the header's height; observed on macOS 27.0.1 through NSTableHeaderView.headerRect(ofColumn:) giving (0, 0, 0, 28), pinned by TableTests.
    @objc(headerRectOfColumn:) func headerRect(ofColumn column: Int) -> NSRect {
        guard let tableView else { return .zero }
        let spans = tableView.geometry.columnSpans
        guard spans.indices.contains(column) else { return NSRect(x: 0, y: 0, width: 0, height: frame.height) }
        return NSRect(x: spans[column].x, y: 0, width: spans[column].width, height: frame.height)
    }

    /// The table's column under a point.
    @objc(columnAtPoint:) func column(at point: NSPoint) -> Int { tableView?.column(at: point) ?? -1 }

    /// The header's background, its bottom edge, and each shown column's header cell.
    @objc(drawRect:) public override func draw(_ dirtyRect: NSRect) {
        guard let tableView else { return }
        NSGraphicsContext.saveGraphicsState()
        NSColor.headerColor.setFill()
        bounds.fill()
        NSColor.separatorColor.setFill()
        NSRect(x: 0, y: bounds.height - 1, width: bounds.width, height: 1).fill()
        NSGraphicsContext.restoreGraphicsState()
        for (column, span) in zip(tableView.visibleColumns, tableView.geometry.columnSpans) {
            column.headerCell.draw(withFrame: NSRect(x: span.x, y: 0, width: span.width, height: max(0, bounds.height - 1)), in: self)
        }
    }

    /// A click on a column's title: the delegate hears of the mouse down, the table sorts by the column's prototype (reversed when it already sorts by its key), and the delegate hears of the click.
    @objc(mouseDown:) public override func mouseDown(with event: NSEvent) {
        guard let tableView else { return }
        let index = tableView.column(at: convert(event.locationInWindow, from: nil))
        let columns = tableView.visibleColumns
        guard columns.indices.contains(index) else { return }
        let column = columns[index]
        let queries = tableView.tableModel.queries
        queries.mouseDownInHeader(of: column)
        if let prototype = column.sortDescriptorPrototype {
            let current = tableView.sortDescriptors.first
            let reverses = TableHeaderSort.reverses(currentKey: current?.key, prototypeKey: prototype.key)
            tableView.sortDescriptors = [reverses ? (current!.reversedSortDescriptor as! NSSortDescriptor) : prototype]
        }
        queries.didClick(column)
        needsDisplay = true
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeTableHeaderViewState(coder)
    }
}

/// The corner above a table's vertical scroller, which draws the header's background.
@objc(_NSCornerView)
final class TableCornerView: NSView {
    /// The header's color.
    override func draw(_ dirtyRect: NSRect) {
        NSGraphicsContext.saveGraphicsState()
        NSColor.headerColor.setFill()
        bounds.fill()
        NSGraphicsContext.restoreGraphicsState()
    }
}
#endif
