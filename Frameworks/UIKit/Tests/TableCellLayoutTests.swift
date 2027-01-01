import Foundation
import UIKit

// Where a table's rows, and what is in its cells, stand. The values were recorded on Mac Catalyst 27.0, in an
// application with a window, with tables 320 points wide unless a width is given.

private class Rows: NSObject, UITableViewDataSource, UITableViewDelegate {
    var make: (Int) -> UITableViewCell = { _ in
        let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
        cell.textLabel?.text = "Row"
        return cell
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 3 }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell { make(indexPath.row) }
}

private func rect(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> CGRect { CGRect(x: x, y: y, width: width, height: height) }

@MainActor private func picture(_ width: CGFloat, _ height: CGFloat) -> UIImage {
    UIGraphicsImageRenderer(size: CGSize(width: width, height: height)).image { $0.fill(CGRect(x: 0, y: 0, width: width, height: height)) }
}

@MainActor private func table(_ style: UITableView.Style, _ rows: Rows, width: CGFloat = 320, margins: UIEdgeInsets? = nil, in window: UIWindow? = nil) -> UITableView {
    let table = UITableView(frame: CGRect(x: 0, y: 0, width: width, height: 480), style: style)
    table.dataSource = rows
    table.delegate = rows
    if let margins { table.layoutMargins = margins }
    window?.addSubview(table)
    table.layoutIfNeeded()
    return table
}

@MainActor func runCellImageAndSubtitleTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 800, height: 600))
    /// The image, the title, the detail and the separator of a cell.
    func places(_ style: UITableViewCell.CellStyle, image: UIImage?, table style2: UITableView.Style = .plain, lines: Int = 1, loose: Bool = false,
                _ set: (UITableView, UITableViewCell) -> Void = { _, _ in }) -> [CGRect] {
        let rows = Rows()
        rows.make = { _ in
            let cell = UITableViewCell(style: style, reuseIdentifier: nil)
            cell.textLabel?.text = "Row"
            cell.textLabel?.numberOfLines = lines
            cell.detailTextLabel?.text = "D"
            cell.imageView?.image = image
            return cell
        }
        let table = table(style2, rows, in: loose ? nil : window)
        defer { table.removeFromSuperview() }
        let cell = table.cellForRow(at: IndexPath(row: 1, section: 0))!
        set(table, cell)
        cell.setNeedsLayout()
        table.layoutIfNeeded()
        let inset = cell.separatorInset
        return [cell.imageView!.image == nil ? .zero : cell.imageView!.frame, cell.textLabel!.frame, cell.detailTextLabel?.frame ?? .zero,
                rect(inset.left, cell.bounds.height, cell.bounds.width - inset.left - inset.right, 0)]
    }
    /// The image's frame, the title's left edge and top, the detail's top, the height of the row and the separator's ends.
    func expect(_ found: [CGRect], image: CGRect, title: CGPoint, detail: CGFloat = 0, height: CGFloat, separator: CGFloat, width: CGFloat, _ what: String) {
        check(found[0] == image && found[1].origin == title && found[2].minY == detail && found[3] == rect(separator, height, width, 0), "\(what): \(found)")
    }
    expect(places(.default, image: nil), image: .zero, title: CGPoint(x: 16, y: 0), height: 44, separator: 16, width: 288, "no image")
    expect(places(.default, image: picture(20, 20)), image: rect(16, 12, 20, 20), title: CGPoint(x: 51, y: 0), height: 44, separator: 51, width: 253, "a small image")
    expect(places(.default, image: picture(30, 30)), image: rect(16, 7, 30, 30), title: CGPoint(x: 61, y: 0), height: 44, separator: 61, width: 243, "an image")
    expect(places(.default, image: picture(60, 60)), image: rect(16, 0, 44, 44), title: CGPoint(x: 75, y: 0), height: 44, separator: 75, width: 229,
           "QUIRK: an image higher than the row is made as high as the row")
    expect(places(.default, image: picture(60, 60), lines: 0), image: rect(16, 11.5, 60, 60), title: CGPoint(x: 91, y: 0), height: 83, separator: 91, width: 213,
           "QUIRK: one beside a title of any number of lines makes the row higher")
    expect(places(.subtitle, image: nil), image: .zero, title: CGPoint(x: 16, y: 9), detail: 32.5, height: 63, separator: 16, width: 288, "a subtitle")
    expect(places(.subtitle, image: picture(30, 30)), image: rect(16, 16.5, 30, 30), title: CGPoint(x: 61, y: 9), detail: 32.5, height: 63, separator: 61, width: 243,
           "a subtitle and an image")
    expect(places(.subtitle, image: picture(150, 100)), image: rect(16, 0, 95, 63), title: CGPoint(x: 126, y: 9), detail: 32.5, height: 63, separator: 126, width: 178, "a wide one")
    expect(places(.value1, image: picture(30, 30)), image: rect(16, 7, 30, 30), title: CGPoint(x: 61, y: 12), detail: 12, height: 44, separator: 61, width: 243, "a value")
    expect(places(.default, image: picture(30, 30), table: .insetGrouped), image: rect(16, 7, 30, 30), title: CGPoint(x: 61, y: 0), height: 44, separator: 61, width: 211,
           "a grouped row")
    expect(places(.default, image: picture(30, 30), loose: true), image: rect(8, 7, 30, 30), title: CGPoint(x: 53, y: 0), height: 44, separator: 53, width: 259, "outside a window")

    // What moves the title and what does not.
    expect(places(.default, image: picture(30, 30)) { $1.indentationLevel = 2 }, image: rect(16, 7, 30, 30), title: CGPoint(x: 81, y: 0), height: 44, separator: 61, width: 243,
           "QUIRK: an indentation moves the title alone")
    expect(places(.default, image: picture(30, 30)) { $1.separatorInset = UIEdgeInsets(top: 0, left: 3, bottom: 0, right: 7) }, image: rect(16, 7, 30, 30),
           title: CGPoint(x: 61, y: 0), height: 44, separator: 3, width: 310, "an inset given to the cell")
    expect(places(.default, image: picture(30, 30)) { $1.separatorInset = UIEdgeInsets(top: 0, left: 80, bottom: 0, right: 6) }, image: rect(16, 7, 30, 30),
           title: CGPoint(x: 80, y: 0), height: 44, separator: 80, width: 234, "QUIRK: a wider one moves the title")
    expect(places(.default, image: picture(30, 30)) { $1.contentView.layoutMargins = UIEdgeInsets(top: 0, left: 40, bottom: 0, right: 20) }, image: rect(40, 7, 30, 30),
           title: CGPoint(x: 85, y: 0), height: 44, separator: 85, width: 219, "margins given to the content")
    let automatic = places(.default, image: picture(30, 30)) { table, _ in
        table.separatorInset = UIEdgeInsets(top: 0, left: 40, bottom: 0, right: 5)
        table.separatorInsetReference = .fromAutomaticInsets
    }
    expect(automatic, image: rect(16, 7, 30, 30), title: CGPoint(x: 61, y: 0), height: 44, separator: 56, width: 243, "QUIRK: an inset from the automatic one goes by the margin")

    // The gap between a title and its subtitle, by the height of the cell and the size of the title's font.
    func gap(_ size: CGFloat, _ height: CGFloat) -> CGFloat {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: nil)
        cell.textLabel?.font = UIFont(name: "Helvetica", size: size)
        cell.detailTextLabel?.font = UIFont(name: "Helvetica", size: 9)
        cell.textLabel?.text = "Rg"
        cell.detailTextLabel?.text = "Dg"
        cell.frame = CGRect(x: 0, y: 0, width: 320, height: height)
        cell.layoutIfNeeded()
        return cell.detailTextLabel!.frame.minY - cell.textLabel!.frame.maxY
    }
    for (size, values) in [(10, [(31, 0), (32, 1), (33, 2), (100, 2)]), (13, [(40, 0), (41, 0.5), (42, 1.5), (43, 2.5)]), (17, [(54, 0), (55, 1), (56, 2), (57, 3), (150, 3)]),
                           (30, [(95, 0), (96, 0.5), (100, 4.5), (101, 5.5), (150, 5.5)])] as [(CGFloat, [(CGFloat, CGFloat)])] {
        for (height, value) in values { check(gap(size, height) == value, "the gap under a title of \(size) points in a cell \(height) high: \(gap(size, height))") }
    }
}

@MainActor func runCellHeightTests() {
    // The labels' fonts, which grow with the text size a person chooses.
    for (style, title, detail) in [(.default, .body, nil), (.value1, .body, .body), (.value2, .footnote, .footnote), (.subtitle, .body, .subheadline)]
        as [(UITableViewCell.CellStyle, UIFont.TextStyle, UIFont.TextStyle?)] {
        let cell = UITableViewCell(style: style, reuseIdentifier: nil), labels = [cell.textLabel, cell.detailTextLabel].compactMap { $0 }
        check(labels.map(\.font) == [title, detail].compactMap { $0.map { UIFont.preferredFont(forTextStyle: $0) } } && labels.allSatisfy(\.adjustsFontForContentSizeCategory),
              "the fonts of a cell of style \(style.rawValue)")
        check(labels.map(\.font.lineHeight) == [title, detail].compactMap { $0.map { UIFont.preferredFont(forTextStyle: $0).lineHeight } }, "and their lines")
    }
    /// The height a cell fits in: with a title of one line, of any number, with a subtitle, and beside a tall image.
    func heights(_ font: UIFont) -> [CGFloat] {
        func height(_ style: UITableViewCell.CellStyle, lines: Int, image: UIImage? = nil) -> CGFloat {
            let cell = UITableViewCell(style: style, reuseIdentifier: nil)
            cell.textLabel?.text = "Row"
            cell.textLabel?.font = font
            cell.textLabel?.numberOfLines = lines
            cell.detailTextLabel?.text = "D"
            cell.imageView?.image = image
            return cell.sizeThatFits(CGSize(width: 320, height: 0)).height
        }
        return [height(.default, lines: 1), height(.default, lines: 0), height(.subtitle, lines: 1), height(.default, lines: 0, image: picture(20, 100)), height(.default, lines: 1, image: picture(20, 100))]
    }
    for (style, values) in [(.largeTitle, [81, 82, 101, 141, 81]), (.title1, [67, 67, 86, 134, 67]), (.title2, [55, 54, 73, 128, 55]), (.title3, [49, 49, 68, 125, 49]), (.body, [43, 43, 62, 122, 43]),
                            (.callout, [41, 40, 59, 121, 41]), (.subheadline, [40, 40, 58, 120, 40]), (.footnote, [40, 40, 53, 118, 40]), (.caption1, [40, 40, 50, 116, 40])] as [(UIFont.TextStyle, [CGFloat])] {
        let found = heights(.preferredFont(forTextStyle: style))
        check(found == values, "cells in \(style.rawValue): \(found), not \(values)")
    }
    for (size, values) in [(12, [40, 40, 45, 112, 40]), (20, [40, 44, 63, 120, 40]), (30, [59, 66, 85, 130, 59])] as [(CGFloat, [CGFloat])] {
        let found = heights(UIFont(name: "Helvetica", size: size)!)
        check(found == values, "cells in Helvetica at \(size): \(found), not \(values)")
    }
    for (size, values) in [(12, [40, 40, 49, 115, 40]), (20, [45, 47, 66, 123, 45]), (30, [69, 70, 89, 135, 69])] as [(CGFloat, [CGFloat])] {
        let found = heights(.systemFont(ofSize: size))
        check(found == values, "cells in the system font at \(size): \(found), not \(values)")
    }
}

@MainActor func runInsetGroupedMarginTests() {
    let rows = Rows(), window = UIWindow(frame: CGRect(x: 0, y: 0, width: 800, height: 600))
    func sides(_ view: UIView) -> [CGFloat] { [view.layoutMargins.left, view.layoutMargins.right] }
    func first(_ table: UITableView) -> UITableViewCell { table.cellForRow(at: IndexPath(row: 0, section: 0))! }
    /// Where the rows are across, the cell's margins and the separator's inset at the left.
    func expect(_ table: UITableView, x: CGFloat, width: CGFloat, margin: CGFloat, separator: CGFloat? = nil, _ what: String) {
        table.layoutIfNeeded()
        let row = table.rectForRow(at: IndexPath(row: 0, section: 0)), cell = first(table)
        check(row.minX == x && row.width == width && sides(cell) == [margin, margin] && sides(cell.contentView) == [margin, margin]
              && cell.separatorInset.left == separator ?? margin, "\(what): \(row) \(sides(cell)) \(cell.separatorInset.left)")
    }
    // QUIRK: the rows are at the table's own margins, whatever they are; what is in them has margins of its own, 16 points
    // or, in a table wider than 402, 20, unless the table has no margin at one side.
    for (left, right, width, margin, separator) in [(1, 1, 398, 16, 16), (8, 8, 384, 16, 16), (40, 40, 320, 16, 16), (2, 8, 390, 16, 16), (100, 100, 200, 16, 16),
                                                    (0, 0, 400, 8, 16), (1, 0, 399, 8, 15), (8, 0, 392, 8, 8), (0, 16, 384, 8, 16)] as [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)] {
        let made = table(.insetGrouped, rows, width: 400, margins: UIEdgeInsets(top: 0, left: left, bottom: 0, right: right))
        expect(made, x: left, width: width, margin: margin, separator: separator, "margins of \(left) and \(right)")
    }
    expect(table(.insetGrouped, rows, width: 402), x: 8, width: 386, margin: 16, "a table 402 wide")
    expect(table(.insetGrouped, rows, width: 403), x: 8, width: 387, margin: 20, "one 403 wide")
    let changing = table(.insetGrouped, rows, width: 400)
    changing.layoutMargins = UIEdgeInsets(top: 0, left: 30, bottom: 0, right: 50)
    expect(changing, x: 30, width: 320, margin: 16, "margins changed after a layout")

    // QUIRK: a table without margins of its own takes 16 points at each side as it enters a window, or 20 if it is wider
    // than 402 then, and keeps them.
    let narrow = table(.insetGrouped, rows, width: 300, in: window)
    check(sides(narrow) == [16, 16], "a narrow table's margins in a window: \(sides(narrow))")
    expect(narrow, x: 16, width: 268, margin: 16, "in a window")
    narrow.frame.size.width = 600
    check(sides(narrow) == [16, 16], "the same once it is wide: \(sides(narrow))")
    expect(narrow, x: 16, width: 568, margin: 20, "made wider")
    let wide = table(.plain, rows, width: 500, in: window)
    check(sides(wide) == [20, 20] && sides(first(wide)) == [20, 20] && first(wide).textLabel!.frame.minX == 20, "a wide one's: \(sides(wide)) \(first(wide).textLabel!.frame)")
    wide.removeFromSuperview()
    check(sides(wide) == [20, 20], "and after it leaves")
    let given = table(.plain, rows, width: 500, margins: UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8), in: window)
    check(sides(given) == [8, 8] && first(given).textLabel!.frame.minX == 16, "margins the program gave stay, though they are the usual ones: \(sides(given))")
    let inside = UITableView(frame: CGRect(x: 0, y: 0, width: 500, height: 300)), holder = UIView(frame: inside.frame)
    holder.addSubview(inside)
    check(sides(inside) == [8, 8], "outside a window: \(sides(inside))")
    window.addSubview(holder)
    check(sides(inside) == [20, 20], "with the view it is in: \(sides(inside))")
    let scroll = UIScrollView(frame: holder.frame)
    window.addSubview(scroll)
    check(sides(scroll) == [8, 8], "another scroll view has the usual margins: \(sides(scroll))")
    for view in [narrow, given, holder, scroll] { view.removeFromSuperview() }

    // A header's title keeps its room beside the rows, and a swiped or edited row stays at the margins.
    final class Titled: Rows { func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? { "Header" } }
    let titled = Titled(), headed = table(.insetGrouped, titled, width: 400, margins: UIEdgeInsets(top: 0, left: 40, bottom: 0, right: 30))
    let header = headed.headerView(forSection: 0)!
    check(header.frame.minX == 0 && header.frame.width == 400 && header.contentView.frame.minX == 40 && header.contentView.frame.width == 330,
          "the header's content is over the rows: \(header.frame) \(header.contentView.frame)")
    headed.setEditing(true, animated: false)
    headed.layoutIfNeeded()
    let edited = first(headed)
    check(edited.frame.minX == 40 && edited.frame.width == 330, "a row being edited: \(edited.frame)")
}

/// Headers and footers of an inset grouped table while its margins and its width change.
@MainActor func runHeaderMarginTests() {
    /// A header and a footer for each request, whose content is half as high as it is wide or shows text that wraps.
    final class Headed: Rows {
        var wraps = false
        func view() -> UIView {
            let view = UITableViewHeaderFooterView(reuseIdentifier: nil)
            if wraps {
                var content = UIListContentConfiguration.groupedHeader()
                content.text = (0..<30).map { "word\($0)" }.joined(separator: " ")
                view.contentConfiguration = content
                return view
            }
            let inside = UIView(), content = view.contentView
            inside.translatesAutoresizingMaskIntoConstraints = false
            content.addSubview(inside)
            NSLayoutConstraint.activate([inside.leftAnchor.constraint(equalTo: content.leftAnchor), inside.rightAnchor.constraint(equalTo: content.rightAnchor),
                                         inside.topAnchor.constraint(equalTo: content.topAnchor), inside.bottomAnchor.constraint(equalTo: content.bottomAnchor),
                                         inside.heightAnchor.constraint(equalTo: inside.widthAnchor, multiplier: 0.5)])
            return view
        }
        func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? { view() }
        func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? { view() }
    }
    final class Titled: Rows {
        func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? { "Header" }
        func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? { "Footer" }
    }
    func sides(_ left: CGFloat, _ right: CGFloat) -> UIEdgeInsets { UIEdgeInsets(top: 0, left: left, bottom: 0, right: right) }
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 800, height: 900))
    /// Changes the margins and the width of a table that was laid out, and looks at its header and footer each time.
    func follow(_ rows: Rows, _ look: (UITableViewHeaderFooterView, CGFloat, CGFloat, String) -> Void) {
        let made = table(.insetGrouped, rows, width: 400, margins: sides(80, 80), in: window)
        made.frame.size.height = 900
        made.layoutIfNeeded()
        let first = made.headerView(forSection: 0)
        for (margins, width) in [(sides(80, 80), 400), (sides(20, 20), 400), (sides(20, 20), 600), (sides(10, 50), 600)] as [(UIEdgeInsets, CGFloat)] {
            made.layoutMargins = margins
            made.frame.size.width = width
            made.layoutIfNeeded()
            let inner = width - margins.left - margins.right
            for (view, name) in [(made.headerView(forSection: 0), "header"), (made.footerView(forSection: 0), "footer")] {
                guard let view else { check(false, "the \(name) is on show"); continue }
                let what = "the \(name) with margins of \(margins.left) and \(margins.right) in \(width) points"
                check(view.contentView.frame.minX == margins.left && view.contentView.frame.width == inner && view.frame.width == width, "\(what): \(view.contentView.frame)")
                look(view, width, inner, what)
            }
            check(made.headerView(forSection: 0) === first, "the header on show stays")
        }
        made.removeFromSuperview()
    }
    let headed = Headed()
    follow(headed) { view, _, inner, what in check(view.frame.height == inner / 2, "\(what) is as high as its content: \(view.frame.height)") }
    headed.wraps = true
    var heights: [CGFloat] = []
    follow(headed) { view, _, inner, what in
        let needed = view.contentView.subviews.first?.sizeThatFits(CGSize(width: inner, height: 0)).height ?? .infinity
        check(view.frame.height >= needed, "\(what) has room for its text: \(view.frame.height) of \(needed)")
        heights.append(view.frame.height)
    }
    check(heights[0] > heights[2] && heights[2] > heights[4] && heights[0] == heights[1], "the wider the lower: \(heights)")
    // A title stands 16 points into the rows, or 20 in a table wider than 402.
    follow(Titled()) { view, width, _, what in
        func label(_ view: UIView) -> UILabel? { view as? UILabel ?? view.subviews.lazy.compactMap(label).first }
        let title = label(view.contentView), x = title.map { $0.convert($0.bounds, to: view.contentView).minX }
        check(x == (width > 402 ? 20 : 16), "the title of \(what): \(x ?? -1)")
    }
}
