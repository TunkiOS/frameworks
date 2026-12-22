#if os(macOS)
import Foundation

@objc @implementation
extension NSScrubberArrangedView {
    private var isItemSelected = false
    private var isItemHighlighted = false

    /// Makes a view with the frame given.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) { super.init(frame: frameRect) }
    /// Makes a view with an empty frame.
    @objc override init() { super.init() }
    /// Makes a view from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Takes nothing from the layout's attributes; subclasses do.
    @objc(applyLayoutAttributes:) func apply(_ layoutAttributes: NSScrubberLayoutAttributes) {}

    /// Whether the item is selected; redraws when it changes.
    @objc(selected) var isSelected: Bool {
        @objc(isSelected) get { isItemSelected }
        @objc(setSelected:) set {
            guard newValue != isItemSelected else { return }
            isItemSelected = newValue
            needsDisplay = true
        }
    }

    /// Whether the item is highlighted; redraws when it changes.
    @objc(highlighted) var isHighlighted: Bool {
        @objc(isHighlighted) get { isItemHighlighted }
        @objc(setHighlighted:) set {
            guard newValue != isItemHighlighted else { return }
            isItemHighlighted = newValue
            needsDisplay = true
        }
    }
}

#endif

#if os(macOS)
@objc @implementation
extension NSScrubberTextItemView {
    @nonobjc private var field = NSTextField.label(string: "")

    /// Makes a view holding a centred, empty text field that fills it.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setUpField()
    }

    /// Makes a view with an empty frame.
    @objc override init() {
        super.init()
        setUpField()
    }

    /// Makes a view from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUpField()
    }

    /// Puts the field in the view, centred and filling it.
    /// QUIRK: on macOS 27.0.1 the system's text item view held one field,
    /// with its text centred; pinned by TouchBarItemTests.
    @nonobjc private final func setUpField() {
        field.alignment = .center
        field.frame = bounds
        field.autoresizingMask = [.width, .height]
        addSubview(field)
    }

    /// The field showing the text.
    @objc var textField: NSTextField { field }

    /// The text shown, which is the field's.
    @objc var title: String {
        get { field.stringValue }
        set { field.stringValue = newValue }
    }

    /// Keeps the field filling the view.
    @objc public override func layout() {
        super.layout()
        field.frame = bounds
    }
}

@objc @implementation
extension NSScrubberImageItemView {
    @nonobjc private var shown = NSImageView(frame: .zero)

    /// Makes a view holding an image view that fills it and scales the
    /// image to fit.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setUpImageView()
    }

    /// Makes a view with an empty frame.
    @objc override init() {
        super.init()
        setUpImageView()
    }

    /// Makes a view from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUpImageView()
    }

    /// Puts the image view in the view, filling it.
    /// QUIRK: on macOS 27.0.1 the system's image item view scaled its image
    /// up or down to fit, centred; pinned by TouchBarItemTests.
    @nonobjc private final func setUpImageView() {
        shown.imageScaling = .scaleProportionallyUpOrDown
        shown.imageAlignment = .alignCenter
        shown.frame = bounds
        shown.autoresizingMask = [.width, .height]
        addSubview(shown)
    }

    /// The view showing the image.
    @objc var imageView: NSImageView { shown }

    /// The image shown, which is the image view's.
    @objc var image: NSImage {
        get { shown.image ?? NSImage(size: .zero) }
        set { shown.image = newValue }
    }

    /// Where the image sits, which is the image view's alignment.
    @objc var imageAlignment: NSImageAlignment {
        get { shown.imageAlignment }
        set { shown.imageAlignment = newValue }
    }

    /// Keeps the image view filling the view.
    @objc public override func layout() {
        super.layout()
        shown.frame = bounds
    }
}
#endif
