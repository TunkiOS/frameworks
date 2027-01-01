import UIKitPrivate
import Foundation
import CoreGraphics

// How a table sizes and shows its rows, headers and footers. The rules marked as observed were recorded
// from the system's UIKit on Mac Catalyst 27.0 and are pinned by runTableSelfSizingTests.

// MARK: Margins

extension UITableView {
    /// Loads the rows again when their text may have another size; the selection, the offset and editing stay.
    /// QUIRK: through the table's `reloadData`, for a new text size, bold text or scale, in a window or not, and a collection
    /// view does nothing of the kind; observed on Mac Catalyst 27.0, pinned by runTextSizeReloadTests.
    @nonobjc func textMayHaveChanged(from previous: UITraitCollection) {
        let traits = traitCollection
        guard table.layout != nil, traits.preferredContentSizeCategory != previous.preferredContentSizeCategory
                || traits.legibilityWeight != previous.legibilityWeight || traits.displayScale != previous.displayScale else { return }
        let selected = table.selection
        reloadData()
        table.selection = selected.filter { $0.section < numberOfSections && $0.row < numberOfRows(inSection: $0.section) }
    }

    /// Gives a table that comes into a window without margins of its own those the system gives one there.
    ///
    /// QUIRK: 16 points at the sides, and 20 for a table wider than 402 then; they stay when its width changes or it
    /// leaves the window, and margins that were set, even to what they were, stay as they are. Observed on Mac Catalyst 27.0
    /// with tables of 300 to 460 points and with one that came in with no size, pinned by runInsetGroupedMarginTests.
    @nonobjc func takeWindowMargins() {
        // A controller's table has those of any controller's view.
        guard window != nil, !layoutRecord.marginsAreSet, !(record.owner is UIViewController) else { return }
        let side = TableMetrics.sideMargin(width: bounds.width), own = ownMargins
        layoutMargins = UIEdgeInsets(top: own.top, left: side, bottom: own.bottom, right: side)
    }
}

// MARK: Heights

extension UITableView {
    /// Works out whether rows are measured as they are shown. They are not when the table gives every row the
    /// same height and the delegate gives none, or when estimates are turned off with a zero estimate.
    @nonobjc func settleRowSizing() {
        let delegateSizes = tableDelegate?.responds(to: #selector(UITableViewDelegate.tableView(_:heightForRowAt:))) ?? false
        let delegateEstimates = tableDelegate?.responds(to: #selector(UITableViewDelegate.tableView(_:estimatedHeightForRowAt:))) ?? false
        let estimatesAreOff = table.estimatedRowHeight == 0 && !delegateEstimates
        table.heightsAreFixed = estimatesAreOff || (table.rowHeight >= 0 && !delegateSizes)
    }

    /// What the rows of a section count for before they are shown: their given heights when no row is
    /// measured, else the heights they last had, else the estimates.
    @nonobjc func placeholderHeights(section: Int, rows: Int) -> [CGFloat] {
        let delegate = tableDelegate
        return (0..<rows).map { row in
            let path = RowPath(section: section, row: row)
            if table.heightsAreFixed {
                // QUIRK: with estimates off, a row left automatic is not fitted to its cell: it keeps the least
                // height of a list cell. Observed on Mac Catalyst 27.0 with estimatedRowHeight 0, pinned by
                // runTableSelfSizingTests.
                return givenRowHeight(at: path) ?? TableMetrics.unmeasuredRowHeight
            }
            let estimate = delegate?.tableView?(self, estimatedHeightForRowAt: IndexPath(path)) ?? table.estimatedRowHeight
            return TableMetrics.placeholderHeight(measured: table.lastHeights[path], estimate: estimate)
        }
    }

    /// The exact height the delegate or the table gives a row, or nil when it is left to the cell.
    @nonobjc func givenRowHeight(at path: RowPath) -> CGFloat? {
        let given = tableDelegate?.tableView?(self, heightForRowAt: IndexPath(path)) ?? table.rowHeight
        return given >= 0 ? given : nil
    }

    /// The height of a section's header or footer: the given one, else what its view or title needs, else the
    /// style's space between sections. Keeps the view and title for showing the section.
    @nonobjc func supplementaryHeight(section: Int, header: Bool, style: TableStyle) -> CGFloat {
        let delegate = tableDelegate
        let view: UIView?, title: String?, given: CGFloat
        if header {
            view = delegate?.tableView?(self, viewForHeaderInSection: section)
            title = dataSource?.tableView?(self, titleForHeaderInSection: section)
            given = delegate?.tableView?(self, heightForHeaderInSection: section) ?? table.sectionHeaderHeight
            table.pendingHeaderViews[section] = view
            table.headerTitles[section] = title
        } else {
            view = delegate?.tableView?(self, viewForFooterInSection: section)
            title = dataSource?.tableView?(self, titleForFooterInSection: section)
            given = delegate?.tableView?(self, heightForFooterInSection: section) ?? table.sectionFooterHeight
            table.pendingFooterViews[section] = view
            table.footerTitles[section] = title
        }
        // QUIRK: the title the data source gives is the text of the delegate's own view too; observed on Mac Catalyst 27.0 with
        // views whose label had a text or none, but not with a content configuration, pinned by runHeaderLabelTests.
        if let title, let shown = view as? UITableViewHeaderFooterView, !shown.showsContentConfiguration { shown.textLabel?.text = title }
        if given >= 0 { return given }
        if let view { return fittingHeight(of: view, section: section, header: header, style: style) }
        if let title, !title.isEmpty {
            return UITableViewHeaderFooterView.titleHeight(title, header: header, sideMargin: titleMargin,
                                                           width: bounds.width - rowMargins.left - rowMargins.right)
        }
        return header ? TableMetrics.headerHeight(style: style, section: section, given: nil, hasContent: false)
                      : TableMetrics.footerHeight(style: style, given: nil, hasContent: false)
    }

    /// The height a delegate's header or footer view needs at the table's width: what its constraints or its
    /// content configuration ask for, else the standard height for its labels or for an empty view.
    @nonobjc func fittingHeight(of view: UIView, section: Int, header: Bool, style: TableStyle) -> CGFloat {
        let target = CGSize(width: bounds.width, height: 0)
        if let headerFooter = view as? UITableViewHeaderFooterView {
            // It is as wide here as it will be shown.
            giveMargins(to: headerFooter)
            let content = headerFooter.contentView
            if headerFooter.showsContentConfiguration || content.hasConstrainedContent {
                return headerFooter.systemLayoutSizeFitting(target, withHorizontalFittingPriority: .required,
                                                            verticalFittingPriority: .fittingSizeLevel).height
            }
            let record = headerFooter.headerFooter
            return TableMetrics.viewHeight(style: style, section: section, header: header, hasLabels: record.textLabel?.text?.isEmpty == false,
                                           hasDetail: record.detailTextLabel?.text?.isEmpty == false)
        }
        if view.hasConstrainedContent {
            return view.systemLayoutSizeFitting(target, withHorizontalFittingPriority: .required, verticalFittingPriority: .fittingSizeLevel).height
        }
        return TableMetrics.viewHeight(style: style, section: section, header: header, hasLabels: false)
    }

    /// The space at the sides of an inset grouped table's rows, and of the content of its headers and footers.
    /// QUIRK: it is the table's own margins, whatever they are; observed on Mac Catalyst 27.0, pinned by
    /// runInsetGroupedMarginTests.
    @nonobjc var rowMargins: TableLayout.RowMargins {
        guard table.style == .insetGrouped else { return TableLayout.RowMargins() }
        let margins = layoutMargins
        return TableLayout.RowMargins(left: margins.left, right: margins.right)
    }

    /// The side margins an inset grouped table gives the titles of its headers and footers.
    @nonobjc private var titleMargin: CGFloat? { table.style == .insetGrouped ? TableMetrics.sideMargin(width: bounds.width) : nil }

    /// Gives a row its height, moving those below it. Returns how much taller it became.
    @nonobjc @discardableResult func setRowHeight(_ height: CGFloat, at path: RowPath) -> CGFloat {
        table.measuredRows.insert(path)
        table.lastHeights[path] = height
        return table.layout?.setRowHeight(height, at: path) ?? 0
    }

    /// Measures a row that is not shown: by the height it is given, else with a cell from the data source, which
    /// then waits to be reused.
    @nonobjc func measureRow(at path: RowPath) {
        guard !table.heightsAreFixed, !table.layingOut, !table.measuredRows.contains(path), table.visibleCells[path] == nil,
              let dataSource, path.row >= 0, path.row < tableLayout.numberOfRows(in: path.section) else { return }
        table.layingOut = true
        defer { table.layingOut = false }
        if let given = givenRowHeight(at: path) {
            setRowHeight(given, at: path)
        } else {
            let cell = dataSource.tableView(self, cellForRowAt: IndexPath(path))
            cell.frame = tableLayout.rect(forRow: path)
            prepare(cell, at: path)
            setRowHeight(cell.fittingRowHeight, at: path)
            if let identifier = cell.reuseIdentifier { table.reusableCells[identifier, default: []].append(cell) }
        }
        contentSize = CGSize(width: bounds.width, height: tableLayout.contentHeight)
    }

    /// Has a visible cell's row measured again, as its content changed.
    @nonobjc func contentChanged(in cell: UITableViewCell) {
        guard !table.layingOut, table.selfSizingInvalidation != .disabled, let path = table.visibleCells.first(where: { $0.value === cell })?.key
        else { return }
        table.measuredRows.remove(path)
        setNeedsLayout()
    }
}

extension UIView {
    /// Whether constraints of the view or of its subviews say how tall it is.
    @nonobjc var hasConstrainedContent: Bool {
        !constraints.isEmpty || subviews.contains { !$0.constraints.isEmpty && !$0.translatesAutoresizingMaskIntoConstraints }
    }
}

// MARK: Showing rows

extension UITableView {
    /// Places the visible rows' cells and the visible sections' headers and footers.
    @nonobjc func layOutRows() {
        guard dataSource != nil || table.layout != nil, !table.layingOut else { return }
        updateSectionIndex()
        table.layingOut = true
        // Measuring a row above those on show moves the content; then there may be one more to show.
        var passes = 0
        while showVisibleRows(), passes < 4 { passes += 1 }
        // A row that grew pushes others out of view.
        retireHiddenRows()
        table.layingOut = false
        let layout = tableLayout, visible = bounds
        if let background = table.backgroundView {
            background.frame = visible
            if background.superview !== self || subviews.first !== background { insertSubview(background, at: 0) }
        }
        if let header = table.tableHeaderView { header.frame = layout.tableHeaderRect }
        if let footer = table.tableFooterView { footer.frame = layout.tableFooterRect }
        layOutSupplementaryViews(layout, visible: visible)
        layOutMovement()
        layOutPlaceholders()
        layOutSectionIndex()
        prefetch()
    }

    /// Takes away the cells of rows that are not in the bounds.
    @nonobjc private func retireHiddenRows() {
        var kept = Set(tableLayout.rows(in: bounds))
        // The row being moved stays with the finger, however far its place scrolls away.
        if let movement = table.movement { kept.insert(movement.original) }
        for (path, cell) in table.visibleCells where !kept.contains(path) {
            table.visibleCells[path] = nil
            // The cell with focus stays in the table, though no longer on show.
            if holdForFocus(cell, at: path) {
                tableDelegate?.tableView?(self, didEndDisplaying: cell, forRowAt: IndexPath(path))
            } else {
                retire(cell, at: path)
            }
        }
    }

    /// Shows the rows in the bounds, from the first down, measuring those not measured yet. Returns whether the
    /// content moved to keep the rows that were on show in place.
    @nonobjc private func showVisibleRows() -> Bool {
        retireHiddenRows()
        if let held = table.listFocus.held { held.cell.frame = tableLayout.rect(forRow: held.path) }
        let firstShown = table.visibleCells.keys.min()
        let heightBefore = tableLayout.contentHeight
        var moved: CGFloat = 0
        var next = tableLayout.rows(in: bounds).first
        while let path = next, tableLayout.rect(forRow: path).minY < bounds.maxY + moved {
            let change = showRow(at: path)
            if let firstShown, path < firstShown { moved += change }
            next = tableLayout.row(after: path)
        }
        if tableLayout.contentHeight != heightBefore || contentSize.height != tableLayout.contentHeight {
            contentSize = CGSize(width: bounds.width, height: tableLayout.contentHeight)
        }
        guard moved != 0 else { return false }
        scroll.motion.shift(by: CGPoint(x: 0, y: moved))
        moveContent(to: CGPoint(x: contentOffset.x, y: max(contentOffset.y + moved, min(contentOffset.y, -adjustedContentInset.top))))
        return true
    }

    /// Shows one row, asking for its cell when it has none, and measures it if need be. Returns how much taller it
    /// became.
    @nonobjc private func showRow(at path: RowPath) -> CGFloat {
        var change: CGFloat = 0
        let measured = table.heightsAreFixed || table.measuredRows.contains(path)
        let given = measured ? nil : givenRowHeight(at: path)
        if let given { change = setRowHeight(given, at: path) }
        let fits = !measured && given == nil
        if let cell = table.visibleCells[path] {
            if fits { change = setRowHeight(cell.fittingRowHeight, at: path) }
            cell.frame = tableLayout.rect(forRow: path)
            place(cell, at: path)
            if cell.superview !== self { addSubview(cell) }
            return change
        }
        let indexPath = IndexPath(path)
        if let cell = takeHeldCell(at: path) as? UITableViewCell {
            if fits { change = setRowHeight(cell.fittingRowHeight, at: path) }
            cell.frame = tableLayout.rect(forRow: path)
            if cell.isSelected != table.selection.contains(path) { cell.setSelected(table.selection.contains(path), animated: false) }
            prepare(cell, at: path)
            table.visibleCells[path] = cell
            tableDelegate?.tableView?(self, willDisplay: cell, forRowAt: indexPath)
            return change
        }
        guard let dataSource else { return change }
        let cell = dataSource.tableView(self, cellForRowAt: indexPath)
        cell.frame = tableLayout.rect(forRow: path)
        if cell.isSelected != table.selection.contains(path) { cell.setSelected(table.selection.contains(path), animated: false) }
        prepare(cell, at: path)
        if fits {
            change = setRowHeight(cell.fittingRowHeight, at: path)
            cell.frame = tableLayout.rect(forRow: path)
        }
        table.visibleCells[path] = cell
        addSubview(cell)
        tableDelegate?.tableView?(self, willDisplay: cell, forRowAt: indexPath)
        return change
    }

    /// Readies a cell for a row: its margins and background in a table, its place in the section, and its editing.
    @nonobjc func prepare(_ cell: UITableViewCell, at path: RowPath) {
        cell.join(self)
        place(cell, at: path)
        if let dragging = table.dragging { cell.setDragState(dragging.state(of: path)) }
        prepareEditing(cell, at: path, animated: false)
    }

    /// Tells a cell where it is in its section, which decides the separators it draws.
    @nonobjc func place(_ cell: UITableViewCell, at path: RowPath) {
        guard let placement = cell.cell.placement else { return }
        cell.followMargins(of: self)
        let rows = tableLayout.numberOfRows(in: path.section)
        let separators: TableSeparators
        if table.separatorStyle == .none {
            separators = TableSeparators(top: .none, bottom: .none)
        } else {
            let endsWithView = tableLayout.sections[path.section].footerHeight > 0
                || (tableLayout.sections.indices.contains(path.section + 1) && tableLayout.sections[path.section + 1].headerHeight > 0)
            separators = TableSeparators.of(row: path.row, rows: rows, style: TableStyle(rawValue: table.style.rawValue) ?? .plain,
                                            endsWithView: endsWithView)
        }
        let corners = table.style == .insetGrouped ? SectionCorners(row: path.row, rows: rows) : nil
        guard placement.separators != separators || placement.color !== table.separatorColor || placement.effect !== table.separatorEffect ||
             placement.corners != corners else { return }
        placement.separators = separators
        placement.corners = corners
        placement.color = table.separatorColor
        placement.effect = table.separatorEffect
        cell.setNeedsLayout()
    }

    /// Shows a change of the separators' style or color in the cells on show.
    @nonobjc func updateSeparators() {
        guard table.layout != nil else { return }
        for (path, cell) in table.visibleCells { place(cell, at: path) }
    }
}

// MARK: Headers and footers

extension UITableView {
    @nonobjc func layOutSupplementaryViews(_ layout: TableLayout, visible: CGRect) {
        let sections = Set(layout.sections(in: visible))
        for (section, view) in table.visibleHeaders where !sections.contains(section) {
            table.visibleHeaders[section] = nil
            retireHeaderFooter(view)
            tableDelegate?.tableView?(self, didEndDisplayingHeaderView: view, forSection: section)
        }
        for (section, view) in table.visibleFooters where !sections.contains(section) {
            table.visibleFooters[section] = nil
            retireHeaderFooter(view)
            tableDelegate?.tableView?(self, didEndDisplayingFooterView: view, forSection: section)
        }
        let floats = table.style == .plain
        for section in sections.sorted() {
            let resting = layout.rect(forHeaderIn: section)
            var headerRect = floats ? layout.floatingHeaderRect(in: section, visibleTop: visible.minY + adjustedContentInset.top) : resting
            headerRect.size.width = bounds.width
            if headerRect.height > 0 {
                let view = table.visibleHeaders[section] ?? makeHeaderFooter(section: section, header: true, frame: headerRect)
                if let headerFooter = view as? UITableViewHeaderFooterView {
                    giveMargins(to: headerFooter)
                    headerFooter.headerFooter.floating = headerRect.minY != resting.minY
                }
                view.frame = headerRect
                if view.superview !== self { addSubview(view) } else { bringSubview(toFront: view) }
            }
            let footerRect = layout.rect(forFooterIn: section)
            if footerRect.height > 0 {
                let view = table.visibleFooters[section] ?? makeHeaderFooter(section: section, header: false, frame: footerRect)
                if let headerFooter = view as? UITableViewHeaderFooterView { giveMargins(to: headerFooter) }
                view.frame = footerRect
                if view.superview !== self { addSubview(view) }
            }
        }
    }

    /// Has the content of a header or footer stand at the sides of the rows, and its title at the table's title margin.
    /// QUIRK: one on show follows the table's margins and width as they change, and is measured again; observed on Mac
    /// Catalyst 27.0 with titles, content configurations and constraints, pinned by runHeaderMarginTests.
    @nonobjc private func giveMargins(to view: UITableViewHeaderFooterView) {
        let record = view.headerFooter
        let tableMargins: (left: CGFloat, right: CGFloat) = table.style == .insetGrouped ? (0, 0) : (layoutMargins.left, layoutMargins.right)
        if record.tableIsMirrored != runsRightToLeft || record.tableMargins != tableMargins {
            record.tableIsMirrored = runsRightToLeft
            record.tableMargins = tableMargins
            view.setNeedsLayout()
        }
        if record.contentMargins != rowMargins {
            record.contentMargins = rowMargins
            view.setNeedsLayout()
        }
        // QUIRK: the margins of a header in an inset grouped table reach from the table's edge to 16 points into the rows, or
        // 20 in a wide table, and a content configuration follows them, as it does those of a plain table, which the header
        // takes over; observed on Mac Catalyst 27.0, pinned by runHeaderContentTests.
        if let side = titleMargin, !view.layoutRecord.marginsAreSet || record.givenMargins.map({ insetsEqual($0, view.ownMargins) }) == true {
            let own = view.ownMargins, margins = UIEdgeInsets(top: own.top, left: rowMargins.left + side, bottom: own.bottom, right: rowMargins.right + side)
            if !insetsEqual(own, margins) { view.layoutMargins = margins }
            record.givenMargins = margins
        }
        if let old = record.titleMargin, let new = titleMargin, old != new {
            view.moveTitle(from: old, to: new)
            record.titleMargin = new
        }
    }

    /// The delegate's view for a header or footer, or a header and footer view showing the title, or an empty one
    /// between sections.
    @nonobjc func makeHeaderFooter(section: Int, header: Bool, frame: CGRect) -> UIView {
        let given = header ? table.pendingHeaderViews[section] : table.pendingFooterViews[section]
        let title = header ? table.headerTitles[section] : table.footerTitles[section]
        let view: UIView
        if let supplied = given.flatMap({ $0 }) {
            view = supplied
        } else {
            let identifier = title == nil ? TableRecord.spacerHeaderFooter : TableRecord.titleHeaderFooter
            let made = dequeueReusableHeaderFooterView(withIdentifier: identifier) ?? UITableViewHeaderFooterView(reuseIdentifier: identifier)
            if let title {
                made.showTitle(title, header: header, sideMargin: titleMargin)
                made.headerFooter.titleMargin = titleMargin
            }
            // QUIRK: a view of the delegate's keeps its own direction, unlike a cell; observed on Mac Catalyst 27.0, pinned by
            // runMirroredHeaderTests.
            made.headerFooter.isMadeByTable = true
            made.followDirection(of: self)
            view = made
        }
        if let headerFooter = view as? UITableViewHeaderFooterView {
            giveMargins(to: headerFooter)
            let record = headerFooter.headerFooter
            record.tableStyle = table.style.rawValue
            record.isHeader = header
            record.section = section
            record.floating = false
            record.textAlignment = NSTextAlignment.natural.rawValue
        }
        // The delegate is told once the view has its place.
        view.frame = frame
        if header {
            table.visibleHeaders[section] = view
            tableDelegate?.tableView?(self, willDisplayHeaderView: view, forSection: section)
        } else {
            table.visibleFooters[section] = view
            tableDelegate?.tableView?(self, willDisplayFooterView: view, forSection: section)
        }
        return view
    }
}
