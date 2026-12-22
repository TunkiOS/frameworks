#if os(macOS)
import AppKitPrivate
import Foundation

// A collection view: items in sections. With a data source it asks for an
// item at each index path and lets its layout place them; without one it
// makes an item like its prototype for each content object and tiles their
// views in rows of equal cells. A click selects the item under it.

/// A supplementary view shown by a collection view: its kind, where it is, and the view.
struct CollectionSupplementary {
    var kind: String
    var path: IndexPath
    var view: NSView
}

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
    var supplementaryNibs: [String: NSNib] = [:]
    var supplementaries: [CollectionSupplementary] = []
    weak var prefetchDataSource: AnyObject?
    var laying = false
}

@objc @implementation
extension NSCollectionView {
    private final var collection = CollectionState()
    private final var localDragMask = NSDragOperation.every
    private final var externalDragMask = NSDragOperation()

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

    /// Registers the nib supplementary views of a kind are loaded from; a nib replaces a class registered for the same kind and identifier.
    @objc(registerNib:forSupplementaryViewOfKind:withIdentifier:) func register(_ nib: NSNib?, forSupplementaryViewOfKind kind: NSCollectionView.SupplementaryElementKind, withIdentifier identifier: NSUserInterfaceItemIdentifier) {
        let key = kind + "\u{0}" + identifier.rawValue
        collection.supplementaryNibs[key] = nib
        if nib != nil { collection.supplementaryClasses[key] = nil }
    }

    /// A supplementary view of the registered class, or the first view of the registered nib.
    @objc(makeSupplementaryViewOfKind:withIdentifier:forIndexPath:) func makeSupplementaryView(ofKind elementKind: NSCollectionView.SupplementaryElementKind, withIdentifier identifier: NSUserInterfaceItemIdentifier, for indexPath: IndexPath) -> NSView {
        let key = elementKind + "\u{0}" + identifier.rawValue
        if let cls = collection.supplementaryClasses[key] as? NSView.Type {
            return cls.init(frame: .zero)
        }
        if let nib = collection.supplementaryNibs[key] {
            var objects: NSArray?
            if nib.instantiate(withOwner: nil, topLevelObjects: &objects), let view = objects?.compactMap({ $0 as? NSView }).first {
                return view
            }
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

    /// The supplementary view of a kind at an index path, while it is shown.
    @objc(supplementaryViewForElementKind:atIndexPath:) func supplementaryView(forElementKind elementKind: NSCollectionView.SupplementaryElementKind, at indexPath: IndexPath) -> (NSView & NSCollectionViewElement)? {
        guard let view = collection.supplementaries.first(where: { $0.kind == elementKind && $0.path == indexPath })?.view else { return nil }
        return unsafeBitCast(view, to: (NSView & NSCollectionViewElement).self)
    }
    /// The supplementary views of a kind that are shown.
    @objc(visibleSupplementaryViewsOfKind:) func visibleSupplementaryViews(ofKind elementKind: NSCollectionView.SupplementaryElementKind) -> [NSView & NSCollectionViewElement] {
        collection.supplementaries.filter { $0.kind == elementKind }.map { unsafeBitCast($0.view, to: (NSView & NSCollectionViewElement).self) }
    }
    /// The index paths of the supplementary views of a kind that are shown.
    @objc(indexPathsForVisibleSupplementaryElementsOfKind:) func indexPathsForVisibleSupplementaryElements(ofKind elementKind: NSCollectionView.SupplementaryElementKind) -> Set<IndexPath> {
        Set(collection.supplementaries.filter { $0.kind == elementKind }.map(\.path))
    }

    /// The object told which items will be wanted soon. Every item is made when the data is loaded, so it is kept but never asked.
    @objc weak var prefetchDataSource: NSCollectionViewPrefetching? {
        get { collection.prefetchDataSource.map { unsafeBitCast($0, to: NSCollectionViewPrefetching.self) } }
        set { collection.prefetchDataSource = newValue }
    }

    /// Whether the view is its window's first responder.
    @objc(firstResponder) var isFirstResponder: Bool {
        @objc(isFirstResponder) get { window?.firstResponder === self }
    }

    /// Collapses the section whose supplementary view holds the sender, or expands it when it is collapsed, if the layout is a flow layout.
    @objc(toggleSectionCollapse:) func toggleSectionCollapse(_ sender: Any) {
        guard let flow = collection.layout as? NSCollectionViewFlowLayout, var view = sender as? NSView else { return }
        while true {
            if let shown = collection.supplementaries.first(where: { $0.view === view }), let section = shown.path.first {
                if flow.section(atIndexIsCollapsed: UInt(section)) {
                    flow.expandSection(at: UInt(section))
                } else {
                    flow.collapseSection(at: UInt(section))
                }
                return
            }
            guard let parent = view.superview, parent !== self else { return }
            view = parent
        }
    }

    /// Scrolls the enclosing clip view to the rectangle that holds the items, by the position: to its top or bottom edge with a margin, to its middle, or only as far as it takes to show it.
    /// QUIRK: an item scrolled to the top or bottom keeps 8 points of margin from the edge, and the scroll stops at the ends of the content; observed on macOS 27.0.1 through NSCollectionView.scrollToItems(at:scrollPosition:), pinned by CollectionLayoutTests.
    @objc(scrollToItemsAtIndexPaths:scrollPosition:) func scrollToItems(at indexPaths: Set<IndexPath>, scrollPosition: NSCollectionView.ScrollPosition) {
        guard let clip = superview as? NSClipView, !scrollPosition.isEmpty else { return }
        let frames = indexPaths.compactMap { path -> NSRect? in
            if let attributes = layoutAttributesForItem(at: path) { return attributes.frame }
            return item(at: path).map { loadedView(of: $0).frame }
        }
        guard let first = frames.first else { return }
        let target = frames.dropFirst().reduce(first) { $0.union($1) }
        let visible = clip.bounds
        let margin: CGFloat = 8
        var origin = visible.origin
        if scrollPosition.contains(.top) {
            origin.y = target.minY - margin
        } else if scrollPosition.contains(.bottom) {
            origin.y = target.maxY + margin - visible.height
        } else if scrollPosition.contains(.centeredVertically) {
            origin.y = target.midY - visible.height / 2
        } else if scrollPosition.contains(.nearestHorizontalEdge) || scrollPosition.contains(.nearestVerticalEdge) {
            if target.minY < visible.minY { origin.y = target.minY - margin } else if target.maxY > visible.maxY { origin.y = target.maxY + margin - visible.height }
        }
        if scrollPosition.contains(.left) {
            origin.x = target.minX - margin
        } else if scrollPosition.contains(.right) {
            origin.x = target.maxX + margin - visible.width
        } else if scrollPosition.contains(.centeredHorizontally) {
            origin.x = target.midX - visible.width / 2
        }
        origin.x = max(0, min(origin.x, frame.width - visible.width))
        origin.y = max(0, min(origin.y, frame.height - visible.height))
        guard origin != visible.origin else { return }
        clip.scroll(to: origin)
        (clip.superview as? NSScrollView)?.reflectScrolledClipView(clip)
    }

    /// An image of the items' views, drawn in the rectangle that holds them all; the offset is left as it is.
    @objc(draggingImageForItemsAtIndexPaths:withEvent:offset:) func draggingImageForItems(at indexPaths: Set<IndexPath>, with event: NSEvent, offset dragImageOffset: NSPointPointer) -> NSImage {
        let views = indexPaths.compactMap { item(at: $0) }.map(loadedView(of:))
        guard let first = views.first else { return NSImage(size: .zero) }
        let bounds = views.dropFirst().reduce(first.frame) { $0.union($1.frame) }
        let image = NSImage(size: bounds.size)
        image.lockFocusFlipped(true)
        for view in views {
            guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { continue }
            view.cacheDisplay(in: view.bounds, to: rep)
            rep.draw(in: view.frame.offsetBy(dx: -bounds.minX, dy: -bounds.minY), from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
        }
        image.unlockFocus()
        return image
    }
    /// An image of items of the first section, for a view with one section.
    /// QUIRK: a view with more than one section raises NSInternalInconsistencyException; observed on macOS 27.0.1 through NSCollectionView.draggingImageForItems(at:with:offset:), pinned by CollectionLayoutTests.
    @objc(draggingImageForItemsAtIndexes:withEvent:offset:) func draggingImageForItems(at indexes: IndexSet, with event: NSEvent, offset dragImageOffset: NSPointPointer) -> NSImage {
        if numberOfSections > 1 {
            NSException(name: .internalInconsistencyException, reason: "items by index need a collection view with one section; use draggingImageForItemsAtIndexPaths:withEvent:offset:").raise()
        }
        return draggingImageForItems(at: Set(indexes.map { IndexPath(indexes: [0, $0]) }), with: event, offset: dragImageOffset)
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
    /// Keeps the operations a drag of items allows, within the application or outside it.
    @objc(setDraggingSourceOperationMask:forLocal:) func setDraggingSourceOperationMask(_ dragOperationMask: NSDragOperation, forLocal localDestination: Bool) {
        if localDestination { localDragMask = dragOperationMask } else { externalDragMask = dragOperationMask }
    }
    /// The operations a drag of items allows where it goes.
    ///
    /// QUIRK: until set, every operation within the application and none outside it; observed on
    /// macOS 27.0.1 through NSDraggingSource, pinned by ListControlTests.
    @objc(draggingSession:sourceOperationMaskForDraggingContext:)
    func draggingSession(_ session: NSDraggingSession, sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation {
        context == .withinApplication ? localDragMask : externalDragMask
    }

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
        item.attach(to: self)
        collection.items.append(item)
        collection.paths.append(path)
        let view = loadedView(of: item)
        if view.superview !== self { addSubview(view) }
    }

    /// Shows a view from the data source for each supplementary element the layout places, keeping the views already shown for the same kind and index path, and takes out the rest.
    @nonobjc func placeSupplementaryViews(_ layout: NSCollectionViewLayout, in rect: NSRect) {
        let elements = layout.layoutAttributesForElements(in: rect).filter { $0.representedElementCategory == .supplementaryView }
        var kept: [CollectionSupplementary] = []
        let source = collection.dataSource
        let asks = (source as? NSObject)?.responds(to: #selector(NSCollectionViewDataSource.collectionView(_:viewForSupplementaryElementOfKind:at:))) ?? false
        for attributes in elements {
            guard let kind = attributes.representedElementKind, let path = attributes.indexPath else { continue }
            var view = collection.supplementaries.first { $0.kind == kind && $0.path == path }?.view
            if view == nil, asks, let source {
                view = TableMessage.object(source, #selector(NSCollectionViewDataSource.collectionView(_:viewForSupplementaryElementOfKind:at:)), self, kind as NSString, path as NSIndexPath) as? NSView
            }
            guard let view else { continue }
            view.frame = attributes.frame
            view.isHidden = attributes.isHidden
            if view.superview !== self { addSubview(view) }
            kept.append(CollectionSupplementary(kind: kind, path: path, view: view))
        }
        for old in collection.supplementaries where !kept.contains(where: { $0.view === old.view }) { old.view.removeFromSuperview() }
        collection.supplementaries = kept
    }

    /// Takes the items' views out.
    @nonobjc func removeItemViews() {
        for item in collection.items { (item.value(forKey: "view") as? NSView)?.removeFromSuperview() }
        for shown in collection.supplementaries { shown.view.removeFromSuperview() }
        collection.supplementaries = []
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
            placeSupplementaryViews(layout, in: NSRect(origin: .zero, size: content))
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
