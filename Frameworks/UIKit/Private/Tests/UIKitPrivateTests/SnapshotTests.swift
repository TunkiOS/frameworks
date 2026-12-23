import Testing
@testable import UIKitPrivate

@Suite struct SnapshotModelTests {
    func sample() throws -> SnapshotModel<String, Int> {
        var model = SnapshotModel<String, Int>()
        try model.appendSections(["a", "b"])
        try model.appendItems([1, 2, 3], to: "a")
        try model.appendItems([4, 5])
        return model
    }

    @Test func reading() throws {
        let model = try sample()
        #expect(model.numberOfSections == 2 && model.numberOfItems == 5)
        #expect(model.items == [1, 2, 3, 4, 5])
        #expect(model.items(in: "b") == [4, 5])
        #expect(model.section(containing: 2) == "a")
        #expect(model.index(of: 4) == 3)
        #expect(model.index(of: "b") == 1)
        #expect(model.location(of: 5)! == (1, 1))
        #expect(model.item(section: 0, item: 2) == 3)
        #expect(model.item(section: 3, item: 0) == nil)
    }

    @Test func errors() throws {
        var empty = SnapshotModel<String, Int>()
        #expect(throws: SnapshotError.noSections) { try empty.appendItems([1]) }
        var model = try sample()
        #expect(throws: SnapshotError.duplicateItem) { try model.appendItems([1], to: "b") }
        #expect(throws: SnapshotError.duplicateItem) { try model.appendItems([9, 9], to: "b") }
        #expect(throws: SnapshotError.duplicateSection) { try model.appendSections(["a"]) }
        #expect(throws: SnapshotError.missingSection) { try model.appendItems([9], to: "z") }
        #expect(throws: SnapshotError.missingItem) { try model.insertItems([9], next: 42, after: true) }
        #expect(throws: SnapshotError.moveToSelf) { try model.moveItem(1, next: 1, after: true) }
        #expect(throws: SnapshotError.missingItem) { try model.reloadItems([42]) }
    }

    @Test func editing() throws {
        var model = try sample()
        try model.insertItems([10], next: 2, after: false)
        try model.insertItems([11], next: 5, after: true)
        #expect(model.items == [1, 10, 2, 3, 4, 5, 11])
        try model.moveItem(1, next: 4, after: true)
        #expect(model.items(in: "a") == [10, 2, 3] && model.items(in: "b") == [4, 1, 5, 11])
        model.deleteItems([2, 99])
        #expect(model.items(in: "a") == [10, 3])
        try model.insertSections(["c"], next: "a", after: false)
        try model.moveSection("a", next: "b", after: true)
        #expect(model.sections == ["c", "b", "a"])
        model.deleteSections(["b"])
        #expect(model.sections == ["c", "a"] && model.section(containing: 4) == nil && model.numberOfItems == 2)
        try model.reloadItems([3, 3])
        try model.reconfigureItems([10])
        try model.reloadSections(["c"])
        #expect(model.reloadedItems == [3] && model.reconfiguredItems == [10] && model.reloadedSections == ["c"])
        #expect(model.clearingMarks.reloadedItems.isEmpty)
        try model.replaceItems(in: "a", with: [7, 8])
        #expect(model.items(in: "a") == [7, 8] && model.section(containing: 3) == nil)
        model.deleteAllItems()
        #expect(model.numberOfSections == 0 && model.numberOfItems == 0)
    }

    @Test func differences() throws {
        let old = try sample()
        var new = old
        new.deleteItems([2])
        try new.appendItems([6], to: "a")
        try new.moveItem(4, next: 1, after: false)
        let update = new.clearingMarks.update(from: old)
        #expect(update.deletedRows == [RowPath(section: 0, row: 1)])
        #expect(update.insertedRows == [RowPath(section: 0, row: 3)])
        #expect(update.movedRows.count == 1 && update.movedRows[0] == (RowPath(section: 1, row: 0), RowPath(section: 0, row: 0)))
        try update.validate(before: [3, 2], after: [4, 1])
        let map = update.rowMap(before: [3, 2], after: [4, 1])
        #expect(map[RowPath(section: 0, row: 0)] == RowPath(section: 0, row: 1))
        #expect(map[RowPath(section: 1, row: 1)] == RowPath(section: 1, row: 0))

        var sections = old
        try sections.moveSection("b", next: "a", after: false)
        try sections.appendSections(["c"])
        let sectionUpdate = sections.update(from: old)
        #expect(sectionUpdate.insertedSections == [2])
        #expect(sectionUpdate.movedSections.count == 1)
        try sectionUpdate.validate(before: [3, 2], after: [2, 3, 0])

        var reloaded = old
        try reloaded.reloadItems([3])
        #expect(reloaded.update(from: old).reloadedRows == [RowPath(section: 0, row: 2)])
        #expect(old.update(from: old).isEmpty)
    }

    @Test func longestRun() {
        let run = longestIncreasing([3, 1, 2, 5, 4])
        #expect(run.count == 3 && run.first == 1 && run[1] == 2)
        #expect(longestIncreasing([]) == [])
    }
}

@Suite struct SectionSnapshotModelTests {
    @Test func tree() throws {
        var model = SectionSnapshotModel<String>()
        try model.append(["fruit", "veg"])
        try model.append(["apple", "pear"], to: "fruit")
        try model.append(["gala"], to: "apple")
        #expect(model.items == ["fruit", "apple", "gala", "pear", "veg"])
        #expect(model.visibleItems == ["fruit", "veg"])
        #expect(model.level(of: "gala") == 2 && model.parent(of: "pear") == "fruit")
        model.expand(["fruit"])
        #expect(model.visibleItems == ["fruit", "apple", "pear", "veg"])
        #expect(model.isVisible("apple") && !model.isVisible("gala"))
        model.expand(["apple"])
        #expect(model.visibleItems.count == 5 && model.expandedItems == ["fruit", "apple"])
        model.collapse(["fruit"])
        #expect(model.visibleItems == ["fruit", "veg"] && model.isExpanded("apple"))
        #expect(throws: SnapshotError.duplicateItem) { try model.append(["gala"]) }
        #expect(throws: SnapshotError.missingItem) { try model.append(["x"], to: "nope") }
    }

    @Test func editing() throws {
        var model = SectionSnapshotModel<String>()
        try model.append(["a", "c"])
        try model.insert(["b"], next: "c", after: false)
        try model.append(["a1", "a2"], to: "a")
        try model.insert(["a0"], next: "a1", after: false)
        #expect(model.items == ["a", "a0", "a1", "a2", "b", "c"])
        let sub = model.snapshot(of: "a", includingParent: false)
        #expect(sub.rootItems == ["a0", "a1", "a2"])
        #expect(model.snapshot(of: "a", includingParent: true).items == ["a", "a0", "a1", "a2"])
        var replacement = SectionSnapshotModel<String>()
        try replacement.append(["x"])
        try model.replace(childrenOf: "a", using: replacement)
        #expect(model.items == ["a", "x", "b", "c"] && !model.contains("a1"))
        var more = SectionSnapshotModel<String>()
        try more.append(["d"])
        try more.append(["d1"], to: "d")
        more.expand(["d"])
        try model.insert(more, next: "c", after: true)
        #expect(model.items == ["a", "x", "b", "c", "d", "d1"] && model.isExpanded("d"))
        model.delete(["a", "d"])
        #expect(model.items == ["b", "c"] && !model.contains("x"))
        model.deleteAll()
        #expect(model.items.isEmpty)
    }

    /// The answers recorded from the system's section snapshots on Mac Catalyst 27.0.
    @Test func insertionAnswer() throws {
        func model(_ roots: [String], _ children: [String: [String]] = [:]) throws -> SectionSnapshotModel<String> {
            var model = SectionSnapshotModel<String>()
            try model.append(roots)
            for parent in roots + children.keys.sorted() {
                if let list = children[parent], !model.items.contains(list[0]) { try model.append(list, to: parent) }
            }
            return model
        }
        let one = try model(["x"])
        #expect(try model(["a", "b", "c"]).itemAnswered(insertingAfter: "a", from: one) == "a")
        #expect(try model(["a", "b", "c"]).itemAnswered(insertingAfter: "b", from: one) == "b")
        #expect(try model(["a", "b", "c"]).itemAnswered(insertingAfter: "c", from: one) == nil)
        #expect(try model(["a", "b", "c"], ["a": ["a1", "a2"]]).itemAnswered(insertingAfter: "a", from: one) == "b")
        #expect(try model(["a", "b", "c"], ["c": ["c1"]]).itemAnswered(insertingAfter: "c", from: one) == nil)
        #expect(try model(["a", "b"], ["a": ["a1", "a2"]]).itemAnswered(insertingAfter: "a1", from: one) == "a1")
        #expect(try model(["a", "b"], ["a": ["a1", "a2"]]).itemAnswered(insertingAfter: "a2", from: one) == "a2")
        #expect(try model(["a"], ["a": ["a1", "a2"]]).itemAnswered(insertingAfter: "a2", from: one) == nil)
        #expect(try model(["a", "b"], ["a": ["a1", "a2"], "a1": ["a11"]]).itemAnswered(insertingAfter: "a1", from: one) == "a2")
        #expect(try model(["a", "b"], ["a": ["a1"], "a1": ["a11"]]).itemAnswered(insertingAfter: "a11", from: one) == "a11")
        #expect(try model(["a", "b"]).itemAnswered(insertingAfter: "a", from: SectionSnapshotModel()) == nil)
        #expect(try model(["a"]).itemAnswered(insertingAfter: "a", from: one) == nil)
    }
}
