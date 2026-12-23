import Testing
@testable import UIKitPrivate

// The sections were read from UILocalizedIndexedCollation.current() on Mac Catalyst 27.0 (English).
@Suite struct IndexedCollationTests {
    let collation = IndexedCollation.english

    @Test func titles() {
        #expect(collation.sectionTitles.count == 27)
        #expect(collation.sectionTitles.first == "A" && collation.sectionTitles.last == "#")
        #expect(collation.sectionIndexTitles == collation.sectionTitles)
    }

    @Test func sections() {
        #expect(collation.section(forFoldedString: "APPLE") == 0)
        #expect(collation.section(forFoldedString: "EMILE") == 4)
        #expect(collation.section(forFoldedString: "ZED") == 25)
        #expect(collation.section(forFoldedString: "123") == 26)
        #expect(collation.section(forFoldedString: "#X") == 26)
        #expect(collation.section(forFoldedString: "") == 26)
        #expect(collation.section(forFoldedString: "  A") == 26)
        #expect(collation.section(forFoldedString: "ØRE") == 14)
        #expect(collation.section(forFoldedString: "ÆBLE") == 0)
        #expect(collation.section(forFoldedString: "SS") == 18)
        #expect(collation.section(forFoldedString: "RI BEN") == 17)
    }

    @Test func indexTitlesAndSorting() {
        #expect(collation.section(forSectionIndexTitleAt: 3) == 3)
        #expect(collation.section(forSectionIndexTitleAt: 40) == 26)
        let sorted = IndexedCollation.stableSorted(["b", "a", "c", "a2"], key: { String($0.prefix(1)) }, ascending: <)
        #expect(sorted == ["a", "a2", "b", "c"])
    }
}
