import Foundation
import CoreGraphics

// Paragraph styles and their tab stops are UIFoundation's classes. String
// drawing reads the values of a style once, into this.

/// The values of a paragraph style that text is laid out by.
struct ParagraphValues {
    var alignment = NSTextAlignment.natural
    var lineBreakMode = NSLineBreakMode.byWordWrapping
    var lineSpacing: CGFloat = 0
    var paragraphSpacing: CGFloat = 0
    var paragraphSpacingBefore: CGFloat = 0
    var firstLineHeadIndent: CGFloat = 0
    var headIndent: CGFloat = 0
    var tailIndent: CGFloat = 0
    var lineHeightMultiple: CGFloat = 0
    var minimumLineHeight: CGFloat = 0
    var maximumLineHeight: CGFloat = 0
    var baseWritingDirection = NSWritingDirection.natural
    var hyphenationFactor: Float = 0
    var tabStops: [NSTextTab] = []
    var defaultTabInterval: CGFloat = 0

    /// The values of the default style.
    init() { self.init(NSParagraphStyle.default) }

    /// The values a style has now.
    init(_ style: NSParagraphStyle) {
        alignment = style.alignment
        lineBreakMode = style.lineBreakMode
        lineSpacing = style.lineSpacing
        paragraphSpacing = style.paragraphSpacing
        paragraphSpacingBefore = style.paragraphSpacingBefore
        firstLineHeadIndent = style.firstLineHeadIndent
        headIndent = style.headIndent
        tailIndent = style.tailIndent
        lineHeightMultiple = style.lineHeightMultiple
        minimumLineHeight = style.minimumLineHeight
        maximumLineHeight = style.maximumLineHeight
        baseWritingDirection = style.baseWritingDirection
        hyphenationFactor = style.hyphenationFactor
        tabStops = style.tabStops
        defaultTabInterval = style.defaultTabInterval
    }
}

extension NSParagraphStyle {
    /// The style's values as they are now.
    var values: ParagraphValues { ParagraphValues(self) }
}
