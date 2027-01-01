import Foundation
import UIKit

// How a collection view sizes its cells, headers and footers, tells its prefetching data source what comes, and draws
// lists: accessories, separators, backgrounds and swipe actions; how a diffable data source moves items; and what of
// this is archived. The frames, orders and keys were recorded from the system's UIKit on Mac Catalyst 27.0 with the
// same views; touches follow the documentation, as they could not be observed.

private func ip(_ section: Int, _ item: Int) -> IndexPath { IndexPath(indexes: [section, item]) }

private class ListSource: NSObject, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UICollectionViewDataSourcePrefetching {
    var counts = [4]
    var log: [String] = []
    var texts: [String] = []
    var make: ((UICollectionView, IndexPath) -> UICollectionViewCell)?
    var configure: ((UICollectionViewListCell, IndexPath) -> Void)?
    func numberOfSections(in collectionView: UICollectionView) -> Int { counts.count }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { counts[section] }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if let make { return make(collectionView, indexPath) }
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "c", for: indexPath)
        guard let list = cell as? UICollectionViewListCell else { return cell }
        if let configure { configure(list, indexPath) } else { show("Row", in: list) }
        return list
    }
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        let view = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "h", for: indexPath)
        if let list = view as? UICollectionViewListCell { show("Title", in: list) }
        return view
    }
    func collectionView(_ collectionView: UICollectionView, prefetchItemsAt indexPaths: [IndexPath]) { log.append("fetch\(indexPaths.map { $0[1] })") }
    func collectionView(_ collectionView: UICollectionView, cancelPrefetchingForItemsAt indexPaths: [IndexPath]) {
        log.append("cancel\(indexPaths.map { $0[1] })")
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) { log.append("select\(indexPath[1])") }
}

private func show(_ text: String, in cell: UICollectionViewListCell) {
    var content = cell.defaultContentConfiguration()
    content.text = text
    cell.contentConfiguration = content
}

private func makeView(_ layout: UICollectionViewLayout, _ source: ListSource, _ cell: UICollectionViewCell.Type, height: CGFloat = 480) -> UICollectionView {
    let view = UICollectionView(frame: CGRect(x: 0, y: 0, width: 320, height: height), collectionViewLayout: layout)
    view.register(cell, forCellWithReuseIdentifier: "c")
    for kind in [UICollectionView.elementKindSectionHeader, UICollectionView.elementKindSectionFooter] {
        view.register(UICollectionViewListCell.self, forSupplementaryViewOfKind: kind, withReuseIdentifier: "h")
    }
    view.dataSource = source
    view.delegate = source
    return view
}

private func makeList(_ configuration: UICollectionLayoutListConfiguration, _ source: ListSource, height: CGFloat = 480) -> UICollectionView {
    makeView(UICollectionViewCompositionalLayout.list(using: configuration), source, UICollectionViewListCell.self, height: height)
}

private func cell(_ view: UICollectionView, _ item: Int, _ section: Int = 0) -> UICollectionViewListCell? {
    view.cellForItem(at: ip(section, item)) as? UICollectionViewListCell
}

private func lines(_ view: UICollectionView) -> [CGRect] {
    (view.collectionViewLayout.layoutAttributesForElements(in: view.bounds) ?? [])
        .filter { ($0.representedElementKind ?? "").hasSuffix("Separator") && !$0.isHidden }.map(\.frame).sorted { $0.minY < $1.minY }
}

func runCollectionListTests() {
    runCollectionSizingTests()
    runCollectionPrefetchTests()
    runListAccessoryTests()
    runListSeparatorTests()
    runListOutlineTests()
    runListSwipeTests()
    runDiffableReorderingTests()
    runListArchivingTests()
    runPrototypeNibTests()
    runTableIndexTests()
    runSpringLoadingTests()
}

// MARK: Sizing

/// A cell as large as its index says.
private final class FittingCell: UICollectionViewCell {
    static var asked = 0
    var size = CGSize.zero
    override func preferredLayoutAttributesFitting(_ layoutAttributes: UICollectionViewLayoutAttributes) -> UICollectionViewLayoutAttributes {
        FittingCell.asked += 1
        layoutAttributes.size = size
        return layoutAttributes
    }
}

func runCollectionSizingTests() {
    let source = ListSource()
    source.counts = [7]
    source.make = { view, path in
        let cell = view.dequeueReusableCell(withReuseIdentifier: "c", for: path) as! FittingCell
        cell.size = CGSize(width: [60, 80, 100][path[1] % 3], height: [30, 40][path[1] % 2])
        return cell
    }
    let flow = UICollectionViewFlowLayout()
    flow.estimatedItemSize = CGSize(width: 50, height: 50)
    let view = makeView(flow, source, FittingCell.self)
    view.layoutIfNeeded()
    let frames = (0..<7).map { view.layoutAttributesForItem(at: ip(0, $0))?.frame }
    check(frames == [CGRect(x: 0, y: 5, width: 60, height: 30), CGRect(x: 100, y: 0, width: 80, height: 40), CGRect(x: 220, y: 5, width: 100, height: 30),
                     CGRect(x: 0, y: 50, width: 60, height: 40), CGRect(x: 100, y: 55, width: 80, height: 30), CGRect(x: 220, y: 50, width: 100, height: 40),
                     CGRect(x: 0, y: 100, width: 60, height: 30)], "cells of a flow layout size themselves: \(frames)")
    check(view.contentSize == CGSize(width: 320, height: 130) && view.cellForItem(at: ip(0, 2))?.frame == frames[2], "and the content with them")
    flow.estimatedItemSize = .zero
    view.reloadData()
    view.layoutIfNeeded()
    check(view.layoutAttributesForItem(at: ip(0, 0))?.size == CGSize(width: 50, height: 50), "without an estimate the item size counts")

    // Constraints in the content view say the size.
    source.make = { view, path in
        let cell = view.dequeueReusableCell(withReuseIdentifier: "c", for: path)
        if cell.contentView.subviews.isEmpty {
            let box = UIView()
            box.translatesAutoresizingMaskIntoConstraints = false
            cell.contentView.addSubview(box)
            NSLayoutConstraint.activate([
                box.widthAnchor.constraint(equalToConstant: 70), box.heightAnchor.constraint(equalToConstant: 33),
                box.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor), box.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor),
                box.topAnchor.constraint(equalTo: cell.contentView.topAnchor), box.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor),
            ])
        }
        return cell
    }
    let automatic = UICollectionViewFlowLayout()
    automatic.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
    let constrained = makeView(automatic, source, UICollectionViewCell.self)
    constrained.layoutIfNeeded()
    check(constrained.cellForItem(at: ip(0, 0))?.frame.size == CGSize(width: 70, height: 33), "constraints size a cell")

    // The space above a list's headers: 22 points in a plain list, none in others, or what the list says.
    for (appearance, padding, wanted) in [(.plain, nil, 22), (.plain, 7, 7), (.grouped, nil, 0), (.grouped, 7, 7), (.insetGrouped, 7, 7)]
        as [(UICollectionLayoutListConfiguration.Appearance, CGFloat?, CGFloat)] {
        let rows = ListSource()
        var configuration = UICollectionLayoutListConfiguration(appearance: appearance)
        configuration.headerMode = .supplementary
        configuration.headerTopPadding = padding
        let list = makeList(configuration, rows)
        list.layoutIfNeeded()
        let top = list.layoutAttributesForSupplementaryElement(ofKind: UICollectionView.elementKindSectionHeader, at: ip(0, 0))?.frame.minY
        check(top == wanted, "a header \(wanted) points down, given \(String(describing: padding)): \(String(describing: top))")
    }

    // Pinned headers and footers.
    let pinned = UICollectionViewFlowLayout()
    pinned.itemSize = CGSize(width: 320, height: 230)
    pinned.headerReferenceSize = CGSize(width: 0, height: 30)
    pinned.footerReferenceSize = CGSize(width: 0, height: 20)
    check(!pinned.shouldInvalidateLayout(forBoundsChange: .zero), "nothing to do without a view")
    pinned.sectionHeadersPinToVisibleBounds = true
    pinned.sectionFootersPinToVisibleBounds = true
    let sections = ListSource()
    sections.counts = [1, 1]
    let scrolled = makeView(pinned, sections, UICollectionViewCell.self, height: 200)
    scrolled.layoutIfNeeded()
    func places() -> [CGFloat?] {
        [0, 1].flatMap { section in [UICollectionView.elementKindSectionHeader, UICollectionView.elementKindSectionFooter].map {
            pinned.layoutAttributesForSupplementaryView(ofKind: $0, at: ip(section, 0))?.frame.minY
        } }
    }
    for (offset, wanted) in [(50, [50, 230, 280, 310]), (200, [200, 260, 280, 380]), (240, [230, 260, 280, 420])] as [(CGFloat, [CGFloat])] {
        scrolled.contentOffset.y = offset
        scrolled.layoutIfNeeded()
        check(places() == wanted, "pinned at \(offset): \(places())")
    }
    check(scrolled.supplementaryView(forElementKind: UICollectionView.elementKindSectionHeader, at: ip(1, 0))?.frame.minY == 280, "the views are moved")
    check(pinned.layoutAttributesForSupplementaryView(ofKind: UICollectionView.elementKindSectionHeader, at: ip(0, 0))?.zIndex == 10, "over the cells")

    // A list measures its rows, headers and footers, and a row again when its content changes.
    var configuration = UICollectionLayoutListConfiguration(appearance: .plain)
    configuration.headerMode = .supplementary
    configuration.footerMode = .supplementary
    let rows = ListSource()
    let list = makeList(configuration, rows)
    list.layoutIfNeeded()
    let one = cell(list, 0)?.frame ?? .zero
    let title = list.supplementaryView(forElementKind: UICollectionView.elementKindSectionHeader, at: ip(0, 0))
    check(one.width == 320 && one.height == 52 && cell(list, 1)?.frame.minY == one.maxY, "a list's row fits its text, and is at least 52 points high on a phone: \(one)")
    check(title?.frame.minY == 22 && abs((title?.frame.height ?? 0) - 40.5) <= 0.5 && title?.frame.maxY == one.minY, "and its header: \(String(describing: title?.frame))")
    if let first = cell(list, 0) {
        var content = first.defaultContentConfiguration()
        content.text = "Row"
        content.secondaryText = "More"
        first.contentConfiguration = content
    }
    list.layoutIfNeeded()
    let two = cell(list, 0)?.frame ?? .zero
    check(two.height > one.height + 15 && cell(list, 1)?.frame.minY == two.maxY, "a row whose content changes is measured again: \(two)")
    list.selfSizingInvalidation = .disabled
    if let first = cell(list, 0) { show("Row", in: first) }
    list.layoutIfNeeded()
    check(cell(list, 0)?.frame == two, "unless the view does not follow changes")

    // Rows measured above those on show leave them where they are.
    let long = ListSource()
    long.counts = [60]
    let end = makeList(UICollectionLayoutListConfiguration(appearance: .plain), long)
    end.layoutIfNeeded()
    end.scrollToItem(at: ip(0, 40), at: .top, animated: false)
    end.layoutIfNeeded()
    let before = end.indexPathsForVisibleItems.dropFirst(2).first ?? ip(0, 0)
    let shownAt = (end.cellForItem(at: before)?.frame.minY ?? 0) - end.contentOffset.y
    end.contentOffset.y -= 100
    end.layoutIfNeeded()
    let now = (end.cellForItem(at: before)?.frame.minY ?? 0) - end.contentOffset.y
    check(abs(now - shownAt - 100) < 0.01, "sizes found above do not move what is on show: \(now - shownAt)")
}

// MARK: Prefetching

func runCollectionPrefetchTests() {
    let source = ListSource()
    source.counts = [100]
    let flow = UICollectionViewFlowLayout()
    flow.itemSize = CGSize(width: 100, height: 100)
    let view = makeView(flow, source, UICollectionViewCell.self, height: 440)
    view.prefetchDataSource = source
    view.layoutIfNeeded()
    check(source.log.isEmpty, "nothing is prefetched at first")
    view.contentOffset.y = 10
    view.layoutIfNeeded()
    let first = source.log.first ?? ""
    check(source.log.count == 1 && first.hasPrefix("fetch[") && !first.contains("[0,"), "a scroll asks for what is ahead: \(source.log)")
    view.contentOffset.y = 20
    view.layoutIfNeeded()
    check(source.log.filter { $0.contains("cancel") }.isEmpty, "and keeps it while it goes on")
    source.log = []
    view.contentOffset.y = 0
    view.layoutIfNeeded()
    check(source.log.first?.hasPrefix("cancel") == true, "a turn cancels it: \(source.log)")
    view.isPrefetchingEnabled = false
    source.log = []
    view.contentOffset.y = 900
    view.layoutIfNeeded()
    check(source.log.isEmpty, "not when it is off")

    // A section's handler hears of the items on show, whether or not others are prefetched.
    func handled(prefetching: Bool) -> [[Int]] {
        var heard: [[Int]] = []
        let row = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .absolute(100))
        let section = NSCollectionLayoutSection(group: .horizontal(layoutSize: row, subitems: [NSCollectionLayoutItem(layoutSize: row)]))
        section.visibleItemsInvalidationHandler = { items, _, _ in heard.append(items.map { $0.indexPath[1] }) }
        let view = makeView(UICollectionViewCompositionalLayout(section: section), source, UICollectionViewCell.self, height: 400)
        if prefetching { view.prefetchDataSource = source }
        view.layoutIfNeeded()
        heard = []
        source.log = []
        view.contentOffset.y = 100
        view.layoutIfNeeded()
        check(source.log.isEmpty != prefetching, "a compositional layout's items are prefetched when asked: \(source.log)")
        return heard
    }
    check(handled(prefetching: true) == handled(prefetching: false) && handled(prefetching: true).last == [1, 2, 3, 4], "the handler sees the same items: \(handled(prefetching: true))")

    final class Rows: NSObject, UITableViewDataSource, UITableViewDataSourcePrefetching {
        var log: [String] = []
        func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 100 }
        func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell { UITableViewCell(style: .default, reuseIdentifier: nil) }
        func tableView(_ tableView: UITableView, prefetchRowsAt indexPaths: [IndexPath]) { log.append("fetch\(indexPaths.first?[1] ?? -1)") }
        func tableView(_ tableView: UITableView, cancelPrefetchingForRowsAt indexPaths: [IndexPath]) { log.append("cancel\(indexPaths.first?[1] ?? -1)") }
    }
    let rows = Rows()
    let table = UITableView(frame: CGRect(x: 0, y: 0, width: 320, height: 440), style: .plain)
    table.rowHeight = 44
    table.dataSource = rows
    table.prefetchDataSource = rows
    table.layoutIfNeeded()
    check(rows.log.isEmpty, "a table prefetches nothing at first")
    table.contentOffset.y = 44
    table.layoutIfNeeded()
    check(rows.log == ["fetch11"], "then the rows ahead: \(rows.log)")
    table.contentOffset.y = 0
    table.layoutIfNeeded()
    check(rows.log == ["fetch11", "cancel11"], "and cancels them at a turn: \(rows.log)")
}

// MARK: Accessories

func runListAccessoryTests() {
    let source = ListSource()
    source.counts = [6]
    let custom = UIView(frame: CGRect(x: 0, y: 0, width: 24, height: 24))
    let leading = UIView(frame: CGRect(x: 0, y: 0, width: 24, height: 24))
    source.configure = { cell, path in
        show("Row", in: cell)
        switch path[1] {
        case 0: cell.accessories = [.disclosureIndicator()]
        case 1: cell.accessories = [.checkmark(), .detail(), .label(text: "9")]
        case 2: cell.accessories = [.customView(configuration: UICellAccessory.CustomViewConfiguration(customView: custom, placement: .trailing()))]
        case 3: cell.accessories = [.customView(configuration: UICellAccessory.CustomViewConfiguration(customView: leading, placement: .leading()))]
        case 4: cell.accessories = [.delete(), .reorder()]
        default: cell.accessories = []
        }
    }
    let list = makeList(UICollectionLayoutListConfiguration(appearance: .plain), source)
    list.layoutIfNeeded()
    let height = cell(list, 5)?.frame.height ?? 0
    func parts(_ item: Int) -> [CGRect] {
        guard let cell = cell(list, item) else { return [] }
        return cell.subviews.filter { $0 !== cell.contentView && $0.frame.width < 200 }.map(\.frame).sorted { $0.minX < $1.minX }
    }
    check(cell(list, 5)?.contentView.frame == CGRect(x: 0, y: 0, width: 320, height: height) && parts(5).isEmpty, "a row without accessories")
    let indicator = parts(0).first ?? .zero
    check(parts(0).count == 1 && indicator.maxX <= 304 && indicator.minX >= 280 && abs(indicator.midY - height / 2) <= 1
        && cell(list, 0)?.contentView.frame.maxX == indicator.minX, "a disclosure indicator in its slot: \(indicator)")
    // Given in any order: the label, the mark, the detail button.
    let three = cell(list, 1)?.subviews.filter { $0 !== cell(list, 1)?.contentView && $0.frame.width < 200 }.sorted { $0.frame.minX < $1.frame.minX } ?? []
    check(three.count == 3 && three.first is UILabel && three.last is UIControl, "accessories have their own order")
    check(custom.superview === cell(list, 2) && custom.frame.maxX == 304, "a custom view at the trailing edge: \(custom.frame)")
    check(leading.frame.minX == 16 && cell(list, 3)?.contentView.frame.minX == 40, "and at the leading one: \(leading.frame)")
    check(parts(4).isEmpty, "editing accessories wait for editing")
    list.isEditing = true
    list.layoutIfNeeded()
    check(parts(4).count >= 2 && (cell(list, 4)?.contentView.frame.minX ?? 0) == 40 && cell(list, 4)?.configurationState.isEditing == true,
          "and show then: \(parts(4))")
    check(parts(0).count == 1, "the others show both ways")
    list.isEditing = false
    list.layoutIfNeeded()
    check(parts(4).isEmpty, "until it ends")
    cell(list, 0)?.accessories = []
    list.layoutIfNeeded()
    check(parts(0).isEmpty, "accessories go when they are taken away")

    // A header starts from a header's content.
    var configuration = UICollectionLayoutListConfiguration(appearance: .insetGrouped)
    configuration.headerMode = .firstItemInSection
    let titled = ListSource()
    let header = makeList(configuration, titled)
    header.layoutIfNeeded()
    check(cell(header, 0)?.defaultContentConfiguration() == .header() && cell(header, 1)?.defaultContentConfiguration() == .cell(),
          "the first item is the header")

    // A tap on a detail button.
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
    let tapped = ListSource()
    tapped.configure = { cell, path in
        show("Row", in: cell)
        cell.accessories = [.detail(displayed: .always, actionHandler: { tapped.log.append("detail\(path[1])") })]
    }
    let shown = makeList(UICollectionLayoutListConfiguration(appearance: .plain), tapped)
    window.addSubview(shown)
    window.makeKeyAndVisible()
    shown.layoutIfNeeded()
    let row = cell(shown, 1)?.frame ?? .zero
    Finger(window, 292, row.midY, at: 20000).up(at: 20000.05)
    check(tapped.log == ["detail1"], "a detail button runs its handler, and the row is not selected: \(tapped.log)")
    window.isHidden = true
}

// MARK: Separators and backgrounds

func runListSeparatorTests() {
    let source = ListSource()
    source.counts = [4]
    source.configure = { cell, path in
        if path[1] == 3 { return }
        show("Row", in: cell)
        cell.indentationLevel = path[1] == 2 ? 2 : 0
    }
    var configuration = UICollectionLayoutListConfiguration(appearance: .plain)
    configuration.headerMode = .firstItemInSection
    let plain = makeList(configuration, source)
    plain.layoutIfNeeded()
    let first = cell(plain, 1)?.frame ?? .zero, second = cell(plain, 2)?.frame ?? .zero, third = cell(plain, 3)?.frame ?? .zero
    check(lines(plain) == [CGRect(x: 16, y: first.maxY - 1, width: 288, height: 1), CGRect(x: 36, y: second.maxY - 1, width: 268, height: 1),
                           CGRect(x: 0, y: third.maxY - 1, width: 320, height: 1)], "lines follow the text: \(lines(plain))")
    plain.selectItem(at: ip(0, 2), animated: false, scrollPosition: [])
    plain.layoutIfNeeded()
    check(lines(plain).count == 1, "the lines beside a selected row hide")
    let drawn = plain.subviews.filter { !($0 is UICollectionViewCell) && $0.frame.height == 1 && !$0.isHidden }
    check(drawn.count == 1 && drawn.first?.backgroundColor == configuration.separatorConfiguration.color, "and the views with them")

    configuration = UICollectionLayoutListConfiguration(appearance: .grouped)
    source.configure = nil
    let grouped = makeList(configuration, source)
    grouped.layoutIfNeeded()
    let rows = (0..<4).map { cell(grouped, $0)?.frame ?? .zero }
    check(lines(grouped).map(\.minX) == [0, 16, 16, 16, 0] && lines(grouped).first?.minY == rows[0].minY && lines(grouped).last?.minY == rows[3].maxY - 1,
          "a grouped section has lines around it: \(lines(grouped))")
    configuration = UICollectionLayoutListConfiguration(appearance: .insetGrouped)
    let inset = makeList(configuration, source)
    inset.layoutIfNeeded()
    check(lines(inset) == rows.dropLast().map { CGRect(x: 32, y: $0.maxY - 1, width: 256, height: 1) }, "an inset one between rows: \(lines(inset))")
    configuration = UICollectionLayoutListConfiguration(appearance: .sidebar)
    let sidebar = makeList(configuration, source)
    sidebar.layoutIfNeeded()
    check(lines(sidebar).isEmpty, "a sidebar none")

    // What the program says of them.
    configuration = UICollectionLayoutListConfiguration(appearance: .plain)
    configuration.separatorConfiguration.color = .red
    configuration.itemSeparatorHandler = { path, given in
        var given = given
        if path[1] == 0 { given.bottomSeparatorVisibility = .hidden }
        if path[1] == 1 { given.topSeparatorVisibility = .visible }
        if path[1] == 2 { given.bottomSeparatorInsets = NSDirectionalEdgeInsets(top: 0, leading: 50, bottom: 0, trailing: 5) }
        return given
    }
    let own = makeList(configuration, source)
    own.layoutIfNeeded()
    check(lines(own).map(\.minX) == [16, 16, 50, 16] && lines(own)[2].maxX == 315, "the item handler changes a row's lines: \(lines(own))")
    check(own.subviews.contains { $0.frame.height == 1 && $0.backgroundColor == .red }, "in the color given")
    configuration.showsSeparators = false
    let none = makeList(configuration, source)
    none.layoutIfNeeded()
    check(lines(none).isEmpty, "or shows none")

    // Backgrounds.
    check(UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout()).backgroundColor == .systemBackground, "a new view's background")
    check(grouped.backgroundColor == .systemGroupedBackground && plain.backgroundColor == .systemBackground && sidebar.backgroundColor == .clear,
          "a list layout's background is the view's")
    let red = makeList(UICollectionLayoutListConfiguration(appearance: .grouped), source)
    red.backgroundColor = .red
    red.layoutIfNeeded()
    check(red.backgroundColor == .red, "unless the program set one")
    let sections = UICollectionViewCompositionalLayout { _, environment in
        .list(using: UICollectionLayoutListConfiguration(appearance: .insetGrouped), layoutEnvironment: environment)
    }
    let mixed = makeView(sections, source, UICollectionViewListCell.self)
    mixed.layoutIfNeeded()
    let behind = mixed.subviews.first { $0.frame.height > 480 }
    check(mixed.backgroundColor == .systemBackground && behind?.backgroundColor == .systemGroupedBackground && behind?.frame.width == 320
        && (behind?.frame.minY ?? 0) == -960, "a list section among others draws its own: \(String(describing: behind?.frame))")
}

// MARK: Outlines

func runListOutlineTests() {
    var log: [String] = []
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
    let view = UICollectionView(frame: window.bounds, collectionViewLayout: UICollectionViewCompositionalLayout.list(using: UICollectionLayoutListConfiguration(appearance: .plain)))
    window.addSubview(view)
    window.makeKeyAndVisible()
    let registration = UICollectionView.CellRegistration<UICollectionViewListCell, String> { cell, _, item in
        show(item, in: cell)
        cell.accessories = item == "a" ? [.outlineDisclosure()] : item == "h" ? [.outlineDisclosure(options: .init(style: .header))] : []
    }
    let source = UICollectionViewDiffableDataSource<Int, String>(collectionView: view) { view, path, item in
        view.dequeueConfiguredReusableCell(using: registration, for: path, item: item)
    }
    source.sectionSnapshotHandlers.willExpandItem = { log.append("expand \($0)") }
    source.sectionSnapshotHandlers.willCollapseItem = { log.append("collapse \($0)") }
    source.sectionSnapshotHandlers.shouldCollapseItem = { $0 != "h" }
    var snapshot = NSDiffableDataSourceSectionSnapshot<String>()
    snapshot.append(["a", "h"])
    snapshot.append(["a1", "a2"], to: "a")
    snapshot.append(["h1"], to: "h")
    snapshot.expand(["a"])
    source.apply(snapshot, to: 0, animatingDifferences: false)
    view.layoutIfNeeded()
    check(cell(view, 0)?.contentView.frame.minX == 30 && cell(view, 1)?.indentationLevel == 1 && cell(view, 1)?.contentView.frame.minX == 10,
          "an outline indents its items: \(String(describing: cell(view, 1)?.contentView.frame))")
    check(cell(view, 0)?.configurationState.isExpanded == true, "the state of an open item")
    let row = cell(view, 0)?.frame ?? .zero
    Finger(window, 23, row.midY, at: 30000).up(at: 30000.05)
    view.layoutIfNeeded()
    check(log == ["collapse a"] && source.snapshot().itemIdentifiers == ["a", "h"], "its disclosure closes it: \(log)")
    Finger(window, 23, row.midY, at: 30010).up(at: 30010.05)
    view.layoutIfNeeded()
    check(log == ["collapse a", "expand a"] && source.snapshot().itemIdentifiers == ["a", "a1", "a2", "h"], "and opens it")
    // In the header style the whole row does; the handler says when it cannot.
    let header = cell(view, 3)?.frame ?? .zero
    Finger(window, 200, header.midY, at: 30020).up(at: 30020.05)
    check(source.snapshot().itemIdentifiers.last == "h1" && view.indexPathsForSelectedItems == [], "a header row opens at a tap: \(source.snapshot().itemIdentifiers)")
    Finger(window, 200, header.midY, at: 30030).up(at: 30030.05)
    check(source.snapshot().itemIdentifiers.last == "h1", "and stays open when it may not close")
    window.isHidden = true
}

// MARK: Swipes

func runListSwipeTests() {
    let source = ListSource()
    var configuration = UICollectionLayoutListConfiguration(appearance: .plain)
    configuration.trailingSwipeActionsConfigurationProvider = { path in
        UISwipeActionsConfiguration(actions: [UIContextualAction(style: .destructive, title: "Remove") { _, _, done in
            source.log.append("remove\(path[1])")
            done(true)
        }])
    }
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
    source.configure = { cell, _ in
        show("Row", in: cell)
        cell.accessories = [.delete()]
    }
    let list = makeList(configuration, source)
    window.addSubview(list)
    window.makeKeyAndVisible()
    list.layoutIfNeeded()
    let row = cell(list, 1)?.frame ?? .zero
    func swipe(by distance: CGFloat, at time: TimeInterval) {
        let finger = Finger(window, 300, row.midY, at: time)
        for step in 1...10 { finger.move(300 + distance * CGFloat(step) / 10, row.midY, at: time + Double(step) * 0.2) }
        finger.up(at: time + 2.2)
    }
    swipe(by: -100, at: 40000)
    check((cell(list, 1)?.bounds.minX ?? 0) > 40 && cell(list, 1)?.frame == row && source.log.isEmpty, "a drag uncovers a row's actions")
    Finger(window, 100, row.maxY + 20, at: 40010).up(at: 40010.05)
    check(cell(list, 1)?.bounds.minX == 0 && source.log.isEmpty, "a tap beside them closes it")
    swipe(by: -290, at: 40020)
    check(source.log == ["remove1"], "a full swipe carries the first out: \(source.log)")
    // A delete accessory without a handler opens the row.
    list.isEditing = true
    list.layoutIfNeeded()
    Finger(window, 28, row.midY, at: 40030).up(at: 40030.05)
    check((cell(list, 1)?.bounds.minX ?? 0) > 40, "a delete accessory uncovers them too")
    window.isHidden = true
    for rightToLeft in [false, true] { runListSwipeSideTests(rightToLeft: rightToLeft) }
}

/// Which end's actions a drag asks for, and where they and the content go, in a list of either direction. As documented, the
/// leading actions are those a drag away from the leading edge shows.
private func runListSwipeSideTests(rightToLeft: Bool) {
    let source = ListSource()
    var asked: [String] = []
    var configuration = UICollectionLayoutListConfiguration(appearance: .plain)
    func provider(_ name: String) -> (IndexPath) -> UISwipeActionsConfiguration? {
        { _ in
            asked.append(name)
            return UISwipeActionsConfiguration(actions: [UIContextualAction(style: .normal, title: name) { _, _, done in done(true) }])
        }
    }
    configuration.leadingSwipeActionsConfigurationProvider = provider("leading")
    configuration.trailingSwipeActionsConfigurationProvider = provider("trailing")
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480)), list = makeList(configuration, source)
    if rightToLeft { list.semanticContentAttribute = .forceRightToLeft }
    window.addSubview(list)
    window.makeKeyAndVisible()
    list.layoutIfNeeded()
    guard let row = cell(list, 1) else { return check(false, "a row") }
    let y = row.convert(row.bounds, to: nil).midY
    for (index, distance) in [100, -100].enumerated() as EnumeratedSequence<[CGFloat]> {
        asked = []
        let time = 41000 + Double(index) * 20, finger = Finger(window, 160, y, at: time)
        for step in 1...10 { finger.move(160 + distance * CGFloat(step) / 10, y, at: time + Double(step) * 0.2) }
        let name = "right to left \(rightToLeft), a drag by \(distance)"
        check(asked == [(distance > 0) != rightToLeft ? "leading" : "trailing"], "the end asked, \(name): \(asked)")
        let middle = row.contentView.convert(CGPoint(x: row.contentView.bounds.midX, y: 0), to: nil).x
        check(abs(middle - (160 + distance)) < 1, "the content follows the finger, \(name): \(middle)")
        let strip = row.subviews.last.map { $0.convert($0.bounds, to: nil) } ?? .null
        check(distance > 0 ? abs(strip.minX) < 1 && abs(strip.maxX - 100) < 1 : abs(strip.minX - 220) < 1 && abs(strip.maxX - 320) < 1,
              "the button is where the content was, \(name): \(strip)")
        finger.up(at: time + 2.2)
        check(distance > 0 ? row.bounds.minX < -40 : row.bounds.minX > 40, "the row stays open, \(name): \(row.bounds)")
        Finger(window, 160, y + 100, at: time + 10).up(at: time + 10.05)
        check(row.bounds.minX == 0, "and closes, \(name)")
    }
    window.isHidden = true
}

// MARK: Reordering

func runDiffableReorderingTests() {
    typealias Source = UICollectionViewDiffableDataSource<Int, String>
    let view = UICollectionView(frame: CGRect(x: 0, y: 0, width: 320, height: 480), collectionViewLayout: UICollectionViewFlowLayout())
    view.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "c")
    let source = Source(collectionView: view) { view, path, _ in view.dequeueReusableCell(withReuseIdentifier: "c", for: path) }
    var snapshot = NSDiffableDataSourceSnapshot<Int, String>()
    snapshot.appendSections([1, 2, 3])
    snapshot.appendItems(["a", "b", "c"], toSection: 1)
    snapshot.appendItems(["d", "e"], toSection: 2)
    snapshot.appendItems(["f"], toSection: 3)
    source.apply(snapshot, animatingDifferences: false)
    view.layoutIfNeeded()
    check(!source.collectionView(view, canMoveItemAt: ip(0, 0)) && !view.beginInteractiveMovementForItem(at: ip(0, 0)), "items stay without a handler")
    var log: [String] = []
    var sections: [NSDiffableDataSourceSectionTransaction<Int, String>] = []
    source.reorderingHandlers.canReorderItem = { $0 != "f" }
    source.reorderingHandlers.willReorder = { transaction in
        log.append("will \(source.snapshot().itemIdentifiers.joined()) \(transaction.finalSnapshot.itemIdentifiers.joined())")
    }
    source.reorderingHandlers.didReorder = { transaction in
        log.append("did \(source.snapshot().itemIdentifiers.joined()) \(transaction.initialSnapshot.itemIdentifiers.joined()) \(transaction.difference.count)")
        sections = transaction.sectionTransactions
    }
    check(source.collectionView(view, canMoveItemAt: ip(0, 0)) && !source.collectionView(view, canMoveItemAt: ip(2, 0)), "the handler says which move")
    check(view.beginInteractiveMovementForItem(at: ip(0, 0)), "a move begins")
    view.updateInteractiveMovementTargetPosition(view.layoutAttributesForItem(at: ip(0, 2))?.center ?? .zero)
    view.endInteractiveMovement()
    check(log == ["will abcdef bcadef", "did bcadef abcdef 2"], "the handlers are called before and after: \(log)")
    check(sections.count == 1 && sections.first?.sectionIdentifier == 1 && sections.first?.initialSnapshot.items == ["a", "b", "c"]
        && sections.first?.finalSnapshot.items == ["b", "c", "a"] && sections.first?.difference.count == 2, "with the section that changed")
    log = []
    source.collectionView(view, moveItemAt: ip(0, 0), to: ip(1, 1))
    check(log == ["will bcadef cadbef", "did cadbef bcadef 2"] && source.snapshot().itemIdentifiers(inSection: 2) == ["d", "b", "e"], "across sections: \(log)")
    check(Set(sections.map(\.sectionIdentifier)) == [1, 2], "with both")

    // The Objective-C transaction gives the same.
    let object = UICollectionViewDiffableDataSourceReference(collectionView: view) { view, path, _ in view.dequeueReusableCell(withReuseIdentifier: "c", for: path) }
    var changes: [Int] = []
    object.reorderingHandlers.canReorderItemHandler = { _ in true }
    object.reorderingHandlers.didReorderHandler = { transaction in
        changes = [transaction.initialSnapshot.numberOfItems, transaction.finalSnapshot.numberOfItems, transaction.sectionTransactions.count,
                   transaction.difference.insertions.count, transaction.difference.removals.count]
    }
    let items = NSDiffableDataSourceSnapshotReference()
    items.appendSections(withIdentifiers: [1])
    items.appendItems(withIdentifiers: ["x", "y"])
    object.applySnapshot(items, animatingDifferences: false)
    view.layoutIfNeeded()
    check(view.beginInteractiveMovementForItem(at: ip(0, 1)), "a move begins in Objective-C's data source")
    view.updateInteractiveMovementTargetPosition(view.layoutAttributesForItem(at: ip(0, 0))?.center ?? .zero)
    view.endInteractiveMovement()
    check(changes == [2, 2, 1, 1, 1] && object.itemIdentifier(for: ip(0, 0)) as? String == "y", "its handler gets the change: \(changes)")
}

// MARK: Archives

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

/// A coder that answers from a table.
private final class Giving: NSCoder {
    let values: [String: Any]
    init(_ values: [String: Any]) { self.values = values }
    override var allowsKeyedCoding: Bool { true }
    override func containsValue(forKey key: String) -> Bool { values[key] != nil }
    override func decodeObject(forKey key: String) -> Any? { values[key] }
    override func decodeBool(forKey key: String) -> Bool { values[key] as? Bool ?? false }
    override func decodeInteger(forKey key: String) -> Int { values[key] as? Int ?? 0 }
    override func decodeInt32(forKey key: String) -> Int32 { Int32(values[key] as? Int ?? 0) }
    override func decodeInt64(forKey key: String) -> Int64 { Int64(values[key] as? Int ?? 0) }
    override func decodeDouble(forKey key: String) -> Double { values[key] as? Double ?? 0 }
    override func decodeFloat(forKey key: String) -> Float { Float(values[key] as? Double ?? 0) }
}

private func reread<T: NSObject & NSCoding>(_ object: T) -> T? {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false),
          let reader = try? NSKeyedUnarchiver(forReadingFrom: data) else { return nil }
    reader.requiresSecureCoding = false
    return reader.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? T
}

func runListArchivingTests() {
    let flow = UICollectionViewFlowLayout()
    let empty = Keeping()
    flow.encode(with: empty)
    check(empty.kept.isEmpty, "a flow layout with its defaults writes nothing: \(empty.kept.keys)")
    flow.itemSize = CGSize(width: 33, height: 22)
    flow.minimumLineSpacing = 1
    flow.minimumInteritemSpacing = 2
    flow.headerReferenceSize = CGSize(width: 3, height: 4)
    flow.sectionInset = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    flow.sectionInsetReference = .fromSafeArea
    flow.scrollDirection = .horizontal
    flow.estimatedItemSize = CGSize(width: 5, height: 5)
    flow.sectionHeadersPinToVisibleBounds = true
    flow.sectionFootersPinToVisibleBounds = true
    let kept = Keeping()
    flow.encode(with: kept)
    check(kept.kept["UIItemSize"] as? String == "{33, 22}" && kept.kept["UILineSpacing"] as? Double == 1 && kept.kept["UIInteritemSpacing"] as? Double == 2
        && kept.kept["UIHeaderReferenceSize"] as? String == "{3, 4}" && kept.kept["UISectionInset"] as? String == "{1, 2, 3, 4}"
        && kept.kept["UISectionInsetReference"] as? Int == 1 && kept.kept["UIScrollDirection"] as? Int == 1 && kept.kept.count == 7, "its settings, but not the estimate or the pinning: \(kept.kept)")
    let read = UICollectionViewFlowLayout(coder: Giving(kept.kept))
    check(read?.itemSize == flow.itemSize && read?.minimumLineSpacing == 1 && read?.minimumInteritemSpacing == 2 && read?.scrollDirection == .horizontal
        && read?.headerReferenceSize == flow.headerReferenceSize && read?.sectionInset == flow.sectionInset && read?.sectionInsetReference == .fromSafeArea
        && read?.footerReferenceSize == .zero, "and reads them")

    let edited = UITableViewCell(coder: Giving(["UIEditingStyle": 2]))
    check(edited?.editingStyle == .insert, "a cell's editing style is read")
    let written = Keeping()
    edited?.encode(with: written)
    check(written.kept["UIEditingStyle"] as? Int == 2, "and written")

    let cell = UITableViewCell(style: .default, reuseIdentifier: "x")
    var content = cell.defaultContentConfiguration()
    content.text = "Kept"
    cell.contentConfiguration = content
    let shown = Keeping()
    cell.encode(with: shown)
    check(shown.kept["UIContentConfigurationIdentifier"] as? String == "UIListContentConfiguration"
        && shown.kept["UIContentConfigurationView"] as AnyObject === cell.contentView, "a content configuration is written with its view")
    let again = reread(cell)
    check((again?.contentConfiguration as? UIListContentConfiguration)?.text == "Kept" && again?.contentView is UIListContentView
        && again?.contentView.superview === again, "and read back")

    let row = UICollectionViewListCell(frame: CGRect(x: 0, y: 0, width: 320, height: 50))
    row.indentationLevel = 2
    row.indentationWidth = 12
    row.accessories = [.checkmark()]
    show("Row", in: row)
    let list = Keeping()
    row.encode(with: list)
    check(list.kept["UIIndentsAccessories"] as? Bool == true && (list.kept["UIAccessories"] as? [Any])?.count == 1, "a list cell's keys")
    let back = reread(row)
    check(back?.indentationLevel == 2 && back?.indentationWidth == 12 && back?.accessories.count == 1 && back?.indentsAccessories == true
        && (back?.contentConfiguration as? UIListContentConfiguration)?.text == "Row", "a list cell is read back")

    let header = UITableViewHeaderFooterView(reuseIdentifier: "h")
    var title = header.defaultContentConfiguration()
    title.text = "Title"
    header.contentConfiguration = title
    check((reread(header)?.contentConfiguration as? UIListContentConfiguration)?.text == "Title", "and a header's content")
}

/// A nib of one object, as a keyed archive.
private func nib(of object: NSObject) -> UINib {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.encode([object], forKey: "UINibTopLevelObjectsKey")
    archiver.encode([object], forKey: "UINibObjectsKey")
    archiver.finishEncoding()
    return UINib(data: archiver.encodedData, bundle: nil)
}

func runPrototypeNibTests() {
    let cell = UITableViewCell(style: .default, reuseIdentifier: "proto")
    cell.contentView.tag = 7
    let title = UITableViewHeaderFooterView(reuseIdentifier: "title")
    title.tag = 8
    let item = UICollectionViewCell(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
    item.contentView.tag = 9
    let header = UICollectionReusableView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
    header.tag = 10
    let table = UITableView(coder: Giving(["UITableViewCellPrototypeNibs": ["proto": nib(of: cell)],
                                           "UITableViewHeaderFooterPrototypeNibs": ["title": nib(of: title)]]))
    let made = table?.dequeueReusableCell(withIdentifier: "proto")
    check(made?.contentView.tag == 7 && made?.reuseIdentifier == "proto" && made !== cell, "a table's prototype cell")
    check(table?.dequeueReusableHeaderFooterView(withIdentifier: "title")?.tag == 8, "and header")
    check(table?.dequeueReusableCell(withIdentifier: "other") == nil, "by its identifier")

    let kind = UICollectionView.elementKindSectionHeader
    let flow = UICollectionViewFlowLayout()
    flow.headerReferenceSize = CGSize(width: 20, height: 20)
    let view = UICollectionView(coder: Giving(["UICollectionLayout": flow, "UICollectionViewCellNibDict": ["c": nib(of: item)],
                                               "UICollectionViewSupplementaryViewNibDict": [kind + "/h": nib(of: header)]]))
    let source = ListSource()
    view?.frame = CGRect(x: 0, y: 0, width: 320, height: 480)
    view?.dataSource = source
    view?.layoutIfNeeded()
    check(view?.cellForItem(at: ip(0, 1))?.contentView.tag == 9, "a collection view's prototype cell")
    check(view?.supplementaryView(forElementKind: kind, at: ip(0, 0))?.tag == 10, "and header, by its kind and identifier")
}

// MARK: Spring loading

func runSpringLoadingTests() {
    final class Folders: NSObject, UITableViewDataSource, UITableViewDelegate, UICollectionViewDelegate {
        var log: [String] = []
        func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 4 }
        func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell { UITableViewCell(style: .default, reuseIdentifier: nil) }
        func tableView(_ tableView: UITableView, shouldSpringLoadRowAt indexPath: IndexPath, with context: any UISpringLoadedInteractionContext) -> Bool { indexPath[1] != 2 }
        func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) { log.append("select\(indexPath[1])") }
        func collectionView(_ collectionView: UICollectionView, shouldSpringLoadItemAt indexPath: IndexPath, with context: any UISpringLoadedInteractionContext) -> Bool { indexPath[1] != 1 }
        func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) { log.append("item\(indexPath[1])") }
    }
    let folders = Folders()
    let table = UITableView(frame: CGRect(x: 0, y: 0, width: 320, height: 440), style: .plain)
    table.rowHeight = 44
    table.dataSource = folders
    table.delegate = folders
    table.layoutIfNeeded()
    func spring(_ view: UIView) -> UISpringLoadedInteraction? { view.interactions.lazy.compactMap { $0 as? UISpringLoadedInteraction }.first }
    check(!table.isSpringLoaded && spring(table) == nil, "a table does not spring open at first")
    table.isSpringLoaded = true
    guard let rows = spring(table) else { return check(false, "spring loading adds an interaction") }
    let point = CGPoint(x: 50, y: 60)
    rows._compatDrag(atLocation: point, time: 100)
    check(table.cellForRow(at: ip(0, 1))?.isHighlighted == true && folders.log.isEmpty, "a drag over a row highlights it")
    for step in 1...50 { rows._compatDrag(atLocation: point, time: 100 + Double(step) / 10) }
    check(folders.log == ["select1"] && table.cellForRow(at: ip(0, 1))?.isHighlighted == false, "and held there selects it once: \(folders.log)")
    rows._compatDragEnded()
    for step in 0...50 { rows._compatDrag(atLocation: CGPoint(x: 50, y: 110), time: 200 + Double(step) / 10) }
    check(folders.log == ["select1"], "not a row the delegate refuses")
    // Going on to another row starts again.
    rows._compatDrag(atLocation: CGPoint(x: 50, y: 10), time: 300)
    rows._compatDrag(atLocation: point, time: 300.1)
    rows._compatDrag(atLocation: point, time: 300.2)
    check(table.cellForRow(at: ip(0, 0))?.isHighlighted == false && table.cellForRow(at: ip(0, 1))?.isHighlighted == true, "the next row is highlighted instead")
    rows._compatDragEnded()
    check(table.cellForRow(at: ip(0, 1))?.isHighlighted == false && folders.log == ["select1"], "until the drag leaves")
    table.isSpringLoaded = false
    check(spring(table) == nil && !table.isSpringLoaded, "and turning it off takes the interaction away")

    let source = ListSource()
    let view = makeView(UICollectionViewFlowLayout(), source, UICollectionViewCell.self)
    view.delegate = folders
    view.layoutIfNeeded()
    view.isSpringLoaded = true
    folders.log = []
    for step in 0...50 { spring(view)?._compatDrag(atLocation: CGPoint(x: 10, y: 10), time: 400 + Double(step) / 10) }
    check(folders.log == ["item0"], "a collection view's item: \(folders.log)")
    spring(view)?._compatDragEnded()
    let second = view.cellForItem(at: ip(0, 1))?.center ?? .zero
    for step in 0...50 { spring(view)?._compatDrag(atLocation: second, time: 500 + Double(step) / 10) }
    check(folders.log == ["item0"], "not one the delegate refuses")

    for on in [true, false] {
        let table = UITableView(frame: .zero, style: .plain), view = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
        table.isSpringLoaded = on
        view.isSpringLoaded = on
        check(reread(table)?.isSpringLoaded == on && reread(view)?.isSpringLoaded == on, "an archive keeps the flag when it is \(on)")
        // QUIRK: the flag is written only when it is on; observed by archiving both classes on Mac Catalyst 27.0.
        for object in [table, view] as [UIView] {
            let coder = Keeping()
            object.encode(with: coder)
            check(coder.kept["UISpringLoaded"] as? Bool == (on ? true : nil), "and \(type(of: object)) writes it only then")
        }
    }

    // The list and its interaction do not keep each other.
    weak var interaction: UISpringLoadedInteraction?
    weak var gone: UIView?
    autoreleasepool {
        let table = UITableView(frame: .zero, style: .plain)
        table.isSpringLoaded = true
        interaction = spring(table)
        gone = table
        check(interaction != nil, "spring loading is on")
    }
    check(gone == nil && interaction == nil, "the interaction goes away with its table")
}

// MARK: Section index

func runTableIndexTests() {
    final class Letters: NSObject, UITableViewDataSource {
        var asked: [String] = []
        func numberOfSections(in tableView: UITableView) -> Int { 5 }
        func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 10 }
        func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell { UITableViewCell(style: .default, reuseIdentifier: nil) }
        func sectionIndexTitles(for tableView: UITableView) -> [String]? { ["A", "B", "C", "D", "E"] }
        func tableView(_ tableView: UITableView, sectionForSectionIndexTitle title: String, at index: Int) -> Int {
            asked.append(title)
            return index
        }
    }
    let source = Letters()
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 440))
    let table = UITableView(frame: window.bounds, style: .plain)
    table.rowHeight = 44
    table.dataSource = source
    window.addSubview(table)
    window.makeKeyAndVisible()
    table.layoutIfNeeded()
    func index() -> UIView? { table.subviews.first { $0 is UIControl } }
    check(index()?.frame == CGRect(x: 290, y: 0, width: 30, height: 440), "the index is over the right side: \(String(describing: index()?.frame))")
    let row = table.cellForRow(at: ip(0, 0))
    row?.layoutIfNeeded()
    check(row?.frame.width == 320 && row?.contentView.frame.width == 290, "the rows' content ends at it")
    check(row?.subviews.first { $0.frame.height == 1 && $0.frame.maxX == 290 } != nil || row?.subviews.contains { $0.frame.height == 1 && $0.frame.maxX < 290 } == true,
          "and their lines")
    table.contentOffset.y = 100
    table.layoutIfNeeded()
    check(index()?.frame.minY == 100, "it stays as the table scrolls")
    let finger = Finger(window, 305, 220, at: 50000)
    check(table.contentOffset.y == 880 && source.asked == ["C"], "a touch shows its section: \(table.contentOffset.y) \(source.asked)")
    finger.move(305, 430, at: 50000.1)
    check(source.asked == ["C", "E"], "and a drag the ones it comes to: \(source.asked)")
    finger.up(at: 50000.2)
    table.sectionIndexMinimumDisplayRowCount = 51
    table.layoutIfNeeded()
    row?.layoutIfNeeded()
    check(index() == nil && table.visibleCells.first?.contentView.frame.width == 320, "there is none for fewer rows than the table says")
    window.isHidden = true
}
