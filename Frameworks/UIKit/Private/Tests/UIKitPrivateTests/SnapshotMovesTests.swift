import Testing
@testable import UIKitPrivate

@Suite struct SnapshotMovesTests {
    private func model() throws -> SnapshotModel<Int, String> {
        var made = SnapshotModel<Int, String>()
        try made.appendSections([1, 2, 3])
        try made.appendItems(["a", "b", "c"], to: 1)
        try made.appendItems(["d"], to: 2)
        return made
    }

    @Test func anItemMovesInItsSection() throws {
        let old = try model()
        var new = old
        let moved1 = new.moveItem(from: RowPath(section: 0, row: 0), to: RowPath(section: 0, row: 2))
        #expect(moved1)
        #expect(new.items(in: 1) == ["b", "c", "a"])
        #expect(new.changedSections(from: old) == [1])
    }

    @Test func anItemMovesToAnotherSection() throws {
        let old = try model()
        var new = old
        let moved2 = new.moveItem(from: RowPath(section: 0, row: 1), to: RowPath(section: 1, row: 1))
        #expect(moved2)
        #expect(new.items(in: 1) == ["a", "c"] && new.items(in: 2) == ["d", "b"])
        #expect(new.section(containing: "b") == 2 && new.changedSections(from: old) == [1, 2])
        // An empty section takes it, and a place past the end is the end.
        let moved3 = new.moveItem(from: RowPath(section: 1, row: 0), to: RowPath(section: 2, row: 9))
        #expect(moved3)
        #expect(new.items(in: 3) == ["d"])
        let none = new.moveItem(from: RowPath(section: 0, row: 5), to: RowPath(section: 0, row: 0))
        #expect(!none)
    }

    @Test func anOutlineItemMovesWithItsChildren() throws {
        var outline = SectionSnapshotModel<String>()
        try outline.append(["a", "b", "c"])
        try outline.append(["a1", "a2"], to: "a")
        try outline.append(["b1"], to: "b")
        outline.expand(["b"])
        let found = outline.takeOut("a")
        let taken = try #require(found)
        #expect(taken.items == ["a", "a1", "a2"] && outline.items == ["b", "b1", "c"])
        let missing = outline.takeOut("z")
        #expect(missing == nil)
        // Past the last child of the row above, it goes beside that child; at the end, beside the last row.
        var last = outline
        last.insert(taken, atVisible: 3)
        #expect(last.items == ["b", "b1", "c", "a", "a1", "a2"] && last.level(of: "a") == 0)
        // Between an open item and its first child it becomes a child.
        var child = outline
        child.insert(taken, atVisible: 1)
        #expect(child.items == ["b", "a", "a1", "a2", "b1", "c"] && child.parent(of: "a") == "b")
        var first = outline
        first.insert(taken, atVisible: 0)
        #expect(first.rootItems == ["a", "b", "c"])
        var empty = SectionSnapshotModel<String>()
        empty.insert(taken, atVisible: 0)
        #expect(empty.items == ["a", "a1", "a2"])
    }
}
