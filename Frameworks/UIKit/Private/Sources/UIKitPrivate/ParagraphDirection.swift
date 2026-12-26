// Which way a paragraph runs when nothing says: rules P2 and P3 of the Unicode
// Bidirectional Algorithm (UAX #9). The first strongly directional character
// decides, and what sits inside a directional isolate is skipped. Which
// characters are strong is the Bidi_Class property of the Unicode Character
// Database, kept in StrongDirectionTable.swift, which a script writes.

/// The direction of a paragraph of text that has no direction given.
public enum ParagraphDirection: Sendable {
    /// What one character says about the direction.
    public enum Strength: Sendable, Equatable {
        /// A character that runs left to right: a Latin letter, a Devanagari digit, the left-to-right mark.
        case leftToRight
        /// A character that runs right to left: a Hebrew or Arabic letter, the right-to-left marks.
        case rightToLeft
        /// A European or Arabic digit, a sign, a space or a combining mark, which decides nothing.
        case none
    }

    /// What a character says about the direction of its paragraph: left to right for the class L, right to
    /// left for the classes R and AL, nothing for every other class.
    /// QUIRK: a code point that has no character counts with the class the database gives it by default,
    /// so U+0378 runs left to right and U+05FF right to left; observed by drawing a code point from each
    /// end and the middle of every run of the table, and 400 unassigned ones, before Hebrew and before
    /// Latin letters with the system's UIKit on Mac Catalyst 27.0, which agreed with the table of Unicode
    /// 17.0.0 on all of them; pinned by runNaturalAlignmentDrawingTests.
    public static func strength(of scalar: Unicode.Scalar) -> Strength {
        let changes = StrongDirectionTable.changes
        // The last change at or before the character: entries are in code point order, the class in the low two bits.
        let key = scalar.value << 2 | 3
        var low = 0, high = changes.count
        while low < high {
            let middle = (low + high) / 2
            if changes[middle] <= key { low = middle + 1 } else { high = middle }
        }
        guard low > 0 else { return .none }
        switch changes[low - 1] & 3 {
        case 1: return .leftToRight
        case 2: return .rightToLeft
        default: return .none
        }
    }

    /// Whether a paragraph runs right to left: its first strong character outside any isolate does.
    /// A paragraph with no strong character runs left to right.
    public static func isRightToLeft<S: Sequence>(_ paragraph: S) -> Bool where S.Element == Unicode.Scalar {
        var isolates = 0
        for scalar in paragraph {
            switch scalar.value {
            case 0x2066, 0x2067, 0x2068:
                isolates += 1
            case 0x2069:
                if isolates > 0 { isolates -= 1 }
            default:
                guard isolates == 0 else { continue }
                switch strength(of: scalar) {
                case .leftToRight: return false
                case .rightToLeft: return true
                case .none: continue
                }
            }
        }
        return false
    }

    /// The width from which a natural alignment is no longer resolved from the writing direction.
    /// QUIRK: in a rectangle 10,000,000 points wide or wider, right-to-left text drawn with the resolving
    /// option stays at the left, while in one of 9,999,999 points it goes to the right edge; observed by
    /// drawing into a bitmap with the system's UIKit on Mac Catalyst 27.0, pinned by
    /// runNaturalAlignmentDrawingTests.
    public static let widestResolvedWidth = 10_000_000.0

    /// Where a line sits in the room it has: 0 at the left, 0.5 centered, 1 at the right.
    /// - Parameters:
    ///   - alignment: the paragraph's alignment.
    ///   - resolvesNatural: whether a natural or justified alignment follows the writing direction.
    ///   - rightToLeft: whether the paragraph runs right to left.
    ///   - width: the width the text is drawn in.
    ///   - userRightToLeft: whether a natural alignment that is not resolved is at the right, as the user's language has it.
    public static func flush(alignment: TextAlignmentName, resolvesNatural: Bool, rightToLeft: @autoclosure () -> Bool, width: Double,
                             userRightToLeft: Bool = false) -> Double {
        switch alignment {
        case .left: return 0
        case .center: return 0.5
        case .right: return 1
        case .natural, .justified:
            return (resolvesNatural && width < widestResolvedWidth ? rightToLeft() : userRightToLeft) ? 1 : 0
        }
    }
}
