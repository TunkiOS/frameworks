import Foundation
import CoreText

/// Shortens each paragraph of an attributed label text so it fits one line, as labels do for the
/// head, middle and tail truncating line break modes.
///
/// QUIRK: SKLabelNode's own `lineBreakMode` property has no visible effect. Observed by drawing the
/// same text with every mode through SKView.texture(from:) on macOS 27: the pictures were byte for
/// byte identical. Only the paragraph style of an attributed text changes the layout. With a
/// `preferredMaxLayoutWidth` above zero and a `numberOfLines` other than 1, a head, middle or tail
/// truncating style puts each paragraph on one line of at most that width, replacing the removed
/// characters with one horizontal ellipsis; `byClipping` keeps each paragraph on one unbroken line.
/// A single-line label (`numberOfLines == 1`), or one without a width, is never truncated. Pinned by
/// the "SKLabelNode truncation" block of Tests/main.swift.
enum LabelTruncation {
    /// The paragraph style's break mode at the start of the text.
    static func mode(of text: NSAttributedString) -> NSLineBreakMode? {
        guard text.length > 0 else { return nil }
        return (text.attribute(.paragraphStyle, at: 0, effectiveRange: nil) as? NSParagraphStyle)?.lineBreakMode
    }

    /// Whether the mode keeps every paragraph on one line instead of wrapping it.
    static func keepsParagraphsOnOneLine(_ mode: NSLineBreakMode) -> Bool {
        switch mode {
        case .byClipping, .byTruncatingHead, .byTruncatingMiddle, .byTruncatingTail: true
        default: false
        }
    }

    /// The text with every paragraph wider than `width` shortened according to `mode`.
    static func truncated(_ text: NSAttributedString, mode: NSLineBreakMode, width: CGFloat) -> NSAttributedString {
        guard mode == .byTruncatingHead || mode == .byTruncatingMiddle || mode == .byTruncatingTail else { return text }
        let result = NSMutableAttributedString()
        let string = text.string as NSString
        var start = 0
        while start <= string.length {
            var end = string.range(of: "\n", range: NSRange(location: start, length: string.length - start)).location
            if end == NSNotFound { end = string.length }
            let paragraph = text.attributedSubstring(from: NSRange(location: start, length: end - start))
            result.append(fit(paragraph, mode: mode, width: width))
            if end < string.length { result.append(text.attributedSubstring(from: NSRange(location: end, length: 1))) }
            start = end + 1
        }
        return result
    }

    private static func width(of text: NSAttributedString) -> CGFloat {
        CGFloat(CTLineGetTypographicBounds(CTLineCreateWithAttributedString(text), nil, nil, nil))
    }

    private static func fit(_ paragraph: NSAttributedString, mode: NSLineBreakMode, width limit: CGFloat) -> NSAttributedString {
        guard paragraph.length > 1, width(of: paragraph) > limit else { return paragraph }
        // UTF-16 length of each character, so cuts never split one.
        let sizes = paragraph.string.map { String($0).utf16.count }
        func piece(from start: Int, length: Int) -> NSAttributedString {
            paragraph.attributedSubstring(from: NSRange(location: start, length: length))
        }
        func candidate(keeping count: Int) -> NSAttributedString {
            let result = NSMutableAttributedString()
            switch mode {
            case .byTruncatingHead:
                let length = sizes.suffix(count).reduce(0, +)
                result.append(ellipsis(like: paragraph, at: paragraph.length - length))
                result.append(piece(from: paragraph.length - length, length: length))
            case .byTruncatingMiddle:
                // The right side gets the odd character.
                let left = sizes.prefix(count / 2).reduce(0, +), right = sizes.suffix((count + 1) / 2).reduce(0, +)
                result.append(piece(from: 0, length: left))
                result.append(ellipsis(like: paragraph, at: max(left - 1, 0)))
                result.append(piece(from: paragraph.length - right, length: right))
            default:
                var kept = piece(from: 0, length: sizes.prefix(count).reduce(0, +))
                // Spaces left dangling before the ellipsis are dropped.
                while kept.length > 0, kept.string.last == " " {
                    kept = kept.attributedSubstring(from: NSRange(location: 0, length: kept.length - 1))
                }
                result.append(kept)
                result.append(ellipsis(like: paragraph, at: max(kept.length - 1, 0)))
            }
            return result
        }
        var low = 0, high = sizes.count - 1
        while low < high {
            let middle = (low + high + 1) / 2
            if width(of: candidate(keeping: middle)) <= limit { low = middle } else { high = middle - 1 }
        }
        return candidate(keeping: low)
    }

    private static func ellipsis(like text: NSAttributedString, at index: Int) -> NSAttributedString {
        NSAttributedString(string: "\u{2026}", attributes: text.length > 0 ? text.attributes(at: min(max(index, 0), text.length - 1), effectiveRange: nil) : [:])
    }
}
