import Foundation
import UIKit

// Diffable data sources: snapshots and section snapshots, and table and collection views fed by
// them. Values marked as observed were recorded from the system's UIKit on Mac Catalyst 27.0.

func runDiffableTests() {
    runSnapshotValueTests()
    runSectionSnapshotValueTests()
    runTableDiffableTests()
    runCollectionDiffableTests()
}

func runSnapshotValueTests() {
    var snapshot = NSDiffableDataSourceSnapshot<String, Int>()
    check(snapshot.numberOfSections == 0 && snapshot.numberOfItems == 0, "an empty snapshot")
    snapshot.appendSections(["a", "b"])
    snapshot.appendItems([1, 2, 3], toSection: "a")
    snapshot.appendItems([4, 5])
    check(snapshot.sectionIdentifiers == ["a", "b"] && snapshot.itemIdentifiers == [1, 2, 3, 4, 5], "appending")
    check(snapshot.numberOfItems(inSection: "a") == 3 && snapshot.itemIdentifiers(inSection: "b") == [4, 5],
          "items of a section")
    check(snapshot.sectionIdentifier(containingItem: 4) == "b" && snapshot.sectionIdentifier(containingItem: 9) == nil,
          "the section of an item")
    check(snapshot.indexOfItem(4) == 3 && snapshot.indexOfItem(9) == nil && snapshot.indexOfSection("b") == 1
          && snapshot.indexOfSection("z") == nil, "indexes")

    var copy = snapshot
    copy.insertItems([0], beforeItem: 1)
    copy.insertItems([6], afterItem: 5)
    copy.moveItem(3, beforeItem: 1)
    check(copy.itemIdentifiers == [0, 3, 1, 2, 4, 5, 6] && snapshot.itemIdentifiers == [1, 2, 3, 4, 5], "a copy changes alone")
    copy.deleteItems([0, 42])
    copy.insertSections(["c"], beforeSection: "a")
    copy.moveSection("b", beforeSection: "c")
    check(copy.sectionIdentifiers == ["b", "c", "a"] && copy.itemIdentifiers == [4, 5, 6, 3, 1, 2], "sections move with their items")
    copy.deleteSections(["b"])
    check(copy.itemIdentifiers == [3, 1, 2] && copy.numberOfSections == 2, "deleting a section takes its items")
    copy.reloadItems([1])
    copy.reconfigureItems([2])
    copy.reloadSections(["a"])
    check(copy.reloadedItemIdentifiers == [1] && copy.reconfiguredItemIdentifiers == [2] && copy.reloadedSectionIdentifiers == ["a"],
          "marks")
    copy.deleteAllItems()
    check(copy.numberOfSections == 0 && copy.numberOfItems == 0, "deleting everything")
}

func runSectionSnapshotValueTests() {
    var section = NSDiffableDataSourceSectionSnapshot<String>()
    section.append(["a", "b"])
    section.append(["a1", "a2"], to: "a")
    section.append(["a1x"], to: "a1")
    check(section.items == ["a", "a1", "a1x", "a2", "b"] && section.rootItems == ["a", "b"], "a tree")
    check(section.visibleItems == ["a", "b"] && !section.isVisible("a1"), "children are hidden until expanded")
    section.expand(["a"])
    check(section.visibleItems == ["a", "a1", "a2", "b"] && section.isExpanded("a"), "expanding")
    // The SDK declares the expanded items from iOS 18.1, later than the tests' deployment target.
    if #available(iOS 18.1, tvOS 18.1, *) { check(section.expandedItems == ["a"], "the expanded items") }
    check(section.level(of: "a1x") == 2 && section.parent(of: "a1x") == "a1" && section.parent(of: "a") == nil
          && section.index(of: "a2") == 3 && section.index(of: "z") == nil && section.contains("b"), "questions")
    let child = section.snapshot(of: "a")
    check(child.items == ["a1", "a1x", "a2"] && child.rootItems == ["a1", "a2"], "a snapshot of a parent's children")
    check(section.snapshot(of: "a", includingParent: true).rootItems == ["a"], "including the parent")
    section.delete(["a1"])
    check(section.items == ["a", "a2", "b"], "deleting takes children too")
    section.collapse(["a"])
    check(section.visibleItems == ["a", "b"], "collapsing")

    // Observed on Mac Catalyst 27.0: insertSnapshot:afterItem: answers the item when it has no children,
    // what follows its descendants when it has, and nil when nothing follows. Called through the runtime,
    // as Swift would take the answer for non-null.
    func insertAfter(_ roots: [String], _ children: [String: [String]], _ anchor: String, _ inserted: [String]) -> (Any?, [String]) {
        let target = NSDiffableDataSourceSectionSnapshotReference()
        target.appendItems(roots)
        for (parent, list) in children { target.appendItems(list, intoParentItem: parent) }
        let other = NSDiffableDataSourceSectionSnapshotReference()
        other.appendItems(inserted)
        let answer = target.perform(NSSelectorFromString("insertSnapshot:afterItem:"), with: other, with: anchor)?.takeUnretainedValue()
        return (answer, target.items.map { $0 as! String })
    }
    let (plain, plainItems) = insertAfter(["a", "b", "c"], [:], "a", ["x", "y"])
    check(plain as? String == "a" && plainItems == ["a", "x", "y", "b", "c"], "QUIRK: after a childless item, the item")
    let (parent, parentItems) = insertAfter(["a", "b"], ["a": ["a1", "a2"]], "a", ["x"])
    check(parent as? String == "b" && parentItems == ["a", "a1", "a2", "x", "b"], "QUIRK: after a parent, what follows its descendants")
    let (last, _) = insertAfter(["a", "b", "c"], [:], "c", ["x"])
    check(last == nil, "QUIRK: after the last item, nil")
    let (empty, _) = insertAfter(["a", "b"], [:], "a", [])
    check(empty == nil, "QUIRK: an empty snapshot, nil")
}

final class DiffableTableLog {
    var cells: [String] = []
}

func runTableDiffableTests() {
    let table = UITableView(frame: CGRect(x: 0, y: 0, width: 320, height: 480), style: .plain)
    table.register(UITableViewCell.self, forCellReuseIdentifier: "c")
    let log = DiffableTableLog()
    let source = UITableViewDiffableDataSource<Int, String>(tableView: table) { tableView, indexPath, item in
        log.cells.append(item)
        return tableView.dequeueReusableCell(withIdentifier: "c", for: indexPath)
    }
    check(table.dataSource === source, "the data source makes itself the table's")
    var snapshot = NSDiffableDataSourceSnapshot<Int, String>()
    snapshot.appendSections([0])
    snapshot.appendItems(["a", "b", "c"])
    source.apply(snapshot, animatingDifferences: false)
    table.layoutIfNeeded()
    check(log.cells == ["a", "b", "c"] && table.numberOfRows(inSection: 0) == 3, "the first snapshot")
    check(source.itemIdentifier(for: IndexPath(indexes: [0, 1])) == "b" && source.indexPath(for: "c") == IndexPath(indexes: [0, 2])
          && source.indexPath(for: "z") == nil && source.sectionIdentifier(for: 0) == 0 && source.index(for: 0) == 0,
          "identifiers and index paths")
    let cellB = table.cellForRow(at: IndexPath(indexes: [0, 1]))
    log.cells = []
    snapshot.insertItems(["x"], beforeItem: "a")
    snapshot.deleteItems(["c"])
    source.apply(snapshot, animatingDifferences: true)
    table.layoutIfNeeded()
    // Observed: an animated change asks only for the new item's cell; the others move.
    check(log.cells == ["x"] && table.cellForRow(at: IndexPath(indexes: [0, 2])) === cellB, "a change asks only for new cells")
    check(source.snapshot().itemIdentifiers == ["x", "a", "b"] && source.snapshot().reloadedItemIdentifiers.isEmpty,
          "the snapshot shown")
    log.cells = []
    var reload = source.snapshot()
    reload.reloadItems(["a"])
    source.apply(reload, animatingDifferences: true)
    table.layoutIfNeeded()
    check(log.cells == ["a"], "reloading an item asks for its cell")
    log.cells = []
    source.apply(reload, animatingDifferences: false)
    table.layoutIfNeeded()
    // Observed: a table's change without animation asks for every visible cell.
    check(log.cells == ["x", "a", "b"], "applying without animation asks for every cell")
    log.cells = []
    source.applySnapshotUsingReloadData(reload)
    table.layoutIfNeeded()
    check(log.cells == ["x", "a", "b"], "applying by reloading asks for every cell")
}

func runCollectionDiffableTests() {
    let layout = UICollectionViewFlowLayout()
    let collection = UICollectionView(frame: CGRect(x: 0, y: 0, width: 320, height: 480), collectionViewLayout: layout)
    collection.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "c")
    let log = DiffableTableLog()
    let source = UICollectionViewDiffableDataSource<String, Int>(collectionView: collection) { collectionView, indexPath, item in
        log.cells.append("\(item)")
        return collectionView.dequeueReusableCell(withReuseIdentifier: "c", for: indexPath)
    }
    check(collection.dataSource === source, "the data source makes itself the collection view's")
    var snapshot = NSDiffableDataSourceSnapshot<String, Int>()
    snapshot.appendSections(["s", "t"])
    snapshot.appendItems([1, 2], toSection: "s")
    snapshot.appendItems([3], toSection: "t")
    source.apply(snapshot, animatingDifferences: false)
    collection.layoutIfNeeded()
    check(log.cells == ["1", "2", "3"] && collection.numberOfSections == 2 && collection.numberOfItems(inSection: 1) == 1,
          "the first snapshot")
    log.cells = []
    // Observed: a collection view's change asks only for new cells, with or without animation.
    snapshot.moveItem(3, beforeItem: 1)
    snapshot.appendItems([4], toSection: "t")
    source.apply(snapshot, animatingDifferences: false)
    collection.layoutIfNeeded()
    check(log.cells == ["4"] && source.itemIdentifier(for: IndexPath(indexes: [0, 0])) == 3, "a change asks only for new cells")
}
