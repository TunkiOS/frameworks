#if os(macOS)
import AppKitPrivate
import Foundation

// A form cell: a title beside an editable field, a cell of a form. Its
// value is the field's text; the title is its own.

@objc @implementation
extension NSFormCell {
    private var formTitle = ""
    private var formTitleWidth: CGFloat = -1
    private var formTitleFont: NSFont?
    private var formTitleAlignment = NSTextAlignment.right
    private var formTitleDirection = NSWritingDirection.natural
    private var formPlaceholder: String?
    private var formAttributedPlaceholder: NSAttributedString?
    private var formPreferredWidth: CGFloat = -1

    /// Makes a form cell titled "Field:".
    /// QUIRK: a form cell made with init is titled "Field:"; observed on macOS 27.0.1, pinned by MatrixTests.
    @objc override init() {
        super.init(textCell: "")
        setUp(title: "Field:")
    }

    /// Makes a form cell with the title and an empty, bezeled, editable field.
    /// QUIRK: the text given is the title, the value stays empty, the field is bezeled and editable and the title is right-aligned; observed on macOS 27.0.1 with NSFormCell(textCell:), pinned by MatrixTests.
    @objc(initTextCell:) override init(textCell string: String?) {
        super.init(textCell: "")
        setUp(title: string ?? "")
    }

    /// Makes a form cell from an archive.
    @objc(initWithCoder:) public required init(coder: NSCoder) { super.init(coder: coder) }

    /// What every form cell has.
    @nonobjc private final func setUp(title: String) {
        formTitle = title
        isBezeled = true
        isEditable = true
    }

    /// The title.
    @objc public override var title: String {
        get { formTitle }
        set { formTitle = newValue }
    }

    /// Opaque when the field is bezeled and there is no title beside it.
    /// QUIRK: a form cell is opaque exactly when it is bezeled and its title is empty; observed on macOS 27.0.1, pinned by CellTests.
    @objc(opaque) public override var isOpaque: Bool { @objc(isOpaque) get { formTitle.isEmpty && isBezeled } }

    /// The title with its font and alignment.
    @objc var attributedTitle: NSAttributedString {
        get {
            let style = NSMutableParagraphStyle()
            style.alignment = formTitleAlignment
            style.baseWritingDirection = formTitleDirection
            return NSAttributedString(string: formTitle, attributes: [.font: titleFont, .paragraphStyle: style])
        }
        set {
            formTitle = newValue.string
            if newValue.length > 0, let font = newValue.attribute(.font, at: 0, effectiveRange: nil) as? NSFont { formTitleFont = font }
        }
    }

    /// The title's measured width with its margin, unless one was set.
    @objc var titleWidth: CGFloat {
        get {
            if formTitleWidth >= 0 { return formTitleWidth }
            let text = (formTitle as NSString).size(withAttributes: [.font: titleFont]).width
            return CGFloat(FormLayout.titleWidth(textWidth: Double(text)))
        }
        set { formTitleWidth = newValue }
    }

    /// The title width, whatever the size.
    @objc(titleWidth:) func titleWidth(_ size: NSSize) -> CGFloat { titleWidth }

    /// The title's font: the cell's font unless set.
    @objc var titleFont: NSFont {
        get { formTitleFont ?? effectiveFont }
        set { formTitleFont = newValue }
    }
    /// The title's alignment; right by default.
    @objc var titleAlignment: NSTextAlignment {
        get { formTitleAlignment }
        set { formTitleAlignment = newValue }
    }
    /// The title's writing direction; natural by default.
    @objc var titleBaseWritingDirection: NSWritingDirection {
        get { formTitleDirection }
        set { formTitleDirection = newValue }
    }
    /// The empty field's text.
    @objc var placeholderString: String? {
        get { formPlaceholder ?? formAttributedPlaceholder?.string }
        set {
            formPlaceholder = newValue
            formAttributedPlaceholder = nil
        }
    }
    /// The empty field's attributed text.
    @objc var placeholderAttributedString: NSAttributedString? {
        get { formAttributedPlaceholder ?? formPlaceholder.map { NSAttributedString(string: $0) } }
        set {
            formAttributedPlaceholder = newValue?.copy() as? NSAttributedString
            formPlaceholder = nil
        }
    }
    /// The field width for layout; -1 by default.
    @objc var preferredTextFieldWidth: CGFloat {
        get { formPreferredWidth }
        set { formPreferredWidth = newValue }
    }

    /// The title, a margin and the value's text.
    @objc public override var cellSize: NSSize {
        let value = (stringValue as NSString).size(withAttributes: [.font: effectiveFont]).width
        return FormLayout.cellSize(titleWidth: Double(titleWidth), valueWidth: Double(value)).size
    }

    /// The title in its width, then the field in the rest.
    @objc(drawWithFrame:inView:) public override func draw(withFrame cellFrame: NSRect, in controlView: NSView) {
        let frame = LayoutRect(cellFrame)
        let width = Double(titleWidth)
        let titleRect = FormLayout.titleRect(in: frame, titleWidth: width).rect
        let title = NSMutableAttributedString(attributedString: attributedTitle)
        title.addAttribute(.foregroundColor, value: displayColor(nil), range: NSRange(location: 0, length: title.length))
        let height = title.size().height
        title.draw(with: NSRect(x: titleRect.minX, y: titleRect.midY - height / 2, width: titleRect.width, height: height), options: [.truncatesLastVisibleLine])
        super.draw(withFrame: FormLayout.fieldRect(in: frame, titleWidth: width).rect, in: controlView)
    }
}
#endif
