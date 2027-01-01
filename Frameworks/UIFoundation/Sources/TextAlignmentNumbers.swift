import Foundation

// The numbers of the text alignments. AppKit's and UIKit's enumeration
// numbers center and right one way on the Intel Mac (macOS and Mac Catalyst:
// right 1, center 2) and the other way everywhere else (center 1, right 2).
// Archives always hold the first numbering, which is Core Text's: left 0,
// right 1, center 2, justified 3, natural 4.

enum TextAlignmentNumber {
    static let left = 0
    static let justified = 3
    static let natural = 4
    #if arch(x86_64) && (os(macOS) || targetEnvironment(macCatalyst))
    static let right = 1
    static let center = 2
    #else
    static let center = 1
    static let right = 2
    #endif

    /// The archive's number for an alignment, and back: the two numberings differ by trading 1 and 2, or not at all.
    static func traded(_ number: Int) -> Int {
        guard right != 1 else { return number }
        return number == 1 ? 2 : number == 2 ? 1 : number
    }

    /// The alignment an archived number stands for.
    /// QUIRK: only the low four bits count, so 17 reads as right, and a number that names no alignment is kept
    /// as it is (5 stays 5); observed by unarchiving paragraph styles and tab stops on macOS 27.0 and Mac
    /// Catalyst 27.0, pinned by ParagraphStyleTests.
    static func read(_ archived: Int) -> Int {
        let kept = archived & 0xF
        return (0...4).contains(kept) ? traded(kept) : kept
    }

    /// The alignment as descriptions name it; nil for a number that names none.
    static func name(_ alignment: Int) -> String? {
        [left: "Left", center: "Center", right: "Right", justified: "Justified", natural: "Natural"][alignment]
    }

    /// The number an archive holds for an alignment.
    static func written(_ alignment: Int) -> Int { (0...4).contains(alignment) ? traded(alignment) : alignment }
}
