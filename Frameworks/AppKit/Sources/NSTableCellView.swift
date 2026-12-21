#if os(macOS)
import Foundation

// A view-based table's cell: its text field and image view, which show its
// object value as the app sets them up.

@objc @implementation
extension NSTableCellView {
    private var cellObject: Any?
    private var cellStyle = NSView.BackgroundStyle.normal
    private var cellRowSize = NSTableView.RowSizeStyle.custom
    @objc unowned(unsafe) var textField: NSTextField?
    @objc unowned(unsafe) var imageView: NSImageView?

    /// The value.
    @objc var objectValue: Any? {
        get { cellObject }
        set { cellObject = newValue }
    }

    /// The background style; the cells of the controls inside take it too, to draw light on an emphasized background.
    @objc var backgroundStyle: NSView.BackgroundStyle {
        get { cellStyle }
        set {
            cellStyle = newValue
            var pending = subviews
            while let view = pending.popLast() {
                if let control = view as? NSControl, let cell = control.cell, cell.backgroundStyle != newValue { cell.backgroundStyle = newValue }
                pending.append(contentsOf: view.subviews)
            }
        }
    }

    /// The row size style.
    /// QUIRK: a new cell view's row size style is custom; observed on macOS 27.0.1 through NSTableCellView.rowSizeStyle, pinned by TableTests.
    @objc var rowSizeStyle: NSTableView.RowSizeStyle {
        get { cellRowSize }
        set { cellRowSize = newValue }
    }

    /// Nothing to reset.
    @objc public override func prepareForReuse() {}

    /// No drag image parts.
    @objc var draggingImageComponents: [NSDraggingImageComponent] { [] }
}
#endif
