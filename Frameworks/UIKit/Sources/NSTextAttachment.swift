import Foundation

// Finding attachments in attributed text. NSTextAttachment itself is
// UIFoundation's, with its view provider.

@objc(NSAttributedStringAttachmentQueries) @implementation
extension NSAttributedString {
    @objc(containsAttachmentsInRange:) func containsAttachments(in range: NSRange) -> Bool {
        var found = false
        enumerateAttribute(TextKeys.attachment, in: range, options: []) { value, _, stop in
            if value != nil { found = true; stop.pointee = true }
        }
        return found
    }
}
