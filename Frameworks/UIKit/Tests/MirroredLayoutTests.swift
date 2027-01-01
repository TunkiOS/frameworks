import Foundation
import UIKit

// What a view that runs from right to left does with its parts: constraints, margins, cells, headers, collections and
// controls. The values were recorded on Mac Catalyst 27.0, in an application with a window; widths of words are not
// compared, since a font's line is not the same to the point.

private func rect(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> CGRect { CGRect(x: x, y: y, width: width, height: height) }

@MainActor private func picture(_ width: CGFloat, _ height: CGFloat) -> UIImage {
    UIGraphicsImageRenderer(size: CGSize(width: width, height: height)).image { $0.fill(CGRect(x: 0, y: 0, width: width, height: height)) }
}

private func near(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) < 0.01 }

/// A window that shows views, in place of an application's own.
@MainActor private func shownWindow() -> UIWindow {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 800, height: 600))
    window.rootViewController = UIViewController()
    window.isHidden = false
    return window
}

// MARK: Constraints and margins

@MainActor func runMirroredConstraintTests() {
    let holder = UIView(frame: rect(0, 0, 400, 300)), view = UIView(), other = UIView()
    for part in [view, other] {
        part.translatesAutoresizingMaskIntoConstraints = false
        holder.addSubview(part)
        NSLayoutConstraint.activate([part.widthAnchor.constraint(equalToConstant: 50), part.heightAnchor.constraint(equalToConstant: 10), part.topAnchor.constraint(equalTo: holder.topAnchor)])
    }
    other.leftAnchor.constraint(equalTo: holder.leftAnchor, constant: 170).isActive = true
    func x(_ constraints: NSLayoutConstraint...) -> CGFloat {
        NSLayoutConstraint.activate(constraints)
        holder.setNeedsLayout()
        holder.layoutIfNeeded()
        NSLayoutConstraint.deactivate(constraints)
        return view.frame.minX
    }
    func item(_ attribute: NSLayoutConstraint.Attribute, _ second: UIView, _ of: NSLayoutConstraint.Attribute, _ multiplier: CGFloat, _ constant: CGFloat) -> NSLayoutConstraint {
        NSLayoutConstraint(item: view, attribute: attribute, relatedBy: .equal, toItem: second, attribute: of, multiplier: multiplier, constant: constant)
    }
    // The direction that counts is the holder's, not that of the two views.
    view.semanticContentAttribute = .forceRightToLeft
    check(x(view.leadingAnchor.constraint(equalTo: holder.leadingAnchor, constant: 10)) == 10, "a view that runs from right to left in one that does not: \(view.frame)")
    view.semanticContentAttribute = .unspecified
    let leading = view.leadingAnchor.constraint(equalTo: holder.leadingAnchor, constant: 10)
    check(x(leading) == 10, "leading is left")
    holder.semanticContentAttribute = .forceRightToLeft
    check(x(leading) == 340, "and right once the holder is turned: \(view.frame)")
    check(x(view.leadingAnchor.constraint(equalTo: other.trailingAnchor, constant: 10)) == 110, "after another view: \(view.frame)")
    check(x(view.trailingAnchor.constraint(equalTo: holder.trailingAnchor, constant: -10)) == 10, "trailing: \(view.frame)")
    check(x(view.leftAnchor.constraint(equalTo: holder.leftAnchor, constant: 10)) == 10, "left stays left: \(view.frame)")
    check(x(item(.centerX, holder, .centerX, 1, 30)) == 205, "between centers the constant is as it is: \(view.frame)")
    check(x(item(.leading, holder, .trailing, 0.5, 10)) == -60, "QUIRK: a multiplier counts from the left: \(view.frame)")
    check(x(item(.leading, other, .trailing, 0.5, 10)) == 25, "QUIRK: also for a sibling: \(view.frame)")
    check(x(item(.centerX, holder, .leading, 1, 30)) == 345, "a center from an edge: \(view.frame)")
    check(x(view.leadingAnchor.constraint(equalTo: holder.layoutMarginsGuide.leadingAnchor, constant: 3)) == 339, "the margins' guide: \(view.frame)")
    let free = view.leadingAnchor.constraint(equalTo: holder.leadingAnchor)
    free.priority = .defaultLow
    check(x(view.leadingAnchor.constraint(greaterThanOrEqualTo: holder.leadingAnchor, constant: 30), free) == 320, "a relation turns too: \(view.frame)")

    // A multiplied place counts from the view the second item stands in, or from the item itself where it holds the constraint.
    let outer = UIView(frame: rect(0, 0, 400, 300)), inner = UIView(frame: rect(30, 20, 300, 200)), uncle = UIView(frame: rect(60, 5, 100, 101))
    let cousin = UIView(frame: rect(10, 5, 30, 31)), small = UIView()
    outer.addSubview(inner)
    outer.addSubview(uncle)
    uncle.addSubview(cousin)
    inner.addSubview(small)
    small.translatesAutoresizingMaskIntoConstraints = false
    func place(_ second: UIView, holder: UIView) -> CGPoint {
        let constraints = [NSLayoutConstraint(item: small, attribute: .left, relatedBy: .equal, toItem: second, attribute: .right, multiplier: 0.5, constant: 3),
                           NSLayoutConstraint(item: small, attribute: .top, relatedBy: .equal, toItem: second, attribute: .bottom, multiplier: 0.5, constant: 3),
                           small.widthAnchor.constraint(equalToConstant: 10), small.heightAnchor.constraint(equalToConstant: 10)]
        holder.addConstraints(constraints)
        outer.setNeedsLayout()
        outer.layoutIfNeeded()
        holder.removeConstraints(constraints)
        return small.frame.origin
    }
    for (name, second, holder, origin) in [("its own", inner, inner, CGPoint(x: 153, y: 103)), ("its superview's", inner, outer, CGPoint(x: 138, y: 93)),
                                           ("a cousin", cousin, outer, CGPoint(x: 53, y: 6)), ("an uncle", uncle, outer, CGPoint(x: 53, y: 36))] {
        let found = place(second, holder: holder)
        check(found == origin, "QUIRK: half a view's far corner, \(name): \(found), not \(origin)")
    }
}

/// Distances made with `anchorWithOffset(to:)`: a view 400 wide holds one of 200 from 50, with a view of 40 from 30 and a guide
/// of 30 from 10 in it, and one of 60 from 300. The view that is placed is 50 wide and in the one of 200.
@MainActor func runMirroredDistanceTests() {
    let window = shownWindow()
    struct Parts { let outer, middle, uncle, sibling, view: UIView, guide: UILayoutGuide }
    func x(_ turned: String, _ make: (Parts) -> [NSLayoutConstraint]) -> CGFloat {
        let parts = Parts(outer: UIView(frame: rect(0, 0, 400, 300)), middle: UIView(frame: rect(50, 0, 200, 100)), uncle: UIView(frame: rect(300, 0, 60, 50)),
                          sibling: UIView(frame: rect(30, 0, 40, 10)), view: UIView(), guide: UILayoutGuide())
        window.rootViewController?.view.addSubview(parts.outer)
        parts.outer.addSubview(parts.middle)
        parts.outer.addSubview(parts.uncle)
        parts.middle.addSubview(parts.sibling)
        parts.middle.addSubview(parts.view)
        parts.middle.addLayoutGuide(parts.guide)
        for (letter, views) in [("o", [parts.outer]), ("m", [parts.middle]), ("i", [parts.uncle, parts.sibling, parts.view])] where turned.contains(letter) {
            for view in views { view.semanticContentAttribute = .forceRightToLeft }
        }
        parts.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([parts.view.widthAnchor.constraint(equalToConstant: 50), parts.view.heightAnchor.constraint(equalToConstant: 10), parts.view.topAnchor.constraint(equalTo: parts.middle.topAnchor),
                                     parts.guide.leftAnchor.constraint(equalTo: parts.middle.leftAnchor, constant: 10), parts.guide.widthAnchor.constraint(equalToConstant: 30)] + make(parts))
        parts.outer.setNeedsLayout()
        parts.outer.layoutIfNeeded()
        parts.outer.removeFromSuperview()
        return parts.view.frame.minX
    }
    func low(_ constraint: NSLayoutConstraint) -> NSLayoutConstraint { constraint.priority = .defaultLow; return constraint }
    // Which views run from right to left: none, the outer one, it and the middle one, all, only those in them, the middle one.
    let directions = ["", "o", "om", "omi", "i", "m"]
    for (name, make, expected) in [
        ("leading", { [$0.middle.leadingAnchor.anchorWithOffset(to: $0.view.leadingAnchor).constraint(equalToConstant: 30)] }, [30, 30, 170, 120, -20, 170]),
        ("trailing", { [$0.view.trailingAnchor.anchorWithOffset(to: $0.middle.trailingAnchor).constraint(equalToConstant: 30)] }, [120, 120, -20, 30, 170, -20]),
        ("after a sibling", { [$0.sibling.trailingAnchor.anchorWithOffset(to: $0.view.leadingAnchor).constraint(equalToConstant: 30)] }, [100, 100, 40, -50, 10, 40]),
        ("from an uncle", { [$0.uncle.leadingAnchor.anchorWithOffset(to: $0.view.leadingAnchor).constraint(equalToConstant: 30)] }, [280, 220, 220, 230, 290, 280]),
        ("from a guide", { [$0.guide.leadingAnchor.anchorWithOffset(to: $0.view.leadingAnchor).constraint(equalToConstant: 30)] }, [40, 40, 10, -40, -10, 10]),
        ("left", { [$0.outer.leftAnchor.anchorWithOffset(to: $0.view.leftAnchor).constraint(equalToConstant: 30)] }, [-20, -20, -20, -20, -20, -20]),
        ("centers", { [$0.middle.centerXAnchor.anchorWithOffset(to: $0.view.centerXAnchor).constraint(equalToConstant: 30)] }, [105, 105, -255, 105, -255, -255]),
        ("siblings' centers", { [$0.sibling.centerXAnchor.anchorWithOffset(to: $0.view.centerXAnchor).constraint(equalToConstant: 30)] }, [55, 55, -5, 55, -5, -5]),
        ("a width that is one", { [$0.view.widthAnchor.constraint(equalTo: $0.sibling.centerXAnchor.anchorWithOffset(to: $0.view.centerXAnchor), constant: 10)] }, [65, 65, -15, 65, -15, -15]),
        ("two", { [$0.middle.leadingAnchor.anchorWithOffset(to: $0.view.leadingAnchor).constraint(equalTo: $0.sibling.leadingAnchor.anchorWithOffset(to: $0.middle.trailingAnchor))] }, [170, 170, 170, 80, 80, 170])
    ] as [(String, (Parts) -> [NSLayoutConstraint], [CGFloat])] {
        let found = directions.map { x($0, make) }
        check(found == expected, "QUIRK: a distance, \(name): \(found), not \(expected)")
    }

    // With constants, multipliers and relations, in a turned view 400 wide, beside a view of 50 from 170.
    let holder = UIView(frame: rect(0, 0, 400, 300)), view = UIView(), other = UIView(frame: rect(170, 0, 50, 10))
    window.rootViewController?.view.addSubview(holder)
    holder.semanticContentAttribute = .forceRightToLeft
    holder.addSubview(view)
    holder.addSubview(other)
    view.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([view.widthAnchor.constraint(equalToConstant: 50), view.heightAnchor.constraint(equalToConstant: 10), view.topAnchor.constraint(equalTo: holder.topAnchor)])
    let distance = holder.leadingAnchor.anchorWithOffset(to: view.leadingAnchor), second = holder.leadingAnchor.anchorWithOffset(to: other.leadingAnchor)
    let atLeading = low(view.leadingAnchor.constraint(equalTo: holder.leadingAnchor)), atTrailing = low(view.trailingAnchor.constraint(equalTo: holder.trailingAnchor))
    for (name, constraints, expected) in [
        ("30", [distance.constraint(equalToConstant: 30)], 370), ("-30", [distance.constraint(equalToConstant: -30)], 430),
        ("at least 30", [distance.constraint(greaterThanOrEqualToConstant: 30), atLeading], 350), ("at most 30", [distance.constraint(lessThanOrEqualToConstant: 30), atTrailing], 370),
        ("a width and 10", [distance.constraint(equalTo: view.widthAnchor, multiplier: 1, constant: 10)], 340), ("half a width less 10", [distance.constraint(equalTo: view.widthAnchor, multiplier: 0.5, constant: -10)], 385),
        ("a width that is it", [view.widthAnchor.constraint(equalTo: distance)], 350), ("and 10", [view.widthAnchor.constraint(equalTo: distance, constant: 10)], 360),
        ("half of it and 10", [view.widthAnchor.constraint(equalTo: distance, multiplier: 0.5, constant: 10)], 320),
        ("a width at least it and 10", [view.widthAnchor.constraint(greaterThanOrEqualTo: distance, constant: 10), atTrailing], 360),
        ("a width at most it and 10", [view.widthAnchor.constraint(lessThanOrEqualTo: distance, constant: 10), atLeading], 350),
        ("another and 10", [distance.constraint(equalTo: second, constant: 10)], 160), ("half another and 10", [distance.constraint(equalTo: second, multiplier: 0.5, constant: 10)], 275),
        ("at least another and 10", [distance.constraint(greaterThanOrEqualTo: second, constant: 10), atLeading], 160)
    ] as [(String, [NSLayoutConstraint], CGFloat)] {
        NSLayoutConstraint.activate(constraints)
        holder.setNeedsLayout()
        holder.layoutIfNeeded()
        NSLayoutConstraint.deactivate(constraints)
        check(view.frame.minX == expected, "QUIRK: a distance from right to left, \(name): \(view.frame.minX), not \(expected)")
    }
    window.isHidden = true
}

@MainActor func runMirroredMarginTests() {
    let window = shownWindow(), view = UIView(frame: rect(100, 100, 200, 50))
    window.rootViewController?.view.addSubview(view)
    func sides() -> [CGFloat] { [view.layoutMargins.left, view.layoutMargins.right, view.directionalLayoutMargins.leading, view.directionalLayoutMargins.trailing] }
    view.layoutMargins = UIEdgeInsets(top: 1, left: 10, bottom: 2, right: 20)
    view.semanticContentAttribute = .forceRightToLeft
    check(sides() == [10, 20, 20, 10], "margins given as left and right stay there: \(sides())")
    view.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 1, leading: 10, bottom: 2, trailing: 20)
    check(sides() == [20, 10, 10, 20], "and leading is right: \(sides())")
    view.semanticContentAttribute = .unspecified
    check(sides() == [10, 20, 10, 20], "margins given as leading and trailing change sides: \(sides())")

    // Which of the two they were is kept in an archive.
    view.semanticContentAttribute = .forceRightToLeft
    for (given, turned) in [(true, [10, 20, 10, 20] as [CGFloat]), (false, [20, 10, 20, 10])] {
        if !given { view.layoutMargins = UIEdgeInsets(top: 1, left: 20, bottom: 2, right: 10) }
        guard let data = try? NSKeyedArchiver.archivedData(withRootObject: view, requiringSecureCoding: false),
              let reader = try? NSKeyedUnarchiver(forReadingFrom: data) else { check(false, "an archive of a view"); return }
        reader.requiresSecureCoding = false
        guard let read = reader.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? UIView else { check(false, "a view read back"); return }
        read.semanticContentAttribute = .unspecified
        let found = [read.layoutMargins.left, read.layoutMargins.right, read.directionalLayoutMargins.leading, read.directionalLayoutMargins.trailing]
        check(found == turned, "margins read back and turned: \(found), not \(turned)")
    }
    window.isHidden = true
}

// MARK: Table cells and headers

private class Rows: NSObject, UITableViewDataSource, UITableViewDelegate {
    var make: () -> UITableViewCell = { UITableViewCell() }
    var header: ((Int) -> UIView)?
    var titles: [String]?
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 3 }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell { make() }
    func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool { true }
    func tableView(_ tableView: UITableView, moveRowAt sourceIndexPath: IndexPath, to destinationIndexPath: IndexPath) {}
    func sectionIndexTitles(for tableView: UITableView) -> [String]? { titles }
}

private final class Headers: Rows {
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? { header?(section) }
}

/// The places of what a cell shows in its own coordinates: its content, labels, image, and controls by their place.
@MainActor private func places(_ cell: UITableViewCell) -> [String: CGRect] {
    var found = ["content": cell.contentView.frame]
    func add(_ name: String, _ view: UIView?) { if let view, view.superview != nil, view.bounds.width > 0 { found[name] = view.convert(view.bounds, to: cell) } }
    add("text", cell.textLabel)
    add("detail", cell.detailTextLabel)
    add("image", cell.imageView)
    for view in cell.subviews where view !== cell.contentView && !view.isHidden && view.frame.width > 0 && view.frame.width < cell.bounds.width {
        found[view.frame.height == 1 ? "separator" : "\(view.frame.size)"] = view.frame
    }
    return found
}

/// Checks that each cell of a table turned around is the mirror image of the one that is not.
@MainActor func runMirroredCellTests() {
    let window = shownWindow()
    var kept: [UITableView] = []
    defer { withExtendedLifetime(kept) {} }
    func cell(_ attribute: UISemanticContentAttribute, _ style: UITableView.Style, editing: Bool = false, titles: [String]? = nil, _ make: @escaping () -> UITableViewCell) -> UITableViewCell {
        let rows = Rows(), table = UITableView(frame: rect(0, 0, 320, 400), style: style)
        rows.make = make
        rows.titles = titles
        table.semanticContentAttribute = attribute
        table.dataSource = rows
        table.delegate = rows
        window.rootViewController?.view.addSubview(table)
        table.isEditing = editing
        table.layoutIfNeeded()
        // The table stays, as its cells go by it.
        kept.append(table)
        defer { withExtendedLifetime(rows) { table.removeFromSuperview() } }
        guard let cell = table.cellForRow(at: IndexPath(row: 1, section: 0)) else { check(false, "a cell"); return UITableViewCell() }
        return cell
    }
    for style in [UITableView.Style.plain, .insetGrouped] {
        for kind in [UITableViewCell.CellStyle.default, .subtitle, .value1, .value2] {
            for accessory in [UITableViewCell.AccessoryType.none, .disclosureIndicator, .detailDisclosureButton, .checkmark, .detailButton] {
                for editing in [false, true] {
                    let make = { () -> UITableViewCell in
                        let cell = UITableViewCell(style: kind, reuseIdentifier: nil)
                        cell.textLabel?.text = "Row"
                        cell.detailTextLabel?.text = "Detail"
                        cell.imageView?.image = picture(30, 30)
                        cell.accessoryType = accessory
                        cell.editingAccessoryType = accessory
                        cell.showsReorderControl = true
                        cell.indentationLevel = 1
                        return cell
                    }
                    let usual = cell(.unspecified, style, editing: editing, make), turned = cell(.forceRightToLeft, style, editing: editing, make)
                    let (a, b) = (places(usual), places(turned))
                    let same = a.count == b.count && a.allSatisfy { name, place in
                        guard let other = b[name] else { return false }
                        return near(other.minX, usual.bounds.width - place.maxX) && near(other.minY, place.minY) && near(other.width, place.width)
                    }
                    check(same, "cell \(kind.rawValue) with accessory \(accessory.rawValue), style \(style.rawValue)\(editing ? ", editing" : ""): \(b) is not the mirror image of \(a)")
                }
            }
        }
    }
    // Some of the places themselves.
    let shown = cell(.forceRightToLeft, .plain) {
        let cell = UITableViewCell(style: .value1, reuseIdentifier: nil)
        cell.textLabel?.text = "Row"
        cell.detailTextLabel?.text = "Detail"
        cell.imageView?.image = picture(30, 30)
        cell.accessoryType = .disclosureIndicator
        return cell
    }
    check(shown.contentView.frame == rect(26.5, 0, 293.5, 44) && shown.imageView?.frame == rect(247.5, 7, 30, 30), "the content is after the accessory: \(places(shown))")
    check(shown.detailTextLabel?.frame.minX == 8 && shown.textLabel.map { near($0.frame.maxX, 232.5) } == true, "the detail is at the left: \(places(shown))")
    check(shown.semanticContentAttribute == .forceRightToLeft && shown.contentView.semanticContentAttribute == .forceRightToLeft, "a table's cells run as it does")
    check(shown.separatorInset.left == 61 && places(shown)["separator"]?.minX == 16, "QUIRK: the left of a separator's inset is its leading one: \(shown.separatorInset)")

    // An accessory view, and an inset of the cell's own.
    let own = cell(.forceRightToLeft, .plain) {
        let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
        cell.accessoryView = UIView(frame: rect(0, 0, 25, 10))
        cell.separatorInset = UIEdgeInsets(top: 0, left: 40, bottom: 0, right: 5)
        return cell
    }
    check(own.accessoryView?.frame.minX == 16 && places(own)["separator"] == rect(5, 43, 275, 1), "an accessory view and a separator: \(places(own))")

    // A table's index is at the left.
    let rows = Rows(), table = UITableView(frame: rect(0, 0, 320, 400))
    rows.titles = ["A", "B"]
    table.semanticContentAttribute = .forceRightToLeft
    table.dataSource = rows
    window.rootViewController?.view.addSubview(table)
    table.layoutIfNeeded()
    let index = table.subviews.first { $0 is UIControl && !($0 is UITableViewCell) }
    check(index?.frame.minX == 0 && (index?.frame.width ?? 0) > 0, "a section index from right to left: \(String(describing: index?.frame))")
    window.isHidden = true
}

@MainActor private func labels(in view: UIView) -> [UILabel] { view.subviews.flatMap { ($0 as? UILabel).map { [$0] } ?? labels(in: $0) }.filter { !$0.isHidden && $0.bounds.width > 0 } }

@MainActor private func header(_ style: UITableView.Style, _ attribute: UISemanticContentAttribute = .unspecified, in window: UIWindow, height: CGFloat? = nil, section: Int = 0,
                               width: CGFloat = 320, margins: (left: CGFloat, right: CGFloat)? = nil,
                               _ make: @escaping () -> UITableViewHeaderFooterView) -> UITableViewHeaderFooterView? {
    let rows = Headers(), table = UITableView(frame: rect(0, 0, width, 400), style: style)
    if let margins { table.layoutMargins = UIEdgeInsets(top: 0, left: margins.left, bottom: 0, right: margins.right) }
    rows.header = { _ in make() }
    table.semanticContentAttribute = attribute
    if let height { table.sectionHeaderHeight = height }
    table.dataSource = rows
    table.delegate = rows
    window.rootViewController?.view.addSubview(table)
    table.layoutIfNeeded()
    defer { withExtendedLifetime(rows) { table.removeFromSuperview() } }
    return table.headerView(forSection: section)
}

@MainActor func runMirroredHeaderTests() {
    let window = shownWindow()
    for (style, inset) in [(UITableView.Style.plain, 16), (.grouped, 16), (.insetGrouped, 32)] as [(UITableView.Style, CGFloat)] {
        for turnsView in [false, true] {
            let view = header(style, .forceRightToLeft, in: window) {
                let view = UITableViewHeaderFooterView(reuseIdentifier: nil)
                view.textLabel?.text = "Own"
                if turnsView { view.semanticContentAttribute = .forceRightToLeft }
                return view
            }
            guard let view, let label = view.textLabel else { check(false, "a header"); continue }
            let place = label.convert(label.bounds, to: view)
            // The view is the delegate's, and keeps its own direction; turned, it does not count an inset table's margin.
            check(turnsView ? abs(place.maxX - 304) <= 0.5 : near(place.minX, inset), "a header's label, style \(style.rawValue), turned \(turnsView): \(place)")
        }
    }
    window.isHidden = true
}

/// Where a header's content configuration stands: with the cells' text, as a title does.
@MainActor func runHeaderContentTests() {
    let window = shownWindow()
    for (style, inset) in [(UITableView.Style.plain, 16), (.grouped, 16), (.insetGrouped, 32)] as [(UITableView.Style, CGFloat)] {
        for configuration in [UIListContentConfiguration.plainHeader(), .groupedHeader()] {
            let view = header(style, in: window) {
                let view = UITableViewHeaderFooterView(reuseIdentifier: nil)
                var content = configuration
                content.text = "Conf"
                view.contentConfiguration = content
                return view
            }
            guard let view, let label = labels(in: view.contentView).first else { check(false, "a header with a configuration"); continue }
            let place = label.convert(label.bounds, to: view)
            check(near(place.minX, inset), "a configuration's text in a header, style \(style.rawValue): \(place)")
        }
    }
    window.isHidden = true
}

/// Where the labels of a header that the delegate makes stand down it.
@MainActor func runHeaderLabelTests() {
    let window = shownWindow()
    func view(_ style: UITableView.Style, height: CGFloat? = nil, detail: String? = nil) -> UITableViewHeaderFooterView? {
        header(style, in: window, height: height) {
            let view = UITableViewHeaderFooterView(reuseIdentifier: nil)
            view.textLabel?.text = "Own"
            if let detail { view.detailTextLabel?.text = detail }
            return view
        }
    }
    for height in [40, 90] as [CGFloat] {
        guard let shown = view(.plain, height: height), let label = shown.textLabel else { check(false, "a header"); continue }
        check(shown.frame.height == height && abs(label.frame.midY - height / 2) <= 0.5, "QUIRK: the text is in the middle of a plain header of \(height): \(label.frame)")
        guard let grouped = view(.grouped, height: height), let other = grouped.textLabel else { check(false, "a header"); continue }
        check(near(other.frame.maxY, height - 5.5), "QUIRK: and 5.5 over the bottom of a grouped one: \(other.frame)")
    }
    check(view(.plain)?.frame.height == 28 && view(.grouped)?.frame.height == 55.5, "the height of a header of labels")
    guard let both = view(.grouped, detail: "Det"), let text = both.textLabel, let detail = both.detailTextLabel else { check(false, "a header"); return }
    check(both.frame.height == 70 && near(detail.frame.maxY, 66.5) && near(text.frame.maxY, 49.5), "QUIRK: a detail label makes a grouped header higher: \(both.frame), \(text.frame), \(detail.frame)")

    // A view outside a table.
    let alone = UITableViewHeaderFooterView(reuseIdentifier: nil)
    alone.textLabel?.text = "Own"
    for height in [40, 90] as [CGFloat] {
        alone.frame = rect(0, 0, 320, height)
        alone.layoutIfNeeded()
        check(alone.textLabel.map { $0.frame.minX == 15 && near($0.frame.maxY, height - 9.5) } == true, "QUIRK: a label outside a table: \(alone.textLabel?.frame ?? .null)")
    }
    window.isHidden = true
}

/// Where the label of a header that the delegate makes starts, for the table's margins and width and both directions.
@MainActor func runHeaderLabelMarginTests() {
    let window = shownWindow()
    typealias Case = (width: CGFloat, margins: (left: CGFloat, right: CGFloat)?, inset: [CGFloat], other: [CGFloat])
    // The space before the text from the table's edge on its side: for a table and a view that run from left to right, both
    // from right to left, only the view, and only the table.
    for (width, margins, inset, other) in [
        (320, nil, [16, 16, 32, 32], [16, 16, 16, 16]), (320, (20, 20), [20, 20, 36, 36], [20, 20, 16, 16]), (320, (40, 40), [40, 40, 56, 56], [40, 40, 16, 16]),
        (320, (40, 20), [40, 20, 36, 56], [40, 20, 16, 16]), (320, (20, 40), [20, 40, 56, 36], [20, 40, 16, 16]), (320, (8, 8), [16, 16, 24, 24], [16, 16, 16, 16]),
        (320, (0, 0), [16, 16, 16, 16], [16, 16, 16, 16]), (402, nil, [16, 16, 32, 32], [16, 16, 16, 16]), (403, nil, [20, 20, 40, 40], [20, 20, 16, 16]),
        (600, nil, [20, 20, 40, 40], [20, 20, 16, 16]), (600, (8, 8), [20, 20, 28, 28], [20, 20, 16, 16]), (600, (40, 30), [40, 30, 50, 60], [40, 30, 16, 16]),
        (600, (0, 0), [20, 20, 16, 16], [20, 20, 16, 16])
    ] as [Case] {
        for style in [UITableView.Style.plain, .grouped, .insetGrouped] {
            for (index, (table, turned)) in [(false, false), (true, true), (false, true), (true, false)].enumerated() {
                let view = header(style, table ? .forceRightToLeft : .unspecified, in: window, width: width, margins: margins) {
                    let view = UITableViewHeaderFooterView(reuseIdentifier: nil)
                    view.textLabel?.text = "Own"
                    if turned { view.semanticContentAttribute = .forceRightToLeft }
                    return view
                }
                guard let view, let label = view.textLabel else { check(false, "a header"); continue }
                let place = label.convert(label.bounds, to: view), space = turned ? width - place.maxX : place.minX, expected = (style == .insetGrouped ? inset : other)[index]
                check(abs(space - expected) <= 0.5, "QUIRK: the space before a header's label in a table \(width) wide, margins \(String(describing: margins)), style \(style.rawValue), turned \(table) \(turned): \(space), not \(expected)")
            }
        }
    }
    // A long text is cut before the other side.
    for mirrored in [false, true] {
        let view = header(.plain, mirrored ? .forceRightToLeft : .unspecified, in: window, margins: (40, 40)) {
            let view = UITableViewHeaderFooterView(reuseIdentifier: nil)
            view.textLabel?.text = String(repeating: "A long header ", count: 12)
            if mirrored { view.semanticContentAttribute = .forceRightToLeft }
            return view
        }
        let frame = view?.textLabel?.frame ?? .null
        check(frame.minX >= 0 && frame.maxX <= 320 && abs(mirrored ? frame.maxX - 280 : frame.minX - 40) <= 0.5, "a long header, turned \(mirrored): \(frame)")
    }
    window.isHidden = true

    // A header on show follows the margins.
    let rows = Headers(), table = UITableView(frame: rect(0, 0, 320, 400))
    rows.header = { _ in
        let view = UITableViewHeaderFooterView(reuseIdentifier: nil)
        view.textLabel?.text = "Own"
        return view
    }
    table.dataSource = rows
    table.delegate = rows
    window.isHidden = false
    window.rootViewController?.view.addSubview(table)
    table.layoutIfNeeded()
    table.layoutMargins = UIEdgeInsets(top: 0, left: 40, bottom: 0, right: 20)
    table.layoutIfNeeded()
    check(table.headerView(forSection: 0)?.textLabel?.frame.minX == 40, "a label follows new margins: \(table.headerView(forSection: 0)?.textLabel?.frame ?? .null)")
    window.isHidden = true
}

/// The parts of a cell that is edited, with margins of its own or the table's.
@MainActor func runEditedCellTests() {
    let window = shownWindow()
    func cell(_ style: UITableView.Style = .plain, margin: CGFloat, titles: [String]? = nil, editing: Bool = true) -> UITableViewCell? {
        let rows = Rows(), table = UITableView(frame: rect(0, 0, 400, 400), style: style)
        rows.titles = titles
        rows.make = {
            let cell = UITableViewCell(style: .value1, reuseIdentifier: nil)
            cell.textLabel?.text = "Row"
            (cell.accessoryType, cell.editingAccessoryType, cell.showsReorderControl) = (.disclosureIndicator, .disclosureIndicator, true)
            return cell
        }
        table.layoutMargins = UIEdgeInsets(top: 0, left: margin, bottom: 0, right: margin + 3)
        table.dataSource = rows
        table.delegate = rows
        window.rootViewController?.view.addSubview(table)
        table.isEditing = editing
        table.layoutIfNeeded()
        defer { withExtendedLifetime(rows) { table.removeFromSuperview() } }
        return table.cellForRow(at: IndexPath(row: 0, section: 0))
    }
    for (margin, content, line, text) in [(10, rect(40, 0, 289.5, 44), 348, 16), (18, rect(42, 0, 282.5, 44), 343, 16), (50, rect(74, 0, 218.5, 44), 311, 16)] as [(CGFloat, CGRect, CGFloat, CGFloat)] {
        guard let shown = cell(margin: margin) else { check(false, "a cell"); continue }
        check(shown.contentView.frame == content, "QUIRK: an edited cell's content with a margin of \(margin): \(shown.contentView.frame)")
        check(shown.subviews.contains { $0.frame == rect(line, 0, 1, 44) }, "QUIRK: a line before the reorder control: \(shown.subviews.map(\.frame))")
        check(shown.textLabel?.frame.minX == text && shown.contentView.layoutMargins.left == 16 && shown.contentView.layoutMargins.right == 8,
              "QUIRK: the content's margins while it is moved in: \(shown.contentView.layoutMargins)")
    }
    check(cell(margin: 50, editing: false).map { $0.textLabel?.frame.minX == 50 && $0.contentView.frame == rect(0, 0, 336.5, 44) } == true, "a cell that is not edited")
    window.isHidden = true
}

// MARK: Collections

private final class Items: NSObject, UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { 5 }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        collectionView.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath)
    }
}

/// A flow layout whose places are of the other direction, and which has the collection view turn them.
private final class Turning: UICollectionViewFlowLayout {
    override var flipsHorizontallyInOppositeLayoutDirection: Bool { true }
}

/// A layout of its own that says whether it is turned from a property set after it was made, or from the start.
private class Row: UICollectionViewLayout {
    var turns = false
    override var flipsHorizontallyInOppositeLayoutDirection: Bool { turns }
    override var collectionViewContentSize: CGSize { CGSize(width: 300, height: 100) }
    override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? { (0..<3).compactMap { layoutAttributesForItem(at: IndexPath(item: $0, section: 0)) } }
    override func layoutAttributesForItem(at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        let attributes = UICollectionViewLayoutAttributes(forCellWith: indexPath)
        attributes.frame = CGRect(x: 10 + 70 * indexPath.item, y: 0, width: 50, height: 40)
        return attributes
    }
}

private final class TurningRow: Row {
    override var flipsHorizontallyInOppositeLayoutDirection: Bool { true }
}

@MainActor func runMirroredCollectionTests() {
    let window = shownWindow(), items = Items()
    func collection(_ layout: UICollectionViewLayout) -> UICollectionView {
        let view = UICollectionView(frame: rect(0, 0, 300, 200), collectionViewLayout: layout)
        view.semanticContentAttribute = .forceRightToLeft
        view.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "cell")
        view.dataSource = items
        window.rootViewController?.view.addSubview(view)
        view.layoutIfNeeded()
        return view
    }
    func first(_ view: UICollectionView) -> UICollectionViewCell { view.cellForItem(at: IndexPath(item: 0, section: 0)) ?? UICollectionViewCell() }
    func flow(_ layout: UICollectionViewFlowLayout, _ direction: UICollectionView.ScrollDirection) -> UICollectionViewFlowLayout {
        layout.itemSize = CGSize(width: 90, height: 40)
        layout.sectionInset = UIEdgeInsets(top: 1, left: 12, bottom: 2, right: 4)
        layout.scrollDirection = direction
        return layout
    }
    // The layout itself counts from the right.
    let usual = collection(flow(UICollectionViewFlowLayout(), .vertical))
    check(first(usual).frame == rect(198, 1, 90, 40), "a flow layout from right to left: \(first(usual).frame)")
    let wide = collection(flow(UICollectionViewFlowLayout(), .horizontal))
    check(wide.contentOffset.x == -94 && first(wide).frame == rect(104, 1, 90, 40), "one that scrolls sideways starts at its right end: \(wide.contentOffset), \(first(wide).frame)")
    // The view turns what the layout gives.
    let turned = collection(flow(Turning(), .horizontal)), cell = first(turned)
    check(turned.contentOffset.x == 0 && cell.frame == rect(12, 1, 90, 40), "QUIRK: a layout that is turned keeps its places: \(turned.contentOffset), \(cell.frame)")
    let shown = cell.convert(cell.bounds, to: window)
    check(shown == rect(198, 1, 90, 40), "which count from the right on the screen: \(shown)")
    check(cell.convert(CGPoint(x: 5, y: 5), to: window) == CGPoint(x: 203, y: 6), "and its cells are not turned over: \(cell.convert(CGPoint(x: 5, y: 5), to: window))")
    check(turned.hitTest(window.convert(CGPoint(x: 240, y: 20), to: turned), with: nil).map { $0.isDescendant(of: cell) } == true, "a touch where it is shown finds it")

    // A layout is asked once, while it is made.
    let late = Row()
    late.turns = true
    for (layout, x) in [(TurningRow(), 240), (late, 10)] as [(Row, CGFloat)] {
        let cell = first(collection(layout))
        check(cell.convert(cell.bounds, to: window).minX == x, "QUIRK: a layout of its own that is turned from the start, or later: \(cell.convert(cell.bounds, to: window))")
    }

    // A compositional layout is turned as well.
    let item = NSCollectionLayoutItem(layoutSize: NSCollectionLayoutSize(widthDimension: .absolute(90), heightDimension: .absolute(40)))
    let group = NSCollectionLayoutGroup.horizontal(layoutSize: NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .absolute(40)), subitems: [item])
    let columns = collection(UICollectionViewCompositionalLayout(section: NSCollectionLayoutSection(group: group))), left = first(columns)
    check(left.convert(left.bounds, to: window) == rect(210, 0, 90, 40), "a compositional layout from right to left: \(left.convert(left.bounds, to: window))")
    window.isHidden = true
}

private final class ListItems: NSObject, UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { 6 }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let made = collectionView.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath)
        guard let cell = made as? UICollectionViewListCell else { return made }
        var content = cell.defaultContentConfiguration()
        (content.text, content.image) = ("Text", indexPath.item % 2 == 1 ? picture(20, 20) : nil)
        cell.contentConfiguration = content
        switch indexPath.item {
        case 1: cell.accessories = [.disclosureIndicator()]
        case 2: cell.accessories = [.checkmark(), .delete(displayed: .always), .reorder(displayed: .always)]
        case 3: cell.accessories = [.detail()]; cell.indentationLevel = 2
        case 4: cell.accessories = [.label(text: "12"), .disclosureIndicator()]
        case 5: cell.accessories = [.customView(configuration: .init(customView: UIView(frame: rect(0, 0, 17, 9)), placement: .leading()))]
        default: break
        }
        return cell
    }
}

/// Checks that the cells of a list turned around are the mirror images of those that are not.
@MainActor func runMirroredListTests() {
    let window = shownWindow(), items = ListItems()
    func cells(_ attribute: UISemanticContentAttribute, _ appearance: UICollectionLayoutListConfiguration.Appearance) -> [[CGRect]] {
        let view = UICollectionView(frame: rect(0, 0, 320, 500), collectionViewLayout: UICollectionViewCompositionalLayout.list(using: UICollectionLayoutListConfiguration(appearance: appearance)))
        view.semanticContentAttribute = attribute
        view.register(UICollectionViewListCell.self, forCellWithReuseIdentifier: "cell")
        view.dataSource = items
        window.rootViewController?.view.addSubview(view)
        view.layoutIfNeeded()
        defer { view.removeFromSuperview() }
        return (0..<6).map { item in
            guard let cell = view.cellForItem(at: IndexPath(item: item, section: 0)) as? UICollectionViewListCell else { return [] }
            cell.layoutIfNeeded()
            let parts = labels(in: cell.contentView).map { $0.convert($0.bounds, to: cell) } + cell.subviews.filter { !$0.isHidden && $0.frame.height > 1 && $0.frame.width < 200 }.map(\.frame)
                + [cell.contentView.frame, cell.separatorLayoutGuide.layoutFrame]
            return (attribute == .forceRightToLeft ? parts.map { rect(cell.bounds.width - $0.maxX, $0.minY, $0.width, $0.height) } : parts)
        }
    }
    for appearance in [UICollectionLayoutListConfiguration.Appearance.plain, .insetGrouped, .sidebar] {
        for (item, (usual, turned)) in zip(cells(.unspecified, appearance), cells(.forceRightToLeft, appearance)).enumerated() {
            let same = usual.count > 2 && usual.count == turned.count && usual.allSatisfy { part in
                turned.contains { abs($0.minX - part.minX) <= 0.5 && abs($0.width - part.width) <= 0.5 && abs($0.minY - part.minY) <= 0.5 }
            }
            check(same, "list cell \(item), appearance \(appearance): \(turned), not \(usual)")
        }
    }
    window.isHidden = true
}

// MARK: Controls

/// A field from right to left with a right view is as wide as its text, the view and a clear button's room need.
@MainActor func runMirroredFieldSizeTests() {
    for border in [UITextField.BorderStyle.none, .line, .bezel, .roundedRect] {
        for text in ["Hello there world", "Hi"] {
            for (width, room) in [(30, 57), (10.3, 37)] as [(CGFloat, CGFloat)] {
                let plain = UITextField(), field = UITextField()
                for each in [plain, field] {
                    each.borderStyle = border
                    each.text = text
                    each.semanticContentAttribute = .forceRightToLeft
                }
                field.rightView = UIView(frame: rect(0, 0, width, 10))
                field.rightViewMode = .always
                let (own, size) = (plain.intrinsicContentSize, field.intrinsicContentSize)
                check(near(size.width, own.width + room) && near(field.sizeThatFits(.zero).width, size.width), "QUIRK: a field with a right view of \(width), border \(border.rawValue): \(size), without \(own)")
                let (wanted, given) = (plain.textRect(forBounds: CGRect(origin: .zero, size: own)), field.textRect(forBounds: CGRect(origin: .zero, size: size)))
                check(near(given.width, wanted.width), "its text fits at that size, border \(border.rawValue): \(given), not \(wanted)")
            }
        }
    }
}

@MainActor func runMirroredControlTests() {
    let window = shownWindow()
    func put<View: UIView>(_ view: View, _ width: CGFloat, _ height: CGFloat) -> View {
        view.frame = rect(0, 0, width, height)
        view.semanticContentAttribute = .forceRightToLeft
        window.rootViewController?.view.addSubview(view)
        view.layoutIfNeeded()
        return view
    }
    // A button's image is after its title, except where the two fill it.
    for alignment in [UIControl.ContentHorizontalAlignment.center, .left, .right, .leading, .trailing] {
        let button = UIButton(type: .custom)
        button.setTitle("Title", for: .normal)
        button.setImage(picture(20, 20), for: .normal)
        button.contentHorizontalAlignment = alignment
        _ = put(button, 200, 40)
        let (image, title) = (button.imageView?.frame ?? .null, button.titleLabel?.frame ?? .null)
        check(near(image.minX, title.maxX), "the image after the title, aligned \(alignment.rawValue): \(image), \(title)")
        let atRight = alignment == .right || alignment == .leading
        check(alignment == .center ? near(title.minX, 200 - image.maxX) : atRight ? image.maxX == 200 : title.minX == 0, "and the two, aligned \(alignment.rawValue): \(image), \(title)")
    }
    let filling = UIButton(type: .custom)
    filling.setTitle("Title", for: .normal)
    filling.setImage(picture(20, 20), for: .normal)
    filling.contentHorizontalAlignment = .fill
    check(put(filling, 200, 40).imageView?.frame.minX == 0, "QUIRK: a button that is filled has its image at the left: \(filling.imageView?.frame ?? .null)")

    // A text field's side views.
    let field = UITextField()
    field.text = "Text"
    (field.leftView, field.rightView) = (UIView(frame: rect(0, 0, 20, 10)), UIView(frame: rect(0, 0, 30, 10)))
    field.leftViewMode = .always
    _ = put(field, 200, 34)
    check(field.leftViewRect(forBounds: field.bounds) == rect(0, 12, 30, 10) && field.rightViewRect(forBounds: field.bounds) == rect(180, 12, 20, 10) && field.leftView?.frame == rect(180, 12, 20, 10), "QUIRK: each rectangle is for the view on that side; side views change sides: \(field.leftViewRect(forBounds: field.bounds)), \(field.rightViewRect(forBounds: field.bounds))")
    check(field.textRect(forBounds: field.bounds) == rect(0, 0, 180, 34), "the text before the left view: \(field.textRect(forBounds: field.bounds))")
    field.rightViewMode = .always
    check(field.textRect(forBounds: field.bounds) == rect(57, 0, 123, 34), "QUIRK: and after the right one and a clear button's room: \(field.textRect(forBounds: field.bounds))")
    check(field.clearButtonRect(forBounds: field.bounds).minX == 5, "the clear button: \(field.clearButtonRect(forBounds: field.bounds))")

    // A slider's low end is at the right.
    let slider = UISlider()
    slider.value = 0.25
    (slider.minimumValueImage, slider.maximumValueImage) = (picture(20, 20), picture(10, 10))
    _ = put(slider, 200, 34)
    let track = slider.trackRect(forBounds: slider.bounds)
    check(slider.minimumValueImageRect(forBounds: slider.bounds).minX == 180 && slider.maximumValueImageRect(forBounds: slider.bounds).minX == 0, "a slider's images")
    check(track.minX == 21 && track.width == 148, "its track: \(track)")
    check(slider.thumbRect(forBounds: slider.bounds, trackRect: track, value: 0.25).minX == 104, "its thumb: \(slider.thumbRect(forBounds: slider.bounds, trackRect: track, value: 0.25))")
    slider.maximumValueImage = picture(40, 68)
    check(slider.maximumValueImageRect(forBounds: slider.bounds) == rect(0, -17, 40, 68) && slider.intrinsicContentSize.height == 68
          && slider.sizeThatFits(.zero) == CGSize(width: 119, height: 68), "QUIRK: a tall image keeps its size: \(slider.sizeThatFits(.zero))")

    // Segments start at the right.
    let pictures = (0..<3).map { _ in picture(20, 20) }, painted = UISegmentedControl(items: pictures)
    _ = put(painted, 240, 32)
    // By the views of the segments' images, or where the segments are drawn, by what choosing the first one paints.
    func image(_ shown: UIImage, in view: UIView) -> UIView? { view.subviews.lazy.compactMap { ($0 as? UIImageView)?.image == shown ? $0 : image(shown, in: $0) }.first }
    let whole = UIGraphicsImageRendererFormat()
    whole.scale = 1
    func drawn() -> UIImage { UIGraphicsImageRenderer(size: painted.bounds.size, format: whole).image { painted.layer.render(in: $0.cgContext) } }
    let shown = drawn()
    painted.selectedSegmentIndex = 0
    let first = drawn()
    let changed = [40, 120, 200].filter { x in pixel(shown, x, 4) != pixel(first, x, 4) }
    let places = pictures.compactMap { image($0, in: painted).map { ($0.convert($0.bounds, to: painted).midX / 10).rounded() * 10 } }
    check(changed == [200] || places == [200, 120, 40], "the first segment is at the right: \(changed) \(places)")

    // A page control's first page is at the right.
    let pages = UIPageControl()
    (pages.numberOfPages, pages.pageIndicatorTintColor, pages.currentPageIndicatorTintColor) = (5, .clear, .black)
    _ = put(pages, 200, 30)
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    let image = UIGraphicsImageRenderer(size: pages.bounds.size, format: format).image { pages.layer.render(in: $0.cgContext) }
    var bytes = [UInt8](repeating: 0, count: 200 * 30 * 4)
    if let drawn = image.cgImage, let context = CGContext(data: &bytes, width: 200, height: 30, bitsPerComponent: 8, bytesPerRow: 800, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) {
        context.draw(drawn, in: pages.bounds)
    }
    let columns = (0..<200).filter { column in (0..<30).contains { bytes[($0 * 200 + column) * 4 + 3] > 100 } }
    check(columns.first.map { (130...134).contains($0) } == true && columns.last.map { (136...140).contains($0) } == true, "the first page's dot: \(columns.first ?? -1) to \(columns.last ?? -1)")
    window.isHidden = true
}

/// Constraints to a scroll view from in it, and in a view whose bounds do not start at zero. Expected values were recorded on
/// Mac Catalyst 27.0.
@MainActor func runScrolledConstraintTests() {
    func scrolled(_ mirrored: Bool = false, size: CGSize = .zero, _ constraints: (UIScrollView, UIView) -> [NSLayoutConstraint]) -> (UIScrollView, UIView) {
        let scrollView = UIScrollView(frame: CGRect(x: 20, y: 60, width: 200, height: 100)), view = UIView()
        scrollView.contentInsetAdjustmentBehavior = .never
        if mirrored { scrollView.semanticContentAttribute = .forceRightToLeft }
        scrollView.contentSize = size
        scrollView.contentOffset = CGPoint(x: 5, y: 9)
        view.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(view)
        NSLayoutConstraint.activate(constraints(scrollView, view))
        scrollView.layoutIfNeeded()
        return (scrollView, view)
    }
    func pinned(_ scrollView: UIScrollView, _ view: UIView) -> [NSLayoutConstraint] {
        [view.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 1),
         view.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 2),
         view.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -3),
         view.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -4)]
    }
    func sized(_ view: UIView, _ width: CGFloat, _ height: CGFloat) -> [NSLayoutConstraint] {
        [view.widthAnchor.constraint(equalToConstant: width), view.heightAnchor.constraint(equalToConstant: height)]
    }
    for mirrored in [false, true] {
        let (scrollView, view) = scrolled(mirrored) { pinned($0, $1) + sized($1, 300, 400) }
        check(scrollView.contentSize == CGSize(width: 306, height: 404), "a scroll view's edges are its content's: \(scrollView.contentSize)")
        check(view.frame == CGRect(x: mirrored ? 4 : 2, y: 1, width: 300, height: 400), "what sizes the content is not moved by the offset: \(view.frame)")
        scrollView.contentOffset = CGPoint(x: 12, y: 20)
        scrollView.layoutIfNeeded()
        check(view.frame == CGRect(x: mirrored ? 4 : 2, y: 1, width: 300, height: 400), "the content stays as it is scrolled: \(view.frame)")
    }
    let (column, row) = scrolled { [$1.topAnchor.constraint(equalTo: $0.topAnchor), $1.leadingAnchor.constraint(equalTo: $0.leadingAnchor),
                                    $1.trailingAnchor.constraint(equalTo: $0.trailingAnchor), $1.bottomAnchor.constraint(equalTo: $0.bottomAnchor),
                                    $1.widthAnchor.constraint(equalTo: $0.widthAnchor), $1.heightAnchor.constraint(equalToConstant: 400)] }
    check(row.frame == CGRect(x: 0, y: 0, width: 200, height: 400) && column.contentSize == CGSize(width: 200, height: 400),
          "a scroll view's width is that of what it shows: \(row.frame) \(column.contentSize)")
    let size = CGSize(width: 77, height: 88)
    let (open, placed) = scrolled(size: size) { [$1.topAnchor.constraint(equalTo: $0.topAnchor), $1.leadingAnchor.constraint(equalTo: $0.leadingAnchor)]
        + sized($1, 300, 400) }
    check(placed.frame.origin == .zero && open.contentSize == size, "leading and top edges do not size the content: \(placed.frame) \(open.contentSize)")
    let (middle, centered) = scrolled(size: size) { [$1.centerXAnchor.constraint(equalTo: $0.centerXAnchor), $1.centerYAnchor.constraint(equalTo: $0.centerYAnchor)]
        + sized($1, 10, 10) }
    check(centered.frame.origin == CGPoint(x: 95, y: 45) && middle.contentSize == size, "the center is that of what shows before scrolling: \(centered.frame)")
    let (_, held) = scrolled { [$1.topAnchor.constraint(equalTo: $0.frameLayoutGuide.topAnchor, constant: 3),
                                $1.trailingAnchor.constraint(equalTo: $0.frameLayoutGuide.trailingAnchor, constant: -3)] + sized($1, 10, 10) }
    check(held.frame.origin == CGPoint(x: 192, y: 12), "the frame guide moves with the offset: \(held.frame)")

    let resized = UIScrollView(frame: CGRect(x: 20, y: 60, width: 200, height: 100))
    resized.contentInsetAdjustmentBehavior = .never
    resized.contentSize = CGSize(width: 300, height: 400)
    resized.contentOffset = CGPoint(x: 130, y: 330)
    resized.frame.size = CGSize(width: 150, height: 50)
    check(resized.contentOffset == CGPoint(x: 130, y: 330), "an offset in the new range stays: \(resized.contentOffset)")
    resized.frame.size = CGSize(width: 250, height: 100)
    check(resized.contentOffset == CGPoint(x: 50, y: 300), "a larger view brings the offset back to the end: \(resized.contentOffset)")
    resized.contentOffset = CGPoint(x: -20, y: -30)
    resized.bounds.size = CGSize(width: 200, height: 160)
    check(resized.contentOffset == .zero, "and to the start: \(resized.contentOffset)")

    let plain = UIView(frame: CGRect(x: 30, y: 20, width: 300, height: 200)), inner = UIView()
    plain.bounds.origin = CGPoint(x: 20, y: 10)
    inner.translatesAutoresizingMaskIntoConstraints = false
    plain.addSubview(inner)
    NSLayoutConstraint.activate([inner.leftAnchor.constraint(equalTo: plain.leftAnchor, constant: 3),
                                 inner.topAnchor.constraint(equalTo: plain.topAnchor, constant: 1)] + sized(inner, 10, 10))
    plain.layoutIfNeeded()
    check(inner.frame.origin == CGPoint(x: 3, y: 1), "the bounds origin of a view that is no scroll view does not count: \(inner.frame)")
}
