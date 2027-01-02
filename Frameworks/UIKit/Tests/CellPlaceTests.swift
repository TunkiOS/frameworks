import Foundation
import UIKit

// Where the text of cells is for their indentation, inset, margins and fonts, what cells are after an archive, and what views hear of
// margins from above. Every expected line was written by the same code over the system's UIKit on Mac Catalyst 27.0.

/// Where the text of cells begins as their indentation, separator inset, margins and image change, in a table, in editing and alone.
@MainActor func indentedCellLines(_ window: UIWindow) -> [String] {
    var lines: [String] = []
    let picture = UIGraphicsImageRenderer(size: CGSize(width: 30, height: 30)).image { _ in }
    for image in [nil, picture] {
        for margin in [nil, 0, 40] as [CGFloat?] {
            for inset in [nil, 0, 5, 30, 90] as [CGFloat?] {
                let source = MadeRows()
                source.cells = [0, 1, 4, 8].map { level in
                    let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
                    cell.textLabel!.text = "Row"
                    cell.imageView!.image = image
                    if let margin { cell.layoutMargins.left = margin }
                    if let inset { cell.separatorInset.left = inset }
                    cell.indentationLevel = level
                    return cell
                }
                var found: [String] = []
                func add(_ name: String) { found.append(name + " " + source.cells.map { figure($0.textLabel!.frame.minX) }.joined(separator: ",")) }
                for cell in source.cells {
                    cell.frame = CGRect(x: 0, y: 0, width: 400, height: 44)
                    window.rootViewController!.view.addSubview(cell)
                    cell.layoutIfNeeded()
                }
                if margin == nil { add("alone") }
                let table = UITableView(frame: CGRect(x: 0, y: 0, width: 400, height: 500))
                table.rowHeight = 44
                table.dataSource = source
                window.rootViewController!.view.addSubview(table)
                table.layoutIfNeeded()
                add("table")
                if margin == nil {
                    table.isEditing = true
                    table.layoutIfNeeded()
                    add("editing")
                }
                table.removeFromSuperview()
                lines.append("\(image == nil ? "text" : "image") margin \(margin.map(figure) ?? "-") inset \(inset.map(figure) ?? "-"): " + found.joined(separator: " "))
            }
        }
    }
    return lines
}

/// The cells a test made beforehand, as the rows of a table.
final class MadeRows: NSObject, UITableViewDataSource {
    var cells: [UITableViewCell] = []
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { cells.count }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell { cells[indexPath[1]] }
}

/// The labels of cells whose title and detail have fonts of two sizes.
@MainActor func twoFontLines(_ window: UIWindow) -> [String] {
    var lines: [String] = []
    for style in [UITableViewCell.CellStyle.value1, .value2] {
        for (title, detail) in [(17, 17), (11, 17), (17, 11), (24, 17), (17, 24), (11, 30), (30, 11)] as [(CGFloat, CGFloat)] {
            let cell = UITableViewCell(style: style, reuseIdentifier: nil)
            cell.frame = CGRect(x: 0, y: 0, width: 400, height: 60)
            cell.textLabel!.text = "Name"
            cell.detailTextLabel!.text = "Detail"
            cell.textLabel!.font = UIFont(name: "Helvetica", size: title)
            cell.detailTextLabel!.font = UIFont(name: "Helvetica", size: detail)
            window.rootViewController!.view.addSubview(cell)
            cell.layoutIfNeeded()
            lines.append("\(style.rawValue) \(figure(title)) \(figure(detail)): \(figure(cell.textLabel!.frame.minY)) \(figure(cell.detailTextLabel!.frame.minY))")
            cell.removeFromSuperview()
        }
    }
    return lines
}

/// Where sections begin in tables whose headers are given space above them.
@MainActor func headerPaddingLines(_ window: UIWindow) -> [String] {
    var lines: [String] = []
    for style in [UITableView.Style.plain, .grouped, .insetGrouped] {
        for padding in [nil, 0, 5, 30] as [CGFloat?] {
            for title in ["Title", nil] {
                let table = UITableView(frame: CGRect(x: 0, y: 0, width: 400, height: 500), style: style), source = TitledRows()
                source.title = title
                table.rowHeight = 50
                table.sectionHeaderHeight = 33
                if let padding { table.sectionHeaderTopPadding = padding }
                table.dataSource = source
                window.rootViewController!.view.addSubview(table)
                table.layoutIfNeeded()
                lines.append("\(style.rawValue) \(padding.map(figure) ?? "-") \(title ?? "none"): "
                    + [0, 1].map { figure(table.rectForHeader(inSection: $0).minY) + " " + figure(table.rectForRow(at: at($0, 0)).minY) }.joined(separator: " ") + " of \(figure(table.contentSize.height))")
                table.removeFromSuperview()
            }
        }
    }
    return lines
}

/// Two sections of a row with a title, or none.
final class TitledRows: NSObject, UITableViewDataSource {
    var title: String?
    func numberOfSections(in tableView: UITableView) -> Int { 2 }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 1 }
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? { title }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell { UITableViewCell() }
}

/// A rectangle in few characters.
func area(_ rect: CGRect) -> String { "\(figure(rect.minX)),\(figure(rect.minY)) \(figure(rect.width))x\(figure(rect.height))" }

/// What cells, tables and collection views look like once they were read back from an archive.
@MainActor func readBackLines(_ window: UIWindow) -> [String] {
    func back<T: UIView>(_ view: T) -> T {
        let reader = try! NSKeyedUnarchiver(forReadingFrom: NSKeyedArchiver.archivedData(withRootObject: view, requiringSecureCoding: false))
        reader.requiresSecureCoding = false
        // The system's class of the same name may be in the process as well.
        reader.setClass(UIFont.self, forClassName: "UIFont")
        return reader.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as! T
    }
    var lines: [String] = []
    for style in [UITableViewCell.CellStyle.default, .value1, .value2, .subtitle] {
        for change in ["as made", "accessories", "indented", "inset", "selected", "font"] {
            let cell = UITableViewCell(style: style, reuseIdentifier: "x")
            cell.textLabel!.text = "Name"
            cell.detailTextLabel?.text = "Detail"
            cell.textLabel!.font = UIFont(name: "Helvetica", size: 17)
            cell.detailTextLabel?.font = UIFont(name: "Helvetica", size: 13)
            cell.frame = CGRect(x: 0, y: 0, width: 300, height: 44)
            switch change {
            case "accessories": (cell.accessoryType, cell.editingAccessoryType) = (.detailDisclosureButton, .checkmark)
            case "indented": (cell.indentationLevel, cell.indentationWidth) = (2, 7)
            case "inset": cell.separatorInset.left = 40
            case "selected": (cell.isSelected, cell.accessoryType, cell.selectionStyle, cell.focusStyle) = (true, .checkmark, .gray, .custom)
            case "font": cell.textLabel!.font = UIFont(name: "Helvetica", size: 11)
            default: break
            }
            for name in ["new", "shown"] {
                let read = back(cell)
                window.rootViewController!.view.addSubview(read)
                read.layoutIfNeeded()
                let kept = [read.accessoryType.rawValue, read.editingAccessoryType.rawValue, read.selectionStyle.rawValue, read.focusStyle.rawValue, read.isSelected ? 1 : 0]
                let title = read.textLabel!, detail = read.detailTextLabel
                var line = "\(style.rawValue) \(change) \(name): \(kept) \(figure(read.separatorInset.left))"
                line += " title \(area(title.frame)) \(figure(title.font.pointSize))"
                if let detail { line += " detail \(area(detail.frame)) \(figure(detail.font.pointSize))" }
                lines.append(line)
                read.removeFromSuperview()
                window.rootViewController!.view.addSubview(cell)
                cell.layoutIfNeeded()
            }
            cell.removeFromSuperview()
        }
    }
    let items = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout()), rows = UITableView()
    lines.append("selecting in editing: \(items.allowsSelectionDuringEditing) \(back(items).allowsSelectionDuringEditing) \(rows.allowsSelectionDuringEditing) \(back(rows).allowsSelectionDuringEditing)")
    return lines
}

/// A view that counts how often it is told of other margins.
final class ToldView: UIView {
    var told = 0
    override func layoutMarginsDidChange() {
        super.layoutMarginsDidChange()
        told += 1
    }
}

/// What three views, one in the other, are told of the margins they have from above.
@MainActor func toldMarginLines(_ window: UIWindow) -> [String] {
    let views = (0..<3).map { _ in ToldView(frame: CGRect(x: 0, y: 0, width: 200, height: 100)) }, root = window.rootViewController!.view!
    var lines: [String] = []
    func add(_ name: String) {
        window.layoutIfNeeded()
        lines.append("\(name): \(views.map(\.told)) \(views.map { sides($0.layoutMargins) }.joined(separator: " "))")
        for view in views { view.told = 0 }
    }
    for view in views { view.preservesSuperviewLayoutMargins = true }
    views[0].addSubview(views[1])
    views[1].addSubview(views[2])
    add("made")
    root.addSubview(views[0])
    add("added")
    root.layoutMargins.left = 60
    add("margin 60")
    views[0].frame.origin.x = 30
    add("moved by 30")
    views[0].frame.origin.x = 100
    add("moved by 100")
    views[1].frame.size.width = 190
    add("narrower")
    views[1].layoutMargins.left = 70
    add("margin 70 inside")
    views[1].preservesSuperviewLayoutMargins = false
    add("not preserved inside")
    views[0].frame.origin.x = 0
    add("moved back")
    views[0].removeFromSuperview()
    root.layoutMargins.left = 8
    return lines
}

/// The guide of views two levels down as a view comes into one with margins, before and after layout.
@MainActor func guideLines(_ window: UIWindow) -> [String] {
    var lines: [String] = []
    for laidOut in [false, true] {
        let views = (0..<3).map { _ in UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 100)) }, pinned = UIView()
        for view in views { view.preservesSuperviewLayoutMargins = true }
        views[0].addSubview(views[1])
        views[1].addSubview(views[2])
        views[2].addSubview(pinned)
        pinned.translatesAutoresizingMaskIntoConstraints = false
        let guide = views[2].layoutMarginsGuide
        NSLayoutConstraint.activate([pinned.leadingAnchor.constraint(equalTo: guide.leadingAnchor), pinned.trailingAnchor.constraint(equalTo: guide.trailingAnchor),
                                     pinned.topAnchor.constraint(equalTo: guide.topAnchor), pinned.bottomAnchor.constraint(equalTo: guide.bottomAnchor)])
        if laidOut { views[0].layoutIfNeeded() }
        window.rootViewController!.view.addSubview(views[0])
        lines.append("\(laidOut) added: \(sides(views[2].layoutMargins)) \(area(guide.layoutFrame))")
        views[0].layoutIfNeeded()
        lines.append("\(laidOut) after layout: \(area(guide.layoutFrame)) \(area(pinned.frame))")
        window.rootViewController!.view.layoutMargins.left = 50
        lines.append("\(laidOut) margin 50: \(sides(views[2].layoutMargins)) \(area(guide.layoutFrame))")
        window.layoutIfNeeded()
        lines.append("\(laidOut) after layout: \(area(guide.layoutFrame)) \(area(pinned.frame))")
        window.rootViewController!.view.layoutMargins.left = 8
        views[0].removeFromSuperview()
    }
    return lines
}

@MainActor func runIndentedCellTests() {
    let window = placeWindow()
    checkPlaces(indentedCellLines(window), [
        "text margin - inset -: alone 20,30,60,100 table 16,26,56,96 editing 16,16,16,56",
        "text margin - inset 0: alone 20,30,60,100 table 16,16,40,80 editing 16,16,16,40",
        "text margin - inset 5: alone 25,35,65,105 table 16,16,45,85 editing 16,16,16,45",
        "text margin - inset 30: alone 50,60,90,130 table 30,40,70,110 editing 16,16,30,70",
        "text margin - inset 90: alone 110,120,150,190 table 90,100,130,170 editing 50,60,90,130",
        "text margin 0 inset -: table 16,26,56,96",
        "text margin 0 inset 0: table 16,16,40,80",
        "text margin 0 inset 5: table 16,16,45,85",
        "text margin 0 inset 30: table 30,40,70,110",
        "text margin 0 inset 90: table 90,100,130,170",
        "text margin 40 inset -: table 40,50,80,120",
        "text margin 40 inset 0: table 40,40,40,80",
        "text margin 40 inset 5: table 40,40,45,85",
        "text margin 40 inset 30: table 40,40,70,110",
        "text margin 40 inset 90: table 90,100,130,170",
        "image margin - inset -: alone 65,75,105,145 table 61,71,101,141 editing 61,71,101,141",
        "image margin - inset 0: alone 65,65,65,100 table 61,61,61,80 editing 61,61,61,61",
        "image margin - inset 5: alone 65,65,65,105 table 61,61,61,85 editing 61,61,61,61",
        "image margin - inset 30: alone 65,65,90,130 table 61,61,70,110 editing 61,61,61,70",
        "image margin - inset 90: alone 110,120,150,190 table 90,100,130,170 editing 61,61,90,130",
        "image margin 0 inset -: table 61,71,101,141",
        "image margin 0 inset 0: table 61,61,61,80",
        "image margin 0 inset 5: table 61,61,61,85",
        "image margin 0 inset 30: table 61,61,70,110",
        "image margin 0 inset 90: table 90,100,130,170",
        "image margin 40 inset -: table 85,95,125,165",
        "image margin 40 inset 0: table 85,85,85,85",
        "image margin 40 inset 5: table 85,85,85,85",
        "image margin 40 inset 30: table 85,85,85,110",
        "image margin 40 inset 90: table 90,100,130,170",
    ])
    checkPlaces(twoFontLines(window), [
        "1 17 17: 20 20",
        "1 11 17: 25 20",
        "1 17 11: 20 25",
        "1 24 17: 16 21",
        "1 17 24: 21 16",
        "1 11 30: 27 12",
        "1 30 11: 12 27",
        "2 17 17: 20 20",
        "2 11 17: 25 20",
        "2 17 11: 20 25",
        "2 24 17: 16 21",
        "2 17 24: 21 16",
        "2 11 30: 27 12",
        "2 30 11: 12 27",
    ])
    window.isHidden = true
}

@MainActor func runHeaderPaddingTests() {
    let window = placeWindow()
    checkPlaces(headerPaddingLines(window), [
        "0 - Title: 22 55 127 160 of 210",
        "0 - none: 0 0 50 50 of 100",
        "0 0 Title: 0 33 83 116 of 166",
        "0 0 none: 0 0 50 50 of 100",
        "0 5 Title: 5 38 93 126 of 176",
        "0 5 none: 0 0 50 50 of 100",
        "0 30 Title: 30 63 143 176 of 226",
        "0 30 none: 0 0 50 50 of 100",
        "1 - Title: 0 33 100.5 133.5 of 221",
        "1 - none: 35 35 102.5 135.5 of 223",
        "1 0 Title: 0 33 100.5 133.5 of 221",
        "1 0 none: 35 35 102.5 135.5 of 223",
        "1 5 Title: 5 38 110.5 143.5 of 231",
        "1 5 none: 35 35 102.5 135.5 of 223",
        "1 30 Title: 30 63 160.5 193.5 of 281",
        "1 30 none: 35 35 102.5 135.5 of 223",
        "2 - Title: 0 33 100.5 133.5 of 221",
        "2 - none: 35 35 102.5 135.5 of 223",
        "2 0 Title: 0 33 100.5 133.5 of 221",
        "2 0 none: 35 35 102.5 135.5 of 223",
        "2 5 Title: 5 38 110.5 143.5 of 231",
        "2 5 none: 35 35 102.5 135.5 of 223",
        "2 30 Title: 30 63 160.5 193.5 of 281",
        "2 30 none: 35 35 102.5 135.5 of 223",
    ])
    window.isHidden = true
}

@MainActor func runCellReadBackTests() {
    let window = placeWindow()
    checkPlaces(readBackLines(window), [
        "0 as made new: [0, 0, 3, 0, 0] 20 title 20,0 272x44 17",
        "0 as made shown: [0, 0, 3, 0, 0] 20 title 20,0 272x44 17",
        "0 accessories new: [2, 3, 3, 0, 0] 20 title 20,0 221.5x44 17",
        "0 accessories shown: [2, 3, 3, 0, 0] 20 title 20,0 221.5x44 17",
        "0 indented new: [0, 0, 3, 0, 0] 20 title 34,0 258x44 17",
        "0 indented shown: [0, 0, 3, 0, 0] 20 title 34,0 258x44 17",
        "0 inset new: [0, 0, 3, 0, 0] 60 title 60,0 232x44 17",
        "0 inset shown: [0, 0, 3, 0, 0] 60 title 60,0 232x44 17",
        "0 selected new: [3, 0, 2, 1, 0] 20 title 20,0 240x44 17",
        "0 selected shown: [3, 0, 2, 1, 0] 20 title 20,0 240x44 17",
        "0 font new: [0, 0, 3, 0, 0] 20 title 20,0 272x44 11",
        "0 font shown: [0, 0, 3, 0, 0] 20 title 20,0 272x44 11",
        "1 as made new: [0, 0, 3, 0, 0] 20 title 20,12 45.5x20 17 detail 258.5,15 33.5x16 13",
        "1 as made shown: [0, 0, 3, 0, 0] 20 title 20,12 45.5x20 17 detail 258.5,15 33.5x16 13",
        "1 accessories new: [2, 3, 3, 0, 0] 20 title 20,12 45.5x20 17 detail 208,15 33.5x16 13",
        "1 accessories shown: [2, 3, 3, 0, 0] 20 title 20,12 45.5x20 17 detail 208,15 33.5x16 13",
        "1 indented new: [0, 0, 3, 0, 0] 20 title 34,12 45.5x20 17 detail 258.5,15 33.5x16 13",
        "1 indented shown: [0, 0, 3, 0, 0] 20 title 34,12 45.5x20 17 detail 258.5,15 33.5x16 13",
        "1 inset new: [0, 0, 3, 0, 0] 60 title 60,12 45.5x20 17 detail 258.5,15 33.5x16 13",
        "1 inset shown: [0, 0, 3, 0, 0] 60 title 60,12 45.5x20 17 detail 258.5,15 33.5x16 13",
        "1 selected new: [3, 0, 2, 1, 0] 20 title 20,12 45.5x20 17 detail 226.5,15 33.5x16 13",
        "1 selected shown: [3, 0, 2, 1, 0] 20 title 20,12 45.5x20 17 detail 226.5,15 33.5x16 13",
        "1 font new: [0, 0, 3, 0, 0] 20 title 20,16 29.5x13 11 detail 258.5,14 33.5x16 13",
        "1 font shown: [0, 0, 3, 0, 0] 20 title 20,16 29.5x13 11 detail 258.5,14 33.5x16 13",
        "2 as made new: [0, 0, 3, 0, 0] 20 title 20,12 91x20 17 detail 117,15 33.5x16 13",
        "2 as made shown: [0, 0, 3, 0, 0] 20 title 20,12 91x20 17 detail 117,15 33.5x16 13",
        "2 accessories new: [2, 3, 3, 0, 0] 20 title 20,12 91x20 17 detail 117,15 33.5x16 13",
        "2 accessories shown: [2, 3, 3, 0, 0] 20 title 20,12 91x20 17 detail 117,15 33.5x16 13",
        "2 indented new: [0, 0, 3, 0, 0] 20 title 34,12 91x20 17 detail 131,15 33.5x16 13",
        "2 indented shown: [0, 0, 3, 0, 0] 20 title 34,12 91x20 17 detail 131,15 33.5x16 13",
        "2 inset new: [0, 0, 3, 0, 0] 60 title 60,12 91x20 17 detail 157,15 33.5x16 13",
        "2 inset shown: [0, 0, 3, 0, 0] 60 title 60,12 91x20 17 detail 157,15 33.5x16 13",
        "2 selected new: [3, 0, 2, 1, 0] 20 title 20,12 91x20 17 detail 117,15 33.5x16 13",
        "2 selected shown: [3, 0, 2, 1, 0] 20 title 20,12 91x20 17 detail 117,15 33.5x16 13",
        "2 font new: [0, 0, 3, 0, 0] 20 title 20,16 91x13 11 detail 117,14 33.5x16 13",
        "2 font shown: [0, 0, 3, 0, 0] 20 title 20,16 91x13 11 detail 117,14 33.5x16 13",
        "3 as made new: [0, 0, 3, 0, 0] 20 title 20,4 45.5x20 17 detail 20,24 33.5x16 13",
        "3 as made shown: [0, 0, 3, 0, 0] 20 title 20,4 45.5x20 17 detail 20,24 33.5x16 13",
        "3 accessories new: [2, 3, 3, 0, 0] 20 title 20,4 45.5x20 17 detail 20,24 33.5x16 13",
        "3 accessories shown: [2, 3, 3, 0, 0] 20 title 20,4 45.5x20 17 detail 20,24 33.5x16 13",
        "3 indented new: [0, 0, 3, 0, 0] 20 title 34,4 45.5x20 17 detail 34,24 33.5x16 13",
        "3 indented shown: [0, 0, 3, 0, 0] 20 title 34,4 45.5x20 17 detail 34,24 33.5x16 13",
        "3 inset new: [0, 0, 3, 0, 0] 60 title 60,4 45.5x20 17 detail 60,24 33.5x16 13",
        "3 inset shown: [0, 0, 3, 0, 0] 60 title 60,4 45.5x20 17 detail 60,24 33.5x16 13",
        "3 selected new: [3, 0, 2, 1, 0] 20 title 20,4 45.5x20 17 detail 20,24 33.5x16 13",
        "3 selected shown: [3, 0, 2, 1, 0] 20 title 20,4 45.5x20 17 detail 20,24 33.5x16 13",
        "3 font new: [0, 0, 3, 0, 0] 20 title 20,6 29.5x13 11 detail 20,21 33.5x16 13",
        "3 font shown: [0, 0, 3, 0, 0] 20 title 20,6 29.5x13 11 detail 20,21 33.5x16 13",
        "selecting in editing: false true false false",
    ])
    window.isHidden = true
}

@MainActor func runGuideTests() {
    let window = placeWindow()
    checkPlaces(toldMarginLines(window), [
        "made: [0, 0, 0] 8|8 8|8 8|8",
        "added: [1, 1, 1] 20|8 20|8 20|8",
        "margin 60: [1, 1, 1] 60|8 60|8 60|8",
        "moved by 30: [1, 1, 1] 30|8 30|8 30|8",
        "moved by 100: [1, 1, 1] 8|8 8|8 8|8",
        "narrower: [0, 0, 0] 8|8 8|8 8|8",
        "margin 70 inside: [0, 1, 1] 8|8 70|8 70|8",
        "not preserved inside: [0, 0, 0] 8|8 70|8 70|8",
        "moved back: [1, 0, 0] 60|8 70|8 70|8",
    ])
    checkPlaces(guideLines(window), [
        "false added: 20|8 20,8 172x84",
        "false after layout: 20,8 172x84 20,8 172x84",
        "false margin 50: 50|8 50,8 142x84",
        "false after layout: 50,8 142x84 50,8 142x84",
        "true added: 20|8 20,8 172x84",
        "true after layout: 20,8 172x84 20,8 172x84",
        "true margin 50: 50|8 50,8 142x84",
        "true after layout: 50,8 142x84 50,8 142x84",
    ])
    window.isHidden = true
}
