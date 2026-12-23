#if os(macOS)
import Foundation

// An image view is a control over an image cell.

@objc @implementation
extension NSImageView {
    private var imageViewEditable = false
    private var imageViewAnimates = true
    private var imageViewCutCopyPaste = true
    private var imageViewTint: NSColor?
    private var imageViewSymbolConfiguration: NSImage.SymbolConfiguration?
    private var imageViewPreferredRange = NSImage.DynamicRange.unspecified

    /// Makes an image view from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        isEditable = coder.decodeBool(forKey: "NSEditable")
    }
    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(isEditable, forKey: "NSEditable")
    }

    /// Makes an image view with an image cell.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) { super.init(frame: frameRect) }

    /// Makes an image view with an empty frame.
    @objc override init() { super.init() }

    /// The image cell, if the cell is one.
    private var imageCell: NSImageCell? { cell as? NSImageCell }

    /// An image view with the image and an empty frame.
    /// QUIRK: the view starts with a zero frame, proportional scaling down and no frame style; observed on macOS 27.0.1 with NSImageView(image:), pinned by ControlTests.
    @objc(imageViewWithImage:) class func imageView(image: NSImage) -> Self {
        let view = (self as NSObject.Type).init() as! Self
        view.image = image
        return view
    }

    /// The image.
    @objc var image: NSImage? {
        get { cell?.image }
        set {
            cell?.image = newValue
            needsDisplay = true
        }
    }
    /// Whether pictures can be dropped in.
    @objc(editable) var isEditable: Bool {
        @objc(isEditable) get { imageViewEditable }
        set { imageViewEditable = newValue }
    }
    /// The alignment.
    @objc var imageAlignment: NSImageAlignment {
        get { imageCell?.imageAlignment ?? .alignCenter }
        set { imageCell?.imageAlignment = newValue }
    }
    /// The scaling.
    @objc var imageScaling: NSImageScaling {
        get { imageCell?.imageScaling ?? .scaleProportionallyDown }
        set { imageCell?.imageScaling = newValue }
    }
    /// The frame style.
    @objc var imageFrameStyle: NSImageView.FrameStyle {
        get { imageCell?.imageFrameStyle ?? .none }
        set { imageCell?.imageFrameStyle = newValue }
    }
    /// The symbol configuration.
    @objc var symbolConfiguration: NSImage.SymbolConfiguration? {
        get { imageViewSymbolConfiguration }
        set { imageViewSymbolConfiguration = newValue?.copy() as? NSImage.SymbolConfiguration }
    }
    /// The tint color.
    @objc var contentTintColor: NSColor? {
        get { imageViewTint }
        set { imageViewTint = newValue?.copy() as? NSColor; needsDisplay = true }
    }
    /// Whether animations play; yes by default.
    @objc var animates: Bool {
        get { imageViewAnimates }
        set { imageViewAnimates = newValue }
    }
    /// Whether cut, copy and paste work; yes by default.
    @objc var allowsCutCopyPaste: Bool {
        get { imageViewCutCopyPaste }
        set { imageViewCutCopyPaste = newValue }
    }
    /// The dynamic range new views prefer.
    @objc class var defaultPreferredImageDynamicRange: NSImage.DynamicRange {
        get { ImageViewDefaults.preferredRange }
        set { ImageViewDefaults.preferredRange = newValue }
    }
    /// The dynamic range this view prefers.
    @objc var preferredImageDynamicRange: NSImage.DynamicRange {
        get { imageViewPreferredRange }
        set { imageViewPreferredRange = newValue }
    }
    /// The range the picture is shown in: standard, as nothing here draws high dynamic range.
    @objc var imageDynamicRange: NSImage.DynamicRange { .standard }

    /// The image's size with no frame; none with a frame or without an image.
    /// QUIRK: an image view's intrinsic size is its image's with no frame style and -1 by -1 with the gray bezel; observed on macOS 27.0.1, pinned by ControlTests.
    @objc public override var intrinsicContentSize: NSSize {
        guard let image, imageFrameStyle == .none else { return NSSize(width: -1, height: -1) }
        return image.size
    }
}

/// The class-wide setting of image views.
private enum ImageViewDefaults {
    nonisolated(unsafe) static var preferredRange = NSImage.DynamicRange.unspecified
}
#endif
