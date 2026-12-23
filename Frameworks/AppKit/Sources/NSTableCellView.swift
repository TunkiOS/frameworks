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

    /// Makes a cell view from an archive, with the text field and image view it names.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        textField = coder.decodeObject(forKey: "NSTableCellViewTextField") as? NSTextField
        imageView = coder.decodeObject(forKey: "NSTableCellViewImageView") as? NSImageView
    }
    /// Makes a cell view with the frame.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) { super.init(frame: frameRect) }
    /// Makes a cell view with an empty frame.
    @objc override init() { super.init() }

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

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeTableCellViewState(coder)
    }
}
#endif
