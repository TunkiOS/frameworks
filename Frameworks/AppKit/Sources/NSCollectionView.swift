#if os(macOS)
import AppKitPrivate
import Foundation

// A collection view: items in sections. With a data source it asks for an
// item at each index path and lets its layout place them; without one it
// makes an item like its prototype for each content object and tiles their
// views in rows of equal cells. A click selects the item under it.

/// A collection view's items, selection and settings.
final class CollectionState {
    weak var dataSource: AnyObject?
    weak var delegate: AnyObject?
    var content: [Any] = []
    var prototype: NSCollectionViewItem?
    var items: [NSCollectionViewItem] = []
    var paths: [IndexPath] = []
    var selection = CollectionSelection()
    var selectable = false
    var maxRows = 0
    var maxColumns = 0
    var minItemSize = NSSize.zero
    var maxItemSize = NSSize.zero
    var backgroundColors: [NSColor] = [.controlBackgroundColor]
    var backgroundView: NSView?
    var backgroundScrolls = false
    var layout: NSCollectionViewLayout?
    var itemClasses: [String: AnyClass] = [:]
    var itemNibs: [String: NSNib] = [:]
    var supplementaryClasses: [String: AnyClass] = [:]
    var laying = false
}

@objc @implementation
extension NSCollectionView {
    private final var collection = CollectionState()

    /// Items run down from the top.
    @objc(flipped) public override var isFlipped: Bool { @objc(isFlipped) get { true } }

    /// A selectable view takes the keyboard.
    @objc public override var acceptsFirstResponder: Bool { collection.selectable }

    /// The data source.
    @objc weak var dataSource: NSCollectionViewDataSource? {
        get { collection.dataSource.map { unsafeBitCast($0, to: NSCollectionViewDataSource.self) } }
        set { collection.dataSource = newValue }
    }
    /// The delegate.
    @objc weak var delegate: NSCollectionViewDelegate? {
        get { collection.delegate.map { unsafeBitCast($0, to: NSCollectionViewDelegate.self) } }
        set { collection.delegate = newValue }
    }

    /// The content; setting it makes an item for each object.
    @objc var content: [Any] {
        get { collection.content }
        set {
            collection.content = newValue
            collection.selection.clip(to: [newValue.count])
            makeContentItems()
        }
    }

    /// The background view.
    @objc var backgroundView: NSView? {
        get { collection.backgroundView }
        set { collection.backgroundView = newValue }
    }
    /// Whether the background view scrolls.
    @objc var backgroundViewScrollsWithContent: Bool {
        get { collection.backgroundScrolls }
        set { collection.backgroundScrolls = newValue }
    }

    /// The layout; it is told its collection view, and the items are placed again.
    @objc var collectionViewLayout: NSCollectionViewLayout? {
        get { collection.layout }
        set {
            collection.layout?.owner = nil
            collection.layout = newValue
            newValue?.owner = self
            layOutItems()
        }
    }

    /// The layout's attributes of an item.
    @objc(layoutAttributesForItemAtIndexPath:) func layoutAttributesForItem(at indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? {
        collection.layout?.layoutAttributesForItem(at: indexPath)
    }
    /// The layout's attributes of a supplementary view.
    @objc(layoutAttributesForSupplementaryElementOfKind:atIndexPath:) func layoutAttributesForSupplementaryElement(ofKind kind: NSCollectionView.SupplementaryElementKind, at indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? {
        collection.layout?.layoutAttributesForSupplementaryView(ofKind: kind, at: indexPath)
    }

    /// The frame of an item's view.
    @objc(frameForItemAtIndex:) func frameForItem(at index: UInt) -> NSRect {
        guard let item = item(at: index) else { return .zero }
        return loadedView(of: item).frame
    }
    /// The frame of an item's view.
    @objc(frameForItemAtIndex:withNumberOfItems:) func frameForItem(at index: UInt, withNumberOfItems numberOfItems: UInt) -> NSRect { frameForItem(at: index) }

    /// The background colors.
    /// QUIRK: a new collection view draws the control background color; observed on macOS 27.0.1 through NSCollectionView.backgroundColors, pinned by CollectionTests.
    @objc var backgroundColors: [NSColor]! {
        get { collection.backgroundColors }
        set { collection.backgroundColors = newValue ?? [.controlBackgroundColor]; needsDisplay = true }
    }

    /// The data source's number of sections, else one.
    @objc var numberOfSections: Int {
        guard collection.dataSource != nil else { return 1 }
        return max(0, TableMessage.integer(collection.dataSource, #selector(NSCollectionViewDataSource.numberOfSections(in:)), self) ?? 1)
    }

    /// The data source's count, else the content's.
    @objc(numberOfItemsInSection:) func numberOfItems(inSection section: Int) -> Int {
        guard collection.dataSource != nil else { return section == 0 ? collection.content.count : 0 }
        return max(0, TableMessage.integer(collection.dataSource, #selector(NSCollectionViewDataSource.collectionView(_:numberOfItemsInSection:)), self, index: section) ?? 0)
    }

    // MARK: Selection

    /// Whether clicks select.
    /// QUIRK: a new collection view is not selectable, allows one item and an empty selection; observed on macOS 27.0.1 through NSCollectionView, pinned by CollectionTests.
    @objc(selectable) var isSelectable: Bool {
        @objc(isSelectable) get { collection.selectable }
        set { collection.selectable = newValue }
    }
    /// Whether the selection may be emptied.
    @objc var allowsEmptySelection: Bool {
        get { collection.selection.allowsEmpty }
        set { collection.selection.allowsEmpty = newValue }
    }
    /// Whether several items may be selected.
    @objc var allowsMultipleSelection: Bool {
        get { collection.selection.allowsMultiple }
        set { collection.selection.allowsMultiple = newValue }
    }
    /// The selected items of the first section.
    @objc var selectionIndexes: IndexSet {
        get { IndexSet(collection.selection.paths.filter { $0[0] == 0 }.map { $0[1] }) }
        set {
            collection.selection.set(newValue.map { [0, $0] })
            collection.selection.clip(to: sectionCounts)
            updateItemSelection()
        }
    }
    /// The selected items.
    @objc var selectionIndexPaths: Set<IndexPath> {
        get { Set(collection.selection.paths.map { IndexPath(indexes: $0) }) }
        set {
            collection.selection.set(newValue.filter { $0.count == 2 }.map { [$0[0], $0[1]] })
            collection.selection.clip(to: sectionCounts)
            updateItemSelection()
        }
    }
    /// Adds items to the selection.
    @objc(selectItemsAtIndexPaths:scrollPosition:) func selectItems(at indexPaths: Set<IndexPath>, scrollPosition: NSCollectionView.ScrollPosition) {
        collection.selection.select(indexPaths.filter { $0.count == 2 }.map { [$0[0], $0[1]] })
        collection.selection.clip(to: sectionCounts)
        updateItemSelection()
    }
    /// Takes items out of the selection.
    @objc(deselectItemsAtIndexPaths:) func deselectItems(at indexPaths: Set<IndexPath>) {
        collection.selection.deselect(indexPaths.filter { $0.count == 2 }.map { [$0[0], $0[1]] })
        updateItemSelection()
    }
    /// Selects every item.
    @objc(selectAll:) public override func selectAll(_ sender: Any?) {
        guard collection.selectable, collection.selection.allowsMultiple else { return }
        collection.selection.set(collection.paths.map { [$0[0], $0[1]] })
        updateItemSelection()
    }
    /// Empties the selection.
    @objc(deselectAll:) func deselectAll(_ sender: Any?) {
        guard collection.selection.allowsEmpty else { return }
        collection.selection.set([])
        updateItemSelection()
    }

    // MARK: Items

    /// Registers an item class.
    @objc(registerClass:forItemWithIdentifier:) func register(_ itemClass: AnyClass?, forItemWithIdentifier identifier: NSUserInterfaceItemIdentifier) {
        collection.itemClasses[identifier.rawValue] = itemClass
    }
    /// Registers an item nib.
    @objc(registerNib:forItemWithIdentifier:) func register(_ nib: NSNib?, forItemWithIdentifier identifier: NSUserInterfaceItemIdentifier) {
        collection.itemNibs[identifier.rawValue] = nib
    }
    /// Registers a supplementary view class.
    @objc(registerClass:forSupplementaryViewOfKind:withIdentifier:) func register(_ viewClass: AnyClass?, forSupplementaryViewOfKind kind: NSCollectionView.SupplementaryElementKind, withIdentifier identifier: NSUserInterfaceItemIdentifier) {
        collection.supplementaryClasses[kind + "\u{0}" + identifier.rawValue] = viewClass
    }

    /// An item of the registered class, or from the registered nib.
    @objc(makeItemWithIdentifier:forIndexPath:) func makeItem(withIdentifier identifier: NSUserInterfaceItemIdentifier, for indexPath: IndexPath) -> NSCollectionViewItem {
        if let cls = collection.itemClasses[identifier.rawValue] as? NSCollectionViewItem.Type {
            let item = (cls as NSObject.Type).init() as! NSCollectionViewItem
            _ = loadedView(of: item)
            return item
        }
        if let nib = collection.itemNibs[identifier.rawValue] {
            var objects: NSArray?
            if nib.instantiate(withOwner: nil, topLevelObjects: &objects), let item = objects?.compactMap({ $0 as? NSCollectionViewItem }).first {
                return item
            }
        }
        NSException(name: .internalInconsistencyException, reason: "no item class or nib is registered for the identifier \(identifier.rawValue)").raise()
        fatalError("unreachable")
    }

    /// A supplementary view of the registered class.
    @objc(makeSupplementaryViewOfKind:withIdentifier:forIndexPath:) func makeSupplementaryView(ofKind elementKind: NSCollectionView.SupplementaryElementKind, withIdentifier identifier: NSUserInterfaceItemIdentifier, for indexPath: IndexPath) -> NSView {
        if let cls = collection.supplementaryClasses[elementKind + "\u{0}" + identifier.rawValue] as? NSView.Type {
            return cls.init(frame: .zero)
        }
        NSException(name: .internalInconsistencyException, reason: "no view class is registered for the kind \(elementKind) and identifier \(identifier.rawValue)").raise()
        fatalError("unreachable")
    }

    /// The item at an index of the first section.
    @objc(itemAtIndex:) func item(at index: UInt) -> NSCollectionViewItem? { item(at: IndexPath(indexes: [0, Int(index)])) }
    /// The item at an index path.
    @objc(itemAtIndexPath:) func item(at indexPath: IndexPath) -> NSCollectionViewItem? {
        collection.paths.firstIndex(of: indexPath).map { collection.items[$0] }
    }
    /// All the items.
    @objc func visibleItems() -> [NSCollectionViewItem] { collection.items }
    /// All the items' index paths.
    @objc func indexPathsForVisibleItems() -> Set<IndexPath> { Set(collection.paths) }
    /// An item's index path.
    @objc(indexPathForItem:) func indexPath(for item: NSCollectionViewItem) -> IndexPath? {
        collection.items.firstIndex { $0 === item }.map { collection.paths[$0] }
    }
    /// The index path of the item under a point.
    @objc(indexPathForItemAtPoint:) func indexPathForItem(at point: NSPoint) -> IndexPath? {
        hitItem(at: point).map { collection.paths[$0] }
    }

    /// Makes the items again.
    @objc func reloadData() {
        guard let source = collection.dataSource else {
            makeContentItems()
            return
        }
        removeItemViews()
        for section in 0..<numberOfSections {
            for index in 0..<numberOfItems(inSection: section) {
                let path = IndexPath(indexes: [section, index])
                guard let item = TableMessage.object(source, #selector(NSCollectionViewDataSource.collectionView(_:itemForRepresentedObjectAt:)), self, path as NSIndexPath) as? NSCollectionViewItem else { continue }
                adopt(item, path: path)
                TableMessage.send(collection.delegate, #selector(NSCollectionViewDelegate.collectionView(_:willDisplay:forRepresentedObjectAt:)), self, item, path as NSIndexPath)
            }
        }
        collection.selection.clip(to: sectionCounts)
        updateItemSelection()
        layOutItems()
    }

    /// Sections were added.
    @objc(insertSections:) func insertSections(_ sections: IndexSet) { reloadData() }
    /// Sections were taken out.
    @objc(deleteSections:) func deleteSections(_ sections: IndexSet) { reloadData() }
    /// Sections changed.
    @objc(reloadSections:) func reloadSections(_ sections: IndexSet) { reloadData() }
    /// A section moved.
    @objc(moveSection:toSection:) func moveSection(_ section: Int, toSection newSection: Int) { reloadData() }
    /// Items were added.
    @objc(insertItemsAtIndexPaths:) func insertItems(at indexPaths: Set<IndexPath>) { reloadData() }
    /// Items were taken out.
    @objc(deleteItemsAtIndexPaths:) func deleteItems(at indexPaths: Set<IndexPath>) { reloadData() }
    /// Items changed.
    @objc(reloadItemsAtIndexPaths:) func reloadItems(at indexPaths: Set<IndexPath>) { reloadData() }
    /// An item moved.
    @objc(moveItemAtIndexPath:toIndexPath:) func moveItem(at indexPath: IndexPath, to newIndexPath: IndexPath) { reloadData() }
    /// Runs the changes, then makes the items again.
    @objc(performBatchUpdates:completionHandler:) func performBatchUpdates(_ updates: (() -> Void)?, completionHandler: ((Bool) -> Void)?) {
        updates?()
        reloadData()
        completionHandler?(true)
    }
    /// Not kept.
    @objc(setDraggingSourceOperationMask:forLocal:) func setDraggingSourceOperationMask(_ dragOperationMask: NSDragOperation, forLocal localDestination: Bool) {}

    // MARK: The content's grid

    /// An item of the prototype's class showing the object, with a view of the prototype view's class and frame.
    @objc(newItemForRepresentedObject:) func newItem(forRepresentedObject object: Any) -> NSCollectionViewItem {
        let prototype = collection.prototype
        let cls = prototype.map { Swift.type(of: $0) } ?? NSCollectionViewItem.self
        let item = (cls as NSObject.Type).init() as! NSCollectionViewItem
        if let prototype, let view = prototype.value(forKey: "view") as? NSView {
            item.view = Swift.type(of: view).init(frame: view.frame)
        } else {
            _ = loadedView(of: item)
        }
        item.representedObject = object
        return item
    }
    /// The prototype.
    @objc var itemPrototype: NSCollectionViewItem? {
        get { collection.prototype }
        set { collection.prototype = newValue }
    }
    /// The most rows.
    @objc var maxNumberOfRows: UInt {
        get { UInt(collection.maxRows) }
        set { collection.maxRows = Int(newValue); layOutItems() }
    }
    /// The most columns.
    @objc var maxNumberOfColumns: UInt {
        get { UInt(collection.maxColumns) }
        set { collection.maxColumns = Int(newValue); layOutItems() }
    }
    /// The least item size.
    @objc var minItemSize: NSSize {
        get { collection.minItemSize }
        set { collection.minItemSize = newValue; layOutItems() }
    }
    /// The greatest item size.
    @objc var maxItemSize: NSSize {
        get { collection.maxItemSize }
        set { collection.maxItemSize = newValue; layOutItems() }
    }

    // MARK: Events and drawing

    /// A click selects the item under it, or with shift or command adds it when several are allowed; a click on nothing empties the selection when that is allowed. The delegate hears what changed.
    @objc(mouseDown:) public override func mouseDown(with event: NSEvent) {
        guard collection.selectable else { return super.mouseDown(with: event) }
        _ = window?.makeFirstResponder(self)
        let before = Set(collection.selection.paths)
        let hit = hitItem(at: convert(event.locationInWindow, from: nil))
        let extend = !event.modifierFlags.intersection([.shift, .command]).isEmpty
        collection.selection.click(hit.map { [collection.paths[$0][0], collection.paths[$0][1]] }, extend: extend)
        updateItemSelection()
        let after = Set(collection.selection.paths)
        let removed = before.subtracting(after), added = after.subtracting(before)
        if !removed.isEmpty {
            TableMessage.send(collection.delegate, #selector(NSCollectionViewDelegate.collectionView(_:didDeselectItemsAt:)), self, Set(removed.map { IndexPath(indexes: $0) }) as NSSet)
        }
        if !added.isEmpty {
            TableMessage.send(collection.delegate, #selector(NSCollectionViewDelegate.collectionView(_:didSelectItemsAt:)), self, Set(added.map { IndexPath(indexes: $0) }) as NSSet)
        }
    }

    /// The first background color.
    @objc(drawRect:) public override func draw(_ dirtyRect: NSRect) {
        guard let color = collection.backgroundColors.first else { return }
        NSGraphicsContext.saveGraphicsState()
        color.setFill()
        dirtyRect.fill()
        NSGraphicsContext.restoreGraphicsState()
    }

    /// A new size places the items again.
    @objc(setFrameSize:) public override func setFrameSize(_ newSize: NSSize) {
        let old = frame.size
        super.setFrameSize(newSize)
        if old.width != newSize.width, !collection.laying { layOutItems() }
    }
}

extension NSCollectionView {
    /// Each section's count of items.
    @nonobjc var sectionCounts: [Int] { (0..<numberOfSections).map { numberOfItems(inSection: $0) } }

    /// An item's view, made first if it has none: by its own `loadView` when its class has one, else an empty view.
    @nonobjc func loadedView(of item: NSCollectionViewItem) -> NSView {
        if let view = item.value(forKey: "view") as? NSView { return view }
        let base = class_getInstanceMethod(NSViewController.self, #selector(NSViewController.loadView))
        let own = class_getInstanceMethod(Swift.type(of: item), #selector(NSViewController.loadView))
        if let own, own != base {
            item.loadView()
            if let view = item.value(forKey: "view") as? NSView { return view }
        }
        let view = NSView(frame: .zero)
        item.view = view
        return view
    }

    /// Takes an item in at an index path: it knows the collection view, and its view is shown.
    @nonobjc func adopt(_ item: NSCollectionViewItem, path: IndexPath) {
        item.setValue(self, forKey: "collectionView")
        collection.items.append(item)
        collection.paths.append(path)
        let view = loadedView(of: item)
        if view.superview !== self { addSubview(view) }
    }

    /// Takes the items' views out.
    @nonobjc func removeItemViews() {
        for item in collection.items { (item.value(forKey: "view") as? NSView)?.removeFromSuperview() }
        collection.items = []
        collection.paths = []
    }

    /// Makes an item for each content object, through `newItemForRepresentedObject:`.
    @nonobjc func makeContentItems() {
        removeItemViews()
        for (index, object) in collection.content.enumerated() {
            adopt(newItem(forRepresentedObject: object), path: IndexPath(indexes: [0, index]))
        }
        updateItemSelection()
        layOutItems()
    }

    /// Tells each item whether it is selected.
    @nonobjc func updateItemSelection() {
        for (item, path) in zip(collection.items, collection.paths) {
            let selected = collection.selection.contains([path[0], path[1]])
            if item.isSelected != selected { item.isSelected = selected }
        }
    }

    /// The index of the item whose view is under a point.
    @nonobjc func hitItem(at point: NSPoint) -> Int? {
        collection.items.firstIndex { item in
            guard let view = item.value(forKey: "view") as? NSView, !view.isHidden else { return false }
            return view.frame.contains(point)
        }
    }

    /// Places the items: by the layout's attributes when there is a data source and a layout, else in the content's grid. The view grows to hold them, and at least to fill its clip view.
    @nonobjc func layOutItems() {
        guard !collection.laying else { return }
        collection.laying = true
        defer { collection.laying = false }
        let clip = (superview as? NSClipView)?.bounds.size
        var content: NSSize
        if collection.dataSource != nil, let layout = collection.layout {
            layout.prepare()
            for (item, path) in zip(collection.items, collection.paths) {
                let view = loadedView(of: item)
                let attributes = layout.layoutAttributesForItem(at: path)
                view.isHidden = attributes?.isHidden ?? true
                if let attributes { view.frame = attributes.frame }
            }
            content = layout.collectionViewContentSize
        } else {
            content = tileContent()
        }
        let width = max(clip?.width ?? frame.width, content.width.isFinite ? content.width : 0)
        let height = max(clip?.height ?? 0, content.height.isFinite ? content.height : 0)
        if frame.size != NSSize(width: width, height: height) { setFrameSize(NSSize(width: width, height: height)) }
        needsDisplay = true
    }

    /// The content's grid: cells of the least item size, or else the first view's size, sharing the width up to the greatest item size, in rows from the top; gives the grid's size.
    @nonobjc func tileContent() -> NSSize {
        let views = collection.items.map(loadedView(of:))
        guard let first = views.first else { return .zero }
        var grid = GridLayoutModel()
        grid.maximumRows = collection.maxRows
        grid.maximumColumns = collection.maxColumns
        grid.maximumItemSize = LayoutSize(collection.maxItemSize)
        var least = LayoutSize(first.frame.size)
        if collection.minItemSize.width > 0 { least.width = Double(collection.minItemSize.width) }
        if collection.minItemSize.height > 0 { least.height = Double(collection.minItemSize.height) }
        let width = (superview as? NSClipView)?.bounds.width ?? frame.width
        let frames = grid.layout(count: views.count, width: Double(width), itemSize: least, itemHeight: max(least.height, 1))
        for (view, rect) in zip(views, frames.items.first ?? []) { view.frame = rect.rect }
        return NSSize(width: width, height: frames.contentSize.height)
    }
}

@objc(NSCollectionViewAdditions) @implementation
extension NSIndexPath {
    /// The index path of an item in a section.
    @objc(indexPathForItem:inSection:) class func collectionViewIndexPath(item: Int, section: Int) -> IndexPath {
        IndexPath(indexes: [section, item])
    }
    /// The second index.
    @objc var item: Int { length > 1 ? index(atPosition: 1) : 0 }
    /// The first index.
    @objc var section: Int { length > 0 ? index(atPosition: 0) : 0 }
}
#endif
