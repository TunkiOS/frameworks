import Foundation
import UIKit

// How a table sizes its rows, shows its titles, and draws separators, accessories and editing controls, and what
// swiping a row does. The frames, heights and order of calls were recorded from the system's UIKit on Mac Catalyst
// 27.0 with the same tables; the swipes follow the documentation, as they could not be observed without touches.

/// The index path of a row in a section.
private func ip(_ section: Int, _ row: Int) -> IndexPath { IndexPath(indexes: [section, row]) }

/// A cell whose label is held 15 points from the content view's top and bottom.
private final class ConstrainedCell: UITableViewCell {
    let label = UILabel()
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 10),
            label.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10),
            label.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 15),
            label.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -15),
        ])
    }
    required init?(coder: NSCoder) { fatalError("archives are not read") }
}

/// A cell that says how tall it is.
private final class SevenCell: UITableViewCell {
    override func sizeThatFits(_ size: CGSize) -> CGSize { CGSize(width: size.width, height: 71) }
}

private class DrawingSource: NSObject, UITableViewDataSource, UITableViewDelegate {
    var counts = [3]
    var headers: [String?] = []
    var footers: [String?] = []
    var log: [String] = []
    var make: (UITableView, IndexPath) -> UITableViewCell = { table, path in table.dequeueReusableCell(withIdentifier: "c", for: path) }
    func numberOfSections(in tableView: UITableView) -> Int { counts.count }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { counts[section] }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        log.append("cell\(indexPath[1])")
        return make(tableView, indexPath)
    }
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? { section < headers.count ? headers[section] : nil }
    func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? { section < footers.count ? footers[section] : nil }
}

private func makeTable(_ source: DrawingSource, _ style: UITableView.Style = .plain, height: CGFloat = 480,
                       cell: UITableViewCell.Type = UITableViewCell.self) -> UITableView {
    let table = UITableView(frame: CGRect(x: 0, y: 0, width: 320, height: height), style: style)
    table.register(cell, forCellReuseIdentifier: "c")
    table.dataSource = source
    table.delegate = source
    return table
}

func runTableDrawingTests() {
    runTableTitleTests()
    runTableSelfSizingTests()
    runTableSeparatorTests()
    runTableCellMarginTests()
    runTableAccessoryTests()
    runTableSwipeTests()
    runTableReorderTests()
    runOpenRowReleaseTests()
}

/// A line of the body font, as a label measures it.
private var bodyLine: CGFloat {
    let label = UILabel()
    label.text = "one"
    label.font = .systemFont(ofSize: 17)
    return label.sizeThatFits(.zero).height
}

private func label(in view: UIView?) -> UILabel? { view?.subviews.compactMap { $0 as? UILabel }.first }

/// A coder that keeps what it is given by key.
private final class Keeping: NSCoder {
    var kept: [String: Any] = [:]
    override var allowsKeyedCoding: Bool { true }
    override func encode(_ object: Any?, forKey key: String) { kept[key] = object }
    override func encodeConditionalObject(_ object: Any?, forKey key: String) { kept[key] = object }
    override func encode(_ value: Bool, forKey key: String) { kept[key] = value }
    override func encode(_ value: Int32, forKey key: String) { kept[key] = Int(value) }
    override func encode(_ value: Int64, forKey key: String) { kept[key] = Int(value) }
    override func encode(_ value: Double, forKey key: String) { kept[key] = value }
    override func encode(_ value: Float, forKey key: String) { kept[key] = value }
}

func runTableTitleTests() {
    let source = DrawingSource()
    source.counts = [3, 2]
    source.headers = ["One", "Two"]
    source.footers = ["Foot", nil]
    let table = makeTable(source)
    table.layoutIfNeeded()
    check(table.contentSize.height == 375, "plain table with titles")
    let header = table.headerView(forSection: 0)
    header?.layoutIfNeeded()
    check(header?.frame == CGRect(x: 0, y: 22, width: 320, height: 40.5), "header of one line")
    let title = label(in: header?.contentView)
    check(title?.text == "One" && title?.frame.minX == 8 && abs((title?.frame.minY ?? 0) - 10) <= 1 && title?.frame.height == bodyLine,
          "header title: \(String(describing: title?.frame)) \(bodyLine)")
    check(title?.font.pointSize == 17 && (header?.contentConfiguration as? UIListContentConfiguration)?.text == "One", "header content")
    check(header?.textLabel?.text == nil, "the title is not in the text label")
    let footer = table.footerView(forSection: 0)
    footer?.layoutIfNeeded()
    check(footer?.frame == CGRect(x: 0, y: 194.5, width: 320, height: 30), "footer of one line")
    let note = label(in: footer?.contentView)
    check(note?.text == "Foot" && note?.font.pointSize == 13 && note?.frame.origin == CGPoint(x: 8, y: 8), "footer title")

    // What a table tells its headers goes in their archives.
    let kept = Keeping()
    header?.encode(with: kept)
    check(kept.kept["UITableViewStyle"] as? Int == 0 && kept.kept["UIIsHeader"] as? Bool == true
        && kept.kept["UIFloating"] as? Bool == false && kept.kept["UITextAlignment"] as? Int == 4, "archived header in a table")
    let short = makeTable(source, height: 100)
    short.layoutIfNeeded()
    short.contentOffset.y = 60
    short.layoutIfNeeded()
    let floating = Keeping()
    short.headerView(forSection: 0)?.encode(with: floating)
    check(floating.kept["UIFloating"] as? Bool == true, "a header over the rows floats")
    let under = Keeping()
    makeTable(source, .grouped).also { $0.layoutIfNeeded() }.footerView(forSection: 0)?.encode(with: under)
    check(under.kept["UITableViewStyle"] as? Int == 1 && under.kept["UIIsHeader"] as? Bool == false, "archived footer in a grouped table")

    let grouped = makeTable(source, .grouped)
    grouped.layoutIfNeeded()
    check(grouped.contentSize.height == 368.5, "grouped table with titles")
    let inset = makeTable(source, .insetGrouped)
    inset.layoutIfNeeded()
    let insetHeader = inset.headerView(forSection: 0)
    insetHeader?.layoutIfNeeded()
    check(insetHeader?.contentView.frame == CGRect(x: 8, y: 0, width: 304, height: 40.5)
        && label(in: insetHeader?.contentView)?.frame.minX == 16, "inset grouped header title")
}

private extension UITableView {
    func also(_ change: (UITableView) -> Void) -> UITableView {
        change(self)
        return self
    }
}

private final class SizingSource: DrawingSource {
    var asked: [Int] = []
    var height: (Int) -> CGFloat = { _ in 100 }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        asked.append(indexPath[1])
        return height(indexPath[1])
    }
}

private final class HeaderSource: DrawingSource {
    var view: UIView?
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? { view }
}

func runTableSelfSizingTests() {
    let source = DrawingSource()
    source.make = { table, path in
        let cell = table.dequeueReusableCell(withIdentifier: "c", for: path) as! ConstrainedCell
        cell.label.text = path[1] == 1 ? "one\ntwo\nthree" : "one"
        return cell
    }
    let table = makeTable(source, cell: ConstrainedCell.self)
    table.layoutIfNeeded()
    let heights = (0..<3).map { table.rectForRow(at: ip(0, $0)).height }
    check(heights[0] == bodyLine + 31 && heights[2] == heights[0] && heights[1] >= 90, "rows as tall as their constraints: \(heights)")
    check(table.contentSize.height == heights.reduce(0, +) && table.cellForRow(at: ip(0, 2))?.frame.minY == heights[0] + heights[1],
          "rows placed by their measured heights")

    // Rows not shown count for the least height of a list cell, and are measured when they are.
    source.counts = [100]
    source.make = { table, path in table.dequeueReusableCell(withIdentifier: "c", for: path) }
    let long = makeTable(source, height: 440)
    long.layoutIfNeeded()
    let shown = long.visibleCells.count
    check(shown == 10 && abs(long.contentSize.height - (440 + 90 * 40.04)) < 0.01, "unseen rows are estimated: \(long.contentSize.height)")
    long.estimatedRowHeight = 60
    long.layoutIfNeeded()
    check(abs(long.contentSize.height - (440 + 90 * 60)) < 0.01, "by the table's estimate when it has one")
    source.log = []
    long.scrollToRow(at: ip(0, 50), at: .top, animated: false)
    long.layoutIfNeeded()
    check(abs(long.rectForRow(at: ip(0, 50)).minY - long.contentOffset.y) < 1 && long.cellForRow(at: ip(0, 50)) != nil, "scrolling to a row not measured yet")
    check(!source.log.contains("cell30"), "rows passed over are not asked for")

    // Going back up, rows that come in taller or shorter than estimated leave the ones on show where they are.
    let first = long.indexPathsForVisibleRows![0]
    let gap = long.rectForRow(at: first).minY - long.contentOffset.y
    long.contentOffset.y -= 30
    long.layoutIfNeeded()
    check(abs(long.rectForRow(at: first).minY - long.contentOffset.y - gap - 30) < 0.01, "measuring above keeps the rows in place")

    long.rowHeight = 60
    long.layoutIfNeeded()
    check(long.contentSize.height == 6000, "a table's own row height is exact")
    long.rowHeight = UITableView.automaticDimension
    long.estimatedRowHeight = 0
    long.layoutIfNeeded()
    check(abs(long.rectForRow(at: ip(0, 0)).height - 40.04) < 0.001, "no estimates, no measuring")

    let given = SizingSource()
    given.counts = [50]
    let sized = makeTable(given, height: 300)
    sized.layoutIfNeeded()
    check(sized.rectForRow(at: ip(0, 1)) == CGRect(x: 0, y: 100, width: 320, height: 100), "the delegate's height")
    check(Set(given.asked) == [0, 1, 2], "asked for the rows on show: \(given.asked)")
    given.height = { $0 == 0 ? 70 : 100 }
    sized.beginUpdates()
    sized.endUpdates()
    check(sized.rectForRow(at: ip(0, 1)).minY == 70, "an empty batch asks for heights again")

    let seven = DrawingSource()
    let sevens = makeTable(seven, cell: SevenCell.self)
    sevens.layoutIfNeeded()
    check(sevens.rectForRow(at: ip(0, 0)).height == 72, "a cell's sizeThatFits, and its separator")

    // Content configurations: 20.5 points of text in 15-point margins, and a second text under it.
    let listed = DrawingSource()
    listed.make = { table, path in
        let cell = table.dequeueReusableCell(withIdentifier: "c", for: path)
        var content = cell.defaultContentConfiguration()
        content.text = "Text"
        if path[1] == 1 { content.secondaryText = "More" }
        cell.contentConfiguration = content
        return cell
    }
    let list = makeTable(listed)
    list.layoutIfNeeded()
    // The text and margins are 50.5 points, and a cell's content is at least 52 on a phone; the separator is one more.
    check(bodyLine + 30 < 52 && list.rectForRow(at: ip(0, 0)).height == 53, "a content configuration's row: \(list.rectForRow(at: ip(0, 0)))")
    check(list.rectForRow(at: ip(0, 1)).height > 70, "with a secondary text")
    let cell = list.cellForRow(at: ip(0, 0))!
    var taller = cell.contentConfiguration as! UIListContentConfiguration
    taller.text = "Text\nText\nText"
    cell.contentConfiguration = taller
    list.layoutIfNeeded()
    check(list.rectForRow(at: ip(0, 0)).height > 90, "a visible cell's new content sizes its row")
    check(list.cellForRow(at: ip(0, 1))?.frame.minY == list.rectForRow(at: ip(0, 0)).maxY, "and moves the next")

    // A row that grows pushes the last ones out of view: their cells go, and come back as it shrinks.
    let pushed = DrawingSource()
    pushed.counts = [30]
    pushed.make = listed.make
    let full = makeTable(pushed, height: 440)
    full.layoutIfNeeded()
    let before = full.indexPathsForVisibleRows ?? []
    func strays() -> [CGRect] {
        full.subviews.compactMap { $0 as? UITableViewCell }.filter { !$0.isHidden && full.indexPath(for: $0).map(full.rectForRow(at:)) != $0.frame }.map(\.frame)
    }
    let growing = full.cellForRow(at: ip(0, 2))!
    var content = growing.contentConfiguration as! UIListContentConfiguration
    content.text = Array(repeating: "Text", count: 15).joined(separator: "\n")
    growing.contentConfiguration = content
    full.layoutIfNeeded()
    let after = full.indexPathsForVisibleRows ?? []
    check(full.rectForRow(at: ip(0, 2)).height > 200 && after.count < before.count && after.contains(ip(0, 2)), "a grown row leaves fewer on show: \(after)")
    check(strays().isEmpty && full.subviews.filter { $0 is UITableViewCell && !$0.isHidden }.count == after.count, "and no cell stays over it: \(strays())")
    content.text = "Text"
    growing.contentConfiguration = content
    full.layoutIfNeeded()
    check(full.indexPathsForVisibleRows == before && strays().isEmpty, "shrunk again, the others are back")

    // Built-in labels that wrap.
    let wrapping = DrawingSource()
    wrapping.make = { table, path in
        let cell = table.dequeueReusableCell(withIdentifier: "c", for: path)
        cell.textLabel?.numberOfLines = 0
        cell.textLabel?.text = path[1] == 0 ? "a\nb\nc" : "a"
        return cell
    }
    let wraps = makeTable(wrapping)
    wraps.layoutIfNeeded()
    check(wraps.rectForRow(at: ip(0, 1)).height == 44 && wraps.rectForRow(at: ip(0, 0)).height > 80, "labels of several lines")

    // Header views.
    let heads = HeaderSource()
    let box = UIView()
    let inside = UIView()
    inside.translatesAutoresizingMaskIntoConstraints = false
    box.addSubview(inside)
    NSLayoutConstraint.activate([inside.topAnchor.constraint(equalTo: box.topAnchor, constant: 5), inside.bottomAnchor.constraint(equalTo: box.bottomAnchor),
                                 inside.leadingAnchor.constraint(equalTo: box.leadingAnchor), inside.trailingAnchor.constraint(equalTo: box.trailingAnchor),
                                 inside.heightAnchor.constraint(equalToConstant: 60)])
    heads.view = box
    let headed = makeTable(heads)
    headed.layoutIfNeeded()
    check(headed.rectForHeader(inSection: 0).height == 65, "a header view's constraints")
    heads.view = UIView()
    headed.reloadData()
    check(headed.rectForHeader(inSection: 0).height == 28, "a header view with nothing to measure")
    let labelled = UITableViewHeaderFooterView(reuseIdentifier: "h")
    labelled.textLabel?.text = "Hi"
    heads.view = labelled
    let groupedHeads = makeTable(heads, .grouped)
    groupedHeads.layoutIfNeeded()
    check(groupedHeads.rectForHeader(inSection: 0).height == 55.5, "a grouped table's first header view with a label")
}

/// The one-point lines in a cell.
private func lines(_ cell: UITableViewCell?) -> [CGRect] {
    guard let cell else { return [] }
    cell.layoutIfNeeded()
    return cell.subviews.filter { $0.frame.height == 1 && $0.alpha > 0 }.map(\.frame)
}

/// A cell's label and separator go by the margins the table gives it, and by its own where they are deeper.
private func runTableCellMarginTests() {
    func found(_ style: UITableView.Style, _ margins: (CGFloat, CGFloat), _ tableInset: UIEdgeInsets? = nil, _ change: @escaping (UITableViewCell) -> Void = { _ in }) -> String {
        let source = DrawingSource()
        source.make = { _, _ in
            let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
            cell.textLabel?.text = "Title"
            change(cell)
            return cell
        }
        let table = makeTable(source, style)
        table.layoutMargins = UIEdgeInsets(top: 0, left: margins.0, bottom: 0, right: margins.1)
        if let tableInset { table.separatorInset = tableInset }
        table.layoutIfNeeded()
        guard let cell = table.cellForRow(at: ip(0, 0)) else { return "no cell" }
        cell.layoutIfNeeded()
        let title = cell.textLabel!.frame, inset = cell.separatorInset
        let line = cell.subviews.filter { $0 !== cell.contentView && $0.frame.height == 1 && $0.frame.minY > 1 }.map(\.frame).first ?? .zero
        return [title.minX, title.maxX, inset.left, inset.right, line.minX, line.maxX].map { "\(Int($0))" }.joined(separator: " ")
    }
    let inset = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 5), deep = UIEdgeInsets(top: 0, left: 60, bottom: 0, right: 5)
    let fifty = UIEdgeInsets(top: 0, left: 50, bottom: 0, right: 50)
    for style in [UITableView.Style.plain, .grouped] {
        let all = [
            found(style, (40, 40)), found(style, (40, 30)), found(style, (2, 2)), found(style, (40, 40), inset), found(style, (40, 40), deep),
            found(style, (40, 40)) { $0.separatorInset = inset }, found(style, (40, 40)) { $0.separatorInset = deep },
            found(style, (40, 40)) { $0.preservesSuperviewLayoutMargins = false }, found(style, (40, 40)) { $0.contentView.preservesSuperviewLayoutMargins = false },
            found(style, (16, 16)) { $0.layoutMargins = fifty }, found(style, (16, 16)) { $0.contentView.layoutMargins = fifty },
            found(style, (40, 40)) { $0.indentationLevel = 2 },
        ]
        check(all == ["40 280 40 40 40 280", "40 290 40 30 40 290", "16 312 16 8 16 312", "40 280 20 5 20 315", "60 280 60 5 60 315",
                      "40 280 20 5 20 315", "60 280 60 5 60 315", "40 312 40 8 40 312", "40 312 40 40 40 280",
                      "50 270 50 50 50 270", "50 270 50 16 50 304", "60 280 40 40 40 280"], "\(style.rawValue): labels and separators go by the margins: \(all)")
    }
}

func runTableSeparatorTests() {
    let source = DrawingSource()
    source.make = { table, path in
        let cell = table.dequeueReusableCell(withIdentifier: "c", for: path)
        cell.textLabel?.text = "Row"
        return cell
    }
    let table = makeTable(source)
    table.layoutIfNeeded()
    let insetLine = CGRect(x: 16, y: 43, width: 296, height: 1)
    check((0..<3).allSatisfy { lines(table.cellForRow(at: ip(0, $0))) == [insetLine] }, "plain separators")
    let cell = table.cellForRow(at: ip(0, 0))!
    check(cell.separatorInset == UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 8), "automatic separator inset")
    check(cell.textLabel?.frame == CGRect(x: 16, y: 0, width: 296, height: 44), "text starts at the separator")
    check(cell.layoutMargins == UIEdgeInsets(top: 15, left: 8, bottom: 15, right: 8), "margins in a table")
    check(cell.backgroundColor == .systemBackground && table.backgroundColor == .systemBackground, "plain backgrounds")
    table.selectRow(at: ip(0, 1), animated: false, scrollPosition: .none)
    check(lines(table.cellForRow(at: ip(0, 1))).isEmpty, "no separator under a selected row")

    // An effect: a vibrant one takes the place of the color, a blur goes over it.
    func line() -> UIView? {
        cell.layoutIfNeeded()
        return cell.subviews.first { $0.frame == insetLine }
    }
    check(table.separatorEffect == nil && line()?.backgroundColor == table.separatorColor, "the color alone at first")
    table.separatorEffect = UIVibrancyEffect(blurEffect: UIBlurEffect(style: .dark))
    check(line()?.backgroundColor == nil && (line()?.subviews.first as? UIVisualEffectView)?.contentView.backgroundColor == .white, "a vibrancy effect over white")
    let blur = UIBlurEffect(style: .light)
    table.separatorEffect = blur
    check(table.separatorEffect === blur && line()?.backgroundColor == table.separatorColor
            && (line()?.subviews.first as? UIVisualEffectView)?.effect == blur, "a blur over the color")
    table.separatorEffect = nil
    check(line()?.subviews.isEmpty == true, "and none again")
    table.separatorStyle = .none
    check(lines(cell).isEmpty && table.rectForRow(at: ip(0, 0)).height == 44, "no separators, the same rows")

    let own = makeTable(source)
    own.separatorInset = UIEdgeInsets(top: 0, left: 30, bottom: 0, right: 10)
    own.layoutIfNeeded()
    let inset = own.cellForRow(at: ip(0, 0))
    check(lines(inset) == [CGRect(x: 30, y: 43, width: 280, height: 1)] && inset?.textLabel?.frame == CGRect(x: 30, y: 0, width: 282, height: 44),
          "a table's separator inset")
    inset?.separatorInset = UIEdgeInsets(top: 0, left: 50, bottom: 0, right: 30)
    check(lines(inset) == [CGRect(x: 50, y: 43, width: 240, height: 1)], "a cell's own")
    inset?.separatorInset = .zero
    check(lines(inset) == [CGRect(x: 0, y: 43, width: 320, height: 1)] && inset?.textLabel?.frame.minX == 8, "none leaves the text at the margin")
    let automatic = makeTable(source)
    automatic.separatorInsetReference = .fromAutomaticInsets
    automatic.separatorInset = UIEdgeInsets(top: 0, left: 30, bottom: 0, right: 10)
    automatic.layoutIfNeeded()
    check(lines(automatic.cellForRow(at: ip(0, 0))) == [CGRect(x: 38, y: 43, width: 264, height: 1)], "from automatic insets")

    let grouped = makeTable(source, .grouped)
    grouped.layoutIfNeeded()
    check(Set(lines(grouped.cellForRow(at: ip(0, 0))).map(\.debugDescription)) == Set([insetLine, CGRect(x: 0, y: 0, width: 320, height: 1)].map(\.debugDescription)),
          "a grouped section's first row")
    check(lines(grouped.cellForRow(at: ip(0, 2))) == [CGRect(x: 0, y: 43, width: 320, height: 1)], "and its last")
    let rounded = makeTable(source, .insetGrouped)
    rounded.layoutIfNeeded()
    check(lines(rounded.cellForRow(at: ip(0, 0))) == [CGRect(x: 16, y: 43, width: 272, height: 1)]
        && lines(rounded.cellForRow(at: ip(0, 2))).isEmpty, "an inset grouped section's rows")
    check(rounded.backgroundColor == .systemGroupedBackground, "grouped background")

    source.headers = ["One"]
    source.footers = ["End"]
    let titled = makeTable(source)
    titled.layoutIfNeeded()
    check(lines(titled.cellForRow(at: ip(0, 2))).isEmpty, "no line before a footer")
}

private final class EditingSource: DrawingSource {
    var style = UITableViewCell.EditingStyle.delete
    var indents = true
    var tapped: [Int] = []
    var commits: [String] = []
    func tableView(_ tableView: UITableView, editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle { style }
    func tableView(_ tableView: UITableView, shouldIndentWhileEditingRowAt indexPath: IndexPath) -> Bool { indents }
    func tableView(_ tableView: UITableView, moveRowAt sourceIndexPath: IndexPath, to destinationIndexPath: IndexPath) {}
    func tableView(_ tableView: UITableView, accessoryButtonTappedForRowWith indexPath: IndexPath) { tapped.append(indexPath[1]) }
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        commits.append("\(editingStyle.rawValue) \(indexPath[1])")
    }
    func tableView(_ tableView: UITableView, willBeginEditingRowAt indexPath: IndexPath) { log.append("begin\(indexPath[1])") }
    func tableView(_ tableView: UITableView, didEndEditingRowAt indexPath: IndexPath?) { log.append("end\(indexPath?[1] ?? -1)") }
}

/// The frames of what a cell draws beside its content view and separators.
private func extras(_ cell: UITableViewCell) -> [CGRect] {
    cell.layoutIfNeeded()
    return cell.subviews.filter { $0 !== cell.contentView && $0.frame.height > 1 }.map(\.frame).sorted { $0.minX < $1.minX }
}

func runTableAccessoryTests() {
    let source = EditingSource()
    source.counts = [4]
    let types: [UITableViewCell.AccessoryType] = [.disclosureIndicator, .detailDisclosureButton, .checkmark, .detailButton]
    source.make = { table, path in
        let cell = table.dequeueReusableCell(withIdentifier: "c", for: path)
        cell.accessoryType = types[path[1]]
        return cell
    }
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
    let table = makeTable(source)
    window.addSubview(table)
    window.makeKeyAndVisible()
    table.layoutIfNeeded()
    let cells = (0..<4).map { table.cellForRow(at: ip(0, $0))! }
    check(extras(cells[0]) == [CGRect(x: 293.5, y: 15, width: 10.5, height: 14)] && cells[0].contentView.frame.width == 293.5, "disclosure indicator")
    check(extras(cells[1]) == [CGRect(x: 260.5, y: 9, width: 26, height: 26), CGRect(x: 293.5, y: 15, width: 10.5, height: 14)]
        && cells[1].contentView.frame.width == 261.5, "detail button and disclosure indicator")
    check(extras(cells[2]) == [CGRect(x: 282.5, y: 13, width: 19, height: 18)] && cells[2].contentView.frame.width == 280, "checkmark")
    check(extras(cells[3]) == [CGRect(x: 279, y: 9, width: 26, height: 26)] && cells[3].contentView.frame.width == 280, "detail button")
    check(cells[2].subviews.compactMap { ($0 as? UIImageView)?.image }.count == 1, "the checkmark is an image")
    let finger = Finger(window, 292, 3 * 44 + 22, at: 9000)
    finger.up(at: 9000.05)
    check(source.tapped == [3] && table.indexPathForSelectedRow == nil, "a detail button tells the delegate and selects nothing")
    cells[2].accessoryType = .none
    check(extras(cells[2]).isEmpty && cells[2].contentView.frame.width == 320, "taken away")

    table.setEditing(true, animated: false)
    table.layoutIfNeeded()
    check(extras(cells[0]) == [CGRect(x: 15, y: 8, width: 26, height: 26)], "a delete control: \(extras(cells[0]))")
    check(cells[0].contentView.frame == CGRect(x: 40, y: 0, width: 280, height: 44) && cells[0].shouldIndentWhileEditing, "the content moves in")
    cells[0].showsReorderControl = true
    check(extras(cells[0]).last == CGRect(x: 277, y: 0, width: 27, height: 44) && cells[0].contentView.frame.width == 237, "a reorder control")
    cells[0].showsReorderControl = false
    source.style = .insert
    table.reloadData()
    table.layoutIfNeeded()
    let insert = Finger(window, 28, 22, at: 9001)
    insert.up(at: 9001.05)
    check(source.commits == ["2 0"], "an insert control commits: \(source.commits)")
    source.style = .none
    source.indents = false
    table.reloadData()
    table.layoutIfNeeded()
    let bare = table.cellForRow(at: ip(0, 0))!
    check(extras(bare).isEmpty && bare.contentView.frame.minX == 0, "no control and no indentation")
    source.indents = true
    table.reloadData()
    table.layoutIfNeeded()
    check(table.cellForRow(at: ip(0, 0))?.contentView.frame.minX == 40, "indented with no control")
    window.isHidden = true

    let alone = UITableViewCell(style: .default, reuseIdentifier: nil)
    alone.textLabel?.text = "x"
    alone.indentationLevel = 3
    alone.layoutIfNeeded()
    check(alone.textLabel?.frame == CGRect(x: 38, y: 0, width: 274, height: 44), "indentation moves the text")
}

private final class SwipeSource: DrawingSource {
    var done: ((Bool) -> Void)?
    var full = true
    var hasLeading = true
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let first = UIContextualAction(style: .destructive, title: "Remove") { [weak self] _, _, done in
            self?.log.append("remove\(indexPath[1])")
            self?.done = done
        }
        let second = UIContextualAction(style: .normal, title: "Flag") { [weak self] _, _, done in
            self?.log.append("flag\(indexPath[1])")
            done(true)
        }
        let configuration = UISwipeActionsConfiguration(actions: [first, second])
        configuration.performsFirstActionWithFullSwipe = full
        return configuration
    }
    func tableView(_ tableView: UITableView, leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        guard hasLeading else { return nil }
        return UISwipeActionsConfiguration(actions: [UIContextualAction(style: .normal, title: "Read") { _, _, done in done(true) }])
    }
    func tableView(_ tableView: UITableView, willBeginEditingRowAt indexPath: IndexPath) { log.append("begin\(indexPath[1])") }
    func tableView(_ tableView: UITableView, didEndEditingRowAt indexPath: IndexPath?) { log.append("end\(indexPath?[1] ?? -1)") }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) { log.append("select\(indexPath[1])") }
}

/// Drags a finger across a window in steps slow enough not to be a flick, and lifts it.
private func swipe(_ window: UIWindow, from x: CGFloat, by distance: CGFloat, y: CGFloat, at time: TimeInterval) {
    let finger = Finger(window, x, y, at: time)
    for step in 1...10 { finger.move(x + distance * CGFloat(step) / 10, y, at: time + Double(step) * 0.2) }
    finger.up(at: time + 2.2)
}

func runTableSwipeTests() {
    let source = SwipeSource()
    source.counts = [20]
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 440))
    let table = makeTable(source, height: 440)
    window.addSubview(table)
    window.makeKeyAndVisible()
    table.layoutIfNeeded()
    source.log = []
    swipe(window, from: 250, by: -100, y: 60, at: 10000)
    let cell = table.cellForRow(at: ip(0, 1))!
    check(source.log == ["begin1"] && cell.showingDeleteConfirmation, "a drag to the left opens the row: \(source.log)")
    let buttons = cell.subviews.flatMap(\.subviews).compactMap { $0 as? UIControl }.map { ($0, $0.convert($0.bounds, to: table)) }
        .filter { $0.1.minX > 100 }.sorted { $0.1.minX > $1.1.minX }
    check(buttons.count == 2 && buttons[0].1.maxX == 320 && buttons[0].0.accessibilityLabel == "Remove" && buttons[1].1.maxX == buttons[0].1.minX
        && buttons[0].1.height == 44, "the first action is nearest the edge")
    check(cell.contentView.convert(CGPoint.zero, to: table).x == -(320 - (buttons.last?.1.minX ?? 0)), "the content moved aside")
    check(cell.frame == CGRect(x: 0, y: 44, width: 320, height: 44), "the cell itself stays")
    if let flag = buttons.last?.1 {
        Finger(window, flag.midX, flag.midY, at: 10010).up(at: 10010.05)
    }
    check(source.log == ["begin1", "flag1", "end1"] && !cell.showingDeleteConfirmation && cell.bounds.origin == .zero,
          "an action runs and its completion closes the row: \(source.log)")

    source.log = []
    swipe(window, from: 300, by: -280, y: 104, at: 10020)
    check(source.log == ["begin2", "remove2"], "a full swipe carries out the first action")
    source.done?(true)
    check(source.log == ["begin2", "remove2", "end2"], "and closes when it is done")
    source.full = false
    source.log = []
    swipe(window, from: 300, by: -280, y: 104, at: 10030)
    check(source.log == ["begin2"], "not when the configuration says no")
    Finger(window, 20, 300, at: 10040).up(at: 10040.05)
    check(source.log == ["begin2", "end2"], "a tap elsewhere only closes the row: \(source.log)")

    source.log = []
    swipe(window, from: 20, by: 60, y: 60, at: 10050)
    check(source.log == ["begin1"] && !cell.showingDeleteConfirmation && cell.bounds.origin.x < 0, "leading actions")
    swipe(window, from: 200, by: -60, y: 60, at: 10060)
    check(source.log == ["begin1", "end1"], "dragged back over")
    source.hasLeading = false
    source.log = []
    swipe(window, from: 20, by: 60, y: 60, at: 10070)
    check(source.log.isEmpty, "no actions, no swipe")
    let up = Finger(window, 160, 400, at: 10080)
    for step in 1...10 { up.move(160, 400 - CGFloat(step) * 10, at: 10080 + Double(step) * 0.2) }
    check(table.contentOffset.y > 50, "a drag down the table still scrolls it")
    up.up(at: 10082.2)
    window.isHidden = true

    // From right to left the actions of the row's end come from the left, as documented.
    let turned = SwipeSource(), third = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 440))
    turned.counts = [3]
    let mirrored = makeTable(turned, height: 440)
    mirrored.semanticContentAttribute = .forceRightToLeft
    third.addSubview(mirrored)
    third.makeKeyAndVisible()
    mirrored.layoutIfNeeded()
    turned.log = []
    swipe(third, from: 70, by: 100, y: 60, at: 10090)
    let row = mirrored.cellForRow(at: ip(0, 1))!
    check(turned.log == ["begin1"] && row.showingDeleteConfirmation && row.bounds.origin.x < 0, "a drag to the right opens a turned row: \(turned.log)")
    let removal = row.subviews.flatMap(\.subviews).first { $0.accessibilityLabel == "Remove" }
    check(removal.map { $0.convert($0.bounds, to: mirrored).minX } == 0, "with the first action at the left edge")
    Finger(third, 250, 20, at: 10095).up(at: 10095.05)
    swipe(third, from: 250, by: -100, y: 60, at: 10096)
    check(!row.showingDeleteConfirmation && row.bounds.origin.x > 0, "and one to the left the leading actions")
    third.isHidden = true

    // With no actions given, a data source that commits edits gets a delete button.
    let editing = EditingSource()
    editing.counts = [3]
    let second = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 440))
    let plain = makeTable(editing, height: 440)
    second.addSubview(plain)
    second.makeKeyAndVisible()
    plain.layoutIfNeeded()
    editing.log = []
    swipe(second, from: 250, by: -60, y: 20, at: 10100)
    Finger(second, 300, 20, at: 10110).up(at: 10110.05)
    check(editing.commits == ["1 0"] && editing.log == ["begin0", "end0"], "a delete button commits: \(editing.commits) \(editing.log)")
    plain.setEditing(true, animated: false)
    plain.layoutIfNeeded()
    editing.commits = []
    Finger(second, 28, 20, at: 10120).up(at: 10120.05)
    check(plain.cellForRow(at: ip(0, 0))?.showingDeleteConfirmation == true && editing.commits.isEmpty, "a delete control asks first")
    Finger(second, 300, 20, at: 10130).up(at: 10130.05)
    check(editing.commits == ["1 0"], "then commits")
    second.isHidden = true
}

// MARK: Reordering

private final class ReorderSource: DrawingSource {
    var rows = [["a", "b", "c", "d", "e"], ["f", "g"]]
    var allowed: ((IndexPath) -> IndexPath)?
    var reloads = false
    var keeps = false
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { rows[section].count }
    func tableView(_ tableView: UITableView, editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle { .none }
    func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool { rows[indexPath[0]][indexPath[1]] != "b" }
    func tableView(_ tableView: UITableView, targetIndexPathForMoveFromRowAt sourceIndexPath: IndexPath, toProposedIndexPath proposed: IndexPath) -> IndexPath {
        log.append("ask\(proposed[0]).\(proposed[1])")
        return allowed?(proposed) ?? proposed
    }
    func tableView(_ tableView: UITableView, moveRowAt source: IndexPath, to target: IndexPath) {
        log.append("move\(source[0]).\(source[1])>\(target[0]).\(target[1])")
        guard !keeps else { return }
        let row = rows[source[0]].remove(at: source[1])
        rows[target[0]].insert(row, at: target[1])
        if reloads { tableView.reloadData() }
    }
}

func runTableReorderTests() {
    let source = ReorderSource()
    source.counts = [5, 2]
    source.make = { [unowned source] table, path in
        let cell = table.dequeueReusableCell(withIdentifier: "c", for: path)
        cell.showsReorderControl = true
        cell.textLabel?.text = source.rows[path[0]][path[1]]
        return cell
    }
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 200))
    let table = makeTable(source, height: 200)
    table.rowHeight = 44
    window.addSubview(table)
    window.makeKeyAndVisible()
    table.setEditing(true, animated: false)
    table.layoutIfNeeded()
    /// Puts a finger on a row's control and drags it by a distance.
    func lift(_ y: CGFloat, by distance: CGFloat, at time: TimeInterval) -> Finger {
        let finger = Finger(window, 290, y, at: time)
        for step in 1...10 { finger.move(290, y + distance * CGFloat(step) / 10, at: time + Double(step) * 0.2) }
        table.layoutIfNeeded()
        return finger
    }
    func text(_ section: Int, _ row: Int) -> String? { table.cellForRow(at: ip(section, row))?.textLabel?.text }

    source.log = []
    let down = lift(22, by: 80, at: 20000)
    let dragged = table.cellForRow(at: ip(0, 0))
    check(source.log == ["ask0.1", "ask0.2"], "the delegate is asked of each place: \(source.log)")
    check(dragged?.frame.minY == 80 && table.cellForRow(at: ip(0, 1))?.frame.minY == 0 && table.cellForRow(at: ip(0, 2))?.frame.minY == 44
        && table.cellForRow(at: ip(0, 3))?.frame.minY == 132, "the row follows the finger and the others make room")
    check(table.contentOffset.y == 0, "the table does not scroll")
    down.up(at: 20003)
    table.layoutIfNeeded()
    check(source.log.last == "move0.0>0.2" && source.log.filter { $0.hasPrefix("move") }.count == 1, "let go, the data source moves it once: \(source.log)")
    check(table.cellForRow(at: ip(0, 2)) === dragged && dragged?.frame.minY == 88 && (0..<4).map { text(0, $0) } == ["b", "c", "a", "d"], "and the cell is in its new place")
    check(table.panGestureRecognizer.isEnabled, "the table can be scrolled again")

    // To another section, where the delegate allows only its first row.
    source.allowed = { $0[0] == 1 ? ip(1, 0) : $0 }
    table.contentOffset.y = 108
    table.layoutIfNeeded()
    source.log = []
    lift(90, by: 84, at: 20010).up(at: 20013)
    table.layoutIfNeeded()
    check(source.log.last == "move0.4>1.0" && source.rows == [["b", "c", "a", "d"], ["e", "f", "g"]], "to another section: \(source.log)")
    check(table.numberOfRows(inSection: 1) == 3 && text(1, 0) == "e", "the table follows")
    source.allowed = nil

    // Nothing moves when the row is let go where it was, or the touch is cancelled.
    table.contentOffset.y = 0
    table.layoutIfNeeded()
    source.log = []
    lift(66, by: 15, at: 20020).up(at: 20023)
    lift(66, by: 60, at: 20030).cancel(at: 20033)
    table.layoutIfNeeded()
    check(!source.log.contains { $0.hasPrefix("move") } && table.cellForRow(at: ip(0, 1))?.frame.minY == 44, "nothing moves otherwise: \(source.log)")
    check(table.cellForRow(at: ip(0, 0))?.subviews.contains { $0.frame.width == 27 } == false, "a row that cannot move has no control")

    // A data source that reloads the table, and one that moves nothing.
    source.reloads = true
    lift(66, by: 50, at: 20040).up(at: 20043)
    table.layoutIfNeeded()
    check((0..<4).map { text(0, $0) } == ["b", "a", "c", "d"], "reloading while told shows the new order")
    source.reloads = false
    source.keeps = true
    table.contentOffset.y = 64
    table.layoutIfNeeded()
    lift(90, by: 60, at: 20050).up(at: 20053)
    table.layoutIfNeeded()
    check(table.numberOfRows(inSection: 0) == 4 && table.numberOfRows(inSection: 1) == 3 && text(0, 3) == "d", "a data source that does not move it has the last word")
    window.isHidden = true
}

// MARK: What an open row keeps

func runOpenRowReleaseTests() {
    weak var row: UITableViewCell?
    weak var list: UITableView?
    autoreleasepool {
        let source = SwipeSource()
        source.counts = [20]
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 440))
        let table = makeTable(source, height: 440)
        window.addSubview(table)
        window.makeKeyAndVisible()
        table.layoutIfNeeded()
        swipe(window, from: 250, by: -100, y: 60, at: 21000)
        row = table.cellForRow(at: ip(0, 1))
        list = table
        check(row?.showingDeleteConfirmation == true, "a row is open")
        table.removeFromSuperview()
        window.isHidden = true
    }
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.4))
    check(list == nil && row == nil, "a table goes away with its open row")
}
