/// How a label shortens a paragraph that is wider than its layout width: which characters stay,
/// with one horizontal ellipsis standing for the ones removed.
///
/// QUIRK: SKLabelNode's own `lineBreakMode` property has no visible effect. Observed by drawing the
/// same text with every mode through SKView.texture(from:) on macOS 27: the pictures were byte for
/// byte identical. Only the paragraph style of an attributed text changes the layout. With a
/// `preferredMaxLayoutWidth` above zero and a `numberOfLines` other than 1, a head, middle or tail
/// truncating style puts each paragraph on one line of at most that width, replacing the removed
/// characters with one horizontal ellipsis; `byClipping` keeps each paragraph on one unbroken line.
/// A single-line label (`numberOfLines == 1`), or one without a width, is never truncated. Pinned by
/// the "SKLabelNode truncation" block of Tests/main.swift and by `TextTruncationTests`.
public enum TextTruncation {
    /// Where characters are removed.
    public enum Style: Sendable {
        /// From the start of the paragraph.
        case head
        /// From the middle of the paragraph.
        case middle
        /// From the end of the paragraph.
        case tail

        /// The style for an `NSLineBreakMode` code (head 3, tail 4, middle 5), or `nil` for one
        /// that does not truncate.
        public init?(lineBreakCode: Int) {
            switch lineBreakCode {
            case 3: self = .head
            case 4: self = .tail
            case 5: self = .middle
            default: return nil
            }
        }

        /// Whether an `NSLineBreakMode` code keeps every paragraph on one line instead of
        /// wrapping it: clipping (2) and the three truncating modes.
        public static func keepsOneLine(lineBreakCode: Int) -> Bool {
            lineBreakCode == 2 || Style(lineBreakCode: lineBreakCode) != nil
        }
    }

    /// The characters a shortened paragraph keeps: `leading` from its start and `trailing` from
    /// its end, with the ellipsis between them.
    public struct Cut: Equatable, Sendable {
        /// Characters kept from the start.
        public var leading: Int
        /// Characters kept from the end.
        public var trailing: Int

        /// A cut keeping the given numbers of characters.
        public init(leading: Int, trailing: Int) {
            self.leading = leading
            self.trailing = trailing
        }
    }

    /// The cut that keeps `count` of a paragraph's characters in a style. The middle style keeps
    /// the odd character on the right; the tail style drops spaces left before the ellipsis.
    public static func cut(keeping count: Int, of characters: [Character], style: Style) -> Cut {
        let count = min(max(count, 0), characters.count)
        switch style {
        case .head:
            return Cut(leading: 0, trailing: count)
        case .middle:
            return Cut(leading: count / 2, trailing: (count + 1) / 2)
        case .tail:
            var leading = count
            while leading > 0, characters[leading - 1] == " " { leading -= 1 }
            return Cut(leading: leading, trailing: 0)
        }
    }

    /// The cut that keeps the most characters whose text, as `fits` measures it, fits the line,
    /// or `nil` when the paragraph needs no shortening: it fits whole, or is empty. The whole
    /// paragraph is never tried; when no cut fits, the one keeping no characters is returned.
    public static func fit(_ characters: [Character], style: Style, fitsWhole: Bool, fits: (Cut) -> Bool) -> Cut? {
        guard !characters.isEmpty, !fitsWhole else { return nil }
        var low = 0, high = characters.count - 1
        while low < high {
            let middle = (low + high + 1) / 2
            if fits(cut(keeping: middle, of: characters, style: style)) { low = middle } else { high = middle - 1 }
        }
        return cut(keeping: low, of: characters, style: style)
    }

    /// The UTF-16 offset ranges of the paragraphs of a text, split at line feeds, which belong
    /// to none of them. A text ending in a line feed has an empty last paragraph.
    public static func paragraphs(in text: String) -> [Range<Int>] {
        var result: [Range<Int>] = []
        var start = 0, offset = 0
        for unit in text.utf16 {
            if unit == 0x0A {
                result.append(start..<offset)
                start = offset + 1
            }
            offset += 1
        }
        result.append(start..<offset)
        return result
    }

    /// The UTF-16 length of each character, so that cuts never split one.
    public static func utf16Lengths(of characters: [Character]) -> [Int] {
        characters.map { $0.utf16.count }
    }
}
