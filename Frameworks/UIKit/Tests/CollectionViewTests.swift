import Foundation
import UIKit

// UICollectionView with a flow layout: the defaults, layout attributes, the frames the flow layout
// gives, asking the data source for cells and supplementary views, selection, scrolling to items and
// batch updates. Values marked as observed were recorded from the system's UIKit on Mac Catalyst 27.0.

final class CollectionSource: NSObject, UICollectionViewDataSource, UICollectionViewDelegate {
    var log: [String] = []
    var counts = [5]
    var headers = false
    func numberOfSections(in collectionView: UICollectionView) -> Int { counts.count }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { counts[section] }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "c", for: indexPath)
        log.append("cell\(indexPath[0]).\(indexPath[1])")
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String,
                        at indexPath: IndexPath) -> UICollectionReusableView {
        log.append("header\(indexPath[0])")
        return collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "h", for: indexPath)
    }
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        log.append("willDisplay\(indexPath[0]).\(indexPath[1])")
    }
    func collectionView(_ collectionView: UICollectionView, didEndDisplaying cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        log.append("didEnd\(indexPath[0]).\(indexPath[1])")
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        log.append("didSelect\(indexPath[1])")
    }
    func collectionView(_ collectionView: UICollectionView, didDeselectItemAt indexPath: IndexPath) {
        log.append("didDeselect\(indexPath[1])")
    }
}

private func items(_ list: [IndexPath]?) -> [[Int]] { (list ?? []).map { [$0[0], $0[1]] } }

private func item(_ section: Int, _ item: Int) -> IndexPath { IndexPath(indexes: [section, item]) }

private func makeCollection(width: CGFloat = 330, height: CGFloat = 100, source: CollectionSource) -> UICollectionView {
    let layout = UICollectionViewFlowLayout()
    layout.itemSize = CGSize(width: 100, height: 50)
    let collection = UICollectionView(frame: CGRect(x: 0, y: 0, width: width, height: height), collectionViewLayout: layout)
    collection.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "c")
    collection.register(UICollectionReusableView.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
                        withReuseIdentifier: "h")
    collection.dataSource = source
    collection.delegate = source
    return collection
}

func runCollectionViewTests() {
    runLayoutAttributesTests()
    runCollectionDefaultsTests()
    runCollectionLayoutTests()
    runCollectionSelectionTests()
    runCollectionScrollTests()
    runCollectionUpdateTests()
}

func runLayoutAttributesTests() {
    let attributes = UICollectionViewLayoutAttributes(forCellWith: item(1, 2))
    check(attributes.frame == .zero && attributes.alpha == 1 && attributes.zIndex == 0 && !attributes.isHidden,
          "attributes start empty and opaque")
    check(attributes.representedElementCategory == .cell && attributes.representedElementKind == nil, "cell attributes")
    attributes.frame = CGRect(x: 10, y: 20, width: 30, height: 40)
    check(attributes.center == CGPoint(x: 25, y: 40) && attributes.bounds == CGRect(x: 0, y: 0, width: 30, height: 40)
          && attributes.size == CGSize(width: 30, height: 40), "the frame sets the center and size")
    let copy = attributes.copy() as! UICollectionViewLayoutAttributes
    check(copy !== attributes && copy == attributes && copy.isEqual(attributes), "a copy is equal and distinct")
    copy.alpha = 0.5
    check(copy != attributes, "a changed copy differs")
    let header = UICollectionViewLayoutAttributes(forSupplementaryViewOfKind: "k", with: item(0, 0))
    check(header.representedElementCategory == .supplementaryView && header.representedElementKind == "k",
          "supplementary attributes")

    let base = UICollectionViewLayout()
    check(base.collectionViewContentSize == .zero && base.layoutAttributesForElements(in: .infinite) == nil
          && !base.shouldInvalidateLayout(forBoundsChange: .zero), "the base layout places nothing")
    let cell = UICollectionViewCell()
    check(cell.frame == .zero && cell.contentView.frame == .zero && cell.reuseIdentifier == nil, "a cell made with no frame")
}

func runCollectionDefaultsTests() {
    let layout = UICollectionViewFlowLayout()
    check(layout.itemSize == CGSize(width: 50, height: 50) && layout.minimumLineSpacing == 10
          && layout.minimumInteritemSpacing == 10 && layout.scrollDirection == .vertical
          && layout.headerReferenceSize == .zero && layout.sectionInset.top == 0 && layout.sectionInset.left == 0 && layout.sectionInset.bottom == 0 && !layout.sectionHeadersPinToVisibleBounds,
          "flow layout defaults")
    let collection = UICollectionView(frame: CGRect(x: 0, y: 0, width: 200, height: 300), collectionViewLayout: layout)
    check(layout.collectionView === collection, "the layout knows its collection view")
    check(collection.dragInteractionEnabled && collection.reorderingCadence == .immediate
          && collection.selfSizingInvalidation == .enabled && !collection.remembersLastFocusedIndexPath
          && collection.allowsFocus && !collection.allowsFocusDuringEditing && !collection.isEditing
          && collection.allowsSelection && !collection.allowsMultipleSelection && collection.isPrefetchingEnabled,
          "collection view defaults")
    // Observed: without a data source there is one section.
    check(collection.numberOfSections == 1 && collection.numberOfItems(inSection: 0) == 0, "one empty section with no data source")
    check(collection.indexPathsForSelectedItems == [], "nothing selected")
}

func runCollectionLayoutTests() {
    let source = CollectionSource()
    source.headers = true
    let collection = makeCollection(source: source)
    (collection.collectionViewLayout as! UICollectionViewFlowLayout).headerReferenceSize = CGSize(width: 0, height: 20)
    check(collection.numberOfSections == 1 && collection.numberOfItems(inSection: 0) == 5, "counts")
    collection.layoutIfNeeded()
    // Observed: cells are asked for in order, each shown before the next, then the header.
    check(source.log == ["cell0.0", "willDisplay0.0", "cell0.1", "willDisplay0.1", "cell0.2", "willDisplay0.2",
                         "cell0.3", "willDisplay0.3", "cell0.4", "willDisplay0.4", "header0"], "cells, then the header")
    check(collection.contentSize == CGSize(width: 330, height: 130), "content size")
    let frames = (0..<5).map { collection.cellForItem(at: item(0, $0))!.frame }
    // Observed: a full line is justified; the last line starts at the leading edge.
    check(frames == [CGRect(x: 0, y: 20, width: 100, height: 50), CGRect(x: 115, y: 20, width: 100, height: 50),
                     CGRect(x: 230, y: 20, width: 100, height: 50), CGRect(x: 0, y: 80, width: 100, height: 50),
                     CGRect(x: 115, y: 80, width: 100, height: 50)], "flow frames")
    let cell = collection.cellForItem(at: item(0, 0))!
    check(cell.contentView.frame == CGRect(x: 0, y: 0, width: 100, height: 50) && cell.reuseIdentifier == "c",
          "the content view fills the cell")
    let header = collection.supplementaryView(forElementKind: UICollectionView.elementKindSectionHeader, at: item(0, 0))
    check(header?.frame == CGRect(x: 0, y: 0, width: 330, height: 20)
          && collection.indexPathsForVisibleSupplementaryElements(ofKind: UICollectionView.elementKindSectionHeader) == [item(0, 0)],
          "the header")
    check(items(collection.indexPathsForVisibleItems) == [[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]
          && collection.visibleCells.count == 5 && collection.indexPath(for: cell) == item(0, 0), "visible items")
    check(collection.indexPathForItem(at: CGPoint(x: 10, y: 30)) == item(0, 0)
          && collection.indexPathForItem(at: CGPoint(x: 105, y: 30)) == nil, "items under points")
    check(collection.cellForItem(at: item(0, 9)) == nil && collection.layoutAttributesForItem(at: item(0, 9)) == nil,
          "an item that does not exist")

    let layout = collection.collectionViewLayout
    check(!layout.shouldInvalidateLayout(forBoundsChange: CGRect(x: 0, y: 30, width: 330, height: 50))
          && layout.shouldInvalidateLayout(forBoundsChange: CGRect(x: 0, y: 0, width: 200, height: 100)),
          "a vertical flow layout follows the width")
    source.log = []
    collection.frame = CGRect(x: 0, y: 0, width: 100, height: 300)
    collection.layoutIfNeeded()
    // Observed: one item to a line is centered.
    check(collection.contentSize == CGSize(width: 100, height: 310) && collection.cellForItem(at: item(0, 1))?.frame
          == CGRect(x: 0, y: 80, width: 100, height: 50), "narrower view")

    let reused = UICollectionView(frame: CGRect(x: 0, y: 0, width: 330, height: 50), collectionViewLayout: UICollectionViewFlowLayout())
    let reuseSource = CollectionSource()
    reuseSource.counts = [40]
    reused.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "c")
    reused.dataSource = reuseSource
    reused.delegate = reuseSource
    reused.layoutIfNeeded()
    reused.contentOffset = CGPoint(x: 0, y: 120)
    reused.layoutIfNeeded()
    check(reused.cellForItem(at: item(0, 0)) == nil && reuseSource.log.contains("didEnd0.0"),
          "a cell that leaves the view is taken off it")
}

func runCollectionSelectionTests() {
    let source = CollectionSource()
    source.counts = [4, 2]
    let collection = makeCollection(width: 200, height: 300, source: source)
    collection.layoutIfNeeded()
    source.log = []
    collection.selectItem(at: item(0, 2), animated: false, scrollPosition: [])
    collection.selectItem(at: item(0, 3), animated: false, scrollPosition: [])
    check(items(collection.indexPathsForSelectedItems) == [[0, 3]] && source.log.isEmpty, "single selection replaces quietly")
    check(collection.cellForItem(at: item(0, 3))!.isSelected && !collection.cellForItem(at: item(0, 2))!.isSelected,
          "cells follow the selection")
    collection.allowsMultipleSelection = true
    collection.selectItem(at: item(0, 1), animated: false, scrollPosition: [])
    check(items(collection.indexPathsForSelectedItems) == [[0, 1], [0, 3]], "multiple selection")
    collection.allowsMultipleSelection = false
    // Observed: turning multiple selection off keeps the latest selected item.
    check(items(collection.indexPathsForSelectedItems) == [[0, 1]], "turning multiple selection off keeps the latest")
    collection.deselectItem(at: item(0, 1), animated: false)
    check(collection.indexPathsForSelectedItems == [], "deselect")
    collection.selectItem(at: item(0, 1), animated: false, scrollPosition: [])
    collection.reloadData()
    // Observed: reloading clears the selection.
    check(collection.indexPathsForSelectedItems == [], "reloading clears the selection")

    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 300))
    window.addSubview(collection)
    window.makeKeyAndVisible()
    collection.layoutIfNeeded()
    collection.selectItem(at: item(0, 0), animated: false, scrollPosition: [])
    source.log = []
    let finger = Finger(window, 100, 80, at: 9000)
    finger.up(at: 9000.05)
    check(source.log == ["didDeselect0", "didSelect1"] && items(collection.indexPathsForSelectedItems) == [[0, 1]],
          "a tap selects an item, telling the delegate")
    window.isHidden = true
}

func runCollectionScrollTests() {
    let source = CollectionSource()
    let collection = makeCollection(source: source)
    collection.layoutIfNeeded()
    // Observed: positions are kept inside the content (content 110 high, view 100).
    collection.selectItem(at: item(0, 4), animated: false, scrollPosition: .top)
    check(collection.contentOffset == CGPoint(x: 0, y: 10), "selecting can scroll an item to the top")
    collection.contentOffset = .zero
    collection.scrollToItem(at: item(0, 4), at: .centeredVertically, animated: false)
    check(collection.contentOffset == CGPoint(x: 0, y: 10), "centering is kept inside the content")
    collection.scrollToItem(at: item(0, 0), at: [], animated: false)
    check(collection.contentOffset == .zero, "no position scrolls as little as shows the item")
}

func runCollectionUpdateTests() {
    let source = CollectionSource()
    source.counts = [4, 2]
    let collection = makeCollection(width: 200, height: 300, source: source)
    collection.layoutIfNeeded()
    collection.selectItem(at: item(0, 1), animated: false, scrollPosition: [])
    source.log = []
    let third = collection.cellForItem(at: item(0, 3))
    var finished = false
    collection.performBatchUpdates({
        source.counts[0] = 5
        collection.insertItems(at: [item(0, 0)])
    }, completion: { finished = $0 })
    // Observed: cells and the selection move at once, the new item is asked for at the next layout, and the
    // completion is called later.
    check(!finished && source.log.isEmpty && collection.cellForItem(at: item(0, 4)) === third
          && items(collection.indexPathsForSelectedItems) == [[0, 2]], "inserting moves cells and the selection")
    collection.layoutIfNeeded()
    check(source.log.contains("cell0.0"), "the new item is asked for at layout")
    source.log = []
    collection.performBatchUpdates({
        source.counts[0] = 4
        collection.deleteItems(at: [item(0, 4)])
    }, completion: nil)
    check(source.log == ["didEnd0.4"] && items(collection.indexPathsForSelectedItems) == [[0, 2]], "deleting retires the cell")
    collection.layoutIfNeeded()
    source.log = []
    collection.reloadItems(at: [item(1, 0)])
    check(source.log == ["didEnd1.0"], "reloading an item retires its cell")
    collection.layoutIfNeeded()
    source.log = []
    let before = collection.cellForItem(at: item(1, 1))
    collection.reconfigureItems(at: [item(1, 1)])
    check(source.log == ["cell1.1"] && collection.cellForItem(at: item(1, 1)) === before, "reconfiguring keeps the cell")
}
