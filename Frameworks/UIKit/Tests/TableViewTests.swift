import Foundation
import UIKit

// UITableView and its cells: the defaults, the rectangles of rows, headers and footers, asking the
// data source for cells, reuse, selection, batch updates, editing and the table view controller.
// The defaults, metrics and behavior marked as observed were recorded from the system's UIKit on
// Mac Catalyst 27.0.

final class TableSource: NSObject, UITableViewDataSource, UITableViewDelegate {
    var log: [String] = []
    var counts = [3, 2]
    var titles = false
    func numberOfSections(in tableView: UITableView) -> Int { counts.count }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { counts[section] }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        log.append("cell\(indexPath[0]).\(indexPath[1])")
        return tableView.dequeueReusableCell(withIdentifier: "c", for: indexPath)
    }
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? { titles ? "H\(section)" : nil }
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        log.append("willDisplay\(indexPath[0]).\(indexPath[1])")
    }
    func tableView(_ tableView: UITableView, didEndDisplaying cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        log.append("didEnd\(indexPath[0]).\(indexPath[1])")
    }
    func tableView(_ tableView: UITableView, willSelectRowAt indexPath: IndexPath) -> IndexPath? {
        log.append("willSelect\(indexPath[1])")
        return indexPath
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) { log.append("didSelect\(indexPath[1])") }
    func tableView(_ tableView: UITableView, didDeselectRowAt indexPath: IndexPath) { log.append("didDeselect\(indexPath[1])") }
}

final class LoggingCell: UITableViewCell {
    var transitions: [UInt] = []
    override func willTransition(to state: UITableViewCell.StateMask) { transitions.append(state.rawValue) }
}

private func paths(_ list: [IndexPath]?) -> [[Int]] { (list ?? []).map { [$0[0], $0[1]] } }

/// The index path of a row in a section.
private func ip(_ section: Int, _ row: Int) -> IndexPath { IndexPath(indexes: [section, row]) }

private func makeTable(_ style: UITableView.Style = .plain, height: CGFloat = 480, source: TableSource) -> UITableView {
    let table = UITableView(frame: CGRect(x: 0, y: 0, width: 320, height: height), style: style)
    table.register(LoggingCell.self, forCellReuseIdentifier: "c")
    table.dataSource = source
    table.delegate = source
    return table
}

func runTableViewTests() {
    runIndexPathTests()
    runTableViewCellTests()
    runTableDefaultsTests()
    runTableLayoutTests()
    runTableReuseTests()
    runTableSelectionTests()
    runTableUpdateTests()
    runTableEditingTests()
    runTableControllerTests()
}

func runIndexPathTests() {
    let row = NSIndexPath(row: 4, section: 2)
    check(row.section == 2 && row.row == 4 && row.length == 2, "index path of a row")
    let item = NSIndexPath(item: 7, section: 1)
    check(item.section == 1 && item.item == 7 && item.row == 7, "index path of an item")
    check(NSIndexPath(index: 3).row == NSNotFound, "a one-index path has no row")
}

func runTableViewCellTests() {
    let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "x")
    check(cell.frame == CGRect(x: 0, y: 0, width: 320, height: 44), "a cell starts 320 by 44")
    check(cell.contentView.superview === cell && cell.contentView.frame == cell.bounds, "content view fills the cell")
    check(cell.reuseIdentifier == "x" && UITableViewCell().reuseIdentifier == nil, "reuse identifier")
    check(cell.selectionStyle == .default && cell.accessoryType == .none && cell.indentationWidth == 10, "cell defaults")
    check(cell.separatorInset == UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 8), "a lone cell's separator inset is its margins")
    let separated = UITableViewCell(frame: .zero)
    separated.separatorInset = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    check(separated.separatorInset == UIEdgeInsets(top: 0, left: 10, bottom: 0, right: 12), "a separator inset reads past the margins, without top or bottom")
    separated.separatorInset = UIEdgeInsets(top: 0, left: -5, bottom: 0, right: 100)
    check(separated.separatorInset == UIEdgeInsets(top: 0, left: 3, bottom: 0, right: 108), "a negative separator inset is added too")
    separated.preservesSuperviewLayoutMargins = false
    separated.layoutMargins = UIEdgeInsets(top: 0, left: 30, bottom: 0, right: 30)
    check(separated.separatorInset == UIEdgeInsets(top: 0, left: 25, bottom: 0, right: 130), "the separator inset follows later margins")
    separated.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 0, leading: 1, bottom: 0, trailing: 2)
    separated.separatorInset = UIEdgeInsets(top: 0, left: 1, bottom: 0, right: 1)
    check(separated.separatorInset == UIEdgeInsets(top: 0, left: 2, bottom: 0, right: 3), "and directional margins")
    check(!cell.shouldIndentWhileEditing && !cell.showsReorderControl && cell.editingStyle == .none, "editing defaults")

    cell.accessoryType = .disclosureIndicator
    cell.layoutIfNeeded()
    check(cell.contentView.frame.width == 301.5, "a disclosure indicator narrows the content")
    cell.accessoryType = .checkmark
    cell.layoutIfNeeded()
    check(cell.contentView.frame.width == 288, "a checkmark narrows the content")
    let accessory = UIView(frame: CGRect(x: 0, y: 0, width: 30, height: 20))
    cell.accessoryView = accessory
    cell.layoutIfNeeded()
    check(accessory.superview === cell && accessory.frame == CGRect(x: 282, y: 12, width: 30, height: 20), "accessory view at the trailing edge")
    check(cell.contentView.frame.width == 282, "content ends at the accessory view")

    let background = UIView()
    let selected = UIView()
    cell.backgroundView = background
    cell.selectedBackgroundView = selected
    cell.layoutIfNeeded()
    check(background.superview === cell && selected.superview == nil, "selected background hidden until selected")
    cell.isSelected = true
    cell.layoutIfNeeded()
    check(selected.superview === cell && cell.subviews.firstIndex(of: selected)! < cell.subviews.firstIndex(of: cell.contentView)!,
          "selected background behind the content")
    cell.isHighlighted = true
    cell.prepareForReuse()
    check(!cell.isSelected && !cell.isHighlighted, "prepareForReuse clears selection and highlight")
    cell.selectionStyle = .none
    cell.isSelected = true
    cell.layoutIfNeeded()
    check(selected.superview == nil, "no selected background for selection style none")

    let logging = LoggingCell(style: .default, reuseIdentifier: nil)
    logging.setEditing(true, animated: false)
    logging.setEditing(false, animated: false)
    check(logging.transitions == [1, 0], "editing transitions")

    let header = UITableViewHeaderFooterView(reuseIdentifier: "h")
    check(header.frame == .zero && header.reuseIdentifier == "h", "header view starts empty")
    header.frame = CGRect(x: 0, y: 0, width: 200, height: 30)
    header.layoutIfNeeded()
    check(header.contentView.frame == header.bounds, "header content fills it")
}

func runTableDefaultsTests() {
    let table = UITableView(frame: CGRect(x: 0, y: 0, width: 320, height: 480), style: .grouped)
    check(table.style == .grouped && UITableView(frame: .zero).style == .plain, "style")
    check(table.rowHeight == UITableView.automaticDimension && table.estimatedRowHeight == -1, "automatic row heights")
    check(table.sectionHeaderHeight == -1 && table.sectionFooterHeight == -1 && table.sectionHeaderTopPadding == -1, "automatic section heights")
    check(table.separatorStyle == .singleLine && table.separatorInset.left == 16, "separators")
    check(table.allowsSelection && !table.allowsMultipleSelection && !table.isEditing, "selection defaults")
    check(table.fillerRowHeight == 0 && table.isPrefetchingEnabled && table.selfSizingInvalidation == .enabled, "other defaults")
    check(table.numberOfSections == 1 && table.indexPathsForSelectedRows == nil, "QUIRK: no data source, one section")
    check(UITableView.indexSearch == "{search}", "index search title")
}

func runTableLayoutTests() {
    let source = TableSource()
    let table = makeTable(source: source)
    check(table.numberOfRows(inSection: 0) == 3, "rows are asked for before layout")
    table.layoutIfNeeded()
    check(source.log == ["cell0.0", "willDisplay0.0", "cell0.1", "willDisplay0.1", "cell0.2", "willDisplay0.2",
                         "cell1.0", "willDisplay1.0", "cell1.1", "willDisplay1.1"], "cells asked for in order")
    check(table.contentSize == CGSize(width: 320, height: 220), "plain content size")
    check(table.rectForRow(at: ip(0, 2)) == CGRect(x: 0, y: 88, width: 320, height: 44), "row rect")
    check(table.cellForRow(at: ip(1, 1))?.frame == CGRect(x: 0, y: 176, width: 320, height: 44), "cell placed")
    check(table.indexPathForRow(at: CGPoint(x: 10, y: 50)) == ip(0, 1), "row at a point")
    check(table.indexPathForRow(at: CGPoint(x: 10, y: 5000)) == nil, "no row past the end")
    check(paths(table.indexPathsForVisibleRows) == [[0, 0], [0, 1], [0, 2], [1, 0], [1, 1]], "visible rows")
    let cell = table.cellForRow(at: ip(0, 2))!
    check(table.indexPath(for: cell) == ip(0, 2), "index path for a cell")

    source.titles = true
    table.reloadData()
    table.layoutIfNeeded()
    check(table.contentSize.height == 345, "plain with titles")
    check(table.rectForHeader(inSection: 0) == CGRect(x: 0, y: 22, width: 320, height: 40.5), "header after its padding")
    check(table.headerView(forSection: 0) != nil, "a header view shows the title's place")

    let grouped = makeTable(.grouped, source: source)
    source.titles = false
    grouped.layoutIfNeeded()
    check(grouped.contentSize.height == 327.5, "grouped content size")
    check(grouped.rect(forSection: 0) == CGRect(x: 0, y: 35, width: 320, height: 149.5), "grouped first section")
    let inset = makeTable(.insetGrouped, source: source)
    inset.layoutIfNeeded()
    check(inset.rectForRow(at: ip(0, 0)) == CGRect(x: 8, y: 35, width: 304, height: 44), "inset grouped row")

    let short = makeTable(height: 100, source: source)
    short.rowHeight = 50
    short.layoutIfNeeded()
    check(paths(short.indexPathsForVisibleRows) == [[0, 0], [0, 1]], "only the visible rows get cells")
    source.log = []
    short.contentOffset = CGPoint(x: 0, y: 120)
    short.layoutIfNeeded()
    check(source.log.contains("didEnd0.0") && source.log.contains("cell0.2") && source.log.contains("cell1.0"),
          "scrolling retires and asks for cells")
    short.scrollToRow(at: ip(1, 1), at: .top, animated: false)
    check(short.contentOffset.y == 150, "scroll a row to the top, held at the end")
    short.scrollToRow(at: ip(0, 0), at: .none, animated: false)
    check(short.contentOffset.y == 0, "scroll the least to show a row")
    short.scrollToRow(at: ip(0, 2), at: .bottom, animated: false)
    check(short.contentOffset.y == 50, "scroll a row to the bottom")
}

func runTableReuseTests() {
    let table = UITableView(frame: CGRect(x: 0, y: 0, width: 320, height: 480), style: .plain)
    check(table.dequeueReusableCell(withIdentifier: "c") == nil, "nothing registered, no cell")
    table.register(LoggingCell.self, forCellReuseIdentifier: "c")
    let made = table.dequeueReusableCell(withIdentifier: "c")
    check(made is LoggingCell && made?.reuseIdentifier == "c" && made?.frame.size == CGSize(width: 320, height: 44),
          "a registered class makes cells")
    table.register(UITableViewHeaderFooterView.self, forHeaderFooterViewReuseIdentifier: "h")
    check(table.dequeueReusableHeaderFooterView(withIdentifier: "h")?.reuseIdentifier == "h", "registered header view")

    let source = TableSource()
    let short = makeTable(height: 88, source: source)
    short.layoutIfNeeded()
    let first = short.cellForRow(at: ip(0, 0))
    short.contentOffset = CGPoint(x: 0, y: 88)
    short.layoutIfNeeded()
    check(short.visibleCells.contains { $0 === first }, "a cell that scrolled out is reused")
}

func runTableSelectionTests() {
    let source = TableSource()
    let table = makeTable(source: source)
    table.layoutIfNeeded()
    source.log = []
    table.selectRow(at: ip(0, 1), animated: false, scrollPosition: .none)
    check(source.log.isEmpty, "selecting in code does not tell the delegate")
    check(paths(table.indexPathsForSelectedRows) == [[0, 1]] && table.cellForRow(at: ip(0, 1))!.isSelected,
          "row and cell selected")
    table.selectRow(at: ip(0, 0), animated: false, scrollPosition: .none)
    check(paths(table.indexPathsForSelectedRows) == [[0, 0]], "single selection replaces")
    table.selectRow(at: nil, animated: false, scrollPosition: .none)
    check(table.indexPathsForSelectedRows == nil, "nil clears the selection")

    table.allowsMultipleSelection = true
    table.selectRow(at: ip(0, 0), animated: false, scrollPosition: .none)
    table.selectRow(at: ip(0, 2), animated: false, scrollPosition: .none)
    check(paths(table.indexPathsForSelectedRows) == [[0, 0], [0, 2]] && table.indexPathForSelectedRow == ip(0, 0),
          "multiple selection")
    table.allowsSelection = false
    check(paths(table.indexPathsForSelectedRows) == [[0, 0], [0, 2]], "turning selection off keeps it")
    table.allowsSelection = true
    table.selectRow(at: ip(0, 0), animated: false, scrollPosition: .none)
    table.allowsMultipleSelection = false
    // Turning selection off turned multiple selection off too, so that only the row selected since is there.
    check(paths(table.indexPathsForSelectedRows) == [[0, 0]], "only the row selected since")
    table.deselectRow(at: ip(0, 0), animated: false)
    check(table.indexPathsForSelectedRows == nil, "deselect")
    table.selectRow(at: ip(0, 1), animated: false, scrollPosition: .none)
    table.reloadData()
    check(table.indexPathsForSelectedRows == nil, "reloading clears the selection")

    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
    window.addSubview(table)
    window.makeKeyAndVisible()
    table.layoutIfNeeded()
    var notes = 0
    let observer = NotificationCenter.default.addObserver(forName: UITableView.selectionDidChangeNotification, object: table, queue: nil) { _ in
        notes += 1
    }
    table.selectRow(at: ip(0, 0), animated: false, scrollPosition: .none)
    source.log = []
    let finger = Finger(window, 50, 60, at: 8000)
    finger.up(at: 8000.05)
    check(source.log == ["willSelect1", "didDeselect0", "didSelect1"], "a tap selects a row, telling the delegate")
    check(paths(table.indexPathsForSelectedRows) == [[0, 1]] && notes == 1, "tap selection and its notification")
    NotificationCenter.default.removeObserver(observer)
    window.isHidden = true
}

func runTableUpdateTests() {
    let source = TableSource()
    let table = makeTable(source: source)
    table.layoutIfNeeded()
    table.selectRow(at: ip(0, 1), animated: false, scrollPosition: .none)
    let moving = table.cellForRow(at: ip(0, 1))
    source.counts = [4, 2]
    source.log = []
    table.insertRows(at: [ip(0, 0)], with: .automatic)
    check(table.contentSize.height == 264 && table.numberOfRows(inSection: 0) == 4, "inserting a row")
    check(source.log == ["cell0.0", "willDisplay0.0"], "only the new row's cell is asked for")
    check(table.cellForRow(at: ip(0, 2)) === moving, "cells move with their rows")
    check(paths(table.indexPathsForSelectedRows) == [[0, 2]], "the selection moves with its row")

    source.counts = [4, 3]
    source.log = []
    table.beginUpdates()
    table.insertRows(at: [ip(1, 0)], with: .none)
    check(source.log.isEmpty, "nothing is asked inside a batch")
    table.endUpdates()
    check(source.log == ["cell1.0", "willDisplay1.0"], "the batch is applied at its end")

    source.counts = [3, 3]
    var finished = false
    table.performBatchUpdates({ table.deleteRows(at: [ip(0, 2)], with: .fade) }) { finished = $0 }
    check(finished && table.indexPathsForSelectedRows == nil && table.numberOfRows(inSection: 0) == 3, "deleting the selected row")

    source.counts = [3]
    table.deleteSections(IndexSet(integer: 1), with: .automatic)
    check(table.numberOfSections == 1 && table.contentSize.height == 132, "deleting a section")
    source.log = []
    table.reloadRows(at: [ip(0, 0)], with: .none)
    check(source.log.contains("cell0.0") && source.log.contains("didEnd0.0"), "reloading a row asks for its cell again")
    let kept = table.cellForRow(at: ip(0, 1))
    table.reconfigureRows(at: [ip(0, 1)])
    check(table.cellForRow(at: ip(0, 1)) === kept, "reconfiguring keeps the cell")
    check(!table.hasUncommittedUpdates, "no uncommitted updates")
}

func runTableEditingTests() {
    let source = TableSource()
    let table = makeTable(source: source)
    table.layoutIfNeeded()
    table.setEditing(true, animated: false)
    let cells = table.visibleCells.compactMap { $0 as? LoggingCell }
    check(table.isEditing && cells.count == 5 && cells.allSatisfy { $0.isEditing && $0.editingStyle == .delete }, "editing reaches the cells")
    check(cells.allSatisfy { $0.transitions == [1] }, "cells told of the edit control")
    table.isEditing = false
    check(cells.allSatisfy { !$0.isEditing && $0.transitions == [1, 0] }, "leaving editing")
}

final class RowsController: UITableViewController {
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 2 }
}

func runTableControllerTests() {
    let controller = RowsController(style: .insetGrouped)
    check(controller.clearsSelectionOnViewWillAppear, "clears selection by default")
    let table = controller.tableView!
    check(table.style == .insetGrouped && controller.view === table, "the view is a table of the style")
    check(table.dataSource === controller && table.delegate === controller, "the controller serves the table")
    check(table.numberOfRows(inSection: 0) == 2, "the subclass gives the rows")
    controller.viewWillAppear(false)
    table.selectRow(at: ip(0, 0), animated: false, scrollPosition: .none)
    controller.viewWillAppear(false)
    check(table.indexPathsForSelectedRows == nil, "selection cleared when the view appears again")
    check(UITableViewController().tableView.style == .plain, "plain by default")
}
