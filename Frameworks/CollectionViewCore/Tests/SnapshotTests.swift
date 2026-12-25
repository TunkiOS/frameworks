import Foundation
import CollectionViewCore

// The snapshot of a diffable data source, as the system's on macOS 27.0 and Mac Catalyst 27.0.

private typealias Snapshot = NSDiffableDataSourceSnapshot<NSString, NSString>

private func sections(_ snapshot: Snapshot) -> String { (snapshot.sectionIdentifiers as [String]).joined(separator: ",") }
private func items(_ snapshot: Snapshot) -> String { (snapshot.itemIdentifiers as [String]).joined(separator: ",") }
private func items(_ snapshot: Snapshot, in section: NSString) -> String { (snapshot.itemIdentifiersInSection(withIdentifier: section) as [String]).joined(separator: ",") }

func runSnapshotTests() {
    runSnapshotReadingTests()
    runSnapshotItemTests()
    runSnapshotSectionTests()
    runSnapshotMarkTests()
}

private func runSnapshotReadingTests() {
    let snapshot = Snapshot()
    check(snapshot.numberOfItems == 0 && snapshot.numberOfSections == 0 && snapshot.sectionIdentifiers.isEmpty && snapshot.itemIdentifiers.isEmpty, "an empty snapshot")
    check(raises { snapshot.appendItems(withIdentifiers: ["a"]) }, "adding items before there is a section raises")
    snapshot.appendSections(withIdentifiers: ["s1", "s2"])
    snapshot.appendItems(withIdentifiers: ["a", "b"], intoSectionWithIdentifier: "s1")
    snapshot.appendItems(withIdentifiers: ["c"])
    check(sections(snapshot) == "s1,s2" && items(snapshot) == "a,b,c" && items(snapshot, in: "s1") == "a,b" && items(snapshot, in: "s2") == "c",
          "items go to the section named, or to the last one")
    check(snapshot.numberOfItems == 3 && snapshot.numberOfSections == 2 && snapshot.numberOfItems(inSection: "s1") == 2, "counts")
    check(snapshot.index(ofItemIdentifier: "c") == 2 && snapshot.index(ofSectionIdentifier: "s2") == 1 && snapshot.index(ofItemIdentifier: "zz") == NSNotFound
            && snapshot.index(ofSectionIdentifier: "zz") == NSNotFound, "indexes, and NSNotFound for what the snapshot lacks")
    check(snapshot.sectionIdentifier(forSectionContainingItemIdentifier: "c") == "s2" && snapshot.sectionIdentifier(forSectionContainingItemIdentifier: "zz") == nil,
          "the section of an item, nil for one the snapshot lacks")
    check(raises { _ = snapshot.numberOfItems(inSection: "zz") } && raises { _ = snapshot.itemIdentifiersInSection(withIdentifier: "zz") },
          "asking for the items of a section the snapshot lacks raises")

    let copied = snapshot.copy() as! Snapshot
    check(copied !== snapshot && copied.isEqual(snapshot), "a snapshot's copy is another, equal snapshot")
    copied.appendItems(withIdentifiers: ["d"])
    check(!copied.isEqual(snapshot) && snapshot.numberOfItems == 3 && copied.numberOfItems == 4, "a copy changes alone")
    let apart = Snapshot()
    apart.appendSections(withIdentifiers: ["s1", "s2"])
    apart.appendItems(withIdentifiers: ["a", "b"], intoSectionWithIdentifier: "s1")
    apart.appendItems(withIdentifiers: ["c"], intoSectionWithIdentifier: "s2")
    check(apart.isEqual(snapshot) && Snapshot().isEqual(Snapshot()), "snapshots made apart with the same sections and items are equal")
    apart.moveItem(withIdentifier: "b", beforeItemWithIdentifier: "a")
    check(!apart.isEqual(snapshot), "snapshots whose items are in another order are not equal")
    snapshot.deleteAllItems()
    check(snapshot.numberOfItems == 0 && snapshot.numberOfSections == 0, "deleting everything takes the sections too")
}

private func runSnapshotItemTests() {
    let snapshot = Snapshot()
    snapshot.appendSections(withIdentifiers: ["s1", "s2"])
    snapshot.appendItems(withIdentifiers: ["a", "b"], intoSectionWithIdentifier: "s1")
    snapshot.appendItems(withIdentifiers: ["c"])
    snapshot.appendItems(withIdentifiers: ["a"])
    check(items(snapshot, in: "s1") == "b" && items(snapshot, in: "s2") == "c,a", "appending an item the snapshot has moves it")
    check(raises { snapshot.appendItems(withIdentifiers: ["x", "x"]) } && items(snapshot) == "b,c,a", "appending a list that names an item twice raises and changes nothing")
    check(raises { snapshot.appendItems(withIdentifiers: ["y"], intoSectionWithIdentifier: "zz") }
            && raises { snapshot.appendItems(withIdentifiers: [], intoSectionWithIdentifier: "zz") }, "appending to a section the snapshot lacks raises")
    snapshot.appendItems(withIdentifiers: [])
    check(items(snapshot) == "b,c,a", "appending nothing changes nothing")

    check(raises { snapshot.insertItems(withIdentifiers: ["q"], beforeItemWithIdentifier: "zz") }, "inserting next to an item the snapshot lacks raises")
    snapshot.insertItems(withIdentifiers: ["c"], beforeItemWithIdentifier: "b")
    check(items(snapshot, in: "s1") == "c,b" && items(snapshot, in: "s2") == "a", "inserting an item the snapshot has moves it, across sections too")
    check(raises { snapshot.insertItems(withIdentifiers: ["b"], beforeItemWithIdentifier: "b") } && items(snapshot) == "c,b,a", "inserting an item next to itself raises")
    check(raises { snapshot.insertItems(withIdentifiers: ["k", "k"], afterItemWithIdentifier: "b") } && items(snapshot) == "c,b,a",
          "inserting a list that names an item twice raises and changes nothing")
    snapshot.insertItems(withIdentifiers: ["m", "n"], afterItemWithIdentifier: "b")
    check(items(snapshot) == "c,b,m,n,a" && items(snapshot, in: "s1") == "c,b,m,n", "inserting after an item")

    check(raises { snapshot.moveItem(withIdentifier: "zz", beforeItemWithIdentifier: "b") } && raises { snapshot.moveItem(withIdentifier: "b", beforeItemWithIdentifier: "zz") },
          "moving an item the snapshot lacks, or next to one it lacks, raises")
    check(raises { snapshot.moveItem(withIdentifier: "b", afterItemWithIdentifier: "b") }, "moving an item next to itself raises")
    snapshot.moveItem(withIdentifier: "n", beforeItemWithIdentifier: "b")
    snapshot.moveItem(withIdentifier: "c", afterItemWithIdentifier: "a")
    check(items(snapshot, in: "s1") == "n,b,m" && items(snapshot, in: "s2") == "a,c", "moving an item, across sections too")

    snapshot.deleteItems(withIdentifiers: ["zz", "m"])
    check(items(snapshot) == "n,b,a,c", "deleting passes over items the snapshot lacks")
    check(raises { snapshot.deleteItems(withIdentifiers: ["a", "a"]) } && items(snapshot) == "n,b,a,c", "deleting a list that names an item twice raises and changes nothing")
    snapshot.appendItems(withIdentifiers: ["s1"], intoSectionWithIdentifier: "s1")
    check(items(snapshot, in: "s1") == "n,b,s1" && snapshot.sectionIdentifier(forSectionContainingItemIdentifier: "s1") == "s1", "an item may have a section's identifier")
}

private func runSnapshotSectionTests() {
    let snapshot = Snapshot()
    snapshot.appendSections(withIdentifiers: ["s1", "s2"])
    check(raises { snapshot.appendSections(withIdentifiers: ["s1"]) } && raises { snapshot.appendSections(withIdentifiers: ["s3", "s3"]) } && sections(snapshot) == "s1,s2",
          "appending a section the snapshot has, or one twice, raises and changes nothing")
    snapshot.appendSections(withIdentifiers: [])
    snapshot.appendItems(withIdentifiers: ["a", "b"], intoSectionWithIdentifier: "s1")
    snapshot.appendItems(withIdentifiers: ["c"], intoSectionWithIdentifier: "s2")
    check(raises { snapshot.insertSections(withIdentifiers: ["s0"], beforeSectionWithIdentifier: "zz") }
            && raises { snapshot.insertSections(withIdentifiers: ["s2"], beforeSectionWithIdentifier: "s1") }
            && raises { snapshot.insertSections(withIdentifiers: ["k", "k"], afterSectionWithIdentifier: "s1") } && sections(snapshot) == "s1,s2",
          "inserting next to a section the snapshot lacks, one it has, or one twice, raises")
    snapshot.insertSections(withIdentifiers: ["s0"], beforeSectionWithIdentifier: "s1")
    snapshot.insertSections(withIdentifiers: ["s9"], afterSectionWithIdentifier: "s1")
    check(sections(snapshot) == "s0,s1,s9,s2" && snapshot.numberOfItems(inSection: "s9") == 0, "inserting sections before and after")

    check(raises { snapshot.moveSection(withIdentifier: "s1", beforeSectionWithIdentifier: "s1") }
            && raises { snapshot.moveSection(withIdentifier: "zz", beforeSectionWithIdentifier: "s1") }
            && raises { snapshot.moveSection(withIdentifier: "s1", afterSectionWithIdentifier: "zz") }, "moving a section next to itself, or one the snapshot lacks, raises")
    snapshot.moveSection(withIdentifier: "s2", beforeSectionWithIdentifier: "s0")
    check(sections(snapshot) == "s2,s0,s1,s9" && items(snapshot) == "c,a,b", "a section moves with its items")
    snapshot.moveSection(withIdentifier: "s2", afterSectionWithIdentifier: "s9")
    check(sections(snapshot) == "s0,s1,s9,s2" && items(snapshot) == "a,b,c", "moving a section after the last")

    snapshot.deleteSections(withIdentifiers: ["zz", "s1"])
    check(sections(snapshot) == "s0,s9,s2" && items(snapshot) == "c", "deleting a section takes its items, and passes over sections the snapshot lacks")
    check(raises { snapshot.deleteSections(withIdentifiers: ["s0", "s0"]) } && sections(snapshot) == "s0,s9,s2", "deleting a list that names a section twice raises and changes nothing")
}

private func runSnapshotMarkTests() {
    let snapshot = Snapshot()
    snapshot.appendSections(withIdentifiers: ["s"])
    snapshot.appendItems(withIdentifiers: ["a", "b", "c"])
    check(snapshot.reloadedItemIdentifiers.isEmpty && snapshot.reconfiguredItemIdentifiers.isEmpty && snapshot.reloadedSectionIdentifiers.isEmpty, "nothing is marked at first")
    // What a refused request leaves marked is not looked at: another snapshot is asked.
    let refusing = snapshot.copy() as! Snapshot
    check(raises { refusing.reloadItems(withIdentifiers: ["zz"]) } && raises { refusing.reloadItems(withIdentifiers: ["b", "a", "b"]) }
            && raises { refusing.reconfigureItems(withIdentifiers: ["zz"]) } && raises { refusing.reloadSections(withIdentifiers: ["zz"]) }
            && raises { refusing.reloadSections(withIdentifiers: ["s", "s"]) }, "marking what the snapshot lacks, or the same twice in a list, raises")
    snapshot.reloadItems(withIdentifiers: ["b", "a"])
    snapshot.reloadItems(withIdentifiers: ["c", "a"])
    snapshot.reloadItems(withIdentifiers: [])
    check((snapshot.reloadedItemIdentifiers as [String]) == ["b", "a", "c"], "items are marked once, in the order they were first marked")
    snapshot.reconfigureItems(withIdentifiers: ["c", "a"])
    check((snapshot.reconfiguredItemIdentifiers as [String]) == ["c", "a"] && (snapshot.reloadedItemIdentifiers as [String]) == ["b", "a", "c"],
          "reconfigured items are a list of their own")
    snapshot.reloadSections(withIdentifiers: ["s"])
    snapshot.reloadSections(withIdentifiers: ["s"])
    check((snapshot.reloadedSectionIdentifiers as [String]) == ["s"], "a section is marked once")

    let apart = Snapshot()
    apart.appendSections(withIdentifiers: ["s"])
    apart.appendItems(withIdentifiers: ["a", "b", "c"])
    check(apart.isEqual(snapshot), "marks do not count in equality")
    let copied = snapshot.copy() as! Snapshot
    check((copied.reloadedItemIdentifiers as [String]) == ["b", "a", "c"] && (copied.reconfiguredItemIdentifiers as [String]) == ["c", "a"]
            && (copied.reloadedSectionIdentifiers as [String]) == ["s"], "a copy keeps the marks")
    snapshot.deleteItems(withIdentifiers: ["a"])
    check((snapshot.reloadedItemIdentifiers as [String]) == ["b", "a", "c"] && (snapshot.reconfiguredItemIdentifiers as [String]) == ["c", "a"], "a deleted item stays marked")
    snapshot.deleteSections(withIdentifiers: ["s"])
    check((snapshot.reloadedSectionIdentifiers as [String]) == ["s"] && snapshot.numberOfItems == 0, "a deleted section stays marked")
    snapshot.deleteAllItems()
    check((snapshot.reloadedItemIdentifiers as [String]) == ["b", "a", "c"], "deleting everything leaves the marks")
}
