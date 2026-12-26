#if os(macOS)
import Foundation

// The attributed string of one attachment. NSTextAttachment itself is
// UIFoundation's, with its view provider.

@objc(NSAttributedStringAttachmentConveniences) @implementation
extension NSAttributedString {
    /// The object replacement character with the attachment as its attribute.
    @objc(attributedStringWithAttachment:) class func attributedString(attachment: NSTextAttachment) -> NSAttributedString {
        NSAttributedString(string: "\u{FFFC}", attributes: [.attachment: attachment])
    }
}
#endif
