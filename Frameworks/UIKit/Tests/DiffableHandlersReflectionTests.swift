import Foundation
import UIKit

// What reflection shows of a collection view data source's handler values, and how those values
// behave as a program sees them. The expected text and results were recorded from the system's
// UIKit on Mac Catalyst 27.0 by running this same code against it, with addresses masked.

/// The text with every hexadecimal address replaced by `0x`.
private func masked(_ text: String) -> String {
    text.replacingOccurrences(of: "0x[0-9a-f]+", with: "0x", options: .regularExpression)
}

/// The labels of a value's reflected children, in order.
private func labels(_ value: Any) -> [String] {
    Mirror(reflecting: value).children.map { $0.label ?? "" }
}

/// The types of a value's reflected children, in order.
private func types(_ value: Any) -> [String] {
    Mirror(reflecting: value).children.map { String(describing: type(of: $0.value)) }
}

/// The Objective-C handlers object a handlers value reflects first.
private func implementation(_ value: Any) -> NSObject? {
    Mirror(reflecting: value).children.first { $0.label == "_impl" }?.value as? NSObject
}

/// Whether the handlers value's Objective-C object has a block for the key.
private func hasBlock(_ value: Any, _ key: String) -> Bool {
    implementation(value)?.value(forKey: key) != nil
}

/// What dump writes for a value, addresses masked.
private func dumped(_ value: Any) -> String {
    var text = ""
    dump(value, to: &text)
    return masked(text)
}

@MainActor func runDiffableHandlersReflectionTests() {
    typealias Source = UICollectionViewDiffableDataSource<Int, String>
    let sourcePath = "UIKit.UICollectionViewDiffableDataSource<Swift.Int, Swift.String>"
    let transaction = "Optional<(NSDiffableDataSourceTransaction<Int, String>) -> ()>"

    // Reordering handlers: the Objective-C object, then a field for each block.
    let reorderingObject = "<UICollectionViewDiffableDataSourceReorderingHandlers: 0x>"
    var reordering = Source.ReorderingHandlers()
    check(labels(reordering) == ["_impl", "_canReorderItemHandler", "_willReorderItemHandler", "_didReorderItemHandler"],
          "reordering handlers' reflected fields: \(labels(reordering))")
    check(types(reordering) == ["UICollectionViewDiffableDataSourceReorderingHandlers", "Optional<(String) -> Bool>", transaction, transaction],
          "reordering handlers' field types: \(types(reordering))")
    check(Mirror(reflecting: reordering).displayStyle == .struct, "reordering handlers reflect as a struct")
    check(masked(String(describing: reordering))
          == "ReorderingHandlers(_impl: \(reorderingObject), _canReorderItemHandler: nil, _willReorderItemHandler: nil, _didReorderItemHandler: nil)",
          "default reordering handlers print as the system's: \(reordering)")
    check(masked(String(reflecting: reordering))
          == "\(sourcePath).ReorderingHandlers(_impl: \(reorderingObject), _canReorderItemHandler: nil, _willReorderItemHandler: nil, _didReorderItemHandler: nil)",
          "default reordering handlers' debug text")
    check(dumped(reordering) == """
        ▿ \(sourcePath).ReorderingHandlers
          - _impl: \(reorderingObject) #0
            - super: NSObject
          - _canReorderItemHandler: nil
          - _willReorderItemHandler: nil
          - _didReorderItemHandler: nil

        """, "default reordering handlers dump as the system's: \(dumped(reordering))")
    check(!hasBlock(reordering, "canReorderItemHandler") && !hasBlock(reordering, "willReorderHandler") && !hasBlock(reordering, "didReorderHandler"),
          "a new value's object has no blocks")
    check(implementation(Source.ReorderingHandlers()) !== implementation(Source.ReorderingHandlers()), "each new value has its own object")

    // A block that is set shows in its field and on the object; the object stays the same one.
    let object = implementation(reordering)
    reordering.canReorderItem = { $0 == "a" }
    reordering.willReorder = { _ in }
    check(masked(String(describing: reordering))
          == "ReorderingHandlers(_impl: \(reorderingObject), _canReorderItemHandler: Optional((Function)), _willReorderItemHandler: Optional((Function)), _didReorderItemHandler: nil)",
          "set blocks print as functions: \(reordering)")
    check(implementation(reordering) === object, "setting a block keeps the object")
    check(hasBlock(reordering, "canReorderItemHandler") && hasBlock(reordering, "willReorderHandler") && !hasBlock(reordering, "didReorderHandler"),
          "the object has the blocks that were set")
    check(reordering.canReorderItem?("a") == true && reordering.canReorderItem?("b") == false && reordering.didReorder == nil,
          "the value answers the blocks it was given")

    // A copy shares the object: a block set on the copy reaches the object, while the first
    // value's own fields stay as they were.
    var copy = reordering
    check(implementation(copy) === object, "a copy shares the object")
    copy.didReorder = { _ in }
    copy.canReorderItem = nil
    check(reordering.didReorder == nil && reordering.canReorderItem != nil, "the first value's fields are unchanged by the copy")
    check(hasBlock(reordering, "didReorderHandler") && !hasBlock(reordering, "canReorderItemHandler"), "the shared object follows the copy")

    // Section snapshot handlers: the same shape, with five blocks.
    let sectionObject = "<UICollectionViewDiffableDataSourceSectionSnapshotHandlers: 0x>"
    let sectionFields = ["_shouldExpandItemHandler", "_willExpandItemHandler", "_shouldCollapseItemHandler", "_willCollapseItemHandler",
                         "_snapshotForExpandingParentHandler"]
    var section = Source.SectionSnapshotHandlers<String>()
    check(labels(section) == ["_impl"] + sectionFields, "section snapshot handlers' reflected fields: \(labels(section))")
    check(types(section) == ["UICollectionViewDiffableDataSourceSectionSnapshotHandlers", "Optional<(String) -> Bool>", "Optional<(String) -> ()>",
                             "Optional<(String) -> Bool>", "Optional<(String) -> ()>",
                             "Optional<(String, NSDiffableDataSourceSectionSnapshot<String>) -> NSDiffableDataSourceSectionSnapshot<String>>"],
          "section snapshot handlers' field types: \(types(section))")
    let emptyFields = sectionFields.map { "\($0): nil" }.joined(separator: ", ")
    check(masked(String(describing: section)) == "SectionSnapshotHandlers<String>(_impl: \(sectionObject), \(emptyFields))",
          "default section snapshot handlers print as the system's: \(section)")
    check(masked(String(reflecting: section)) == "\(sourcePath).SectionSnapshotHandlers<Swift.String>(_impl: \(sectionObject), \(emptyFields))",
          "default section snapshot handlers' debug text")
    check(dumped(section) == """
        ▿ \(sourcePath).SectionSnapshotHandlers<Swift.String>
          - _impl: \(sectionObject) #0
            - super: NSObject
          - _shouldExpandItemHandler: nil
          - _willExpandItemHandler: nil
          - _shouldCollapseItemHandler: nil
          - _willCollapseItemHandler: nil
          - _snapshotForExpandingParentHandler: nil

        """, "default section snapshot handlers dump as the system's: \(dumped(section))")
    let objectKeys = ["shouldExpandItemHandler", "willExpandItemHandler", "shouldCollapseItemHandler", "willCollapseItemHandler",
                      "snapshotForExpandingParentItemHandler"]
    check(objectKeys.allSatisfy { !hasBlock(section, $0) }, "a new value's object has no blocks")
    var expanded: [String] = []
    section.shouldExpandItem = { $0 == "parent" }
    section.willExpandItem = { expanded.append($0) }
    section.shouldCollapseItem = { _ in false }
    section.willCollapseItem = { _ in }
    section.snapshotForExpandingParent = { _, children in children }
    let fullFields = sectionFields.map { "\($0): Optional((Function))" }.joined(separator: ", ")
    check(masked(String(describing: section)) == "SectionSnapshotHandlers<String>(_impl: \(sectionObject), \(fullFields))",
          "set section blocks print as functions: \(section)")
    check(objectKeys.allSatisfy { hasBlock(section, $0) }, "the object has every block that was set")
    check(section.shouldExpandItem?("parent") == true && section.shouldCollapseItem?("parent") == false, "the value answers its blocks")
    // The object's blocks take the item as an object and call the typed ones.
    if let typed = implementation(section) as? __UICollectionViewDiffableDataSourceSectionSnapshotHandlers {
        check(typed.shouldExpandItemHandler?("parent" as NSString) == true && typed.shouldExpandItemHandler?("leaf" as NSString) == false,
              "the object's block asks the typed block")
        typed.willExpandItemHandler?("parent" as NSString)
        check(expanded == ["parent"], "the object's block calls the typed block with the item")
    } else {
        check(false, "the reflected object is the Objective-C handlers class")
    }
    var sectionCopy = section
    sectionCopy.willExpandItem = nil
    check(section.willExpandItem != nil && !hasBlock(section, "willExpandItemHandler"), "a section copy shares the object too")

    // Through a data source: the getter's value has no block fields, whatever was set; the
    // object it reflects has the blocks, and is not the object that was set.
    let collection = UICollectionView(frame: CGRect(x: 0, y: 0, width: 100, height: 100), collectionViewLayout: UICollectionViewFlowLayout())
    let source = Source(collectionView: collection) { _, _, _ in nil }
    var snapshot = NSDiffableDataSourceSnapshot<Int, String>()
    snapshot.appendSections([0])
    snapshot.appendItems(["a", "b"])
    source.apply(snapshot, animatingDifferences: false)
    let first = IndexPath(item: 0, section: 0), second = IndexPath(item: 1, section: 0)
    check(masked(String(describing: source.reorderingHandlers))
          == "ReorderingHandlers(_impl: \(reorderingObject), _canReorderItemHandler: nil, _willReorderItemHandler: nil, _didReorderItemHandler: nil)",
          "a data source's default reordering handlers print as a new value's")
    check(masked(String(describing: source.sectionSnapshotHandlers)) == "SectionSnapshotHandlers<String>(_impl: \(sectionObject), \(emptyFields))",
          "a data source's default section snapshot handlers print as a new value's")
    check(!source.collectionView(collection, canMoveItemAt: first), "nothing moves without handlers")

    // The getter answers the data source's own object, the same one on every read, so a block
    // set on a value read from it is asked without the value being set back.
    check(implementation(source.reorderingHandlers) === implementation(source.reorderingHandlers), "each read gives the same reordering object")
    check(implementation(source.sectionSnapshotHandlers) === implementation(source.sectionSnapshotHandlers),
          "each read gives the same section snapshot object")
    var read = source.reorderingHandlers
    read.canReorderItem = { $0 == "b" }
    check(source.collectionView(collection, canMoveItemAt: second) && !source.collectionView(collection, canMoveItemAt: first),
          "a block set on a value read from the data source is asked without setting the value back")
    check(hasBlock(source.reorderingHandlers, "canReorderItemHandler"), "and a later read's object has it")
    var readSection = source.sectionSnapshotHandlers
    readSection.shouldExpandItem = { _ in true }
    check(hasBlock(source.sectionSnapshotHandlers, "shouldExpandItemHandler"), "the same holds for the section snapshot handlers")

    var given = Source.ReorderingHandlers()
    given.canReorderItem = { $0 == "a" }
    given.willReorder = { _ in }
    source.reorderingHandlers = given
    check(source.collectionView(collection, canMoveItemAt: first) && !source.collectionView(collection, canMoveItemAt: second),
          "the data source asks the block it was given")
    check(!source.collectionView(collection, canMoveItemAt: IndexPath(item: 9, section: 0)), "no item, no move")
    let kept = source.reorderingHandlers
    check(kept.canReorderItem == nil && kept.willReorder == nil && kept.didReorder == nil, "the getter's value has no block fields")
    check(masked(String(describing: kept))
          == "ReorderingHandlers(_impl: \(reorderingObject), _canReorderItemHandler: nil, _willReorderItemHandler: nil, _didReorderItemHandler: nil)",
          "and prints them as nil: \(kept)")
    check(hasBlock(kept, "canReorderItemHandler") && hasBlock(kept, "willReorderHandler") && !hasBlock(kept, "didReorderHandler"),
          "the getter's object has the blocks that were set")
    check(implementation(kept) !== implementation(given), "the data source keeps a copy of the object")
    check(implementation(kept) === implementation(source.reorderingHandlers), "and hands that copy out on every read")
    check(implementation(read) !== implementation(kept), "a value read before the set keeps the object that was replaced")
    read.didReorder = { _ in }
    check(!hasBlock(source.reorderingHandlers, "didReorderHandler"), "so a block set on it no longer reaches the data source")
    given.canReorderItem = { _ in true }
    check(!source.collectionView(collection, canMoveItemAt: second), "a later change to the value that was set does not reach the data source")

    // Setting one block in place keeps the others, since the getter's value carries the object.
    source.reorderingHandlers.didReorder = { _ in }
    let changed = source.reorderingHandlers
    check(hasBlock(changed, "canReorderItemHandler") && hasBlock(changed, "willReorderHandler") && hasBlock(changed, "didReorderHandler"),
          "setting a block in place keeps the others")
    check(source.collectionView(collection, canMoveItemAt: first), "and the data source still asks them")
    check(implementation(changed) !== implementation(kept), "setting in place sets the value back, so the data source keeps a new copy")
    source.reorderingHandlers = Source.ReorderingHandlers()
    check(!source.collectionView(collection, canMoveItemAt: first) && !hasBlock(source.reorderingHandlers, "canReorderItemHandler"),
          "new handlers replace the old ones")

    source.sectionSnapshotHandlers = section
    let keptSection = source.sectionSnapshotHandlers
    check(keptSection.shouldExpandItem == nil && keptSection.snapshotForExpandingParent == nil, "the section getter's value has no block fields")
    check(hasBlock(keptSection, "shouldExpandItemHandler") && hasBlock(keptSection, "snapshotForExpandingParentItemHandler")
          && !hasBlock(keptSection, "willExpandItemHandler"), "the section getter's object has the blocks that were set")
    check(implementation(keptSection) !== implementation(section), "the data source keeps a copy of the section object")
    check(implementation(keptSection) === implementation(source.sectionSnapshotHandlers), "and hands that copy out on every read")
}
