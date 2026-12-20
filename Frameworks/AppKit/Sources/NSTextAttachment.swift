#if os(macOS)
import Foundation

@objc @implementation
extension NSTextAttachment {
    private var attachedImage: NSImage?
    private var attachedBounds = NSRect.zero

    /// Makes an attachment with no image.
    @objc override init() { super.init() }

    /// The picture shown.
    @objc var image: NSImage? {
        get { attachedImage }
        set { attachedImage = newValue }
    }

    /// Where the picture goes, from the baseline.
    @objc var bounds: NSRect {
        get { attachedBounds }
        set { attachedBounds = newValue }
    }
}

@objc(NSAttributedStringAttachmentConveniences) @implementation
extension NSAttributedString {
    /// The object replacement character with the attachment as its attribute.
    @objc(attributedStringWithAttachment:) class func attributedString(attachment: NSTextAttachment) -> NSAttributedString {
        NSAttributedString(string: "\u{FFFC}", attributes: [.attachment: attachment])
    }
}
#endif
