import Foundation
import UIKit

// Stack views whose views change, what a diffable data source keeps of the selection, and pickers loaded again. Expected values
// were recorded from the system's UIKit on Mac Catalyst 27.0.

private final class SizedView: UIView {
    let size: CGSize
    init(_ width: CGFloat, _ height: CGFloat) {
        size = CGSize(width: width, height: height)
        super.init(frame: .zero)
    }
    required init?(coder: NSCoder) { nil }
    override var intrinsicContentSize: CGSize { size }
}

@MainActor private func window() -> UIWindow {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 800, height: 600))
    window.rootViewController = UIViewController()
    window.isHidden = false
    return window
}

@MainActor func runStackRuleTests() {
    func stack(_ alignment: UIStackView.Alignment, _ distribution: UIStackView.Distribution = .fill, _ views: [SizedView]? = nil) -> (UIStackView, [SizedView]) {
        let views = views ?? [SizedView(30, 20), SizedView(50, 35), SizedView(20, 10)]
        let stack = UIStackView(arrangedSubviews: views)
        stack.frame = CGRect(x: 0, y: 0, width: 200, height: 180)
        stack.alignment = alignment
        stack.distribution = distribution
        stack.spacing = 6
        return (stack, views)
    }
    func fitting(_ stack: UIStackView) -> CGSize { stack.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize) }
    // However many views would rather be smaller, none of them is pressed for it.
    let four = [SizedView(30, 20), SizedView(11, 12), SizedView(50, 35), SizedView(20, 10)]
    check(fitting(stack(.fill, .fill, four).0) == CGSize(width: 129, height: 35), "four views keep the tallest one's height: \(fitting(stack(.fill, .fill, four).0))")
    check(fitting(stack(.fill, .fillEqually, four).0) == CGSize(width: 218, height: 35), "and the widest one's width: \(fitting(stack(.fill, .fillEqually, four).0))")

    for (alignment, top) in [(UIStackView.Alignment.top, 0), (.center, 72.5), (.bottom, 145)] as [(UIStackView.Alignment, CGFloat)] {
        let (row, views) = stack(alignment)
        views[1].isHidden = true
        row.layoutIfNeeded()
        check(views[1].frame.width == 0 && views[1].frame.height == 35 && abs(views[1].frame.minY - top) <= 0.5, "QUIRK: a hidden view keeps its height and place: \(views[1].frame)")
        check(fitting(row) == CGSize(width: 56, height: 20), "and does not count for the stack's: \(fitting(row))")
    }

    for alignment in [UIStackView.Alignment.fill, .center] {
        let (empty, views) = stack(alignment)
        views.forEach { $0.isHidden = true }
        check(fitting(empty) == .zero, "a stack with every view hidden is empty: \(fitting(empty))")
    }

    // Centers stop being evenly spaced before views that resist at 150 are pressed.
    for (priority, widths) in [(Float(150), [18, 50, 0]), (149, [12, 50, 0])] as [(Float, [CGFloat])] {
        let (row, views) = stack(.fill, .equalCentering)
        row.frame.size.width = 80
        for (index, view) in views.enumerated() { view.setContentCompressionResistancePriority(.init(index == 2 ? priority - 1 : priority), for: .horizontal) }
        row.layoutIfNeeded()
        check(views.map(\.frame.width) == widths, "QUIRK: even centers against views that resist at \(priority): \(views.map(\.frame))")
    }

    let (shares, views) = stack(.fill, .fillProportionally)
    shares.setCustomSpacing(15, after: views[0])
    shares.layoutIfNeeded()
    check(zip(views.map(\.frame.width), [53.5, 89.5, 36] as [CGFloat]).allSatisfy { abs($0 - $1) <= 0.5 }, "QUIRK: shares go by the stack's own spacing: \(views.map(\.frame))")
    check(abs(fitting(shares).width - 196) <= 0.5, "QUIRK: and the stack asks for the width where every share fits: \(fitting(shares))")
}

@MainActor func runDiffableSelectionTests() {
    let window = window(), frame = CGRect(x: 0, y: 0, width: 320, height: 480)
    typealias Snapshot = NSDiffableDataSourceSnapshot<Int, String>
    var first = Snapshot()
    first.appendSections([0, 1])
    first.appendItems(["a", "b", "c", "d"], toSection: 0)
    first.appendItems(["e", "f"], toSection: 1)
    var asked: [String] = []
    let changes: [(String, (inout Snapshot) -> Void, [String], [IndexPath], [IndexPath])] = [
        ("an insertion", { $0.insertItems(["x"], afterItem: "a") }, ["x"], [[0, 3]], [[0, 3]]),
        ("a move", { $0.moveItem("c", afterItem: "f") }, [], [[1, 2]], [[1, 2]]),
        ("a deletion", { $0.deleteItems(["c"]) }, [], [], []),
        ("a reload", { $0.reloadItems(["c"]) }, ["c"], [], [[0, 2]]),
        ("a section's reload", { $0.reloadSections([0]) }, ["a", "b", "c", "d"], [], [[0, 2]]),
        ("a reconfiguration", { $0.reconfigureItems(["c"]) }, ["c"], [[0, 2]], [[0, 2]]),
    ]
    for (name, change, cells, rows, items) in changes {
        let table = UITableView(frame: frame), collection = UICollectionView(frame: frame, collectionViewLayout: UICollectionViewFlowLayout())
        table.register(UITableViewCell.self, forCellReuseIdentifier: "c")
        collection.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "c")
        let tableSource = UITableViewDiffableDataSource<Int, String>(tableView: table) { table, path, item in
            asked.append(item)
            return table.dequeueReusableCell(withIdentifier: "c", for: path)
        }
        let collectionSource = UICollectionViewDiffableDataSource<Int, String>(collectionView: collection) { collection, path, item in
            asked.append(item)
            return collection.dequeueReusableCell(withReuseIdentifier: "c", for: path)
        }
        window.rootViewController?.view.addSubview(table)
        window.rootViewController?.view.addSubview(collection)
        tableSource.apply(first, animatingDifferences: false)
        collectionSource.apply(first, animatingDifferences: false)
        table.layoutIfNeeded()
        collection.layoutIfNeeded()
        table.selectRow(at: [0, 2], animated: false, scrollPosition: .none)
        collection.selectItem(at: [0, 2], animated: false, scrollPosition: [])
        var next = first
        change(&next)
        asked = []
        tableSource.apply(next, animatingDifferences: false)
        check(asked.sorted() == cells, "QUIRK: a table in a window asks for the cells of \(name) alone: \(asked)")
        check((table.indexPathsForSelectedRows ?? []) == rows, "the table's selection after \(name): \(table.indexPathsForSelectedRows ?? [])")
        asked = []
        collectionSource.apply(next, animatingDifferences: false)
        check(asked.sorted() == cells, "QUIRK: a collection view in a window asks at once for the cells of \(name): \(asked)")
        check((collection.indexPathsForSelectedItems ?? []) == items, "QUIRK: the collection view's selection after \(name): \(collection.indexPathsForSelectedItems ?? [])")
        table.removeFromSuperview()
        collection.removeFromSuperview()
    }
    window.isHidden = true
}

@MainActor func runPickerReloadTests() {
    let source = PickerSource(), picker = UIPickerView(frame: CGRect(x: 0, y: 0, width: 320, height: 216))
    source.rows = 8
    picker.dataSource = source
    picker.delegate = source
    picker.layoutIfNeeded()
    picker.selectRow(6, inComponent: 0, animated: false)
    picker.selectRow(2, inComponent: 1, animated: false)
    func selected() -> [Int] { [picker.selectedRow(inComponent: 0), picker.selectedRow(inComponent: 1)] }
    source.rows = 4
    picker.reloadAllComponents()
    check(selected() == [6, 2], "loading again keeps the rows: \(selected())")
    picker.layoutIfNeeded()
    check(selected() == [3, 2], "QUIRK: and the next layout selects the last row for one past it: \(selected())")
    check(source.selections.isEmpty, "the delegate is not told")
}

@MainActor func runCalendarRangeTests() {
    let view = UICalendarView(), one = UICalendarSelectionSingleDate(delegate: nil)
    view.calendar = Calendar(identifier: .gregorian)
    view.timeZone = TimeZone(identifier: "UTC")
    view.visibleDateComponents = DateComponents(year: 2024, month: 5, day: 1)
    check(view.visibleDateComponents.calendar != nil && view.visibleDateComponents.timeZone == nil && view.visibleDateComponents.day == nil, "QUIRK: the month shown has no time zone: \(view.visibleDateComponents)")
    view.selectionBehavior = one
    one.selectedDate = DateComponents(year: 2024, month: 5, day: 6)
    check(one.selectedDate?.day == 6 && one.selectedDate?.calendar != nil && one.selectedDate?.timeZone == nil, "QUIRK: nor has a day: \(String(describing: one.selectedDate))")
    let calendar = Calendar(identifier: .gregorian), many = UICalendarSelectionMultiDate(delegate: nil)
    func range(_ month: Int) -> DateInterval {
        DateInterval(start: calendar.date(from: DateComponents(year: 2024, month: month, day: 10))!, end: calendar.date(from: DateComponents(year: 2024, month: 8, day: 10))!)
    }
    view.availableDateRange = range(4)
    check(one.selectedDate?.day == 6, "a day in the range stays selected")
    view.selectionBehavior = many
    many.selectedDates = [DateComponents(year: 2024, month: 5, day: 2), DateComponents(year: 2024, month: 7, day: 1)]
    view.availableDateRange = range(6)
    check(many.selectedDates.map(\.month) == [7], "QUIRK: a day out of the new range is no longer selected: \(many.selectedDates)")
    check(one.selectedDate?.day == 6, "a selection that is replaced keeps its day: \(String(describing: one.selectedDate))")
}

@MainActor func runDatePickerDurationTests() {
    for (style, duration) in [(UIDatePickerStyle.wheels, 25_689), (.inline, 0), (.compact, 0)] as [(UIDatePickerStyle, TimeInterval)] {
        let picker = UIDatePicker()
        picker.timeZone = TimeZone(identifier: "UTC")
        picker.preferredDatePickerStyle = style
        picker.date = Date(timeIntervalSince1970: 1_714_979_289)
        check(picker.countDownDuration == duration, "QUIRK: a picker of dates answers the time of day, style \(style.rawValue): \(picker.countDownDuration)")
    }
}

@MainActor func runListCellHeightTests() {
    let window = window(), target = CGSize(width: 320, height: 0)
    func fitting(_ view: UIView) -> CGFloat { view.systemLayoutSizeFitting(target, withHorizontalFittingPriority: .required, verticalFittingPriority: .fittingSizeLevel).height }
    // 52 points for a cell on a phone and 44 for a sidebar row, and 0.77 of that where the system shows an iPad's rows on a Mac.
    for (name, base, phone) in [("cell", UIListContentConfiguration.cell(), 52), ("sidebar", .sidebarCell(), 44), ("header", .header(), 0)] as [(String, UIListContentConfiguration, CGFloat)] {
        var content = base
        content.text = "A"
        content.textProperties.font = .systemFont(ofSize: 8)
        content.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4)
        let cells = [UITableViewCell(), UICollectionViewCell(), UICollectionViewListCell()], alone = UIListContentView(configuration: content)
        for view in cells + [alone] {
            view.frame = CGRect(x: 0, y: 100, width: 320, height: 10)
            (view as? UITableViewCell)?.contentConfiguration = content
            (view as? UICollectionViewCell)?.contentConfiguration = content
            window.rootViewController?.view.addSubview(view)
        }
        let scale: CGFloat = window.traitCollection.userInterfaceIdiom == .pad ? 0.77 : 1
        let least = max(14, phone * scale)
        for cell in cells {
            let content = (cell as? UITableViewCell)?.contentView ?? (cell as! UICollectionViewCell).contentView
            check(abs(fitting(content) - least) < 0.01, "QUIRK: a \(name)'s content in a \(type(of: cell)) keeps its least height: \(fitting(content))")
        }
        check(abs(fitting(alone) - least) < 0.01, "and on its own: \(fitting(alone))")
    }
    window.isHidden = true
}
