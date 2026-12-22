import Foundation
import CoreText
import SpriteKitPrivate

/// Shortens each paragraph of an attributed label text so it fits one line, measuring with Core
/// Text; `TextTruncation` decides which characters stay (see the QUIRK there).
enum LabelTruncation {
    /// The `NSLineBreakMode` code of the paragraph style at the start of the text.
    static func lineBreakCode(of text: NSAttributedString) -> Int? {
        guard text.length > 0, let style = text.attribute(.paragraphStyle, at: 0, effectiveRange: nil) as? NSParagraphStyle else { return nil }
        return Int(style.lineBreakMode.rawValue)
    }

    /// The text with every paragraph wider than `width` shortened in the style.
    static func truncated(_ text: NSAttributedString, style: TextTruncation.Style, width: CGFloat) -> NSAttributedString {
        let result = NSMutableAttributedString()
        let paragraphs = TextTruncation.paragraphs(in: text.string)
        for (index, range) in paragraphs.enumerated() {
            let paragraph = text.attributedSubstring(from: NSRange(location: range.lowerBound, length: range.count))
            result.append(fit(paragraph, style: style, width: width))
            if index < paragraphs.count - 1 { result.append(text.attributedSubstring(from: NSRange(location: range.upperBound, length: 1))) }
        }
        return result
    }

    private static func width(of text: NSAttributedString) -> CGFloat {
        CGFloat(CTLineGetTypographicBounds(CTLineCreateWithAttributedString(text), nil, nil, nil))
    }

    private static func fit(_ paragraph: NSAttributedString, style: TextTruncation.Style, width limit: CGFloat) -> NSAttributedString {
        let characters = Array(paragraph.string)
        let lengths = TextTruncation.utf16Lengths(of: characters)
        func build(_ cut: TextTruncation.Cut) -> NSAttributedString {
            let leading = lengths.prefix(cut.leading).reduce(0, +)
            let trailing = lengths.suffix(cut.trailing).reduce(0, +)
            // The ellipsis takes the attributes of the first kept character at the head, else of the one it follows.
            let ellipsisSource = style == .head ? paragraph.length - trailing : leading - 1
            let result = NSMutableAttributedString(attributedString: paragraph.attributedSubstring(from: NSRange(location: 0, length: leading)))
            result.append(ellipsis(like: paragraph, at: ellipsisSource))
            result.append(paragraph.attributedSubstring(from: NSRange(location: paragraph.length - trailing, length: trailing)))
            return result
        }
        guard let cut = TextTruncation.fit(characters, style: style, fitsWhole: paragraph.length <= 1 || width(of: paragraph) <= limit,
                                           fits: { width(of: build($0)) <= limit }) else { return paragraph }
        return build(cut)
    }

    private static func ellipsis(like text: NSAttributedString, at index: Int) -> NSAttributedString {
        NSAttributedString(string: "\u{2026}", attributes: text.length > 0 ? text.attributes(at: min(max(index, 0), text.length - 1), effectiveRange: nil) : [:])
    }
}
