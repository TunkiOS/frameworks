import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UICollectionView {
    @nonobjc final let collection = CollectionRecord()

    /// Reads a collection view from an archive: its layout (a flow layout when there is none), then its
    /// values on top of the scroll view's.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUpCollection(layout: coder.decoded("UICollectionLayout", as: UICollectionViewLayout.self) ?? UICollectionViewFlowLayout())
        decodeCollection(from: coder)
    }

    /// Writes the collection view's values after the scroll view's.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeCollection(to: coder)
    }

    /// Makes a collection view placed by a layout.
    /// QUIRK: a view given no layout, which `init` and `initWithFrame:` ask for with nil, raises NSInvalidArgumentException, so that a
    /// subclass can put a layout of its own there; observed on Mac Catalyst 27.0, pinned by runMadeRaiseTests.
    @objc(initWithFrame:collectionViewLayout:) init(frame: CGRect, collectionViewLayout layout: UICollectionViewLayout) {
        requireLayout(layout)
        super.init(frame: frame)
        // QUIRK: a new collection view has the system background, whatever its layout, and a list layout puts the
        // list's in its place at the first layout unless the program set one, nil included; observed on Mac Catalyst
        // 27.0, pinned by runListSeparatorTests.
        backgroundColor = .systemBackground
        collection.layoutBackground = backgroundColor
        setUpCollection(layout: layout)
    }

    /// Takes on a layout and the recognizer that selects items.
    @nonobjc final fileprivate func setUpCollection(layout: UICollectionViewLayout) {
        adopt(layout)
        let handler = CollectionSelectionHandler(collectionView: self)
        collection.selectionHandler = handler
        let tap = CollectionSelectionGestureRecognizer(handler: handler)
        tap.delegate = handler
        addGestureRecognizer(tap)
    }

    // MARK: Configuration

    /// The layout; setting it lays the views out again.
    @objc var collectionViewLayout: UICollectionViewLayout {
        get { collection.layout ?? UICollectionViewLayout() }
        set { setCollectionViewLayout(newValue, animated: false) }
    }

    /// The object that gives the sections, items and views.
    @objc weak var dataSource: (any UICollectionViewDataSource)? {
        didSet { reloadData() }
    }

    /// The object told which items a scroll will bring on show soon, and which it no longer will.
    @objc weak var prefetchDataSource: (any UICollectionViewDataSourcePrefetching)?

    /// Whether items are prefetched; YES by default.
    @objc(prefetchingEnabled) var isPrefetchingEnabled: Bool {
        @objc(isPrefetchingEnabled) get { collection.prefetchingEnabled }
        set { collection.prefetchingEnabled = newValue }
    }

    /// Whether items can be dragged; kept, as dragging items is not written.
    @objc var dragInteractionEnabled: Bool {
        get { collection.dragInteractionEnabled }
        set {
            collection.dragInteractionEnabled = newValue
            collection.dragging?.drag?.isEnabled = newValue
        }
    }

    /// What shows the menus the delegate gives; nil until the delegate is one that does.
    @objc var contextMenuInteraction: UIContextMenuInteraction? { ListContextMenus.of(self)?.interaction }

    /// Whether a drag held over an item selects it.
    @objc(springLoaded) var isSpringLoaded: Bool {
        @objc(isSpringLoaded) get { collection.springLoading != nil }
        set {
            guard newValue != (collection.springLoading != nil) else { return }
            collection.springLoading?.remove()
            collection.springLoading = newValue ? ListSpringLoading(self) : nil
        }
    }

    /// How quickly items move aside during a drag; kept.
    @objc var reorderingCadence: UICollectionView.ReorderingCadence {
        get { collection.reorderingCadence }
        set { collection.reorderingCadence = newValue }
    }

    /// Whether a visible cell whose content configuration changes is asked for its size again.
    @objc var selfSizingInvalidation: UICollectionView.SelfSizingInvalidation {
        get { collection.selfSizingInvalidation }
        set { collection.selfSizingInvalidation = newValue }
    }

    /// A view behind the items, the size of the collection view.
    @objc var backgroundView: UIView? {
        get { collection.backgroundView }
        set {
            collection.backgroundView?.removeFromSuperview()
            collection.backgroundView = newValue
            setNeedsLayout()
        }
    }

    // MARK: Reuse

    /// Registers the class cells are made of for an identifier; nil takes it away.
    @objc(registerClass:forCellWithReuseIdentifier:) func register(_ cellClass: AnyClass?, forCellWithReuseIdentifier identifier: String) {
        collection.cellClasses[identifier] = cellClass
        collection.cellNibs[identifier] = nil
    }

    /// Registers the class supplementary views of a kind are made of for an identifier; nil takes it away.
    @objc(registerClass:forSupplementaryViewOfKind:withReuseIdentifier:)
    func register(_ viewClass: AnyClass?, forSupplementaryViewOfKind elementKind: String, withReuseIdentifier identifier: String) {
        collection.supplementaryClasses[ReuseKey(kind: elementKind, identifier: identifier)] = viewClass
        collection.supplementaryNibs[ReuseKey(kind: elementKind, identifier: identifier)] = nil
    }

    /// A cell for an item, reused or made from the registered class and placed where the layout puts the item.
    @objc(dequeueReusableCellWithReuseIdentifier:forIndexPath:)
    func dequeueReusableCell(withReuseIdentifier identifier: String, for indexPath: IndexPath) -> UICollectionViewCell {
        if let reconfiguring = collection.reconfiguring, reconfiguring.reuseIdentifier == identifier { return reconfiguring }
        let key = ReuseKey(kind: nil, identifier: identifier)
        let cell: UICollectionViewCell
        if let waiting = takeReusable(key) as? UICollectionViewCell {
            cell = waiting
        } else if let cellClass = collection.cellClasses[identifier],
                  let made = unsafeBitCast(cellClass, to: FrameMaking.Type.self).init(frame: .zero) as? UICollectionViewCell {
            cell = made
            cell.reusable.reuseIdentifier = identifier
        } else if let nib = collection.cellNibs[identifier],
                  let made = nib.instantiate(withOwner: nil, options: collection.cellPrototypes.options(identifier)).first(where: { $0 is UICollectionViewCell }) as? UICollectionViewCell {
            cell = made
            cell.reusable.reuseIdentifier = identifier
        } else {
            NSException(name: .internalInconsistencyException,
                        reason: "UICollectionView has no cell class registered for the reuse identifier \(identifier)",
                        userInfo: nil).raise()
            return UICollectionViewCell(frame: .zero)
        }
        if let attributes = layoutAttributesForItem(at: indexPath) { cell.apply(attributes) }
        place(cell, at: RowPath(indexPath))
        return cell
    }

    /// A supplementary view, reused or made from the registered class and placed where the layout puts it.
    @objc(dequeueReusableSupplementaryViewOfKind:withReuseIdentifier:forIndexPath:)
    func dequeueReusableSupplementaryView(ofKind elementKind: String, withReuseIdentifier identifier: String,
                                          for indexPath: IndexPath) -> UICollectionReusableView {
        let key = ReuseKey(kind: elementKind, identifier: identifier)
        let view: UICollectionReusableView
        if let waiting = takeReusable(key) {
            view = waiting
        } else if let viewClass = collection.supplementaryClasses[key],
                  let made = unsafeBitCast(viewClass, to: FrameMaking.Type.self).init(frame: .zero) as? UICollectionReusableView {
            view = made
            view.reusable.reuseIdentifier = identifier
            view.reusable.elementKind = elementKind
        } else if let nib = collection.supplementaryNibs[key],
                  let made = nib.instantiate(withOwner: nil, options: collection.supplementaryPrototypes.options(elementKind + "/" + identifier))
                    .first(where: { $0 is UICollectionReusableView }) as? UICollectionReusableView {
            view = made
            view.reusable.reuseIdentifier = identifier
            view.reusable.elementKind = elementKind
        } else {
            NSException(name: .internalInconsistencyException,
                        reason: "UICollectionView has no \(elementKind) view class registered for the reuse identifier \(identifier)",
                        userInfo: nil).raise()
            return UICollectionReusableView(frame: .zero)
        }
        if let attributes = layoutAttributesForSupplementaryElement(ofKind: elementKind, at: indexPath) { view.apply(attributes) }
        if let cell = view as? UICollectionViewCell { place(cell, kind: elementKind, section: indexPath.first ?? 0) }
        return view
    }

    // MARK: Selection

    /// Whether the user can select items; YES by default.
    @objc var allowsSelection: Bool {
        get { collection.allowsSelection }
        set {
            collection.allowsSelection = newValue
            if !newValue && !collection.editing { clearSelection() }
        }
    }

    /// Whether several items can be selected; NO by default.
    @objc var allowsMultipleSelection: Bool {
        get { collection.allowsMultipleSelection }
        set {
            collection.allowsMultipleSelection = newValue
            // Observed on Mac Catalyst 27.0: turning multiple selection off keeps the latest selected item
            // (runCollectionViewTests checks it).
            if !newValue && !collection.editing, let latest = collection.selection.last { keepOnlySelected(latest) }
        }
    }

    /// The selected items, in order.
    @objc var indexPathsForSelectedItems: [IndexPath]? { collection.selection.sorted().map(IndexPath.init) }

    /// Selects an item, or clears the selection for nil, scrolling to it unless the position is empty.
    @objc(selectItemAtIndexPath:animated:scrollPosition:)
    func selectItem(at indexPath: IndexPath?, animated: Bool, scrollPosition: UICollectionView.ScrollPosition) {
        guard let indexPath else {
            clearSelection()
            return
        }
        let path = RowPath(indexPath)
        if !currentlyAllowsMultipleSelection { keepOnlySelected(path) }
        select(path)
        if !scrollPosition.isEmpty { scrollToItem(at: indexPath, at: scrollPosition, animated: animated) }
    }

    /// Deselects an item.
    @objc(deselectItemAtIndexPath:animated:) func deselectItem(at indexPath: IndexPath, animated: Bool) {
        deselect(RowPath(indexPath))
    }

    // MARK: Data

    /// Whether changes are waiting for a drop; never here.
    @objc var hasUncommittedUpdates: Bool { !collection.placeholders.isEmpty }

    /// Asks the data source for everything again; the selection is cleared.
    @objc func reloadData() {
        // Observed on Mac Catalyst 27.0: reloading clears the selection (runCollectionViewTests checks it).
        collection.selection.removeAll()
        collection.prefetch.reset()
        forgetPlaceholders()
        collectionViewLayout.moveMeasurements { _ in nil }
        for (path, cell) in collection.visibleCells { retire(cell, at: path) }
        letGoOfHeldCell()
        collection.visibleCells.removeAll()
        retireSupplementaryViews()
        collection.counts = nil
        invalidateLayoutState()
    }

    /// Changes the layout.
    @objc(setCollectionViewLayout:animated:) func setCollectionViewLayout(_ layout: UICollectionViewLayout, animated: Bool) {
        setCollectionViewLayout(layout, animated: animated, completion: nil)
    }

    /// Changes the layout, lays out again and calls the completion with YES.
    @objc(setCollectionViewLayout:animated:completion:)
    func setCollectionViewLayout(_ layout: UICollectionViewLayout, animated: Bool, completion: ((Bool) -> Void)?) {
        if let old = collection.layout, old !== layout {
            old.layoutState.collectionView = nil
            for cell in collection.visibleCells.values { cell.willTransition(from: old, to: layout) }
            adopt(layout)
            layoutIfNeeded()
            for cell in collection.visibleCells.values { cell.didTransition(from: old, to: layout) }
        } else {
            adopt(layout)
            layoutIfNeeded()
        }
        completion?(true)
    }

    /// The number of sections; one when there is no data source.
    @objc var numberOfSections: Int { counts.count }

    /// The number of items in a section; 0 for a section that does not exist.
    @objc(numberOfItemsInSection:) func numberOfItems(inSection section: Int) -> Int {
        let counts = counts
        return counts.indices.contains(section) ? counts[section] + collection.placeholders.count(in: section) : 0
    }

    /// The layout's attributes for an item.
    @objc(layoutAttributesForItemAtIndexPath:)
    func layoutAttributesForItem(at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        prepareLayoutIfNeeded()
        return collectionViewLayout.layoutAttributesForItem(at: placeInLayout(indexPath))
    }

    /// The layout's attributes for a supplementary element.
    @objc(layoutAttributesForSupplementaryElementOfKind:atIndexPath:)
    func layoutAttributesForSupplementaryElement(ofKind kind: String, at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        prepareLayoutIfNeeded()
        return collectionViewLayout.layoutAttributesForSupplementaryView(ofKind: kind, at: indexPath)
    }

    /// The item whose frame holds a point.
    @objc(indexPathForItemAtPoint:) func indexPathForItem(at point: CGPoint) -> IndexPath? {
        prepareLayoutIfNeeded()
        let probe = CGRect(x: point.x - 0.5, y: point.y - 0.5, width: 1, height: 1)
        let found = (collectionViewLayout.layoutAttributesForElements(in: probe) ?? [])
            .filter { $0.representedElementCategory == .cell && !$0.isHidden && $0.frame.contains(point) }
        return found.compactMap { itemPath(at: RowPath($0.indexPath)) }.min().map(IndexPath.init)
    }

    /// The item a visible cell shows.
    @objc(indexPathForCell:) func indexPath(for cell: UICollectionViewCell) -> IndexPath? {
        collection.visibleCells.first { $0.value === cell }.map { IndexPath($0.key) }
    }

    /// The place of a visible supplementary view.
    @objc(indexPathForSupplementaryView:) func indexPath(forSupplementaryView supplementaryView: UICollectionReusableView) -> IndexPath? {
        collection.visibleSupplementaryViews.first { $0.value === supplementaryView }?.key.indexPath
    }

    /// The cell of a visible item.
    @objc(cellForItemAtIndexPath:) func cellForItem(at indexPath: IndexPath) -> UICollectionViewCell? {
        collection.visibleCells[RowPath(indexPath)]
    }

    /// The cells on show, in item order.
    @objc var visibleCells: [UICollectionViewCell] {
        collection.visibleCells.sorted { $0.key < $1.key }.map(\.value)
    }

    /// The items on show, in order.
    @objc var indexPathsForVisibleItems: [IndexPath] { collection.visibleCells.keys.sorted().map(IndexPath.init) }

    /// A visible supplementary view.
    @objc(supplementaryViewForElementKind:atIndexPath:)
    func supplementaryView(forElementKind elementKind: String, at indexPath: IndexPath) -> UICollectionReusableView? {
        collection.visibleSupplementaryViews[SupplementaryKey(kind: elementKind, indexPath: indexPath)]
    }

    /// The visible supplementary views of a kind, in order.
    @objc(visibleSupplementaryViewsOfKind:) func visibleSupplementaryViews(ofKind elementKind: String) -> [UICollectionReusableView] {
        collection.visibleSupplementaryViews.filter { $0.key.kind == elementKind }
            .sorted { $0.key < $1.key }.map(\.value)
    }

    /// The places of the visible supplementary views of a kind, in order.
    @objc(indexPathsForVisibleSupplementaryElementsOfKind:)
    func indexPathsForVisibleSupplementaryElements(ofKind elementKind: String) -> [IndexPath] {
        collection.visibleSupplementaryViews.keys.filter { $0.kind == elementKind }.sorted().map(\.indexPath)
    }

    /// Scrolls an item to a position on each axis; an axis with no position scrolls as little as shows the item.
    @objc(scrollToItemAtIndexPath:atScrollPosition:animated:)
    func scrollToItem(at indexPath: IndexPath, at scrollPosition: UICollectionView.ScrollPosition, animated: Bool) {
        guard let frame = layoutAttributesForItem(at: indexPath)?.frame else {
            NSException(name: .invalidArgumentException,
                        reason: "UICollectionView cannot scroll to item \(indexPath), which does not exist", userInfo: nil).raise()
            return
        }
        let inset = adjustedContentInset
        let vertical: ScrollAlignment = scrollPosition.contains(.top) ? .start
            : scrollPosition.contains(.centeredVertically) ? .center : scrollPosition.contains(.bottom) ? .end : .nearest
        let horizontal: ScrollAlignment = scrollPosition.contains(.left) ? .start
            : scrollPosition.contains(.centeredHorizontally) ? .center : scrollPosition.contains(.right) ? .end : .nearest
        let x = horizontal.offset(showing: frame.minX, frame.maxX, current: contentOffset.x, view: bounds.width,
                                  insetStart: inset.left, insetEnd: inset.right, content: contentSize.width)
        let y = vertical.offset(showing: frame.minY, frame.maxY, current: contentOffset.y, view: bounds.height,
                                insetStart: inset.top, insetEnd: inset.bottom, content: contentSize.height)
        setContentOffset(CGPoint(x: x, y: y), animated: animated)
    }

    // MARK: Updates

    /// Adds sections.
    @objc(insertSections:) func insertSections(_ sections: IndexSet) {
        update { $0.insertedSections.formUnion(sections) }
    }

    /// Removes sections.
    @objc(deleteSections:) func deleteSections(_ sections: IndexSet) {
        update { $0.deletedSections.formUnion(sections) }
    }

    /// Moves a section.
    @objc(moveSection:toSection:) func moveSection(_ section: Int, toSection newSection: Int) {
        update { $0.movedSections.append((section, newSection)) }
    }

    /// Asks for the items of sections again.
    @objc(reloadSections:) func reloadSections(_ sections: IndexSet) {
        update {
            $0.deletedSections.formUnion(sections)
            $0.insertedSections.formUnion(sections)
        }
    }

    /// Adds items.
    @objc(insertItemsAtIndexPaths:) func insertItems(at indexPaths: [IndexPath]) {
        update { $0.insertedRows.formUnion(indexPaths.map(RowPath.init)) }
    }

    /// Removes items.
    @objc(deleteItemsAtIndexPaths:) func deleteItems(at indexPaths: [IndexPath]) {
        update { $0.deletedRows.formUnion(indexPaths.map(RowPath.init)) }
    }

    /// Moves an item.
    @objc(moveItemAtIndexPath:toIndexPath:) func moveItem(at indexPath: IndexPath, to newIndexPath: IndexPath) {
        update { $0.movedRows.append((RowPath(indexPath), RowPath(newIndexPath))) }
    }

    /// Asks for the cells of items again, at the next layout.
    @objc(reloadItemsAtIndexPaths:) func reloadItems(at indexPaths: [IndexPath]) {
        update { $0.reloadedRows.formUnion(indexPaths.map(RowPath.init)) }
    }

    /// Asks the data source for the visible cells of items again at once, handing back the same cells when it dequeues.
    @objc(reconfigureItemsAtIndexPaths:) func reconfigureItems(at indexPaths: [IndexPath]) {
        guard let dataSource else { return }
        for path in indexPaths.map(RowPath.init) {
            guard let existing = collection.visibleCells[path] else { continue }
            collection.reconfiguring = existing
            let given = dataSource.collectionView(self, cellForItemAt: IndexPath(path))
            collection.reconfiguring = nil
            if given !== existing {
                retire(existing, at: path)
                collection.visibleCells[path] = given
                addSubview(given)
            }
        }
    }

    /// Applies the changes the block makes as one batch; the completion is called with YES on a later turn of
    /// the main queue.
    @objc(performBatchUpdates:completion:)
    func performBatchUpdates(_ updates: (() -> Void)?, completion: ((Bool) -> Void)?) {
        beginBatch()
        updates?()
        endBatch()
        // Observed on Mac Catalyst 27.0: the completion has not run when performBatchUpdates returns
        // (runCollectionUpdateTests checks it).
        if let completion { DispatchQueue.main.async { completion(true) } }
    }

    // MARK: Focus and editing

    /// Whether focus goes back to the last focused item when it comes back to the view.
    @objc var remembersLastFocusedIndexPath: Bool {
        get { collection.remembersLastFocusedIndexPath }
        set { collection.remembersLastFocusedIndexPath = newValue }
    }

    /// Whether focusing an item selects it, where the delegate does not say.
    @objc var selectionFollowsFocus: Bool {
        get { collection.selectionFollowsFocus }
        set { collection.selectionFollowsFocus = newValue }
    }

    /// Whether items can take focus, where the delegate does not say.
    @objc var allowsFocus: Bool {
        get { collection.allowsFocus }
        set { collection.allowsFocus = newValue }
    }

    /// Whether items can take focus while editing, where the delegate does not say.
    @objc var allowsFocusDuringEditing: Bool {
        get { collection.allowsFocusDuringEditing }
        set { collection.allowsFocusDuringEditing = newValue }
    }

    /// Whether a drag is under way; never.
    @objc var hasActiveDrag: Bool { collection.dragging?.isDragging ?? false }

    /// Whether a drop is under way; never.
    @objc var hasActiveDrop: Bool { collection.dragging?.isDropping ?? false }

    /// Whether the collection view is editing; selection then follows the editing settings.
    @objc(editing) var isEditing: Bool {
        @objc(isEditing) get { collection.editing }
        set {
            guard collection.editing != newValue else { return }
            collection.editing = newValue
            collection.swipes?.close(animated: true)
            for (path, cell) in collection.visibleCells { place(cell, at: path) }
        }
    }

    /// Whether the user can select items while editing; NO by default.
    @objc var allowsSelectionDuringEditing: Bool {
        get { collection.allowsSelectionDuringEditing }
        set { collection.allowsSelectionDuringEditing = newValue }
    }

    /// Whether several items can be selected while editing; NO by default.
    @objc var allowsMultipleSelectionDuringEditing: Bool {
        get { collection.allowsMultipleSelectionDuringEditing }
        set { collection.allowsMultipleSelectionDuringEditing = newValue }
    }

    // MARK: Layout

    /// Shows the cells and supplementary views the layout places in the visible part, asking for new ones and
    /// reusing those that left.
    @objc open override func layoutSubviews() {
        super.layoutSubviews()
        let layout = collectionViewLayout
        if let last = collection.laidOutBounds, last != bounds, layout.shouldInvalidateLayout(forBoundsChange: bounds) {
            layout.invalidateLayout(with: layout.invalidationContext(forBoundsChange: bounds))
        }
        collection.laidOutBounds = bounds
        if scroll.phase == .dragging { collection.swipes?.close(animated: true) }
        layOutElements()
    }
}

// MARK: - Internals

extension UICollectionView {
    @nonobjc var collectionDelegate: (any UICollectionViewDelegate)? { delegate as? any UICollectionViewDelegate }

    @nonobjc var currentlyAllowsMultipleSelection: Bool {
        collection.editing ? collection.allowsMultipleSelectionDuringEditing : collection.allowsMultipleSelection
    }

    /// The item counts, asked of the data source when not known.
    @nonobjc var counts: [Int] {
        if let counts = collection.counts { return counts }
        let counts = currentCounts()
        collection.counts = counts
        return counts
    }

    /// The item counts the data source gives now; one empty section when there is none.
    @nonobjc func currentCounts() -> [Int] {
        // Observed on Mac Catalyst 27.0: a collection view without a data source has one section
        // (runCollectionViewTests checks it).
        guard let dataSource else { return [0] }
        let sections = dataSource.numberOfSections?(in: self) ?? 1
        return (0..<max(sections, 0)).map { max(dataSource.collectionView(self, numberOfItemsInSection: $0), 0) }
    }

    /// Where the layout has an item of the data source, counting the placeholders before it.
    @nonobjc func placeInLayout(_ indexPath: IndexPath) -> IndexPath {
        collection.placeholders.isEmpty || indexPath.count != 2 ? indexPath : IndexPath(collection.placeholders.place(ofRow: RowPath(indexPath)))
    }

    /// The data source's item at a place of the layout; nil for a placeholder's.
    @nonobjc func itemPath(at place: RowPath) -> RowPath? {
        collection.placeholders.isEmpty ? place : collection.placeholders.row(at: place)
    }

    @nonobjc func adopt(_ layout: UICollectionViewLayout) {
        collection.layout = layout
        layout.layoutState.collectionView = self
        invalidateLayoutState()
    }

    @nonobjc func invalidateLayoutState() {
        collection.layout?.layoutState.prepared = false
        setNeedsLayout()
    }

    /// Prepares the layout when it was invalidated, taking its content size.
    @nonobjc func prepareLayoutIfNeeded() {
        let layout = collectionViewLayout
        guard !layout.layoutState.prepared else { return }
        layout.layoutState.prepared = true
        _ = counts
        layout.prepare()
        turnCoordinates()
        contentSize = layout.collectionViewContentSize
        startAtLeadingEdge()
    }

    @nonobjc func takeReusable(_ key: ReuseKey) -> UICollectionReusableView? {
        guard var waiting = collection.reusableViews[key], let view = waiting.popLast() else { return nil }
        collection.reusableViews[key] = waiting
        view.prepareForReuse()
        return view
    }

    /// Tells a cell where it is: whether the view is editing, and what it is in a list.
    @nonobjc func place(_ cell: UICollectionViewCell, at path: RowPath) {
        let list = listConfiguration(section: path.section)
        let headers = list?.headers == .firstItemInSection ? 1 : 0
        let isHeader = path.row < headers
        let corners = list?.listAppearance == .insetGrouped && !isHeader
            ? SectionCorners(row: path.row - headers, rows: numberOfItems(inSection: path.section) - headers) : nil
        place(cell, ListPlace(part: isHeader ? .header : .row, appearance: list?.listAppearance, corners: corners),
              level: collection.outline?.level(at: path) ?? 0)
    }

    /// Tells a cell shown as a header or footer what it is in a list.
    @nonobjc func place(_ cell: UICollectionViewCell, kind: String, section: Int) {
        let part = kind == UICollectionView.elementKindSectionFooter ? ListPlace.Part.footer : .header
        place(cell, ListPlace(part: part, appearance: listConfiguration(section: section)?.listAppearance), level: 0)
    }

    @nonobjc private func place(_ cell: UICollectionViewCell, _ place: ListPlace, level: Int) {
        let record = cell.collectionCell
        guard record.editing != collection.editing || record.place != place || record.level != level else { return }
        let editingChanged = record.editing != collection.editing
        record.editing = collection.editing
        record.place = place
        record.level = level
        cell._compatPlaced()
        if editingChanged { cell.setNeedsUpdate() }
        cell.setNeedsLayout()
    }

    @nonobjc func enqueue(_ view: UICollectionReusableView) {
        view.removeFromSuperview()
        guard let identifier = view.reuseIdentifier else { return }
        collection.reusableViews[ReuseKey(kind: view.reusable.elementKind, identifier: identifier), default: []].append(view)
    }

    @nonobjc func retire(_ cell: UICollectionViewCell, at path: RowPath) {
        collection.swipes?.retire(cell)
        cell.setDragState(0)
        collection.remeasured.remove(ObjectIdentifier(cell))
        enqueue(cell)
        collectionDelegate?.collectionView?(self, didEndDisplaying: cell, forItemAt: IndexPath(path))
    }

    @nonobjc func retireSupplementaryView(_ view: UICollectionReusableView, key: SupplementaryKey) {
        enqueue(view)
        collectionDelegate?.collectionView?(self, didEndDisplayingSupplementaryView: view, forElementOfKind: key.kind, at: key.indexPath)
    }

    @nonobjc func retireSupplementaryViews() {
        for (key, view) in collection.visibleSupplementaryViews { retireSupplementaryView(view, key: key) }
        collection.visibleSupplementaryViews.removeAll()
    }

    /// Places the elements the layout puts in the visible part: cells first, then supplementary views.
    @nonobjc func layOutElements() {
        if let background = collection.backgroundView {
            background.frame = bounds
            if background.superview !== self || subviews.first !== background { insertSubview(background, at: 0) }
        }
        guard !collection.layingOut else { return }
        collection.layingOut = true
        defer { collection.layingOut = false }
        prepareLayoutIfNeeded()
        // The item kept in place as the ones above it take their sizes.
        let kept = contentOffset.y > -adjustedContentInset.top || contentOffset.x > -adjustedContentInset.left
            ? collection.visibleCells.filter { bounds.intersects($0.value.frame) }.keys.min() : nil
        let origin = kept.flatMap { collectionViewLayout.layoutAttributesForItem(at: placeInLayout(IndexPath($0)))?.frame.origin }
        // Cells that size themselves have the layout done again, with one more to show perhaps.
        var passes = 0
        while layOutVisibleElements(), passes < 20 {
            passes += 1
            prepareLayoutIfNeeded()
            if let kept, let origin { keepInPlace(kept, from: origin) }
        }
        layOutListParts()
        prefetch()
    }

    /// Places the views of the elements in the bounds. Returns whether one of them changed the layout with its size.
    @nonobjc private func layOutVisibleElements() -> Bool {
        let elements = collectionViewLayout.layoutAttributesForElements(in: bounds) ?? []
        var cells: [RowPath: UICollectionViewLayoutAttributes] = [:]
        var placeholders: [ObjectIdentifier: UICollectionViewLayoutAttributes] = [:]
        var supplementary: [SupplementaryKey: UICollectionViewLayoutAttributes] = [:]
        var decorations: [SupplementaryKey: UICollectionViewLayoutAttributes] = [:]
        for attributes in elements {
            let key = SupplementaryKey(kind: attributes.representedElementKind ?? "", indexPath: attributes.indexPath)
            switch attributes.representedElementCategory {
            case .cell:
                let place = RowPath(attributes.indexPath)
                if let path = itemPath(at: place) { cells[path] = attributes }
                else if let placeholder = collection.placeholders.placeholder(at: place) { placeholders[placeholder] = attributes }
            case .supplementaryView: supplementary[key] = attributes
            case .decorationView: decorations[key] = attributes
            @unknown default: break
            }
        }
        var changed = layOutCells(cells)
        layOutPlaceholders(placeholders)
        if layOutSupplementaryViews(supplementary) { changed = true }
        layOutDecorations(decorations)
        return changed
    }

    /// Fits a list's lines to the text of its rows and gives the view the list's background, and follows swipes when
    /// a list has actions.
    @nonobjc private func layOutListParts() {
        guard let layout = collectionViewLayout as? UICollectionViewCompositionalLayout else { return }
        let lists = layout.compositional
        if let color = layout.wholeListBackground, let shown = collection.layoutBackground, backgroundColor === shown, shown !== color {
            backgroundColor = color
            collection.layoutBackground = color
        }
        guard lists.descriptions.contains(where: { $0?.listConfiguration != nil }) else { return }
        if lists.hasSwipeActions { _ = swipeController }
        var starts: [RowPath: CGFloat] = [:]
        for (path, cell) in collection.visibleCells where lists.list(path.section) != nil {
            cell.layoutIfNeeded()
            starts[path] = cell.collectionCell.separatorStart
        }
        guard starts != lists.separatorStarts else { return }
        lists.separatorStarts = starts
        for (key, view) in collection.decorationViews where key.kind == CompositionalRecord.topSeparatorKind || key.kind == CompositionalRecord.bottomSeparatorKind {
            if let attributes = lists.separatorAttributes(kind: key.kind, at: key.indexPath, layout: layout) { view.apply(attributes) }
        }
    }

    /// Places the cells wanted. Returns whether one of them changed the layout with its size.
    @nonobjc func layOutCells(_ wanted: [RowPath: UICollectionViewLayoutAttributes]) -> Bool {
        var changed = false
        for (path, cell) in collection.visibleCells where wanted[path] == nil {
            collection.visibleCells[path] = nil
            // The cell with focus stays in the view, though no longer on show.
            if holdForFocus(cell, at: path) {
                collectionDelegate?.collectionView?(self, didEndDisplaying: cell, forItemAt: IndexPath(path))
            } else {
                retire(cell, at: path)
            }
        }
        if let held = collection.listFocus.held, let frame = focusFrame(at: held.path) { held.cell.frame = frame }
        for (path, laidOut) in wanted.sorted(by: { $0.key < $1.key }) {
            var attributes = laidOut
            if let movement = collection.movement, movement.current == path {
                attributes = collectionViewLayout.layoutAttributesForInteractivelyMovingItem(at: IndexPath(path), withTargetPosition: movement.position)
            }
            if let cell = collection.visibleCells[path] {
                cell.apply(attributes)
                place(cell, at: path)
                if cell.superview !== self { addSubview(cell) }
                if collection.remeasured.contains(ObjectIdentifier(cell)), measure(cell, attributes) { changed = true }
                continue
            }
            guard let dataSource else { break }
            let indexPath = IndexPath(path)
            let held = takeHeldCell(at: path) as? UICollectionViewCell
            let cell = held ?? dataSource.collectionView(self, cellForItemAt: indexPath)
            cell.followDirection(of: self)
            turn(cell)
            cell.apply(attributes)
            place(cell, at: path)
            if let dragging = collection.dragging { cell.setDragState(dragging.state(of: path)) }
            // Cells that size themselves tell the layout, which may lay out again with their sizes.
            if measure(cell, attributes) { changed = true }
            let selected = collection.selection.contains(path)
            if cell.isSelected != selected { cell.isSelected = selected }
            collection.visibleCells[path] = cell
            addSubview(cell)
            collectionDelegate?.collectionView?(self, willDisplay: cell, forItemAt: indexPath)
        }
        return changed
    }

    /// Places the supplementary views wanted. Returns whether one of them changed the layout with its size.
    @nonobjc func layOutSupplementaryViews(_ wanted: [SupplementaryKey: UICollectionViewLayoutAttributes]) -> Bool {
        var changed = false
        for (key, view) in collection.visibleSupplementaryViews where wanted[key] == nil {
            collection.visibleSupplementaryViews[key] = nil
            retireSupplementaryView(view, key: key)
        }
        for (key, attributes) in wanted.sorted(by: { $0.key < $1.key }) {
            if let view = collection.visibleSupplementaryViews[key] {
                view.apply(attributes)
                if view.superview !== self { addSubview(view) }
                if collection.remeasured.contains(ObjectIdentifier(view)), measure(view, attributes) { changed = true }
                continue
            }
            guard let dataSource,
                  let view = dataSource.collectionView?(self, viewForSupplementaryElementOfKind: key.kind, at: key.indexPath) else { continue }
            view.followDirection(of: self)
            turn(view)
            view.apply(attributes)
            if let cell = view as? UICollectionViewCell { place(cell, kind: key.kind, section: key.indexPath.first ?? 0) }
            if measure(view, attributes) { changed = true }
            collection.visibleSupplementaryViews[key] = view
            addSubview(view)
            collectionDelegate?.collectionView?(self, willDisplaySupplementaryView: view, forElementKind: key.kind, at: key.indexPath)
        }
        return changed
    }

    /// Places decoration views of the layout's registered classes behind the cells.
    @nonobjc func layOutDecorations(_ wanted: [SupplementaryKey: UICollectionViewLayoutAttributes]) {
        for (key, view) in collection.decorationViews where wanted[key] == nil {
            collection.decorationViews[key] = nil
            view.removeFromSuperview()
        }
        for (key, attributes) in wanted.sorted(by: { $0.key < $1.key }) {
            let view: UICollectionReusableView
            if let existing = collection.decorationViews[key] {
                view = existing
            } else {
                let layoutState = collectionViewLayout.layoutState
                if let viewClass = layoutState.decorationClasses[key.kind],
                   let made = unsafeBitCast(viewClass, to: FrameMaking.Type.self).init(frame: .zero) as? UICollectionReusableView {
                    view = made
                } else if let nib = layoutState.decorationNibs[key.kind],
                          let made = nib.instantiate(withOwner: nil, options: nil).first(where: { $0 is UICollectionReusableView }) as? UICollectionReusableView {
                    view = made
                } else if let made = CompositionalRecord.decorationView(of: key.kind) {
                    view = made
                } else {
                    continue
                }
                collection.decorationViews[key] = view
                turn(view)
            }
            view.apply(attributes)
            if view.superview !== self { insertSubview(view, at: collection.backgroundView == nil ? 0 : 1) }
        }
    }

    @nonobjc func select(_ path: RowPath) {
        collection.selection.removeAll { $0 == path }
        collection.selection.append(path)
        if let cell = collection.visibleCells[path], !cell.isSelected { cell.isSelected = true }
        // The lines beside a selected row go.
        if listConfiguration(section: path.section) != nil { setNeedsLayout() }
    }

    @nonobjc func deselect(_ path: RowPath) {
        collection.selection.removeAll { $0 == path }
        if let cell = collection.visibleCells[path], cell.isSelected { cell.isSelected = false }
        if listConfiguration(section: path.section) != nil { setNeedsLayout() }
    }

    /// Deselects every item but one (or all, for nil).
    @nonobjc func keepOnlySelected(_ kept: RowPath?) {
        for path in collection.selection where path != kept { deselect(path) }
    }

    @nonobjc func clearSelection() { keepOnlySelected(nil) }

    /// Records a change, applying it at once when no batch is open.
    @nonobjc func update(_ change: (inout ListUpdate) -> Void) {
        beginBatch()
        if var pending = collection.pendingUpdate {
            change(&pending)
            collection.pendingUpdate = pending
        }
        endBatch()
    }

    @nonobjc func beginBatch() {
        if collection.updateDepth == 0 {
            collection.countsBeforeUpdate = collection.counts
            collection.pendingUpdate = ListUpdate()
        }
        collection.updateDepth += 1
    }

    @nonobjc func endBatch() {
        guard collection.updateDepth > 0 else { return }
        collection.updateDepth -= 1
        guard collection.updateDepth == 0, let update = collection.pendingUpdate else { return }
        collection.pendingUpdate = nil
        applyUpdate(update, before: collection.countsBeforeUpdate)
    }

    /// Checks a batch against the data source's new counts and moves the cells and selection to their new items.
    /// New and reloaded items get their cells at the next layout.
    @nonobjc func applyUpdate(_ update: ListUpdate, before known: [Int]?) {
        guard let before = known else {
            collection.counts = nil
            invalidateLayoutState()
            return
        }
        let after = currentCounts()
        do {
            try update.validate(before: before, after: after)
        } catch {
            NSException(name: .internalInconsistencyException,
                        reason: "UICollectionView was given an update that does not fit its data source: \(before) items before, "
                            + "\(after) after (\(error))",
                        userInfo: nil).raise()
            return
        }
        // Observed on Mac Catalyst 27.0: cells and the selection follow their items at once, and new or
        // reloaded items are asked for at the next layout (runCollectionViewTests checks it).
        let map = update.rowMap(before: before, after: after)
        var moved: [RowPath: UICollectionViewCell] = [:]
        for (path, cell) in collection.visibleCells {
            if let destination = map[path], !update.reloadedRows.contains(path) {
                moved[destination] = cell
            } else {
                retire(cell, at: path)
            }
        }
        collection.visibleCells = moved
        collection.selection = collection.selection.compactMap { map[$0] }
        collection.prefetch.reset()
        let placeholders = collection.placeholders
        collection.placeholders.apply(update, before: before, after: after)
        for key in Array(collection.placeholderContexts.keys) where collection.placeholders.path(before: key) == nil { forgetPlaceholder(key) }
        moveMeasurements(from: placeholders) { update.reloadedRows.contains($0) ? nil : map[$0] }
        collection.dragging?.follow(map)
        moveFocusPaths { map[$0] }
        retireSupplementaryViews()
        collection.counts = after
        invalidateLayoutState()
    }

    /// Handles a tap on an item: highlight, then select it (or, when several can be selected, deselect a selected
    /// one), asking and telling the delegate.
    @nonobjc func tapped(at point: CGPoint) {
        // A tap beside an open row's actions only closes it.
        if collection.swipes?.row != nil {
            collection.swipes?.close(animated: true)
            return
        }
        if let path = indexPathForItem(at: point), collection.visibleCells[RowPath(path)]?._compatTakesTap() == true { return }
        guard let indexPath = indexPathForItem(at: point) else { return }
        choose(RowPath(indexPath), by: .action)
    }

    /// Selects an item the user chose, or deselects a selected one when several can be selected, asking and telling
    /// the delegate, and then performs its primary action if the user asked for that. An item that focus moved to is
    /// selected alone.
    @nonobjc func choose(_ path: RowPath, by choice: ListChoice) {
        let allowed = collection.editing ? collection.allowsSelectionDuringEditing : collection.allowsSelection
        guard allowed else { return }
        let indexPath = IndexPath(path)
        let delegate = collectionDelegate
        // Nothing is pressed when focus moves.
        if choice != .focus {
            guard delegate?.collectionView?(self, shouldHighlightItemAt: indexPath) ?? true else { return }
            collection.visibleCells[path]?.isHighlighted = true
            delegate?.collectionView?(self, didHighlightItemAt: indexPath)
            collection.visibleCells[path]?.isHighlighted = false
            delegate?.collectionView?(self, didUnhighlightItemAt: indexPath)
        }

        if choice != .focus && currentlyAllowsMultipleSelection && collection.selection.contains(path) {
            guard delegate?.collectionView?(self, shouldDeselectItemAt: indexPath) ?? true else { return }
            deselect(path)
            delegate?.collectionView?(self, didDeselectItemAt: indexPath)
            return
        }
        guard delegate?.collectionView?(self, shouldSelectItemAt: indexPath) ?? true else { return }
        if !currentlyAllowsMultipleSelection || choice == .focus {
            for old in collection.selection where old != path {
                deselect(old)
                delegate?.collectionView?(self, didDeselectItemAt: IndexPath(old))
            }
        }
        select(path)
        delegate?.collectionView?(self, didSelectItemAt: indexPath)
        if choice == .action, delegate?.collectionView?(self, canPerformPrimaryActionForItemAt: indexPath) ?? !collection.editing {
            delegate?.collectionView?(self, performPrimaryActionForItemAt: indexPath)
        }
    }
}

/// Where a scroll to an item puts it on one axis.
enum ScrollAlignment {
    case nearest, start, center, end

    /// The offset that shows the span from `low` to `high` in a view `view` points long, kept inside the content.
    func offset(showing low: CGFloat, _ high: CGFloat, current: CGFloat, view: CGFloat,
                insetStart: CGFloat, insetEnd: CGFloat, content: CGFloat) -> CGFloat {
        let target: CGFloat
        switch self {
        case .start: target = low - insetStart
        case .center: target = (low + high) / 2 - view / 2
        case .end: target = high - view + insetEnd
        case .nearest:
            if low - insetStart < current { target = low - insetStart }
            else if high + insetEnd > current + view { target = high - view + insetEnd }
            else { return current }
        }
        // Observed on Mac Catalyst 27.0: the offset stays inside the content (runCollectionViewTests checks it).
        let lowest = -insetStart
        let highest = max(lowest, content - view + insetEnd)
        return min(max(target, lowest), highest)
    }
}

/// How a registered view class is made: the class answers `initWithFrame:`.
@objc private protocol FrameMaking {
    init(frame: CGRect)
}

/// A reuse queue's key: the kind of supplementary view (nil for cells) and the reuse identifier.
struct ReuseKey: Hashable {
    var kind: String?
    var identifier: String
}

/// A supplementary or decoration view's place: its kind and index path.
struct SupplementaryKey: Hashable, Comparable {
    var kind: String
    var indexPath: IndexPath

    static func < (lhs: SupplementaryKey, rhs: SupplementaryKey) -> Bool {
        lhs.indexPath == rhs.indexPath ? lhs.kind < rhs.kind : lhs.indexPath.lexicographicallyPrecedes(rhs.indexPath)
    }
}

/// The state of a collection view.
final class CollectionRecord {
    /// Whether the layout's frames are counted from the right edge, and whether the view has been laid out with content.
    var countsFromRight = false
    var hasStarted = false
    var layout: UICollectionViewLayout?
    var prefetchingEnabled = true
    var springLoading: ListSpringLoading?
    var dragInteractionEnabled = true
    weak var dragDelegate: (any UICollectionViewDragDelegate)?
    weak var dropDelegate: (any UICollectionViewDropDelegate)?
    var dragging: ListDragController?
    /// The placeholders of dropped items, by the context that stands for each, and their cells.
    var placeholders = ListPlaceholders<ObjectIdentifier>()
    var placeholderContexts: [ObjectIdentifier: CollectionPlaceholderContext] = [:]
    var placeholderCells: [ObjectIdentifier: UICollectionViewCell] = [:]
    var reorderingCadence = UICollectionView.ReorderingCadence.immediate
    var selfSizingInvalidation = UICollectionView.SelfSizingInvalidation.enabled
    var backgroundView: UIView?
    var remembersLastFocusedIndexPath = false
    let listFocus = ListFocusRecord()
    var selectionFollowsFocus = false
    var allowsFocus = true
    var allowsFocusDuringEditing = false

    var counts: [Int]?
    var laidOutBounds: CGRect?
    var cellClasses: [String: AnyClass] = [:]
    var supplementaryClasses: [ReuseKey: AnyClass] = [:]
    var cellNibs: [String: UINib] = [:]
    var supplementaryNibs: [ReuseKey: UINib] = [:]
    /// The nibs the view was archived with.
    var cellPrototypes = PrototypeNibs()
    var supplementaryPrototypes = PrototypeNibs()
    /// The item being moved by the user, while it is.
    var movement: CollectionMovement?
    /// The change of layout under way, while it is.
    var interactiveTransition: CollectionTransition?
    var reusableViews: [ReuseKey: [UICollectionReusableView]] = [:]
    var visibleCells: [RowPath: UICollectionViewCell] = [:]
    var visibleSupplementaryViews: [SupplementaryKey: UICollectionReusableView] = [:]
    /// The cells, supplementary and decoration views on show.
    var shownElements: [UICollectionReusableView] {
        visibleCells.values.map { $0 as UICollectionReusableView } + Array(visibleSupplementaryViews.values) + Array(decorationViews.values)
    }
    var decorationViews: [SupplementaryKey: UICollectionReusableView] = [:]
    var reconfiguring: UICollectionViewCell?

    var editing = false
    var allowsSelection = true
    var allowsMultipleSelection = false
    var allowsSelectionDuringEditing = false
    var allowsMultipleSelectionDuringEditing = false
    /// The selected items, the latest last.
    var selection: [RowPath] = []

    var updateDepth = 0
    var pendingUpdate: ListUpdate?
    var countsBeforeUpdate: [Int]?

    var selectionHandler: CollectionSelectionHandler?

    /// The background the view or its list layout chose, while the program sets none of its own.
    var layoutBackground: UIColor?
    var layingOut = false
    /// The views whose content changed since they were measured.
    var remeasured: Set<ObjectIdentifier> = []
    var prefetch = PrefetchWindow()
    var swipes: SwipeActionsController?
    /// The diffable data source, which knows the levels of an outline's items.
    weak var outline: UICollectionViewDiffableDataSourceReference?
}

/// The target and delegate of a collection view's selection recognizer; it holds the collection view weakly.
final class CollectionSelectionHandler: NSObject, UIGestureRecognizerDelegate {
    weak var collectionView: UICollectionView?

    init(collectionView: UICollectionView) {
        self.collectionView = collectionView
        super.init()
    }

    @objc func tap(_ recognizer: UITapGestureRecognizer) {
        guard let collectionView, recognizer.state == .ended else { return }
        collectionView.tapped(at: recognizer.location(in: collectionView))
    }

    /// Touches on controls inside a cell are left to the control.
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        var view = touch.view
        while let current = view, current !== collectionView {
            if current.isKind(of: UIControl.self) { return false }
            view = current.superview
        }
        return true
    }
}

/// The recognizer that selects a collection view's items when tapped.
@objc(UICollectionViewSelectionGestureRecognizer)
final class CollectionSelectionGestureRecognizer: UITapGestureRecognizer {
    init(handler: CollectionSelectionHandler) {
        super.init(target: handler, action: #selector(CollectionSelectionHandler.tap(_:)))
        cancelsTouchesInView = false
    }
}

/// Raises for a collection view that was given nil for its layout, though it is declared as never nil.
@inline(never) private func requireLayout(_ layout: AnyObject) {
    guard unsafeBitCast(layout, to: UInt.self) == 0 else { return }
    NSException(name: .invalidArgumentException, reason: "A UICollectionView needs a layout; make it with initWithFrame:collectionViewLayout:.", userInfo: nil).raise()
}
