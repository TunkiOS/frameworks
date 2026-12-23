import Foundation

// The sections of a localized indexed collation: the titles of a language's index, and which section
// a string belongs in. Strings reach here already written in Latin letters without diacritics and in
// capitals (the Objective-C layer does that with the platform's transforms).
//
// QUIRK: for English the titles are A to Z and then "#"; a string goes in the section of its first
// letter, and anything that does not start with a letter, a space included, in "#". Letters that
// do not decompose go in the section of the letter they are written from (Ø in O, Æ in A). Observed on
// Mac Catalyst 27.0 with UILocalizedIndexedCollation.current(), pinned by `IndexedCollationTests`.

/// The sections of an index of strings.
public struct IndexedCollation: Equatable, Sendable {
    /// The titles of the sections, in order.
    public let sectionTitles: [String]
    /// The titles shown in a table's section index.
    public let sectionIndexTitles: [String]

    public init(sectionTitles: [String], sectionIndexTitles: [String]) {
        self.sectionTitles = sectionTitles
        self.sectionIndexTitles = sectionIndexTitles
    }

    /// English: A to Z, then "#".
    public static let english: IndexedCollation = {
        let letters = (UInt8(ascii: "A")...UInt8(ascii: "Z")).map { String(UnicodeScalar($0)) }
        return IndexedCollation(sectionTitles: letters + ["#"], sectionIndexTitles: letters + ["#"])
    }()

    /// Latin capitals that have no decomposition, and the letter each is filed under.
    static let undecomposed: [Character: Character] = [
        "Ø": "O", "Æ": "A", "Œ": "O", "Ð": "D", "Þ": "T", "Ł": "L", "Đ": "D", "Ħ": "H", "Ŧ": "T", "Ŋ": "N",
    ]

    /// The section of a string already in Latin capitals without diacritics.
    public func section(forFoldedString string: String) -> Int {
        let other = sectionTitles.count - 1
        guard var first = string.first else { return max(other, 0) }
        if let mapped = Self.undecomposed[first] { first = mapped }
        return sectionTitles.firstIndex(of: String(first)) ?? max(other, 0)
    }

    /// The section a title of the section index stands for: the same position, within the sections.
    public func section(forSectionIndexTitleAt index: Int) -> Int {
        min(max(index, 0), max(sectionTitles.count - 1, 0))
    }

    /// The items sorted by their keys with an ordering, keeping the order of equal keys.
    public static func stableSorted<T>(_ items: [T], key: (T) -> String, ascending: (String, String) -> Bool) -> [T] {
        let keyed = items.enumerated().map { (offset: $0.offset, key: key($0.element), item: $0.element) }
        return keyed.sorted {
            if ascending($0.key, $1.key) { return true }
            if ascending($1.key, $0.key) { return false }
            return $0.offset < $1.offset
        }.map(\.item)
    }
}
