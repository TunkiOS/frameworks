import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UITableView {
    @nonobjc final let table = TableRecord()

    /// Reads a table from an archive: its style first, then its values on top of the scroll view's.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUpTable(style: UITableView.archivedStyle(in: coder))
        alwaysBounceVertical = coder.decodeBool(forKey: "UIAlwaysBounceVertical")
        decodeTable(from: coder)
    }

    /// Writes the table's values after the scroll view's.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeTable(to: coder)
    }

    /// Makes a table of a style at a frame. Unlike other scroll views, it takes one touch at a time.
    @objc(initWithFrame:style:) init(frame: CGRect, style: UITableView.Style) {
        super.init(frame: frame)
        setUpTable(style: style)
        appearanceRecord.multipleTouch = false
    }

    /// Makes a plain table at a frame.
    @objc(initWithFrame:) override convenience init(frame: CGRect) {
        self.init(frame: frame, style: .plain)
    }

    // MARK: Configuration

    /// The table's look, fixed when it is made.
    @objc var style: UITableView.Style { table.style }

    /// The object that gives the sections, rows and cells.
    @objc weak var dataSource: (any UITableViewDataSource)? {
        didSet { invalidateData() }
    }

    /// The object told which rows will be needed soon, and which no longer will.
    @objc weak var prefetchDataSource: (any UITableViewDataSourcePrefetching)?

    /// Whether rows are prefetched; YES by default.

    @objc(prefetchingEnabled) var isPrefetchingEnabled: Bool {
        @objc(isPrefetchingEnabled) get { table.prefetchingEnabled }
        set { table.prefetchingEnabled = newValue }
    }

    /// The height of rows the delegate does not size.
    @objc var rowHeight: CGFloat {
        get { table.rowHeight }
        set { table.rowHeight = newValue; remeasure() }
    }

    /// The height of headers the delegate does not size.
    @objc var sectionHeaderHeight: CGFloat {
        get { table.sectionHeaderHeight }
        set { table.sectionHeaderHeight = newValue; remeasure() }
    }

    /// The height of footers the delegate does not size.
    @objc var sectionFooterHeight: CGFloat {
        get { table.sectionFooterHeight }
        set { table.sectionFooterHeight = newValue; remeasure() }
    }

    /// The rough row height used when no exact height is given.
    @objc var estimatedRowHeight: CGFloat {
        get { table.estimatedRowHeight }
        set { table.estimatedRowHeight = newValue; remeasure() }
    }

    /// The rough header height; kept, as headers are measured when the table lays out its sections.
    @objc var estimatedSectionHeaderHeight: CGFloat {
        get { table.estimatedSectionHeaderHeight }
        set { table.estimatedSectionHeaderHeight = newValue }
    }

    /// The rough footer height; kept, as footers are measured with the headers.
    @objc var estimatedSectionFooterHeight: CGFloat {
        get { table.estimatedSectionFooterHeight }
        set { table.estimatedSectionFooterHeight = newValue }
    }

    /// The height of filler rows; kept, as no filler rows are drawn.
    @objc var fillerRowHeight: CGFloat {
        get { table.fillerRowHeight }
        set {
            // QUIRK: only a plain table keeps one; observed on Mac Catalyst 27.0, pinned by runFillerRowTests.
            guard table.style == .plain else { return }
            table.fillerRowHeight = newValue
            if table.layout != nil { setNeedsLayout() }
        }
    }

    /// The space above each header of a plain table; automatic by default, which is 22 points.
    @objc var sectionHeaderTopPadding: CGFloat {
        get { table.sectionHeaderTopPadding }
        set { table.sectionHeaderTopPadding = newValue; remeasure() }
    }

    /// The inset of the rows' separators, which the rows' text follows. Until one is set, or while one of its
    /// sides is negative, it is automatic: where the text starts at the left, and the cell's margin at the right.
    @objc var separatorInset: UIEdgeInsets {
        get { table.separatorInsetIsSet ? table.separatorInset : automaticSeparatorInset }
        set {
            table.separatorInset = newValue
            table.separatorInsetIsSet = newValue.left >= 0 && newValue.right >= 0
        }
    }

    /// What the separator inset is measured from.
    @objc var separatorInsetReference: UITableView.SeparatorInsetReference {
        get { table.separatorInsetReference }
        set { table.separatorInsetReference = newValue }
    }

    /// Whether a visible cell whose content configuration changes has its row measured again.
    @objc var selfSizingInvalidation: UITableView.SelfSizingInvalidation {
        get { table.selfSizingInvalidation }
        set { table.selfSizingInvalidation = newValue }
    }

    /// A view behind the rows, the size of the table.
    @objc var backgroundView: UIView? {
        get { table.backgroundView }
        set {
            table.backgroundView?.removeFromSuperview()
            table.backgroundView = newValue
            setNeedsLayout()
        }
    }

    // MARK: Geometry

    /// The number of sections, asked of the data source the first time.
    /// QUIRK: a table without a data source has one section; observed on Mac Catalyst 27.0, pinned by
    /// runControlDefaultTests.
    @objc var numberOfSections: Int { dataSource == nil ? 1 : tableLayout.numberOfSections }

    /// The number of rows in a section; 0 for one that is not there.
    @objc(numberOfRowsInSection:) func numberOfRows(inSection section: Int) -> Int {
        tableLayout.numberOfRows(in: section)
    }

    /// A section's rectangle, padding, header and footer included.
    @objc(rectForSection:) func rect(forSection section: Int) -> CGRect { tableLayout.rect(forSection: section) }

    /// A section header's rectangle.
    @objc(rectForHeaderInSection:) func rectForHeader(inSection section: Int) -> CGRect {
        tableLayout.rect(forHeaderIn: section)
    }

    /// A section footer's rectangle.
    @objc(rectForFooterInSection:) func rectForFooter(inSection section: Int) -> CGRect {
        tableLayout.rect(forFooterIn: section)
    }

    /// A row's rectangle; empty for one that is not there. A row not shown yet is measured first, those above it
    /// counting for their estimates.
    @objc(rectForRowAtIndexPath:) func rectForRow(at indexPath: IndexPath) -> CGRect {
        _ = tableLayout
        measureRow(at: RowPath(indexPath))
        return tableLayout.rect(forRow: RowPath(indexPath))
    }

    /// The row under a point, or nil over a header, footer, padding or nothing.
    @objc(indexPathForRowAtPoint:) func indexPathForRow(at point: CGPoint) -> IndexPath? {
        tableLayout.row(at: point).map(IndexPath.init)
    }

    /// The row a visible cell shows.
    @objc(indexPathForCell:) func indexPath(for cell: UITableViewCell) -> IndexPath? {
        table.visibleCells.first { $0.value === cell }.map { IndexPath($0.key) }
    }

    /// The rows that meet a rectangle.
    @objc(indexPathsForRowsInRect:) func indexPathsForRows(in rect: CGRect) -> [IndexPath]? {
        tableLayout.rows(in: rect).map(IndexPath.init)
    }

    /// The cell of a visible row, or nil.
    @objc(cellForRowAtIndexPath:) func cellForRow(at indexPath: IndexPath) -> UITableViewCell? {
        table.visibleCells[RowPath(indexPath)]
    }

    /// The cells on show, in row order.
    @objc var visibleCells: [UITableViewCell] {
        table.visibleCells.sorted { $0.key < $1.key }.map(\.value)
    }

    /// The rows on show, in order.
    @objc var indexPathsForVisibleRows: [IndexPath]? {
        table.visibleCells.keys.sorted().map(IndexPath.init)
    }

    /// The header of a visible section, when it is a header and footer view.
    @objc(headerViewForSection:) func headerView(forSection section: Int) -> UITableViewHeaderFooterView? {
        table.visibleHeaders[section] as? UITableViewHeaderFooterView
    }

    /// The footer of a visible section, when it is a header and footer view.
    @objc(footerViewForSection:) func footerView(forSection section: Int) -> UITableViewHeaderFooterView? {
        table.visibleFooters[section] as? UITableViewHeaderFooterView
    }

    // MARK: Scrolling

    /// Scrolls a row to a position; `none` scrolls as little as shows it.
    @objc(scrollToRowAtIndexPath:atScrollPosition:animated:)
    func scrollToRow(at indexPath: IndexPath, at scrollPosition: UITableView.ScrollPosition, animated: Bool) {
        let layout = tableLayout
        let path = RowPath(indexPath)
        guard layout.sections.indices.contains(path.section), path.row < layout.numberOfRows(in: path.section) else {
            NSException(name: .invalidArgumentException,
                        reason: "UITableView cannot scroll to row \(path.row) of section \(path.section), which does not exist",
                        userInfo: nil).raise()
            return
        }
        let inset = adjustedContentInset
        let position = TableScrollPosition(rawValue: scrollPosition.rawValue) ?? .none
        // Rows that come into view are measured, which can move the row; a few more tries settle it.
        for _ in 0..<4 {
            measureRow(at: path)
            let y = tableLayout.offset(toShow: path, position: position, current: contentOffset.y, viewHeight: bounds.height,
                                       insetTop: inset.top, insetBottom: inset.bottom, style: TableStyle(rawValue: table.style.rawValue) ?? .plain)
            if animated || table.heightsAreFixed {
                setContentOffset(CGPoint(x: contentOffset.x, y: y), animated: animated)
                return
            }
            guard y != contentOffset.y else { return }
            setContentOffset(CGPoint(x: contentOffset.x, y: y), animated: false)
            layoutIfNeeded()
        }
    }

    /// Scrolls the first selected row to a position.
    @objc(scrollToNearestSelectedRowAtScrollPosition:animated:)
    func scrollToNearestSelectedRow(at scrollPosition: UITableView.ScrollPosition, animated: Bool) {
        guard let first = table.selection.min() else { return }
        scrollToRow(at: IndexPath(first), at: scrollPosition, animated: animated)
    }

    // MARK: Updates

    /// Applies the changes the block makes as one batch, then calls the completion with YES.
    @objc(performBatchUpdates:completion:)
    func performBatchUpdates(_ updates: (() -> Void)?, completion: ((Bool) -> Void)?) {
        beginUpdates()
        updates?()
        endUpdates()
        completion?(true)
    }

    /// Starts gathering changes into one batch.
    @objc func beginUpdates() {
        if table.updateDepth == 0 {
            table.countsBeforeUpdate = tableLayout.sections.map(\.rowHeights.count)
            table.pendingUpdate = ListUpdate()
        }
        table.updateDepth += 1
    }

    /// Applies the batch once every `beginUpdates` is matched; raises when the counts do not fit it.
    @objc func endUpdates() {
        guard table.updateDepth > 0 else { return }
        table.updateDepth -= 1
        guard table.updateDepth == 0, let update = table.pendingUpdate else { return }
        table.pendingUpdate = nil
        applyUpdate(update, before: table.countsBeforeUpdate)
    }

    /// Adds sections.
    @objc(insertSections:withRowAnimation:) func insertSections(_ sections: IndexSet, with animation: UITableView.RowAnimation) {
        update { $0.insertedSections.formUnion(sections) }
    }

    /// Removes sections.
    @objc(deleteSections:withRowAnimation:) func deleteSections(_ sections: IndexSet, with animation: UITableView.RowAnimation) {
        update { $0.deletedSections.formUnion(sections) }
    }

    /// Moves a section.
    @objc(moveSection:toSection:) func moveSection(_ section: Int, toSection newSection: Int) {
        update { $0.movedSections.append((section, newSection)) }
    }

    /// Asks for the rows of sections again.
    @objc(reloadSections:withRowAnimation:) func reloadSections(_ sections: IndexSet, with animation: UITableView.RowAnimation) {
        update {
            $0.deletedSections.formUnion(sections)
            $0.insertedSections.formUnion(sections)
        }
    }

    /// Adds rows.
    @objc(insertRowsAtIndexPaths:withRowAnimation:) func insertRows(at indexPaths: [IndexPath], with animation: UITableView.RowAnimation) {
        update { $0.insertedRows.formUnion(indexPaths.map(RowPath.init)) }
    }

    /// Removes rows.
    @objc(deleteRowsAtIndexPaths:withRowAnimation:) func deleteRows(at indexPaths: [IndexPath], with animation: UITableView.RowAnimation) {
        update { $0.deletedRows.formUnion(indexPaths.map(RowPath.init)) }
    }

    /// Moves a row.
    @objc(moveRowAtIndexPath:toIndexPath:) func moveRow(at indexPath: IndexPath, to newIndexPath: IndexPath) {
        update { $0.movedRows.append((RowPath(indexPath), RowPath(newIndexPath))) }
    }

    /// Asks for the cells of rows again.
    @objc(reloadRowsAtIndexPaths:withRowAnimation:) func reloadRows(at indexPaths: [IndexPath], with animation: UITableView.RowAnimation) {
        update { $0.reloadedRows.formUnion(indexPaths.map(RowPath.init)) }
    }

    /// Asks the data source for the visible cells of rows again, handing back the same cells when it dequeues.
    @objc(reconfigureRowsAtIndexPaths:) func reconfigureRows(at indexPaths: [IndexPath]) {
        guard let dataSource else { return }
        for path in indexPaths.map(RowPath.init) {
            guard let existing = table.visibleCells[path] else { continue }
            table.reconfiguring = existing
            let given = dataSource.tableView(self, cellForRowAt: IndexPath(path))
            table.reconfiguring = nil
            if given !== existing { replaceCell(at: path, with: given) }
            table.measuredRows.remove(path)
            setNeedsLayout()
        }
    }

    /// Whether changes are waiting for a drop; never here.
    @objc var hasUncommittedUpdates: Bool { !table.placeholders.isEmpty }

    /// Asks the data source for everything again; the selection is cleared.
    @objc func reloadData() {
        table.movement = nil
        forgetPlaceholders()
        // Observed on Mac Catalyst 27.0: reloading clears the selection (runTableViewTests checks it).
        table.selection.removeAll()
        for (path, cell) in table.visibleCells {
            retire(cell, at: path)
        }
        letGoOfHeldCell()
        table.visibleCells.removeAll()
        retireSupplementaryViews()
        table.layout = nil
        table.measuredRows.removeAll()
        table.prefetch.reset()
        table.indexIsCurrent = false
        _ = tableLayout
        setNeedsLayout()
    }

    /// Asks for the section index titles again at the next layout.
    @objc func reloadSectionIndexTitles() {
        table.indexIsCurrent = false
        setNeedsLayout()
    }

    // MARK: Editing

    /// Whether the rows show their editing controls.

    @objc(editing) var isEditing: Bool {
        @objc(isEditing) get { table.editing }
        set { setEditing(newValue, animated: false) }
    }

    /// Enters or leaves editing, telling each visible cell.
    @objc(setEditing:animated:) func setEditing(_ editing: Bool, animated: Bool) {
        table.swipes?.close(animated: animated)
        if table.movement != nil {
            table.movement = nil
            setNeedsLayout()
        }
        if table.editing != editing, !SelectionAllowance.keepsSelection(beginning: editing, normally: table.allowance.amount,
                                                                        editing: table.allowanceEditing.amount) {
            keepOnlySelected(nil)
        }
        table.editing = editing
        for (path, cell) in table.visibleCells.sorted(by: { $0.key < $1.key }) {
            prepareEditing(cell, at: path, animated: animated)
        }
    }

    // MARK: Selection

    // QUIRK: allowing several rows allows selecting, allowing none takes that back, and a selection is dropped as several rows
    // are allowed no longer, by setters that tell no delegate; observed on Mac Catalyst 27.0, pinned by runListSelectionTests.

    /// Whether the user can select rows; YES by default.
    @objc var allowsSelection: Bool {
        get { table.allowance.any }
        set { change(\.allowance, editing: false) { $0.allowAny(newValue) } }
    }

    /// Whether the user can select rows while editing; NO by default.
    @objc var allowsSelectionDuringEditing: Bool {
        get { table.allowanceEditing.any }
        set { change(\.allowanceEditing, editing: true) { $0.allowAny(newValue) } }
    }

    /// Whether several rows can be selected, which allows selecting too. Turning it off clears the selection.
    @objc var allowsMultipleSelection: Bool {
        get { table.allowance.several }
        set { change(\.allowance, editing: false) { $0.allowSeveral(newValue) } }
    }

    /// Whether several rows can be selected while editing, which allows selecting then too.
    @objc var allowsMultipleSelectionDuringEditing: Bool {
        get { table.allowanceEditing.several }
        set { change(\.allowanceEditing, editing: true) { $0.allowSeveral(newValue) } }
    }

    /// The first selected row.
    @objc var indexPathForSelectedRow: IndexPath? { table.selection.min().map(IndexPath.init) }

    /// The selected rows in the order they were selected, or nil when none is.
    @objc var indexPathsForSelectedRows: [IndexPath]? {
        table.selection.isEmpty ? nil : table.selection.map(IndexPath.init)
    }

    /// Selects a row, or clears the selection for nil, and scrolls to it; the delegate is not told. Where the table does not
    /// allow selecting now, nothing happens.
    @objc(selectRowAtIndexPath:animated:scrollPosition:)
    func selectRow(at indexPath: IndexPath?, animated: Bool, scrollPosition: UITableView.ScrollPosition) {
        guard currentAllowance.any else { return }
        guard let indexPath else {
            keepOnlySelected(nil)
            return
        }
        let path = RowPath(indexPath)
        if !currentlyAllowsMultipleSelection { keepOnlySelected(path) }
        select(path, animated: animated)
        if scrollPosition != .none {
            scrollToRow(at: indexPath, at: scrollPosition, animated: animated)
        }
    }

    /// Deselects a row; the delegate is not told.
    @objc(deselectRowAtIndexPath:animated:) func deselectRow(at indexPath: IndexPath, animated: Bool) {
        deselect(RowPath(indexPath), animated: animated)
    }

    // MARK: Appearance

    /// The fewest rows that show a section index.
    @objc var sectionIndexMinimumDisplayRowCount: Int {
        get { table.sectionIndexMinimumDisplayRowCount }
        set { table.sectionIndexMinimumDisplayRowCount = newValue; reloadSectionIndexTitles() }
    }

    /// The section index's text color; nil for the tint color.
    @objc var sectionIndexColor: UIColor? {
        get { table.sectionIndexColor }
        set { table.sectionIndexColor = newValue; table.sectionIndex?.setNeedsDisplay() }
    }

    /// The section index's background color.
    @objc var sectionIndexBackgroundColor: UIColor? {
        get { table.sectionIndexBackgroundColor }
        set { table.sectionIndexBackgroundColor = newValue; table.sectionIndex?.updateBackground() }
    }

    /// The section index's background color while touched; nil to keep the other one.
    @objc var sectionIndexTrackingBackgroundColor: UIColor? {
        get { table.sectionIndexTrackingBackgroundColor }
        set { table.sectionIndexTrackingBackgroundColor = newValue }
    }

    /// Whether lines separate the rows; the etched style is drawn as the single line.
    @objc var separatorStyle: UITableViewCell.SeparatorStyle {
        get { table.separatorStyle }
        set {
            let changesRoom = (table.separatorStyle == .none) != (newValue == .none)
            table.separatorStyle = newValue
            updateSeparators()
            if changesRoom, table.layout != nil {
                table.measuredRows.removeAll()
                setNeedsLayout()
            }
        }
    }

    /// The separators' color.
    @objc var separatorColor: UIColor? {
        get { table.separatorColor }
        set {
            table.separatorColor = newValue
            updateSeparators()
        }
    }

    /// The effect the separators are drawn with.
    @objc var separatorEffect: UIVisualEffect? {
        get { table.separatorEffect }
        set {
            table.separatorEffect = newValue?.copy() as? UIVisualEffect
            updateSeparators()
        }
    }

    /// Whether the rows, headers and footers keep their content to the readable width; NO by default.
    @objc var cellLayoutMarginsFollowReadableWidth: Bool {
        get { table.cellLayoutMarginsFollowReadableWidth }
        set {
            guard table.cellLayoutMarginsFollowReadableWidth != newValue else { return }
            table.cellLayoutMarginsFollowReadableWidth = newValue
            marginsChanged()
        }
    }

    /// Whether the content views of rows, headers and footers stay out of the safe area at the sides; YES by default.
    @objc var insetsContentViewsToSafeArea: Bool {
        get { table.insetsContentViewsToSafeArea }
        set {
            guard table.insetsContentViewsToSafeArea != newValue else { return }
            table.insetsContentViewsToSafeArea = newValue
            setNeedsLayout()
        }
    }

    /// A view above the sections, as tall as its frame and as wide as the table.
    @objc var tableHeaderView: UIView? {
        get { table.tableHeaderView }
        set {
            table.tableHeaderView?.removeFromSuperview()
            table.tableHeaderView = newValue
            if let newValue { addSubview(newValue) }
            remeasure()
        }
    }

    /// A view below the sections, as tall as its frame and as wide as the table.
    @objc var tableFooterView: UIView? {
        get { table.tableFooterView }
        set {
            table.tableFooterView?.removeFromSuperview()
            table.tableFooterView = newValue
            if let newValue { addSubview(newValue) }
            remeasure()
        }
    }

    // MARK: Reuse

    /// A cell waiting under an identifier, or a new one of the registered class, or nil.
    @objc(dequeueReusableCellWithIdentifier:) func dequeueReusableCell(withIdentifier identifier: String) -> UITableViewCell? {
        if let reconfiguring = table.reconfiguring, reconfiguring.reuseIdentifier == identifier { return reconfiguring }
        if var waiting = table.reusableCells[identifier], let cell = waiting.popLast() {
            table.reusableCells[identifier] = waiting
            cell.prepareForReuse()
            return cell
        }
        if table.cellClasses[identifier] == nil, let nib = table.cellNibs[identifier] {
            let made = nib.instantiate(withOwner: nil, options: table.cellPrototypes.options(identifier)).first(where: { $0 is UITableViewCell }) as? UITableViewCell
            made?.cell.reuseIdentifier = identifier
            return made
        }
        guard let cellClass = table.cellClasses[identifier] else { return nil }
        let made = unsafeBitCast(cellClass, to: CellMaking.Type.self).init(style: 0, reuseIdentifier: identifier)
        return made as? UITableViewCell
    }

    /// A cell for a row, sized to it; raises when nothing is registered for the identifier.
    @objc(dequeueReusableCellWithIdentifier:forIndexPath:)
    func dequeueReusableCell(withIdentifier identifier: String, for indexPath: IndexPath) -> UITableViewCell {
        guard let cell = dequeueReusableCell(withIdentifier: identifier) else {
            NSException(name: .internalInconsistencyException,
                        reason: "UITableView has no cell class registered for the reuse identifier \(identifier)",
                        userInfo: nil).raise()
            return UITableViewCell(style: .default, reuseIdentifier: identifier)
        }
        if let layout = table.layout {
            let rect = layout.rect(forRow: RowPath(indexPath))
            if rect.width > 0 { cell.bounds = CGRect(origin: .zero, size: rect.size) }
        }
        return cell
    }

    /// A header or footer view waiting under an identifier, or a new one of the registered class, or nil.
    @objc(dequeueReusableHeaderFooterViewWithIdentifier:)
    func dequeueReusableHeaderFooterView(withIdentifier identifier: String) -> UITableViewHeaderFooterView? {
        if var waiting = table.reusableHeaderFooters[identifier], let view = waiting.popLast() {
            table.reusableHeaderFooters[identifier] = waiting
            view.prepareForReuse()
            return view
        }
        if table.headerFooterClasses[identifier] == nil, let nib = table.headerFooterNibs[identifier] {
            let made = nib.instantiate(withOwner: nil, options: table.headerFooterPrototypes.options(identifier))
                .first(where: { $0 is UITableViewHeaderFooterView }) as? UITableViewHeaderFooterView
            made?.headerFooter.reuseIdentifier = identifier
            return made
        }
        guard let viewClass = table.headerFooterClasses[identifier] else { return nil }
        return unsafeBitCast(viewClass, to: HeaderFooterMaking.Type.self).init(reuseIdentifier: identifier) as? UITableViewHeaderFooterView
    }

    /// Registers the class cells are made of for an identifier; nil takes it away.
    @objc(registerClass:forCellReuseIdentifier:) func register(_ cellClass: AnyClass?, forCellReuseIdentifier identifier: String) {
        table.cellClasses[identifier] = cellClass
        table.cellNibs[identifier] = nil
    }

    /// Registers the class header and footer views are made of for an identifier; nil takes it away.
    @objc(registerClass:forHeaderFooterViewReuseIdentifier:)
    func register(_ aClass: AnyClass?, forHeaderFooterViewReuseIdentifier identifier: String) {
        table.headerFooterClasses[identifier] = aClass
        table.headerFooterNibs[identifier] = nil
    }

    // MARK: Focus and drag

    /// Whether focus goes back to the last focused row when it comes back to the table.
    @objc var remembersLastFocusedIndexPath: Bool {
        get { table.remembersLastFocusedIndexPath }
        set { table.remembersLastFocusedIndexPath = newValue }
    }

    /// Whether focusing a row selects it, where the delegate does not say.
    @objc var selectionFollowsFocus: Bool {
        get { table.selectionFollowsFocus }
        set { table.selectionFollowsFocus = newValue }
    }

    /// Whether rows can take focus, where the delegate does not say.
    @objc var allowsFocus: Bool {
        get { table.allowsFocus }
        set { table.allowsFocus = newValue }
    }

    /// Whether rows can take focus while editing, where the delegate does not say.
    @objc var allowsFocusDuringEditing: Bool {
        get { table.allowsFocusDuringEditing }
        set { table.allowsFocusDuringEditing = newValue }
    }

    /// Whether rows can be dragged, when there is a drag delegate; YES by default.
    @objc var dragInteractionEnabled: Bool {
        get { table.dragInteractionEnabled }
        set {
            table.dragInteractionEnabled = newValue
            table.dragging?.drag?.isEnabled = newValue
        }
    }

    /// What shows the menus the delegate gives; nil until the delegate is one that does.
    @objc var contextMenuInteraction: UIContextMenuInteraction? { ListContextMenus.of(self)?.interaction }

    /// Whether a drag held over a row selects it.
    @objc(springLoaded) var isSpringLoaded: Bool {
        @objc(isSpringLoaded) get { table.springLoading != nil }
        set {
            guard newValue != (table.springLoading != nil) else { return }
            table.springLoading?.remove()
            table.springLoading = newValue ? ListSpringLoading(self) : nil
        }
    }

    /// Whether rows of the table are being dragged.
    @objc var hasActiveDrag: Bool { table.dragging?.isDragging ?? false }

    /// Whether a drag the table takes is over it, or being dropped on it.
    @objc var hasActiveDrop: Bool { table.dragging?.isDropping ?? false }

    /// Which elements hug their content; kept.
    @objc var contentHuggingElements: UITableView.ContentHuggingElements {
        get { table.contentHuggingElements }
        set { table.contentHuggingElements = newValue }
    }

    // MARK: Layout

    /// Shows the cells, headers and footers of the visible part, asking for new ones and reusing those that left.
    @objc open override func layoutSubviews() {
        super.layoutSubviews()
        if let layout = table.layout, layout.width != bounds.width || layout.rowMargins != rowMargins { remeasure() }
        if scroll.phase == .dragging { table.swipes?.close(animated: true) }
        layOutRows()
    }
}

// MARK: - Internals

extension UITableView {
    @nonobjc fileprivate func setUpTable(style: UITableView.Style) {
        table.style = style
        if backgroundColor == nil { backgroundColor = style == .plain ? .systemBackground : .systemGroupedBackground }
        // QUIRK: a table bounces vertically however short its content; observed by archiving a new table on
        // Mac Catalyst 27.0, pinned by runCollectionArchivingTests.
        alwaysBounceVertical = true
        let handler = TableSelectionHandler(table: self)
        table.selectionHandler = handler
        let tap = TableSelectionGestureRecognizer(handler: handler)
        tap.delegate = handler
        table.selectionRecognizer = tap
        addGestureRecognizer(tap)
        table.swipes = SwipeActionsController(host: self)
    }

    @nonobjc var tableDelegate: (any UITableViewDelegate)? { delegate as? any UITableViewDelegate }

    /// The arrangement of the sections, asked of the data source and delegate when there is none.
    @nonobjc var tableLayout: TableLayout {
        if let layout = table.layout { return layout }
        let layout = measure(counts: nil)
        table.layout = layout
        contentSize = CGSize(width: bounds.width, height: layout.contentHeight)
        return layout
    }

    /// Forgets the arrangement, for the next use to ask again.
    @nonobjc func invalidateData() {
        guard table.layout != nil else { return }
        reloadData()
    }

    /// Measures again with the same row counts, keeping the cells.
    @nonobjc func remeasure() {
        guard let layout = table.layout else { return }
        table.measuredRows.removeAll()
        table.lastHeights.removeAll()
        let measured = measure(counts: layout.sections.map(\.rowHeights.count))
        table.layout = measured
        contentSize = CGSize(width: bounds.width, height: measured.contentHeight)
        setNeedsLayout()
    }

    /// The row counts the data source gives now.
    @nonobjc func currentCounts() -> [Int] {
        guard let dataSource else { return [] }
        let sections = dataSource.numberOfSections?(in: self) ?? 1
        return (0..<max(sections, 0)).map { max(dataSource.tableView(self, numberOfRowsInSection: $0), 0) }
    }

    /// Lays out sections of the given row counts, or the data source's. Headers and footers are measured now; rows
    /// count for their estimates until they are shown, unless every row has the same given height.
    @nonobjc func measure(counts given: [Int]?) -> TableLayout {
        let counts = given ?? currentCounts()
        settleRowSizing()
        let style = TableStyle(rawValue: table.style.rawValue) ?? .plain
        var sections: [TableLayout.Section] = []
        for (section, rows) in counts.enumerated() {
            let header = supplementaryHeight(section: section, header: true, style: style)
            let footer = supplementaryHeight(section: section, header: false, style: style)
            let heights = placeholderHeights(section: section, rows: rows)
            sections.append(TableLayout.Section(headerHeight: header, hasHeader: table.sectionsWithHeader.contains(section), rowHeights: heights, footerHeight: footer))
        }
        let padding = table.sectionHeaderTopPadding >= 0 ? table.sectionHeaderTopPadding : nil
        var layout = TableLayout.styled(style, width: bounds.width, sections: sections,
                                        tableHeaderHeight: table.tableHeaderView?.frame.height ?? 0,
                                        tableFooterHeight: table.tableFooterView?.frame.height ?? 0,
                                        headerTopPadding: padding, rowMargins: rowMargins)
        makeRoom(in: &layout)
        return layout
    }

    /// Records a change, applying it at once when no batch is open.
    @nonobjc func update(_ change: (inout ListUpdate) -> Void) {
        beginUpdates()
        if var pending = table.pendingUpdate {
            change(&pending)
            table.pendingUpdate = pending
        }
        endUpdates()
    }

    /// Checks a batch against the data source's new counts, moves the cells and selection to their new rows and
    /// lays out again.
    @nonobjc func applyUpdate(_ update: ListUpdate, before: [Int]) {
        guard table.layout != nil else {
            _ = tableLayout
            return
        }
        interruptMovement()
        let after = currentCounts()
        do {
            try update.validate(before: before, after: after)
        } catch {
            NSException(name: .internalInconsistencyException,
                        reason: "UITableView was given an update that does not fit its data source: \(before) rows before, "
                            + "\(after) after (\(error))",
                        userInfo: nil).raise()
            return
        }
        let map = update.rowMap(before: before, after: after)
        let anchor = anchorRow(through: update, before: before, after: after)
        var moved: [RowPath: UITableViewCell] = [:]
        for (path, cell) in table.visibleCells {
            if let destination = map[path] {
                moved[destination] = cell
            } else {
                retire(cell, at: path)
            }
        }
        table.visibleCells = moved
        table.selection = table.selection.compactMap { map[$0] }
        table.placeholders.apply(update, before: before, after: after)
        for (key, cell) in table.placeholderCells where table.placeholders.path(before: key) == nil {
            cell.removeFromSuperview()
            table.placeholderCells[key] = nil
        }
        table.dragging?.follow(map)
        moveFocusPaths { map[$0] }
        table.prefetch.reset()
        table.indexIsCurrent = false
        // Heights are asked for again, the last ones standing in for rows that are not shown.
        table.measuredRows.removeAll()
        table.lastHeights = Dictionary(uniqueKeysWithValues: table.lastHeights.compactMap { path, height in map[path].map { ($0, height) } })
        retireSupplementaryViews()
        let measured = measure(counts: after)
        table.layout = measured
        contentSize = CGSize(width: bounds.width, height: measured.contentHeight)
        setNeedsLayout()
        if let anchor {
            let range = adjustedContentInset, lowest = measured.contentHeight + range.bottom - bounds.height
            let offset = min(measured.rect(forRow: anchor.row).minY - anchor.top, max(lowest, -range.top))
            scroll.motion.shift(by: CGPoint(x: 0, y: offset - contentOffset.y))
            moveContent(to: CGPoint(x: contentOffset.x, y: offset))
        } else {
            // The content does not move, so new rows above count with their own heights.
            var next = measured.row(after: nil)
            while let row = next, let layout = table.layout, layout.rect(forRow: row).minY < contentOffset.y {
                if table.lastHeights[row] == nil { measureRow(at: row) }
                next = layout.row(after: row)
            }
        }
        table.held = anchor.map { .row($0.row) } ?? .offset
        layoutIfNeeded()
        table.held = .visibleRows
    }

    /// The row an update leaves where it is on the screen, by its new place, and how far its top is below the table's.
    ///
    /// QUIRK: it is the first one on show, or the next that stays when that one goes, and the offset changes by what comes
    /// before it. At the top of the content the offset stays instead, and so it does where the first row is still on show, unless
    /// the program gives an estimate for the rows, and where the program turns animations off. Observed by adding, removing and
    /// reloading rows at five offsets in tables of six ways of sizing on Mac Catalyst 27.0, pinned by runTableUpdatePlaceTests.
    @nonobjc private func anchorRow(through update: ListUpdate, before: [Int], after: [Int]) -> (row: RowPath, top: CGFloat)? {
        guard UIView.areAnimationsEnabled, let layout = table.layout, contentOffset.y > 0, let first = layout.rows(in: bounds).first else { return nil }
        if !givesRowEstimates, layout.row(after: nil) == first { return nil }
        // A row that is loaded again keeps its place.
        var places = update
        places.reloadedRows = []
        let map = places.rowMap(before: before, after: after)
        var next: RowPath? = first
        while let row = next {
            if let place = map[row] { return (place, layout.rect(forRow: first).minY - contentOffset.y) }
            next = layout.row(after: row)
        }
        return nil
    }

    /// Whether the program estimates the heights of the rows.
    @nonobjc private var givesRowEstimates: Bool {
        table.estimatedRowHeight > 0 || tableDelegate?.responds(to: #selector(UITableViewDelegate.tableView(_:estimatedHeightForRowAt:))) == true
    }

    /// Takes a cell off the table into its reuse queue and tells the delegate.
    @nonobjc func retire(_ cell: UITableViewCell, at path: RowPath) {
        table.swipes?.retire(cell)
        cell.setDragState(0)
        cell.removeFromSuperview()
        if let identifier = cell.reuseIdentifier {
            table.reusableCells[identifier, default: []].append(cell)
        }
        tableDelegate?.tableView?(self, didEndDisplaying: cell, forRowAt: IndexPath(path))
    }

    @nonobjc func retireSupplementaryViews() {
        for (section, view) in table.visibleHeaders {
            retireHeaderFooter(view)
            tableDelegate?.tableView?(self, didEndDisplayingHeaderView: view, forSection: section)
        }
        for (section, view) in table.visibleFooters {
            retireHeaderFooter(view)
            tableDelegate?.tableView?(self, didEndDisplayingFooterView: view, forSection: section)
        }
        table.visibleHeaders.removeAll()
        table.visibleFooters.removeAll()
    }

    @nonobjc func retireHeaderFooter(_ view: UIView) {
        view.removeFromSuperview()
        if let reusable = view as? UITableViewHeaderFooterView, let identifier = reusable.reuseIdentifier {
            table.reusableHeaderFooters[identifier, default: []].append(reusable)
        }
    }

    @nonobjc func replaceCell(at path: RowPath, with cell: UITableViewCell) {
        if let old = table.visibleCells[path] { retire(old, at: path) }
        table.visibleCells[path] = cell
        setNeedsLayout()
    }

    @nonobjc func prepareEditing(_ cell: UITableViewCell, at path: RowPath, animated: Bool) {
        let indexPath = IndexPath(path)
        var style = UITableViewCell.EditingStyle.none
        if table.editing, dataSource?.tableView?(self, canEditRowAt: indexPath) ?? true {
            style = tableDelegate?.tableView?(self, editingStyleForRowAt: indexPath) ?? .delete
        }
        cell.cell.editingStyle = style
        cell.shouldIndentWhileEditing = tableDelegate?.tableView?(self, shouldIndentWhileEditingRowAt: indexPath) ?? true
        cell.cell.movable = (dataSource?.responds(to: #selector(UITableViewDataSource.tableView(_:moveRowAt:to:))) ?? false)
            && dataSource?.tableView?(self, canMoveRowAt: indexPath) ?? true
        cell.setNeedsLayout()
        if cell.isEditing != table.editing { cell.setEditing(table.editing, animated: animated) }
    }

    @nonobjc var currentAllowance: SelectionAllowance { table.editing ? table.allowanceEditing : table.allowance }

    @nonobjc var currentlyAllowsMultipleSelection: Bool { currentAllowance.several }

    /// Changes what can be selected in editing or out of it, and drops the selection where that is what counts now.
    @nonobjc func change(_ part: ReferenceWritableKeyPath<TableRecord, SelectionAllowance>, editing: Bool, _ body: (inout SelectionAllowance) -> Void) {
        let old = table[keyPath: part].amount
        body(&table[keyPath: part])
        if table.editing == editing, SelectionAllowance.tableForgets(from: old, to: table[keyPath: part].amount, editing: editing) {
            keepOnlySelected(nil)
        }
    }

    @nonobjc func select(_ path: RowPath, animated: Bool) {
        if !table.selection.contains(path) { table.selection.append(path) }
        if let cell = table.visibleCells[path], !cell.isSelected { cell.setSelected(true, animated: animated) }
    }

    @nonobjc func deselect(_ path: RowPath, animated: Bool) {
        table.selection.removeAll { $0 == path }
        if let cell = table.visibleCells[path], cell.isSelected { cell.setSelected(false, animated: animated) }
    }

    /// Deselects every row but one (or all, for nil).
    @nonobjc func keepOnlySelected(_ kept: RowPath?) {
        for path in table.selection where path != kept { deselect(path, animated: false) }
    }

    /// Handles a tap on a row: highlight, then select (or deselect a selected row when several can be selected),
    /// asking and telling the delegate.
    @nonobjc func tapped(at point: CGPoint) {
        // A tap beside an open row's actions only closes it.
        if table.swipes?.row != nil {
            table.swipes?.close(animated: true)
            return
        }
        guard let row = tableLayout.row(at: point) else { return }
        choose(row, by: .action)
    }

    /// Selects a row the user chose, or deselects a selected one when several can be selected, asking and telling the
    /// delegate, and then performs its primary action if the user asked for that. A row that focus moved to is
    /// selected alone.
    @nonobjc func choose(_ row: RowPath, by choice: ListChoice) {
        guard currentAllowance.any else { return }
        let delegate = tableDelegate
        var indexPath = IndexPath(row)
        if choice == .focus {
            // Nothing is pressed when focus moves.
        } else if delegate?.tableView?(self, shouldHighlightRowAt: indexPath) ?? true {
            table.visibleCells[row]?.setHighlighted(true, animated: false)
            delegate?.tableView?(self, didHighlightRowAt: indexPath)
            table.visibleCells[row]?.setHighlighted(false, animated: false)
            delegate?.tableView?(self, didUnhighlightRowAt: indexPath)
        } else {
            return
        }
        var changed = false
        if choice != .focus && currentlyAllowsMultipleSelection && table.selection.contains(row) {
            if let target = willDeselect(indexPath) {
                deselect(RowPath(target), animated: false)
                delegate?.tableView?(self, didDeselectRowAt: target)
                changed = true
            }
        } else {
            guard let chosen = willSelect(indexPath) else { return }
            indexPath = chosen
            let target = RowPath(chosen)
            if !currentlyAllowsMultipleSelection || choice == .focus {
                for old in table.selection where old != target {
                    guard let deselecting = willDeselect(IndexPath(old)) else { continue }
                    deselect(RowPath(deselecting), animated: false)
                    delegate?.tableView?(self, didDeselectRowAt: deselecting)
                }
            }
            select(target, animated: false)
            delegate?.tableView?(self, didSelectRowAt: indexPath)
            changed = true
            if choice == .action, delegate?.tableView?(self, canPerformPrimaryActionForRowAt: indexPath) ?? !table.editing {
                delegate?.tableView?(self, performPrimaryActionForRowAt: indexPath)
            }
        }
        if changed {
            NotificationCenter.default.post(name: UITableView.selectionDidChangeNotification, object: self)
        }
    }
}

extension UITableView {
    /// The row the delegate lets the user select instead of one, or nil for none; the same row when it does not say.
    @nonobjc func willSelect(_ indexPath: IndexPath) -> IndexPath? {
        guard let delegate = tableDelegate,
              delegate.responds(to: #selector(UITableViewDelegate.tableView(_:willSelectRowAt:))) else { return indexPath }
        return delegate.tableView?(self, willSelectRowAt: indexPath)
    }

    /// The row the delegate lets the user deselect instead of one, or nil for none.
    @nonobjc func willDeselect(_ indexPath: IndexPath) -> IndexPath? {
        guard let delegate = tableDelegate,
              delegate.responds(to: #selector(UITableViewDelegate.tableView(_:willDeselectRowAt:))) else { return indexPath }
        return delegate.tableView?(self, willDeselectRowAt: indexPath)
    }
}

extension RowPath {
    init(_ indexPath: IndexPath) {
        self.init(section: indexPath.count > 0 ? indexPath[0] : 0, row: indexPath.count > 1 ? indexPath[1] : 0)
    }
}

extension IndexPath {
    init(_ path: RowPath) {
        self.init(indexes: [path.section, path.row])
    }
}

/// How a registered cell class is made: the class answers `initWithStyle:reuseIdentifier:`.
@objc private protocol CellMaking {
    init(style: Int, reuseIdentifier: String?)
}

/// How a registered header and footer view class is made.
@objc private protocol HeaderFooterMaking {
    init(reuseIdentifier: String?)
}

/// The state of a table view.
final class TableRecord {
    /// The identifier of the views that show titles, and of the empty ones between a grouped table's sections.
    static let titleHeaderFooter = "UITableViewStandardHeaderFooter"
    static let spacerHeaderFooter = "UITableViewSpacerHeaderFooter"

    var style = UITableView.Style.plain
    var prefetchingEnabled = true
    var prefetch = PrefetchWindow()
    var sectionIndex: TableIndexView?
    /// Whether the index titles were asked for since the last reload.
    var indexIsCurrent = false
    var cellNibs: [String: UINib] = [:]
    var headerFooterNibs: [String: UINib] = [:]
    /// The nibs the table was archived with.
    var cellPrototypes = PrototypeNibs()
    var headerFooterPrototypes = PrototypeNibs()
    var rowHeight = TableMetrics.automatic
    var sectionHeaderHeight = TableMetrics.automatic
    var sectionFooterHeight = TableMetrics.automatic
    var estimatedRowHeight = TableMetrics.automatic
    var estimatedSectionHeaderHeight = TableMetrics.automatic
    var estimatedSectionFooterHeight = TableMetrics.automatic
    var fillerRowHeight: CGFloat = 0
    /// The lines of the empty rows below the content.
    var fillerLines: [UIView] = []
    var sectionHeaderTopPadding = TableMetrics.automatic
    var separatorInset = UIEdgeInsets.zero
    var separatorInsetIsSet = false
    var separatorInsetReference = UITableView.SeparatorInsetReference.fromCellEdges
    var selfSizingInvalidation = UITableView.SelfSizingInvalidation.enabled
    var backgroundView: UIView?
    var separatorStyle = UITableViewCell.SeparatorStyle.singleLine
    var separatorColor: UIColor? = .separator
    var separatorEffect: UIVisualEffect?
    var cellLayoutMarginsFollowReadableWidth = false
    var insetsContentViewsToSafeArea = true
    var tableHeaderView: UIView?
    var tableFooterView: UIView?
    var sectionIndexMinimumDisplayRowCount = 0
    var sectionIndexColor: UIColor?
    var sectionIndexBackgroundColor: UIColor?
    var sectionIndexTrackingBackgroundColor: UIColor?
    var remembersLastFocusedIndexPath = false
    let listFocus = ListFocusRecord()
    var selectionFollowsFocus = false
    var allowsFocus = true
    var allowsFocusDuringEditing = false
    var springLoading: ListSpringLoading?
    var dragInteractionEnabled = true
    weak var dragDelegate: (any UITableViewDragDelegate)?
    weak var dropDelegate: (any UITableViewDropDelegate)?
    var dragging: ListDragController?
    /// The placeholders of dropped items, by the context that stands for each, and their cells.
    var placeholders = ListPlaceholders<ObjectIdentifier>()
    var placeholderCells: [ObjectIdentifier: UITableViewCell] = [:]
    var contentHuggingElements = UITableView.ContentHuggingElements(rawValue: 0)

    var layout: TableLayout?
    var cellClasses: [String: AnyClass] = [:]
    var headerFooterClasses: [String: AnyClass] = [:]
    var reusableCells: [String: [UITableViewCell]] = [:]
    var reusableHeaderFooters: [String: [UITableViewHeaderFooterView]] = [:]
    var visibleCells: [RowPath: UITableViewCell] = [:]
    var visibleHeaders: [Int: UIView] = [:]
    var visibleFooters: [Int: UIView] = [:]
    var pendingHeaderViews: [Int: UIView?] = [:]
    var pendingFooterViews: [Int: UIView?] = [:]
    var headerTitles: [Int: String] = [:]
    /// The sections that have a header to show, whatever its height.
    var sectionsWithHeader: Set<Int> = []
    var footerTitles: [Int: String] = [:]
    /// The rows whose heights are known; the others count for estimates.
    var measuredRows: Set<RowPath> = []
    /// The heights rows had when last measured, which stand in for them after a reload.
    var lastHeights: [RowPath: CGFloat] = [:]
    /// Whether no row is measured: all have the table's height, or estimates are off.
    var heightsAreFixed = false
    var layingOut = false
    /// What stays in place on the screen as the rows are measured after an update.
    var held = TableHeldPlace.visibleRows
    var swipes: SwipeActionsController?
    /// The row being dragged by its reorder control.
    var movement: TableMovement?
    var reconfiguring: UITableViewCell?

    var editing = false
    var allowance = SelectionAllowance(allowsOne: true)
    var allowanceEditing = SelectionAllowance(allowsOne: false)
    /// The selected rows, the latest last.
    var selection: [RowPath] = []

    var updateDepth = 0
    var pendingUpdate: ListUpdate?
    var countsBeforeUpdate: [Int] = []

    var selectionHandler: TableSelectionHandler?
    var selectionRecognizer: UITapGestureRecognizer?
}

/// The target and delegate of a table's selection recognizer; it holds the table weakly.
final class TableSelectionHandler: NSObject, UIGestureRecognizerDelegate {
    weak var table: UITableView?

    init(table: UITableView) {
        self.table = table
        super.init()
    }

    @objc func tap(_ recognizer: UITapGestureRecognizer) {
        guard let table, recognizer.state == .ended else { return }
        table.tapped(at: recognizer.location(in: table))
    }

    /// Touches on controls inside a cell are left to the control.
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        var view = touch.view
        while let current = view, current !== table {
            if current.isKind(of: UIControl.self) { return false }
            view = current.superview
        }
        return true
    }
}

/// The recognizer that selects a table's rows when tapped.
@objc(UITableViewSelectionGestureRecognizer)
final class TableSelectionGestureRecognizer: UITapGestureRecognizer {
    init(handler: TableSelectionHandler) {
        super.init(target: handler, action: #selector(TableSelectionHandler.tap(_:)))
        cancelsTouchesInView = false
    }
}
