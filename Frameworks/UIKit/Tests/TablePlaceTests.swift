import Foundation
import UIKit

// Where a table puts its rows, their contents and its content as its width, its safe area and its rows change. Every expected
// line was written by the same code over the system's UIKit on Mac Catalyst 27.0.

@MainActor func readableGuideLines(_ window: UIWindow) -> [String] {
    var lines: [String] = []
    for (left, right) in [(0, 0), (20, 20), (50, 0)] as [(CGFloat, CGFloat)] {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
        window.rootViewController!.view.addSubview(view)
        view.layoutMargins = UIEdgeInsets(top: 8, left: left, bottom: 8, right: right)
        var line = "margins \(figure(left)) \(figure(right)):"
        for width in [600, 1008, 1009, 1010, 1200] as [CGFloat] {
            view.frame.size.width = width
            view.layoutIfNeeded()
            line += " " + span(view.readableContentGuide.layoutFrame)
        }
        lines.append(line)
        view.removeFromSuperview()
    }
    return lines
}

@MainActor func tableRow(_ table: UITableView) -> String {
    table.superview?.layoutIfNeeded()
    table.layoutIfNeeded()
    let cell = table.visibleCells[0]
    var line = "table \(sides(table.layoutMargins)) cell \(span(cell.convert(cell.bounds, to: table))) \(sides(cell.layoutMargins)) content \(span(cell.contentView.frame)) \(sides(cell.contentView.layoutMargins)) line \(sides(cell.separatorInset))"
    if let accessory = cell.accessoryView { line += " accessory \(span(accessory.frame))" }
    return line
}

@MainActor func accessoryRow() -> UITableViewCell {
    let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
    cell.accessoryView = UIView(frame: CGRect(x: 0, y: 0, width: 24, height: 24))
    return cell
}

@MainActor func tableReadableLines(_ window: UIWindow) -> [String] {
    var lines: [String] = []
    for style in [UITableView.Style.plain, .grouped, .insetGrouped] {
        for (left, right, mirrored) in [(0, 0, false), (30, 50, false), (30, 50, true)] as [(CGFloat, CGFloat, Bool)] {
            // A wide table that gets its safe area as it is made keeps margins of before it; the steps below settle those.
            for width in left == 0 ? [600, 1100] : [600] as [CGFloat] {
                let source = PlaceRows(), table = UITableView(frame: .zero, style: style)
                source.make = { _ in accessoryRow() }
                table.dataSource = source
                table.cellLayoutMarginsFollowReadableWidth = true
                let host = placed(table, in: window, width: width, left: left, right: right, mirrored: mirrored)
                lines.append("\(style.rawValue) \(figure(width)) \(figure(left)) \(mirrored): " + tableRow(table))
                takeAway(host)
            }
        }
        // One table through changes of width, safe area and margins.
        let source = PlaceRows(), table = UITableView(frame: .zero, style: style)
        source.make = { _ in accessoryRow() }
        table.dataSource = source
        let host = placed(table, in: window, width: 1100)
        func line(_ name: String) { lines.append("\(style.rawValue) \(name): " + tableRow(table)) }
        table.cellLayoutMarginsFollowReadableWidth = true
        line("follows")
        host.view.frame.size.width = 600
        line("narrow")
        host.view.frame.size.width = 1200
        line("wide")
        host.additionalSafeAreaInsets = UIEdgeInsets(top: 0, left: 30, bottom: 0, right: 50)
        line("safe area")
        table.cellLayoutMarginsFollowReadableWidth = false
        line("as it was")
        takeAway(host)
    }
    return lines
}

@MainActor func tableSafeAreaLines(_ window: UIWindow) -> [String] {
    var lines: [String] = []
    for style in [UITableView.Style.plain, .grouped, .insetGrouped] {
        for insets in [true, false] {
            for (left, right, mirrored) in [(30, 50, false), (30, 50, true), (59, 0, false)] as [(CGFloat, CGFloat, Bool)] {
                let source = PlaceRows(), table = UITableView(frame: .zero, style: style)
                source.make = { _ in accessoryRow() }
                table.dataSource = source
                table.insetsContentViewsToSafeArea = insets
                let host = placed(table, in: window, width: 600, left: left, right: right, mirrored: mirrored)
                lines.append("\(style.rawValue) \(insets) \(figure(left)) \(mirrored): " + tableRow(table))
                if insets, left == 30 {
                    table.isEditing = true
                    lines.append("   editing: " + tableRow(table))
                }
                takeAway(host)
            }
        }
    }
    return lines
}

@MainActor func headerSafeAreaLines(_ window: UIWindow) -> [String] {
    var lines: [String] = []
    for style in [UITableView.Style.plain, .grouped, .insetGrouped] {
        for insets in [true, false] {
            for (left, right, mirrored) in [(30, 50, false), (30, 50, true), (59, 0, false)] as [(CGFloat, CGFloat, Bool)] {
                let source = PlaceRows(), table = UITableView(frame: .zero, style: style)
                source.header = 30
                table.dataSource = source
                table.delegate = source
                table.insetsContentViewsToSafeArea = insets
                let host = placed(table, in: window, width: 500, left: left, right: right, mirrored: mirrored), header = table.headerView(forSection: 0)!
                lines.append("\(style.rawValue) \(insets) \(figure(left)) \(mirrored): \(span(header.frame)) \(sides(header.layoutMargins)) content \(span(header.contentView.frame)) \(sides(header.contentView.layoutMargins))")
                takeAway(host)
            }
        }
    }
    return lines
}

@MainActor func tableScrollLines(_ window: UIWindow) -> [String] {
    var lines: [String] = []
    for style in [UITableView.Style.plain, .grouped] {
        let source = PlaceRows(), table = UITableView(frame: CGRect(x: 0, y: 0, width: 300, height: 400), style: style)
        source.counts = [20, 20]
        (source.header, source.footer) = (40, 30)
        table.rowHeight = 50
        // No estimates, so that nothing moves as it comes into view.
        (table.estimatedSectionHeaderHeight, table.estimatedSectionFooterHeight) = (0, 0)
        table.dataSource = source
        table.delegate = source
        window.rootViewController!.view.addSubview(table)
        for (name, position) in [("top", UITableView.ScrollPosition.top), ("middle", .middle), ("bottom", .bottom), ("none", .none)] {
            var line = "\(style.rawValue) \(name):"
            for path in [at(0, 10), at(1, 19), at(1, 0), at(0, 19), at(0, 3), at(1, 8)] {
                table.scrollToRow(at: path, at: position, animated: false)
                line += " " + figure(table.rectForRow(at: path).minY - table.contentOffset.y)
            }
            lines.append(line)
        }
        var line = "\(style.rawValue) rectangle:"
        for path in [at(0, 10), at(1, 19), at(1, 0), at(0, 3)] {
            table.scrollRectToVisible(table.rectForRow(at: path), animated: false)
            line += " " + figure(table.rectForRow(at: path).minY - table.contentOffset.y)
        }
        lines.append(line)
        table.removeFromSuperview()
    }
    for separators in [UITableViewCell.SeparatorStyle.singleLine, .none] {
        let source = PlaceRows(), table = UITableView(frame: CGRect(x: 0, y: 0, width: 300, height: 400))
        source.counts = [2]
        source.make = { $0[1] == 0 ? TallCell(60) : UITableViewCell() }
        table.separatorStyle = separators
        table.dataSource = source
        window.rootViewController!.view.addSubview(table)
        table.layoutIfNeeded()
        let fitted = table.cellForRow(at: at(0, 0))!.systemLayoutSizeFitting(CGSize(width: 300, height: 0), withHorizontalFittingPriority: .required,
                                                                            verticalFittingPriority: .fittingSizeLevel)
        lines.append("separators \(separators.rawValue): rows \(figure(table.rectForRow(at: at(0, 0)).height)) \(figure(table.rectForRow(at: at(0, 1)).height)) fits \(figure(fitted.height))")
        table.removeFromSuperview()
    }
    lines.append("no table: " + figure(TallCell(60).systemLayoutSizeFitting(CGSize(width: 300, height: 0), withHorizontalFittingPriority: .required,
                                                                          verticalFittingPriority: .fittingSizeLevel).height))
    return lines
}

@MainActor func tableUpdateLines(_ window: UIWindow) -> [String] {
    var lines: [String] = []
    for fixed in [true, false] {
        for start in [0, 20, 200] as [CGFloat] {
            let source = PlaceRows(), table = UITableView(frame: CGRect(x: 0, y: 0, width: 300, height: 400))
            var names = Array(0..<30)
            source.counts = [30]
            source.make = { path in
                let cell = fixed ? UITableViewCell() : TallCell(names[path[1]] % 2 == 0 ? 69 : 89)
                cell.tag = names[path[1]]
                return cell
            }
            if fixed { table.rowHeight = 50 }
            table.dataSource = source
            window.rootViewController!.view.addSubview(table)
            table.layoutIfNeeded()
            table.contentOffset.y = start
            var animated = true
            // The first row whose top is on show, and where that is.
            func shown() -> String {
                table.layoutIfNeeded()
                let cell = table.visibleCells.first { $0.frame.minY >= table.contentOffset.y }!
                return "\(cell.tag)@\(figure(cell.frame.minY - table.contentOffset.y))"
            }
            var line = "\(fixed) \(figure(start)): \(shown())"
            func change(_ name: String, _ body: () -> Void) {
                if animated { body() } else { UIView.performWithoutAnimation(body) }
                source.counts = [names.count]
                line += " \(name) \(shown())"
            }
            change("add") { names.insert(contentsOf: [100, 101], at: 0); source.counts = [32]; table.insertRows(at: [at(0, 0), at(0, 1)], with: .none) }
            change("delete") { names.removeFirst(2); source.counts = [30]; table.deleteRows(at: [at(0, 0), at(0, 1)], with: .none) }
            change("reload") { table.reloadRows(at: [at(0, 3)], with: .none) }
            change("add at the end") { names.append(102); source.counts = [31]; table.insertRows(at: [at(0, 30)], with: .none) }
            animated = false
            change("without animation") { names.insert(contentsOf: [103, 104], at: 0); source.counts = [33]; table.insertRows(at: [at(0, 0), at(0, 1)], with: .none) }
            line += " of \(figure(table.contentOffset.y))"
            lines.append(line)
            table.removeFromSuperview()
        }
    }
    return lines
}

/// Rows of two heights, in cells that size themselves or with given or estimated heights.
final class SizedRows: NSObject, UITableViewDataSource, UITableViewDelegate {
    enum Way: CaseIterable { case automatic, estimate, given, delegate, delegateEstimate, text }
    var names = Array(0..<30), way = Way.automatic
    override func responds(to selector: Selector!) -> Bool {
        if selector == #selector(UITableViewDelegate.tableView(_:heightForRowAt:)) { return way == .delegate }
        if selector == #selector(UITableViewDelegate.tableView(_:estimatedHeightForRowAt:)) { return way == .delegateEstimate }
        return super.responds(to: selector)
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { names.count }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = way == .text ? UITableViewCell() : TallCell(names[indexPath[1]] % 2 == 0 ? 69 : 89)
        if way == .text { cell.textLabel?.text = "\(names[indexPath[1]])" }
        cell.tag = names[indexPath[1]]
        return cell
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { names[indexPath[1]] % 2 == 0 ? 69 : 89 }
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat { 60 }
}

@MainActor func tableAnchorLines(_ window: UIWindow) -> [String] {
    SizedRows.Way.allCases.map { way in
        var line = "\(way):"
        for offset in [10, 20, 60, 80, 120] as [CGFloat] {
            let source = SizedRows(), table = UITableView(frame: CGRect(x: 0, y: 0, width: 300, height: 400))
            source.way = way
            if way == .estimate { table.estimatedRowHeight = 50 }
            if way == .given { (table.rowHeight, table.estimatedRowHeight) = (60, 0) }
            table.dataSource = source
            table.delegate = source
            window.rootViewController!.view.addSubview(table)
            table.layoutIfNeeded()
            table.contentOffset.y = offset
            func shown() -> String {
                table.layoutIfNeeded()
                let cell = table.visibleCells.first { $0.frame.minY >= table.contentOffset.y }!
                return "\(cell.tag)@\(figure(cell.frame.minY - table.contentOffset.y))"
            }
            line += " " + shown()
            source.names.insert(contentsOf: [100, 101], at: 0)
            table.insertRows(at: [at(0, 0), at(0, 1)], with: .none)
            line += " " + shown()
            source.names.removeFirst(2)
            table.deleteRows(at: [at(0, 0), at(0, 1)], with: .none)
            line += " " + shown()
            table.removeFromSuperview()
        }
        return line
    }
}

/// Headers and footers with titles, views or given heights, each where there is one.
final class EndRows: NSObject, UITableViewDataSource, UITableViewDelegate {
    var title: String?, view: (() -> UIView?)?, footerView: (() -> UIView?)?, header: CGFloat?, footer: CGFloat?
    override func responds(to selector: Selector!) -> Bool {
        if selector == #selector(UITableViewDelegate.tableView(_:heightForHeaderInSection:)) { return header != nil }
        if selector == #selector(UITableViewDelegate.tableView(_:heightForFooterInSection:)) { return footer != nil }
        if selector == #selector(UITableViewDelegate.tableView(_:viewForHeaderInSection:)) { return view != nil }
        if selector == #selector(UITableViewDelegate.tableView(_:viewForFooterInSection:)) { return footerView != nil }
        return super.responds(to: selector)
    }
    func numberOfSections(in tableView: UITableView) -> Int { 2 }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 2 }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell { UITableViewCell() }
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? { title }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat { header! }
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat { footer! }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? { section == 0 ? view!() : nil }
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? { section == 0 ? footerView!() : nil }
}

@MainActor func tableEndLines(_ window: UIWindow) -> [String] {
    var lines: [String] = []
    for style in [UITableView.Style.plain, .grouped] {
        for estimated in [true, false] {
            func line(_ name: String, _ set: (EndRows, UITableView) -> Void) {
                let source = EndRows(), table = UITableView(frame: CGRect(x: 0, y: 0, width: 320, height: 480), style: style)
                if !estimated { (table.estimatedSectionHeaderHeight, table.estimatedSectionFooterHeight) = (0, 0) }
                table.rowHeight = 50
                set(source, table)
                table.dataSource = source
                table.delegate = source
                window.rootViewController!.view.addSubview(table)
                table.layoutIfNeeded()
                lines.append("\(style.rawValue) \(estimated) \(name): \(figure(table.rectForRow(at: at(0, 0)).minY)) \(figure(table.rectForRow(at: at(1, 0)).minY)) \(table.tableFooterView.map { figure($0.frame.minY) } ?? "-") \(figure(table.contentSize.height)) view \(table.headerView(forSection: 0) != nil)")
                table.removeFromSuperview()
            }
            func strip(_ height: CGFloat) -> UIView { UIView(frame: CGRect(x: 0, y: 0, width: 10, height: height)) }
            line("nothing") { _, _ in }
            line("table header") { $1.tableHeaderView = strip(30) }
            line("low table header") { $1.tableHeaderView = strip(0.01) }
            line("empty table header") { $1.tableHeaderView = strip(0) }
            line("table footer") { $1.tableFooterView = strip(25) }
            line("empty table footer") { $1.tableFooterView = strip(0) }
            line("both") { $1.tableHeaderView = strip(30); $1.tableFooterView = strip(25) }
            line("no header height") { source, _ in source.header = 0 }
            line("a header height alone") { source, _ in source.header = 30 }
            line("a footer height alone") { source, _ in source.footer = 30 }
            line("heights on the table alone") { $1.sectionHeaderHeight = 30; $1.sectionFooterHeight = 30 }
            line("no views") { source, _ in (source.view, source.footerView) = ({ nil }, { nil }) }
            line("no views, heights") { source, _ in (source.view, source.footerView, source.header, source.footer) = ({ nil }, { nil }, 30, 25) }
            line("no views, slight heights") { source, _ in (source.view, source.footerView, source.header, source.footer) = ({ nil }, { nil }, 0.01, 0.01) }
            line("a title and a height") { source, _ in (source.title, source.header) = ("T", 30) }
            line("no footer height") { source, _ in source.footer = 0 }
            line("no heights on the table") { $1.sectionHeaderHeight = 0; $1.sectionFooterHeight = 0 }
            if estimated {
                line("a title without a height") { source, _ in (source.title, source.header) = ("T", 0) }
                line("a view without a height") { source, _ in (source.view, source.header) = ({ UIView() }, 0) }
            } else {
                line("a view") { source, _ in source.view = { UIView() } }
                line("a title") { source, _ in source.title = "T" }
                line("a title without a height") { source, _ in (source.title, source.header) = ("T", 0) }
            }
        }
    }
    return lines
}

@MainActor func fillerLines(_ window: UIWindow) -> [String] {
    var lines: [String] = []
    for style in [UITableView.Style.plain, .grouped] {
        for (name, height, row) in [("none", 0, -1), ("given", 30, -1), ("automatic", UITableView.automaticDimension, -1), ("rows", UITableView.automaticDimension, 60),
                                    ("footer", 30, -1), ("no separators", 30, -1)] as [(String, CGFloat, CGFloat)] {
            let source = PlaceRows(), table = UITableView(frame: CGRect(x: 0, y: 0, width: 300, height: 400), style: style)
            source.counts = [3]
            table.rowHeight = row
            table.fillerRowHeight = height
            if name == "footer" { table.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 20)) }
            if name == "no separators" { table.separatorStyle = .none }
            table.dataSource = source
            window.rootViewController!.view.addSubview(table)
            table.layoutIfNeeded()
            let thin = table.subviews.filter { !($0 is UITableViewCell) && $0.frame.height <= 1 && $0.frame.width > 100 && $0.frame.minY < 400 }.map(\.frame).sorted { $0.minY < $1.minY }
            lines.append("\(style.rawValue) \(name): \(figure(table.fillerRowHeight)) \(figure(table.contentSize.height)) \(thin.count) \(thin.first.map { span($0) + " at \(figure($0.minY))" } ?? "-")")
            table.removeFromSuperview()
        }
    }
    return lines
}

/// The lines of the empty rows of a table that runs from right to left, by its separator inset and its safe area.
@MainActor func mirroredFillerLines(_ window: UIWindow) -> [String] {
    var lines: [String] = []
    for mirrored in [false, true] {
        for (name, inset) in [("automatic", nil), ("40|5", UIEdgeInsets(top: 0, left: 40, bottom: 0, right: 5))] as [(String, UIEdgeInsets?)] {
            for (left, right) in [(0, 0), (0, 59), (59, 0)] as [(CGFloat, CGFloat)] {
                let source = PlaceRows(), table = UITableView(frame: .zero, style: .plain)
                table.fillerRowHeight = 60
                if let inset { table.separatorInset = inset }
                table.dataSource = source
                let host = placed(table, in: window, width: 300, left: left, right: right, mirrored: mirrored)
                let thin = table.subviews.filter { !($0 is UITableViewCell) && $0.frame.height <= 1 && $0.frame.width > 100 }.map(\.frame)
                lines.append("\(mirrored) \(name) \(figure(left))|\(figure(right)): \(Set(thin.map(span)).sorted().joined(separator: " "))")
                takeAway(host)
            }
        }
    }
    return lines
}

/// The margins of a controller's table, which has no size as it is made, once it is given one and goes on show.
@MainActor func controllerTableLines(_ window: UIWindow) -> [String] {
    var lines = ["made: \(UITableViewController(style: .plain).tableView.frame.size == .zero) \(UICollectionViewController(collectionViewLayout: UICollectionViewFlowLayout()).collectionView.frame.size == .zero)"]
    for style in [UITableView.Style.plain, .grouped, .insetGrouped] {
        for (first, then) in [(390, 390), (600, 390), (390, 600), (1000, 390)] as [(CGFloat, CGFloat)] {
            let controller = UITableViewController(style: style), source = PlaceRows(), table = controller.tableView!
            table.dataSource = source
            table.frame = CGRect(x: 0, y: 0, width: first, height: 400)
            window.rootViewController!.addChild(controller)
            window.rootViewController!.view.addSubview(table)
            controller.didMove(toParent: window.rootViewController)
            table.frame.size.width = then
            table.layoutIfNeeded()
            lines.append("\(style.rawValue) \(figure(first)) \(figure(then)): table \(sides(table.layoutMargins)) cell \(sides(table.visibleCells[0].layoutMargins)) \(span(table.visibleCells[0].contentView.frame))")
            table.removeFromSuperview()
            controller.removeFromParent()
        }
    }
    return lines
}

@MainActor func runReadableGuideTests() {
    let window = placeWindow()
    checkPlaces(readableGuideLines(window), [
        "margins 0 0: 0+600 0+1008 44.5+920 45+920 140+920",
        "margins 20 20: 20+560 20+968 44.5+920 45+920 140+920",
        "margins 50 0: 50+550 50+958 72.5+914.5 72.5+915 165+920",
    ])
    window.isHidden = true
}

@MainActor func runTableReadableWidthTests() {
    let window = placeWindow()
    checkPlaces(tableReadableLines(window), [
        "0 600 0 false: table 20|20 cell 0+600 20|20 content 0+556 20|8 line 20|20 accessory 556+24",
        "0 1100 0 false: table 90|90 cell 0+1100 90|90 content 0+986 90|8 line 90|90 accessory 986+24",
        "0 600 30 false: table 50|70 cell 0+600 50|70 content 30+476 20|8 line 50|70 accessory 506+24",
        "0 600 30 true: table 50|70 cell 0+600 50|70 content 74+476 8|20 line 70|50 accessory 50+24",
        "0 follows: table 90|90 cell 0+1100 90|90 content 0+986 90|8 line 90|90 accessory 986+24",
        "0 narrow: table 20|20 cell 0+600 20|20 content 0+556 20|8 line 20|20 accessory 556+24",
        "0 wide: table 140|140 cell 0+1200 140|140 content 0+1036 140|8 line 140|140 accessory 1036+24",
        "0 safe area: table 130|150 cell 0+1200 130|150 content 30+996 100|8 line 130|150 accessory 1026+24",
        "0 as it was: table 50|70 cell 0+1200 50|70 content 30+1076 20|8 line 50|70 accessory 1106+24",
        "1 600 0 false: table 20|20 cell 0+600 20|20 content 0+556 20|8 line 20|20 accessory 556+24",
        "1 1100 0 false: table 90|90 cell 0+1100 90|90 content 0+986 90|8 line 90|90 accessory 986+24",
        "1 600 30 false: table 50|70 cell 0+600 50|70 content 30+476 20|8 line 50|70 accessory 506+24",
        "1 600 30 true: table 50|70 cell 0+600 50|70 content 74+476 8|20 line 70|50 accessory 50+24",
        "1 follows: table 90|90 cell 0+1100 90|90 content 0+986 90|8 line 90|90 accessory 986+24",
        "1 narrow: table 20|20 cell 0+600 20|20 content 0+556 20|8 line 20|20 accessory 556+24",
        "1 wide: table 140|140 cell 0+1200 140|140 content 0+1036 140|8 line 140|140 accessory 1036+24",
        "1 safe area: table 130|150 cell 0+1200 130|150 content 30+996 100|8 line 130|150 accessory 1026+24",
        "1 as it was: table 50|70 cell 0+1200 50|70 content 30+1076 20|8 line 50|70 accessory 1106+24",
        "2 600 0 false: table 20|20 cell 20+560 20|20 content 0+516 20|8 line 20|20 accessory 516+24",
        "2 1100 0 false: table 90|90 cell 90+920 20|20 content 0+876 20|8 line 20|20 accessory 876+24",
        "2 600 30 false: table 50|70 cell 50+480 16|16 content 0+440 16|8 line 16|16 accessory 440+24",
        "2 600 30 true: table 50|70 cell 50+480 16|16 content 40+440 8|16 line 16|16 accessory 16+24",
        "2 follows: table 90|90 cell 90+920 20|20 content 0+876 20|8 line 20|20 accessory 876+24",
        "2 narrow: table 20|20 cell 20+560 20|20 content 0+516 20|8 line 20|20 accessory 516+24",
        "2 wide: table 140|140 cell 140+920 20|20 content 0+876 20|8 line 20|20 accessory 876+24",
        "2 safe area: table 130|150 cell 130+920 16|16 content 0+880 16|8 line 16|16 accessory 880+24",
        "2 as it was: table 50|70 cell 50+1080 16|16 content 0+1040 16|8 line 16|16 accessory 1040+24",
    ])
    window.isHidden = true
}

@MainActor func runTableSafeAreaTests() {
    let window = placeWindow()
    checkPlaces(tableSafeAreaLines(window), [
        "0 true 30 false: table 50|70 cell 0+600 50|70 content 30+476 20|8 line 50|70 accessory 506+24",
        "   editing: table 50|70 cell 0+600 50|70 content 74+476 16|20 line 50|70 accessory 506+24",
        "0 true 30 true: table 50|70 cell 0+600 50|70 content 74+476 8|20 line 70|50 accessory 50+24",
        "   editing: table 50|70 cell 0+600 50|70 content 30+476 20|16 line 70|50 accessory 50+24",
        "0 true 59 false: table 79|20 cell 0+600 79|20 content 59+497 20|8 line 79|20 accessory 556+24",
        "0 false 30 false: table 50|70 cell 0+600 50|70 content 0+506 50|8 line 50|70 accessory 506+24",
        "0 false 30 true: table 50|70 cell 0+600 50|70 content 74+526 8|70 line 70|50 accessory 50+24",
        "0 false 59 false: table 79|20 cell 0+600 79|20 content 0+556 79|8 line 79|20 accessory 556+24",
        "1 true 30 false: table 50|70 cell 0+600 50|70 content 30+476 20|8 line 50|70 accessory 506+24",
        "   editing: table 50|70 cell 0+600 50|70 content 74+476 16|20 line 50|70 accessory 506+24",
        "1 true 30 true: table 50|70 cell 0+600 50|70 content 74+476 8|20 line 70|50 accessory 50+24",
        "   editing: table 50|70 cell 0+600 50|70 content 30+476 20|16 line 70|50 accessory 50+24",
        "1 true 59 false: table 79|20 cell 0+600 79|20 content 59+497 20|8 line 79|20 accessory 556+24",
        "1 false 30 false: table 50|70 cell 0+600 50|70 content 0+506 50|8 line 50|70 accessory 506+24",
        "1 false 30 true: table 50|70 cell 0+600 50|70 content 74+526 8|70 line 70|50 accessory 50+24",
        "1 false 59 false: table 79|20 cell 0+600 79|20 content 0+556 79|8 line 79|20 accessory 556+24",
        "2 true 30 false: table 50|70 cell 50+480 16|16 content 0+440 16|8 line 16|16 accessory 440+24",
        "   editing: table 50|70 cell 50+480 16|16 content 40+440 16|16 line 16|16 accessory 440+24",
        "2 true 30 true: table 50|70 cell 50+480 16|16 content 40+440 8|16 line 16|16 accessory 16+24",
        "   editing: table 50|70 cell 50+480 16|16 content 0+440 16|16 line 16|16 accessory 16+24",
        "2 true 59 false: table 79|20 cell 79+501 20|20 content 0+457 20|8 line 20|20 accessory 457+24",
        "2 false 30 false: table 50|70 cell 50+480 16|16 content 0+440 16|8 line 16|16 accessory 440+24",
        "2 false 30 true: table 50|70 cell 50+480 16|16 content 40+440 8|16 line 16|16 accessory 16+24",
        "2 false 59 false: table 79|20 cell 79+501 20|20 content 0+457 20|8 line 20|20 accessory 457+24",
    ])
    window.isHidden = true
}

@MainActor func runHeaderSafeAreaTests() {
    let window = placeWindow()
    checkPlaces(headerSafeAreaLines(window), [
        "0 true 30 false: 0+500 50|70 content 30+420 20|20",
        "0 true 30 true: 0+500 50|70 content 30+420 20|20",
        "0 true 59 false: 0+500 79|20 content 59+441 20|20",
        "0 false 30 false: 0+500 50|70 content 0+500 50|70",
        "0 false 30 true: 0+500 50|70 content 0+500 50|70",
        "0 false 59 false: 0+500 79|20 content 0+500 79|20",
        "1 true 30 false: 0+500 50|70 content 30+420 20|20",
        "1 true 30 true: 0+500 50|70 content 30+420 20|20",
        "1 true 59 false: 0+500 79|20 content 59+441 20|20",
        "1 false 30 false: 0+500 50|70 content 0+500 50|70",
        "1 false 30 true: 0+500 50|70 content 0+500 50|70",
        "1 false 59 false: 0+500 79|20 content 0+500 79|20",
        "2 true 30 false: 0+500 66|86 content 50+380 16|16",
        "2 true 30 true: 0+500 66|86 content 50+380 16|16",
        "2 true 59 false: 0+500 99|40 content 79+401 20|20",
        "2 false 30 false: 0+500 66|86 content 50+380 16|16",
        "2 false 30 true: 0+500 66|86 content 50+380 16|16",
        "2 false 59 false: 0+500 99|40 content 79+401 20|20",
    ])
    window.isHidden = true
}

@MainActor func runTableScrollPlaceTests() {
    let window = placeWindow()
    checkPlaces(tableScrollLines(window), [
        "0 top: 40 320 40 40 40 40",
        "0 middle: 175 320 175 175 175 175",
        "0 bottom: 320 320 320 320 212 320",
        "0 none: 40 320 40 40 40 320",
        "0 rectangle: 0 350 0 0",
        "1 top: 0 300 40 0 0 0",
        "1 middle: 175 300 175 175 175 175",
        "1 bottom: 350 320 350 320 190 350",
        "1 none: 0 320 40 0 0 350",
        "1 rectangle: 0 350 0 0",
        "separators 1: rows 61 44 fits 61",
        "separators 0: rows 60 44 fits 60",
        "no table: 61",
    ])
    window.isHidden = true
}

@MainActor func runTableUpdatePlaceTests() {
    let window = placeWindow()
    checkPlaces(tableUpdateLines(window), [
        "true 0: 0@0 add 100@0 delete 0@0 reload 0@0 add at the end 0@0 without animation 103@0 of 0",
        "true 20: 1@30 add 101@30 delete 1@30 reload 1@30 add at the end 1@30 without animation 104@30 of 20",
        "true 200: 4@0 add 4@0 delete 4@0 reload 4@0 add at the end 4@0 without animation 2@0 of 200",
        "false 0: 0@0 add 100@0 delete 0@0 reload 0@0 add at the end 0@0 without animation 103@0 of 0",
        "false 20: 1@50 add 101@50 delete 1@50 reload 1@50 add at the end 1@50 without animation 104@70 of 20",
        "false 200: 3@30 add 3@30 delete 3@30 reload 3@30 add at the end 3@30 without animation 1@30 of 200",
    ])
    checkPlaces(tableAnchorLines(window), [
        "automatic: 1@60 101@60 1@60 1@50 101@50 1@50 1@10 101@10 1@10 2@80 2@80 2@80 2@40 2@40 2@40",
        "estimate: 1@60 1@60 1@60 1@50 1@50 1@50 1@10 1@10 1@10 2@80 2@80 2@80 2@40 2@40 2@40",
        "given: 1@50 101@50 1@50 1@40 101@40 1@40 1@0 1@0 1@0 2@40 2@40 2@40 2@0 2@0 2@0",
        "delegate: 1@59 101@59 1@59 1@49 101@49 1@49 1@9 101@9 1@9 2@78 2@78 2@78 2@38 2@38 2@38",
        "delegateEstimate: 1@60 1@60 1@60 1@50 1@50 1@50 1@10 1@10 1@10 2@80 2@80 2@80 2@40 2@40 2@40",
        "text: 1@34 101@34 1@34 1@24 101@24 1@24 2@28 2@28 2@28 2@8 2@8 2@8 3@12 3@12 3@12",
    ])
    window.isHidden = true
}

@MainActor func runTableEndTests() {
    let window = placeWindow()
    checkPlaces(tableEndLines(window), [
        "0 true nothing: 0 100 - 200 view false",
        "0 true table header: 30 130 - 230 view false",
        "0 true low table header: 0.01 100.01 - 200.01 view false",
        "0 true empty table header: 0 100 - 200 view false",
        "0 true table footer: 0 100 200 225 view false",
        "0 true empty table footer: 0 100 200 200 view false",
        "0 true both: 30 130 230 255 view false",
        "0 true no header height: 0 100 - 200 view false",
        "0 true a header height alone: 0 100 - 200 view false",
        "0 true a footer height alone: 0 100 - 200 view false",
        "0 true heights on the table alone: 0 100 - 200 view false",
        "0 true no views: 42 198 - 312 view true",
        "0 true no views, heights: 52 229 - 354 view true",
        "0 true no views, slight heights: 22.01 144.03 - 244.04 view true",
        "0 true a title and a height: 52 204 - 304 view true",
        "0 true no footer height: 0 100 - 200 view false",
        "0 true no heights on the table: 0 100 - 200 view false",
        "0 true a title without a height: 22 144 - 244 view false",
        "0 true a view without a height: 22 144 - 244 view false",
        "0 false nothing: 0 100 - 200 view false",
        "0 false table header: 30 130 - 230 view false",
        "0 false low table header: 0.01 100.01 - 200.01 view false",
        "0 false empty table header: 0 100 - 200 view false",
        "0 false table footer: 0 100 200 225 view false",
        "0 false empty table footer: 0 100 200 200 view false",
        "0 false both: 30 130 230 255 view false",
        "0 false no header height: 0 100 - 200 view false",
        "0 false a header height alone: 52 204 - 304 view true",
        "0 false a footer height alone: 0 130 - 260 view false",
        "0 false heights on the table alone: 0 100 - 200 view false",
        "0 false no views: 0 100 - 200 view false",
        "0 false no views, heights: 52 229 - 354 view true",
        "0 false no views, slight heights: 22.01 144.03 - 244.04 view true",
        "0 false a title and a height: 52 204 - 304 view true",
        "0 false no footer height: 0 100 - 200 view false",
        "0 false no heights on the table: 0 100 - 200 view false",
        "0 false a view: 0 100 - 200 view false",
        "0 false a title: 50 200 - 300 view true",
        "0 false a title without a height: 0 100 - 200 view false",
        "1 true nothing: 35 170 - 307.5 view false",
        "1 true table header: 30 165 - 302.5 view false",
        "1 true low table header: 0.01 135.01 - 272.51 view false",
        "1 true empty table header: 35 170 - 307.5 view false",
        "1 true table footer: 35 170 287.5 312.5 view false",
        "1 true empty table footer: 35 170 287.5 307.5 view false",
        "1 true both: 30 165 282.5 307.5 view false",
        "1 true no header height: 35 170 - 307.5 view false",
        "1 true a header height alone: 35 170 - 307.5 view false",
        "1 true a footer height alone: 35 170 - 307.5 view false",
        "1 true heights on the table alone: 35 195 - 345 view false",
        "1 true no views: 17.5 152.5 - 290 view false",
        "1 true no views, heights: 30 185 - 330 view false",
        "1 true no views, slight heights: 0.01 100.03 - 220.04 view false",
        "1 true a title and a height: 30 177.5 - 315 view true",
        "1 true no footer height: 35 170 - 307.5 view false",
        "1 true no heights on the table: 35 135 - 255 view false",
        "1 true a title without a height: 0 117.5 - 255 view false",
        "1 true a view without a height: 0 117.5 - 255 view false",
        "1 false nothing: 35 170 - 307.5 view false",
        "1 false table header: 30 165 - 302.5 view false",
        "1 false low table header: 0.01 135.01 - 272.51 view false",
        "1 false empty table header: 35 170 - 307.5 view false",
        "1 false table footer: 35 170 287.5 312.5 view false",
        "1 false empty table footer: 35 170 287.5 307.5 view false",
        "1 false both: 30 165 282.5 307.5 view false",
        "1 false no header height: 35 170 - 307.5 view false",
        "1 false a header height alone: 30 177.5 - 315 view false",
        "1 false a footer height alone: 35 182.5 - 332.5 view false",
        "1 false heights on the table alone: 35 195 - 345 view false",
        "1 false no views: 35 170 - 307.5 view false",
        "1 false no views, heights: 30 185 - 330 view false",
        "1 false no views, slight heights: 0.01 100.03 - 220.04 view false",
        "1 false a title and a height: 30 177.5 - 315 view true",
        "1 false no footer height: 35 170 - 307.5 view false",
        "1 false no heights on the table: 35 135 - 255 view false",
        "1 false a view: 35 170 - 307.5 view false",
        "1 false a title: 17.5 152.5 - 290 view true",
        "1 false a title without a height: 35 152.5 - 290 view false",
    ])
    window.isHidden = true
}

@MainActor func runFillerRowTests() {
    let window = placeWindow()
    checkPlaces(fillerLines(window), [
        "0 none: 0 132 0 -",
        "0 given: 30 132 8 16+284 at 161",
        "0 automatic: -1 132 6 16+284 at 175",
        "0 rows: -1 180 3 16+284 at 239",
        "0 footer: 30 152 0 -",
        "0 no separators: 30 132 0 -",
        "1 none: 0 204.5 0 -",
        "1 given: 0 204.5 0 -",
        "1 automatic: 0 204.5 0 -",
        "1 rows: 0 252.5 0 -",
        "1 footer: 0 204.5 0 -",
        "1 no separators: 0 204.5 0 -",
    ])
    checkPlaces(mirroredFillerLines(window), [
        "false automatic 0|0: 16+284",
        "false automatic 0|59: 16+284",
        "false automatic 59|0: 16+284",
        "false 40|5 0|0: 40+255",
        "false 40|5 0|59: 40+255",
        "false 40|5 59|0: 40+255",
        "true automatic 0|0: 0+284",
        "true automatic 0|59: 0+225",
        "true automatic 59|0: 0+284",
        "true 40|5 0|0: 5+255",
        "true 40|5 0|59: 5+255",
        "true 40|5 59|0: 5+255",
    ])
    window.isHidden = true
}

@MainActor func runControllerTableTests() {
    let window = placeWindow()
    checkPlaces(controllerTableLines(window), [
        "made: true true",
        "0 390 390: table 20|16 cell 20|16 0+390",
        "0 600 390: table 20|20 cell 20|20 0+390",
        "0 390 600: table 20|16 cell 20|16 0+600",
        "0 1000 390: table 20|20 cell 20|20 0+390",
        "1 390 390: table 20|16 cell 20|16 0+390",
        "1 600 390: table 20|20 cell 20|20 0+390",
        "1 390 600: table 20|16 cell 20|16 0+600",
        "1 1000 390: table 20|20 cell 20|20 0+390",
        "2 390 390: table 20|16 cell 16|16 0+354",
        "2 600 390: table 20|20 cell 16|16 0+350",
        "2 390 600: table 20|16 cell 20|20 0+564",
        "2 1000 390: table 20|20 cell 16|16 0+350",
    ])
    window.isHidden = true
}
