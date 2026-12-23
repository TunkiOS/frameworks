import Foundation
import UIKit

final class CollationName: NSObject {
    @objc let name: String
    init(_ name: String) { self.name = name }
}

func runMoreCollectionsAndTablesTests() {
    runIndexedCollationTests()
    runCollectionControllerTests()
    runSectionSnapshotTests()
    runTablePresentationTests()
    runTableCellLabelTests()
    MainActor.assumeIsolated { runContentConfigurationTests() }
}

func runIndexedCollationTests() {
    let collation = UILocalizedIndexedCollation.current()
    // Observed (English): A to Z, then "#", for both the sections and the index.
    check(collation.sectionTitles.count == 27 && collation.sectionTitles.first == "A" && collation.sectionTitles.last == "#"
          && collation.sectionIndexTitles == collation.sectionTitles, "collation titles")
    check(collation.section(forSectionIndexTitle: 5) == 5, "an index title stands for its section")
    let sections = ["apple", "Banana", "Émile", "zed", "123", "#x", "", "  a", "ñ", "Øre", "Ölf", "ß", "æble", "日本"].map {
        collation.section(for: CollationName($0), collationStringSelector: #selector(getter: CollationName.name))
    }
    // Observed: letters without diacritics, the first character only, other scripts in Latin letters.
    check(sections == [0, 1, 4, 25, 26, 26, 26, 26, 13, 14, 14, 18, 0, 17], "collation sections \(sections)")
    let sorted = collation.sortedArray(from: ["b", "A", "a", "B", "é", "e"].map(CollationName.init),
                                       collationStringSelector: #selector(getter: CollationName.name))
    check(sorted.compactMap { ($0 as? CollationName)?.name } == ["a", "A", "b", "B", "e", "é"], "collation order")
}

func runCollectionControllerTests() {
    let layout = UICollectionViewFlowLayout()
    let controller = UICollectionViewController(collectionViewLayout: layout)
    // Observed defaults.
    check(controller.clearsSelectionOnViewWillAppear && controller.installsStandardGestureForInteractiveMovement
          && !controller.useLayoutToLayoutNavigationTransitions, "collection controller defaults")
    check(controller.collectionViewLayout === layout && !controller.isViewLoaded, "the layout before the view is loaded")
    let collection = controller.collectionView!
    check(controller.isViewLoaded && collection.collectionViewLayout === layout, "the collection view takes the layout")
    check(collection.dataSource === controller && collection.delegate === controller, "the controller is data source and delegate")
    // iOS documents the collection view as the controller's view; Mac Catalyst wraps it, so only the
    // containment is checked.
    check(collection === controller.view || collection.isDescendant(of: controller.view), "the collection view is in the view")
}


func runSectionSnapshotTests() {
    let collection = UICollectionView(frame: CGRect(x: 0, y: 0, width: 320, height: 480), collectionViewLayout: UICollectionViewFlowLayout())
    collection.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "c")
    let source = UICollectionViewDiffableDataSource<String, String>(collectionView: collection) { view, path, _ in
        view.dequeueReusableCell(withReuseIdentifier: "c", for: path)
    }
    var section = NSDiffableDataSourceSectionSnapshot<String>()
    section.append(["a", "b"])
    section.append(["a1", "a2"], to: "a")
    source.apply(section, to: "S", animatingDifferences: false)
    // Observed: only visible items become the section's items; the section is added.
    check(source.snapshot().sectionIdentifiers == ["S"] && source.snapshot().itemIdentifiers == ["a", "b"], "a collapsed section snapshot")
    section.expand(["a"])
    source.apply(section, to: "S", animatingDifferences: false)
    check(source.snapshot().itemIdentifiers == ["a", "a1", "a2", "b"], "an expanded section snapshot")
    let back = source.snapshot(for: "S")
    check(back.items == ["a", "a1", "a2", "b"] && back.isExpanded("a") && back.rootItems == ["a", "b"], "the section snapshot comes back")
    check(source.reorderingHandlers.canReorderItem == nil && source.sectionSnapshotHandlers.shouldExpandItem == nil, "handlers are nil by default")
}

func runTablePresentationTests() {
    let table = UITableView(frame: CGRect(x: 0, y: 0, width: 320, height: 480), style: .plain)
    let path = IndexPath(row: 2, section: 1)
    check(table.presentationIndexPath(forDataSourceIndexPath: path) == path && table.dataSourceSectionIndex(forPresentationSectionIndex: 4) == 4,
          "a table's presentation values are the data source's")
    var ran = false
    table.performUsingPresentationValues { ran = true }
    check(ran, "a table runs the block")
}

func runTableCellLabelTests() {
    // Observed: which labels each style has, and their fonts.
    let plain = UITableViewCell(style: .default, reuseIdentifier: nil)
    let value1 = UITableViewCell(style: .value1, reuseIdentifier: nil)
    let value2 = UITableViewCell(style: .value2, reuseIdentifier: nil)
    let subtitle = UITableViewCell(style: .subtitle, reuseIdentifier: nil)
    check(plain.textLabel != nil && plain.detailTextLabel == nil && plain.imageView != nil, "a default cell's views")
    check(value2.detailTextLabel != nil && value2.imageView == nil, "a value2 cell has no image view")
    check(plain.textLabel?.superview === plain.contentView && plain.textLabel?.font.pointSize == 17
          && value2.textLabel?.font.pointSize == 13 && subtitle.detailTextLabel?.font.pointSize == 15
          && value1.detailTextLabel?.font.pointSize == 17, "label fonts")
    check(value2.textLabel?.textAlignment == .right && value1.detailTextLabel?.textAlignment == .right
          && plain.textLabel?.textAlignment == .natural && plain.textLabel?.numberOfLines == 1, "label alignment")

    plain.textLabel?.text = "Title"
    plain.layoutIfNeeded()
    check(plain.textLabel?.frame == CGRect(x: 8, y: 0, width: 304, height: 44), "a default title fills the cell \(plain.textLabel!.frame)")
    check(plain.imageView?.superview == nil, "the image view is out of the cell without an image")
    let image = UIGraphicsImageRenderer(size: CGSize(width: 20, height: 20)).image { _ in }
    plain.imageView?.image = image
    plain.setNeedsLayout()
    plain.layoutIfNeeded()
    check(plain.imageView?.superview === plain.contentView && plain.imageView?.frame == CGRect(x: 8, y: 12, width: 20, height: 20)
          && plain.textLabel?.frame == CGRect(x: 43, y: 0, width: 269, height: 44), "the image comes before the title")

    value1.textLabel?.text = "Title"
    value1.detailTextLabel?.text = "Detail"
    value1.layoutIfNeeded()
    let title = value1.textLabel!.frame, detail = value1.detailTextLabel!.frame
    check(title.minX == 8 && detail.maxX == 312 && abs(title.midY - 22) <= 1 && abs(detail.midY - 22) <= 1, "value1 labels")

    subtitle.textLabel?.text = "Title"
    subtitle.detailTextLabel?.text = "Detail"
    subtitle.layoutIfNeeded()
    let top = subtitle.textLabel!.frame, bottom = subtitle.detailTextLabel!.frame
    check(top.minX == 8 && bottom.minX == 8 && bottom.minY == top.maxY && abs((top.minY + bottom.maxY) / 2 - 22) <= 1, "subtitle labels")

    value2.textLabel?.text = "T"
    value2.detailTextLabel?.text = "D"
    value2.layoutIfNeeded()
    check(value2.textLabel?.frame.minX == 8 && value2.textLabel?.frame.width == 91 && value2.detailTextLabel?.frame.minX == 105, "value2 labels")

    // The pre-3.0 properties reach the title label and image view (observed through key-value coding).
    let old = UITableViewCell(style: .default, reuseIdentifier: nil)
    old.setValue("Hello", forKey: "text")
    old.setValue(UIColor.blue, forKey: "selectedTextColor")
    old.setValue(image, forKey: "selectedImage")
    check(old.textLabel?.text == "Hello" && old.textLabel?.highlightedTextColor == .blue && old.imageView?.highlightedImage === image,
          "the old properties reach the views")
    check((old.value(forKey: "hidesAccessoryWhenEditing") as? Bool) == true && old.value(forKey: "target") == nil, "old defaults")

    let header = UITableViewHeaderFooterView(reuseIdentifier: "h")
    header.frame = CGRect(x: 0, y: 0, width: 320, height: 40)
    header.textLabel?.text = "Header"
    header.layoutIfNeeded()
    check(header.textLabel?.superview === header.contentView && header.textLabel?.frame.minX == 15, "a header's text label")
}
