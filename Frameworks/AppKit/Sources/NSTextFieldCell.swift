#if os(macOS)
import Foundation

// The cell of a text field: the colors of the text and the background, whether
// the background is drawn, the placeholder and the bezel.
@objc @implementation
extension NSTextFieldCell {
    private var fieldTextColor: NSColor? = NSColor.controlTextColor
    private var fieldBackgroundColor: NSColor? = NSColor.textBackgroundColor
    private var fieldDrawsBackground = false
    private var fieldPlaceholder: String?
    private var fieldBezelStyle = NSTextField.BezelStyle.squareBezel
    private var fieldAttributedPlaceholder: NSAttributedString?
    private var fieldInputLocales: [String]?
    private var fieldMarkedTextNotices = false

    /// Makes a cell holding "Field": a text cell that cannot be edited or selected.
    /// QUIRK: a plain text field cell holds the string "Field"; observed on macOS 27.0.1, pinned by TextFieldTests.
    @objc override init() {
        super.init(textCell: "Field")
        tag = 0
    }

    /// Makes a cell holding the string.
    @objc(initTextCell:) override init(textCell string: String) {
        super.init(textCell: string)
    }

    /// Makes a cell for the image.
    @objc(initImageCell:) override init(imageCell image: NSImage?) {
        super.init(imageCell: image)
    }

    /// The text color.
    @objc var textColor: NSColor? {
        get { fieldTextColor }
        set { fieldTextColor = newValue }
    }
    /// The background color.
    @objc var backgroundColor: NSColor? {
        get { fieldBackgroundColor }
        set { fieldBackgroundColor = newValue }
    }
    /// Whether the background is drawn.
    @objc var drawsBackground: Bool {
        get { fieldDrawsBackground }
        set { fieldDrawsBackground = newValue }
    }
    @objc(setWantsNotificationForMarkedText:) func setWantsNotificationForMarkedText(_ flag: Bool) { fieldMarkedTextNotices = flag }

    /// The placeholder.
    @objc var placeholderString: String? {
        get { fieldPlaceholder }
        set { fieldPlaceholder = newValue }
    }
    /// The bezel style.
    @objc var bezelStyle: NSTextField.BezelStyle {
        get { fieldBezelStyle }
        set { fieldBezelStyle = newValue }
    }

    /// The attributed placeholder.
    @objc var placeholderAttributedString: NSAttributedString? {
        get { fieldAttributedPlaceholder }
        set { fieldAttributedPlaceholder = newValue }
    }
    /// The locales allowed while editing; kept, as input sources are not switched here.
    @objc var allowedInputSourceLocales: [String]? {
        get { fieldInputLocales }
        set { fieldInputLocales = newValue }
    }

    /// Makes a text field cell from an archive: the cell, then its colors, background and placeholder.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init(coder: coder)
        applyArchivedTextFieldState(coder)
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeTextFieldCellState(coder)
    }
}
#endif
