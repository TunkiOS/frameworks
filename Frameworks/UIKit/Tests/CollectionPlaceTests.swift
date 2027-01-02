import Foundation
import UIKit

// Where a collection view puts its items, what is in the cells of a list, and its content as it is scrolled and updated. Every
// expected line was written by the same code over the system's UIKit on Mac Catalyst 27.0.

/// List rows with an accessory of a given size.
final class ListRows: NSObject, UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { 2 }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "l", for: indexPath) as! UICollectionViewListCell
        var content = cell.defaultContentConfiguration()
        content.text = "A"
        cell.contentConfiguration = content
        let accessory = UIView(frame: CGRect(x: 0, y: 0, width: 24, height: 24))
        cell.accessories = [.customView(configuration: .init(customView: accessory, placement: .trailing(), reservedLayoutWidth: .actual))]
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "h", for: indexPath)
    }
}

@MainActor func listMarginLines(_ window: UIWindow) -> [String] {
    var lines: [String] = []
    for appearance in [UICollectionLayoutListConfiguration.Appearance.plain, .grouped, .insetGrouped, .sidebar, .sidebarPlain] {
        for (width, left, right, mirrored, margin) in [(390, 0, 0, false, nil), (600, 0, 0, false, nil), (600, 30, 0, false, nil), (600, 30, 50, false, nil),
                                                       (600, 30, 50, true, nil), (390, 0, 0, false, 40), (390, 30, 0, true, 40)] as [(CGFloat, CGFloat, CGFloat, Bool, CGFloat?)] {
            var configuration = UICollectionLayoutListConfiguration(appearance: appearance)
            configuration.headerMode = .supplementary
            let source = ListRows(), view = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewCompositionalLayout.list(using: configuration))
            view.register(UICollectionViewListCell.self, forCellWithReuseIdentifier: "l")
            view.register(UICollectionViewListCell.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "h")
            view.dataSource = source
            if let margin { view.layoutMargins = UIEdgeInsets(top: 0, left: margin, bottom: 0, right: margin) }
            let host = placed(view, in: window, width: width, left: left, right: right, mirrored: mirrored)
            let cell = view.cellForItem(at: at(0, 0))!, header = view.supplementaryView(forElementKind: UICollectionView.elementKindSectionHeader, at: at(0, 0))!
            let thin = view.subviews.filter { !($0 is UICollectionViewCell) && $0.frame.height == 1 && $0.frame.width > 100 }.map(\.frame).min { $0.minY < $1.minY }
            lines.append("\(appearance) \(figure(width)) \(figure(left))|\(figure(right)) \(mirrored) \(margin.map(figure) ?? "-"): cell \(span(cell.frame)) \(sides(cell.layoutMargins)) content \(span(cell.contentView.frame)) \(sides(cell.contentView.layoutMargins)) line \(appearance == .sidebarPlain ? "" : thin.map(span) ?? "-") header \(span(header.frame)) \(sides(header.layoutMargins))")
            takeAway(host)
        }
    }
    return lines
}

@MainActor func sectionLayout(_ height: NSCollectionLayoutDimension, pinned: Bool? = nil) -> UICollectionViewLayout {
    let full = NSCollectionLayoutDimension.fractionalWidth(1), size = NSCollectionLayoutSize(widthDimension: full, heightDimension: height)
    let section = NSCollectionLayoutSection(group: .vertical(layoutSize: size, subitems: [NSCollectionLayoutItem(layoutSize: size)]))
    if let pinned {
        let header = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: .init(widthDimension: full, heightDimension: .absolute(40)),
                                                                 elementKind: UICollectionView.elementKindSectionHeader, alignment: .top)
        let footer = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: .init(widthDimension: full, heightDimension: .absolute(30)),
                                                                 elementKind: UICollectionView.elementKindSectionFooter, alignment: .bottom)
        (header.pinToVisibleBounds, footer.pinToVisibleBounds) = (pinned, pinned)
        section.boundarySupplementaryItems = [header, footer]
    }
    return UICollectionViewCompositionalLayout(section: section)
}

@MainActor func flowLayout(estimated: Bool, pinned: Bool? = nil) -> UICollectionViewLayout {
    let flow = UICollectionViewFlowLayout()
    flow.minimumLineSpacing = 0
    if estimated { flow.estimatedItemSize = CGSize(width: 300, height: 50) } else { flow.itemSize = CGSize(width: 300, height: 50) }
    if let pinned {
        (flow.headerReferenceSize, flow.footerReferenceSize) = (CGSize(width: 300, height: 40), CGSize(width: 300, height: 30))
        (flow.sectionHeadersPinToVisibleBounds, flow.sectionFootersPinToVisibleBounds) = (pinned, pinned)
    }
    return flow
}

@MainActor func collectionScrollLines(_ window: UIWindow) -> [String] {
    var lines: [String] = []
    for (kind, layout) in [("given", sectionLayout(.absolute(50), pinned: false)), ("given, pinned", sectionLayout(.absolute(50), pinned: true)),
                           ("estimated", sectionLayout(.estimated(50))), ("estimated, pinned", sectionLayout(.estimated(50), pinned: true)),
                           ("flow, pinned", flowLayout(estimated: false, pinned: true))] {
        let source = PlaceItems()
        source.sections = [Array(0..<30), Array(0..<30)]
        let view = itemsView(layout, source)
        window.rootViewController!.view.addSubview(view)
        view.layoutIfNeeded()
        for (name, position) in [("top", UICollectionView.ScrollPosition.top), ("centre", .centeredVertically), ("bottom", .bottom), ("none", [])] {
            var line = "\(kind) \(name):"
            for path in [at(0, 20), at(1, 29), at(1, 0), at(0, 3), at(1, 15)] {
                view.scrollToItem(at: path, at: position, animated: false)
                view.layoutIfNeeded()
                line += " " + figure(view.layoutAttributesForItem(at: path)!.frame.minY - view.contentOffset.y)
            }
            lines.append(line)
        }
        view.removeFromSuperview()
    }
    return lines
}

@MainActor func collectionUpdateLines(_ window: UIWindow) -> [String] {
    var lines: [String] = []
    for (kind, estimated, make) in [("given", false, { sectionLayout(.absolute(50)) }), ("estimated", true, { sectionLayout(.estimated(50)) }),
                                    ("flow", false, { flowLayout(estimated: false) }), ("flow, estimated", true, { flowLayout(estimated: true) })]
        as [(String, Bool, () -> UICollectionViewLayout)] {
        for inset in [0, 40] as [CGFloat] {
            for start in [0, 20, 200] as [CGFloat] {
                let source = PlaceItems(), view = itemsView(make(), source)
                source.sections = [Array(0..<30)]
                view.contentInset.top = inset
                window.rootViewController!.view.addSubview(view)
                view.layoutIfNeeded()
                view.contentOffset.y = start - inset
                func shown() -> String {
                    view.layoutIfNeeded()
                    let path = view.indexPathsForVisibleItems.sorted().first { view.cellForItem(at: $0)!.frame.minY >= view.contentOffset.y }!
                    let place = "\(source.sections[0][path[1]])@\(figure(view.cellForItem(at: path)!.frame.minY - view.contentOffset.y))"
                    return estimated ? place : place + " of \(figure(view.contentOffset.y))"
                }
                var line = "\(kind) \(figure(inset)) \(figure(start)): \(shown())"
                source.sections[0].insert(contentsOf: [100, 101], at: 0)
                view.insertItems(at: [at(0, 0), at(0, 1)])
                line += ", add \(shown())"
                source.sections[0].removeFirst(2)
                view.deleteItems(at: [at(0, 0), at(0, 1)])
                line += ", delete \(shown())"
                view.reloadItems(at: [at(0, 0)])
                line += ", reload \(shown())"
                lines.append(line)
                view.removeFromSuperview()
            }
        }
    }
    return lines
}

/// Where the content is when an item is scrolled to a position along one direction only, or to none.
@MainActor func positionLines(_ window: UIWindow) -> [String] {
    let down = UICollectionViewFlowLayout(), across = UICollectionViewFlowLayout()
    across.scrollDirection = .horizontal
    for layout in [down, across] { layout.itemSize = CGSize(width: 80, height: 80) }
    let size = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .absolute(60))
    let section = NSCollectionLayoutSection(group: .vertical(layoutSize: size, subitems: [NSCollectionLayoutItem(layoutSize: size)]))
    return ([("down", down), ("across", across), ("compositional", UICollectionViewCompositionalLayout(section: section))] as [(String, UICollectionViewLayout)]).map { name, layout in
        let source = PlaceItems(), view = itemsView(layout, source)
        source.sections = [Array(0..<60)]
        window.rootViewController!.view.addSubview(view)
        view.layoutIfNeeded()
        var line = name + ":"
        for (name, position) in [("left", .left), ("middle", .centeredHorizontally), ("right", .right), ("none", []), ("top", .top), ("bottom", .bottom)]
            as [(String, UICollectionView.ScrollPosition)] {
            view.contentOffset = .zero
            view.scrollToItem(at: at(0, 45), at: position, animated: false)
            line += " \(name) \(figure(view.contentOffset.x)) \(figure(view.contentOffset.y))"
        }
        view.removeFromSuperview()
        return line
    }
}

@MainActor func insetReferenceLines(_ window: UIWindow) -> [String] {
    var lines: [String] = []
    for (name, reference) in [("automatic", UIContentInsetsReference.automatic), ("none", .none), ("safe area", .safeArea), ("margins", .layoutMargins), ("readable", .readableContent)] {
        for (width, mirrored) in [(600, false), (600, true), (1200, false)] as [(CGFloat, Bool)] {
            let full = NSCollectionLayoutDimension.fractionalWidth(1), size = NSCollectionLayoutSize(widthDimension: full, heightDimension: .absolute(50))
            let section = NSCollectionLayoutSection(group: .vertical(layoutSize: size, subitems: [NSCollectionLayoutItem(layoutSize: size)]))
            section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 5, bottom: 0, trailing: 7)
            section.contentInsetsReference = reference
            section.boundarySupplementaryItems = [NSCollectionLayoutBoundarySupplementaryItem(layoutSize: size, elementKind: UICollectionView.elementKindSectionHeader, alignment: .top)]
            let source = PlaceItems(), view = itemsView(UICollectionViewCompositionalLayout(section: section), source)
            source.sections = [[0]]
            let host = placed(view, in: window, width: width, left: 30, right: 50, mirrored: mirrored)
            lines.append("\(name) \(figure(width)) \(mirrored): \(span(view.layoutAttributesForItem(at: at(0, 0))!.frame)) header \(span(view.layoutAttributesForSupplementaryElement(ofKind: UICollectionView.elementKindSectionHeader, at: at(0, 0))!.frame))")
            takeAway(host)
        }
    }
    for (name, reference) in [("content", UICollectionViewFlowLayout.SectionInsetReference.fromContentInset), ("safe area", .fromSafeArea), ("margins", .fromLayoutMargins)] {
        for (direction, mirrored) in [(UICollectionView.ScrollDirection.vertical, false), (.vertical, true), (.horizontal, false)] {
            let layout = UICollectionViewFlowLayout()
            layout.scrollDirection = direction
            layout.sectionInsetReference = reference
            layout.itemSize = CGSize(width: 50, height: 50)
            layout.sectionInset = UIEdgeInsets(top: 3, left: 5, bottom: 4, right: 7)
            layout.minimumInteritemSpacing = 10
            let source = PlaceItems(), view = itemsView(layout, source)
            source.sections = [Array(0..<30)]
            let host = placed(view, in: window, width: 600, left: 30, right: 50, mirrored: mirrored)
            let frames = (0..<30).map { view.layoutAttributesForItem(at: at(0, $0))!.frame }
            let first = frames.filter { direction == .vertical ? $0.minY == frames[0].minY : $0.minX == frames[0].minX }
            lines.append("flow \(name) \(direction.rawValue) \(mirrored): \(first.count) from \(span(first[0])) at \(figure(first[0].minY)) to \(span(first.last!)) content \(figure(view.contentSize.width))")
            takeAway(host)
        }
    }
    return lines
}

@MainActor func sectionScrollingLines(_ window: UIWindow) -> [String] {
    var lines: [String] = []
    for (name, behavior) in [("continuous", .continuous), ("leading", .continuousGroupLeadingBoundary), ("group", .groupPaging), ("centered", .groupPagingCentered), ("page", .paging)]
        as [(String, UICollectionLayoutSectionOrthogonalScrollingBehavior)] {
        var heard: [String] = []
        let layout = UICollectionViewCompositionalLayout { index, _ in
            guard index == 1 else {
                let size = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .absolute(60))
                return NSCollectionLayoutSection(group: .vertical(layoutSize: size, subitems: [NSCollectionLayoutItem(layoutSize: size)]))
            }
            let size = NSCollectionLayoutSize(widthDimension: .absolute(150), heightDimension: .absolute(80))
            let title = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .absolute(30))
            let section = NSCollectionLayoutSection(group: .horizontal(layoutSize: size, subitems: [NSCollectionLayoutItem(layoutSize: size)]))
            section.interGroupSpacing = 10
            section.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 12, bottom: 9, trailing: 12)
            section.orthogonalScrollingBehavior = behavior
            section.boundarySupplementaryItems = [NSCollectionLayoutBoundarySupplementaryItem(layoutSize: title, elementKind: UICollectionView.elementKindSectionHeader, alignment: .top)]
            section.visibleItemsInvalidationHandler = { items, offset, _ in heard.append("\(items.count) at \(figure(offset.x))") }
            return section
        }
        let source = PlaceItems(), view = itemsView(layout, source)
        source.sections = [Array(0..<12), Array(0..<12), Array(0..<12)]
        view.frame.size.width = 390
        window.rootViewController!.view.addSubview(view)
        view.contentOffset.y = 500
        view.layoutIfNeeded()
        let scroll = view.subviews.lazy.compactMap { $0 as? UIScrollView }.first!
        /// Where the section's items on show are, and the item in the middle of the view.
        func shown() -> String {
            view.layoutIfNeeded()
            let places = view.indexPathsForVisibleItems.filter { $0[0] == 1 }.sorted().map { path in
                let cell = view.cellForItem(at: path)!
                return "\(path[1])@\(figure(cell.convert(cell.bounds, to: view).minX))"
            }
            return places.joined(separator: " ") + " / \(view.indexPathForItem(at: CGPoint(x: 195, y: 790)).map { "\($0[1])" } ?? "-")"
        }
        lines.append("\(name) first: \(shown()) told \(heard.last ?? "-")")
        lines.append("\(name) content: \(figure(scroll.contentSize.width)) \(figure(scroll.contentSize.height)) in \(span(scroll.frame)) of \(figure(view.contentSize.width)) layout \(figure(view.layoutAttributesForItem(at: at(1, 2))!.frame.minX)) \(layout.layoutAttributesForElements(in: view.bounds)!.filter { $0.representedElementCategory == .cell && $0.indexPath[0] == 1 }.count)")
        for offset in [0, 100, 250, 800] as [CGFloat] {
            scroll.contentOffset.x = offset
            lines.append("\(name) set to \(figure(offset)): \(shown()) told \(heard.last!)")
        }
        for (place, position) in [("left", .left), ("right", .right), ("none", []), ("top", .top)] as [(String, UICollectionView.ScrollPosition)] {
            var line = "\(name) \(place):"
            for item in [5, 11, 0, 1, 4] {
                view.contentOffset.y = 500
                view.scrollToItem(at: at(1, item), at: position, animated: false)
                view.layoutIfNeeded()
                line += " " + figure(scroll.contentOffset.x)
            }
            lines.append(line)
        }
        view.contentOffset.y = 500
        scroll.contentOffset.x = 300
        view.layoutIfNeeded()
        view.contentOffset.y = 0
        view.layoutIfNeeded()
        view.contentOffset.y = 500
        lines.append("\(name) away and back: \(shown())")
        view.reloadData()
        lines.append("\(name) reloaded: \(shown())")
        source.sections[1].append(12)
        view.insertItems(at: [at(1, 12)])
        lines.append("\(name) added to: \(shown()) \(figure(scroll.contentSize.width))")
        view.reloadSections(IndexSet(integer: 1))
        lines.append("\(name) section reloaded: \(shown())")
        view.semanticContentAttribute = .forceRightToLeft
        view.reloadData()
        view.scrollToItem(at: at(1, 5), at: .left, animated: false)
        lines.append("\(name) from right to left: \(shown().split(separator: " ").first { $0.hasPrefix("5@") } ?? "-")")
        view.removeFromSuperview()
    }
    return lines
}

/// The offset right after an update, after what a program does next, and after the layout that follows.
@MainActor func updateOffsetLines(_ window: UIWindow) -> [String] {
    let flow = { () -> UICollectionViewLayout in
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: 300, height: 50)
        layout.minimumLineSpacing = 0
        return layout
    }
    let list = { () -> UICollectionViewLayout in
        let size = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .absolute(50))
        return UICollectionViewCompositionalLayout(section: NSCollectionLayoutSection(group: .vertical(layoutSize: size, subitems: [NSCollectionLayoutItem(layoutSize: size)])))
    }
    let updates: [(String, (UICollectionView, PlaceItems) -> Void)] = [
        ("add", { view, source in
            view.performBatchUpdates {
                source.sections[0].insert(contentsOf: [100, 101], at: 0)
                view.insertItems(at: [at(0, 0), at(0, 1)])
            }
        }),
        ("add twice", { view, source in
            for new in [100, 101] {
                source.sections[0].insert(new, at: 0)
                view.insertItems(at: [at(0, 0)])
            }
        }),
        ("delete", { view, source in
            source.sections[0].removeFirst(3)
            view.deleteItems(at: (0..<3).map { at(0, $0) })
        }),
        ("delete many", { view, source in
            source.sections[0].removeFirst(90)
            view.deleteItems(at: (0..<90).map { at(0, $0) })
        }),
    ]
    let changes: [(String, (UICollectionView) -> Void)] = [
        ("nothing", { _ in }), ("0", { $0.contentOffset.y = 0 }), ("30", { $0.contentOffset.y = 30 }), ("1000", { $0.contentOffset.y = 1000 }),
        ("2000", { $0.contentOffset.y = 2000 }), ("3000", { $0.contentOffset.y = 3000 }), ("set", { $0.setContentOffset(.zero, animated: false) }),
        ("rectangle", { $0.scrollRectToVisible(CGRect(x: 0, y: 0, width: 1, height: 1), animated: false) }),
        ("item", { $0.scrollToItem(at: at(0, 0), at: .top, animated: false) }), ("loaded again", { $0.reloadData() }),
    ]
    var lines: [String] = []
    for (kind, make) in [("flow", flow), ("list", list)] {
        for start in [0, 30, 2000, 4600] as [CGFloat] {
            for (name, update) in updates {
                var line = "\(kind) \(figure(start)) \(name):"
                for (change, apply) in changes where name != "delete many" || change == "nothing" {
                    let source = PlaceItems(), view = itemsView(make(), source)
                    source.sections = [Array(0..<100)]
                    view.frame = CGRect(x: 0, y: 0, width: 300, height: 400)
                    window.rootViewController!.view.addSubview(view)
                    view.layoutIfNeeded()
                    view.contentOffset.y = start
                    view.layoutIfNeeded()
                    update(view, source)
                    if change == "nothing" { line += " \(figure(view.contentOffset.y)) of \(figure(view.contentSize.height))" }
                    apply(view)
                    view.layoutIfNeeded()
                    line += " \(change) \(figure(view.contentOffset.y))"
                    view.removeFromSuperview()
                }
                lines.append(line)
            }
        }
    }
    return lines
}

/// A layout of one row of items to a section, each row scrolling by itself.
@MainActor func rowsLayout(_ behavior: UICollectionLayoutSectionOrthogonalScrollingBehavior = .continuous, width: CGFloat = 100) -> UICollectionViewCompositionalLayout {
    let full = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .fractionalHeight(1))
    let group = NSCollectionLayoutGroup.horizontal(layoutSize: NSCollectionLayoutSize(widthDimension: .absolute(width), heightDimension: .absolute(60)),
                                                   subitems: [NSCollectionLayoutItem(layoutSize: full)])
    let section = NSCollectionLayoutSection(group: group)
    section.orthogonalScrollingBehavior = behavior
    return UICollectionViewCompositionalLayout(section: section)
}

/// The cells on show of a section with where they are in the view, the scroll views in it, and the item near its corner.
@MainActor func shownItems(_ view: UICollectionView, section: Int = 0) -> String {
    let places = view.indexPathsForVisibleItems.sorted().compactMap { path -> String? in
        let cell = view.cellForItem(at: path)!, frame = cell.convert(cell.bounds, to: view)
        guard path[0] == section, frame.intersects(view.bounds) else { return nil }
        return "\(path[1])@\(figure(frame.minX)),\(figure(frame.minY - view.contentOffset.y))"
    }
    let inner = view.subviews.filter { $0 is UIScrollView }.count
    let near = view.indexPathForItem(at: CGPoint(x: 10, y: view.contentOffset.y + 10))
    return places.joined(separator: " ") + " in \(inner) near \(near.map { "\($0[0]).\($0[1])" } ?? "-")"
}

/// A section that is scrolled, as the view is given another layout, loaded again and given the first kind of layout back.
@MainActor func sectionLayoutChangeLines(_ window: UIWindow) -> [String] {
    let flow = UICollectionViewFlowLayout()
    flow.itemSize = CGSize(width: 100, height: 50)
    (flow.minimumLineSpacing, flow.minimumInteritemSpacing) = (0, 0)
    return ([("flow", flow), ("the same", rowsLayout()), ("wider", rowsLayout(width: 150)), ("by groups", rowsLayout(.groupPaging, width: 150))] as [(String, UICollectionViewLayout)]).map { name, layout in
        let source = PlaceItems(), view = itemsView(rowsLayout(), source)
        source.sections = [Array(0..<12)]
        view.frame = CGRect(x: 0, y: 0, width: 300, height: 400)
        window.rootViewController!.view.addSubview(view)
        view.layoutIfNeeded()
        view.scrollToItem(at: at(0, 8), at: .left, animated: false)
        view.layoutIfNeeded()
        var line = "\(name): \(shownItems(view))"
        let cell = view.cellForItem(at: at(0, 8))
        view.setCollectionViewLayout(layout, animated: false)
        view.layoutIfNeeded()
        line += ", then \(shownItems(view))"
        if name == "flow" { line += " \(view.cellForItem(at: at(0, 8)) === cell)" }
        view.reloadData()
        view.layoutIfNeeded()
        line += ", reloaded \(shownItems(view))"
        view.setCollectionViewLayout(rowsLayout(), animated: false)
        view.layoutIfNeeded()
        view.removeFromSuperview()
        return line + ", back \(shownItems(view))"
    }
}

/// Where a section is after an animated scroll to an item of it, from far away or beside it.
@MainActor func sectionScrollToLines(_ window: UIWindow) -> [String] {
    var lines: [String] = [], time = 3e7
    for (name, behavior) in [("continuous", .continuous), ("group", .groupPaging)] as [(String, UICollectionLayoutSectionOrthogonalScrollingBehavior)] {
        for (place, position) in [("left and top", [.left, .top]), ("middle", [.centeredHorizontally, .centeredVertically]), ("top", .top), ("none", [])]
            as [(String, UICollectionView.ScrollPosition)] {
            for (section, item) in [(12, 6), (0, 6), (19, 11)] {
                let source = PlaceItems(), view = itemsView(rowsLayout(behavior), source)
                source.sections = Array(repeating: Array(0..<12), count: 20)
                view.frame = CGRect(x: 0, y: 0, width: 300, height: 400)
                window.rootViewController!.view.addSubview(view)
                view.layoutIfNeeded()
                time += 10
                UIApplication.shared._compatAdvanceTime(to: time)
                view.scrollToItem(at: at(section, item), at: position, animated: true)
                UIApplication.shared._compatAdvanceTime(to: time + 5)
                view.layoutIfNeeded()
                lines.append("\(name) \(place) \(section).\(item): \(figure(view.contentOffset.y)) \(shownItems(view, section: section).split(separator: " in ")[0])")
                view.removeFromSuperview()
            }
        }
    }
    return lines
}

@MainActor func runListMarginTests() {
    let window = placeWindow()
    checkPlaces(listMarginLines(window), [
        "plain 390 0|0 false -: cell 0+390 16|16 content 0+350 16|8 line 16+358 header 0+390 16|16",
        "plain 600 0|0 false -: cell 0+600 20|20 content 0+556 20|8 line 20+560 header 0+600 20|20",
        "plain 600 30|0 false -: cell 0+600 50|20 content 30+526 20|8 line 50+530 header 0+600 50|20",
        "plain 600 30|50 false -: cell 0+600 46|66 content 30+480 16|8 line 46+488 header 0+600 46|66",
        "plain 600 30|50 true -: cell 0+600 46|66 content 70+480 8|16 line 66+488 header 0+600 46|66",
        "plain 390 0|0 false 40: cell 0+390 40|40 content 0+326 40|8 line 40+310 header 0+390 40|40",
        "plain 390 30|0 true 40: cell 0+390 70|40 content 94+296 8|40 line 40+280 header 0+390 70|40",
        "grouped 390 0|0 false -: cell 0+390 16|16 content 0+350 16|8 line 0+390 header 0+390 16|16",
        "grouped 600 0|0 false -: cell 0+600 20|20 content 0+556 20|8 line 0+600 header 0+600 20|20",
        "grouped 600 30|0 false -: cell 0+600 50|20 content 30+526 20|8 line 0+600 header 0+600 50|20",
        "grouped 600 30|50 false -: cell 0+600 46|66 content 30+480 16|8 line 0+600 header 0+600 46|66",
        "grouped 600 30|50 true -: cell 0+600 46|66 content 70+480 8|16 line 0+600 header 0+600 46|66",
        "grouped 390 0|0 false 40: cell 0+390 40|40 content 0+326 40|8 line 0+390 header 0+390 40|40",
        "grouped 390 30|0 true 40: cell 0+390 70|40 content 94+296 8|40 line 0+390 header 0+390 70|40",
        "insetGrouped 390 0|0 false -: cell 16+358 16|16 content 0+318 16|8 line 32+326 header 16+358 16|16",
        "insetGrouped 600 0|0 false -: cell 20+560 20|20 content 0+516 20|8 line 40+520 header 20+560 20|20",
        "insetGrouped 600 30|0 false -: cell 50+530 20|20 content 0+486 20|8 line 70+490 header 50+530 20|20",
        "insetGrouped 600 30|50 false -: cell 46+488 16|16 content 0+448 16|8 line 62+456 header 46+488 16|16",
        "insetGrouped 600 30|50 true -: cell 66+488 16|16 content 40+448 8|16 line 82+456 header 66+488 16|16",
        "insetGrouped 390 0|0 false 40: cell 40+310 16|16 content 0+270 16|8 line 56+278 header 40+310 16|16",
        "insetGrouped 390 30|0 true 40: cell 40+280 16|16 content 40+240 8|16 line 56+248 header 40+280 16|16",
        "sidebar 390 0|0 false -: cell 13+364 7.792|7.792 content 0+332.208 8|8 line - header 13+364 7.792|7.792",
        "sidebar 600 0|0 false -: cell 13+574 7.792|7.792 content 0+542.208 8|8 line - header 13+574 7.792|7.792",
        "sidebar 600 30|0 false -: cell 43+544 7.792|7.792 content 0+512.208 8|8 line - header 43+544 7.792|7.792",
        "sidebar 600 30|50 false -: cell 43+494 7.792|7.792 content 0+462.208 8|8 line - header 43+494 7.792|7.792",
        "sidebar 600 30|50 true -: cell 63+494 7.792|7.792 content 31.792+462.208 8|8 line - header 63+494 7.792|7.792",
        "sidebar 390 0|0 false 40: cell 13+364 27|27 content 0+313 27|8 line - header 13+364 27|27",
        "sidebar 390 30|0 true 40: cell 13+334 27|27 content 51+283 8|27 line - header 13+334 27|27",
        "sidebarPlain 390 0|0 false -: cell 13+364 7.792|7.792 content 0+332.208 8|8 line  header 0+390 20.779|20.779",
        "sidebarPlain 600 0|0 false -: cell 13+574 7.792|7.792 content 0+542.208 8|8 line  header 0+600 20.779|20.779",
        "sidebarPlain 600 30|0 false -: cell 43+544 7.792|7.792 content 0+512.208 8|8 line  header 0+600 50.779|20.779",
        "sidebarPlain 600 30|50 false -: cell 43+494 7.792|7.792 content 0+462.208 8|8 line  header 0+600 50.779|70.779",
        "sidebarPlain 600 30|50 true -: cell 63+494 7.792|7.792 content 31.792+462.208 8|8 line  header 0+600 50.779|70.779",
        "sidebarPlain 390 0|0 false 40: cell 13+364 27|27 content 0+313 27|8 line  header 0+390 40|40",
        "sidebarPlain 390 30|0 true 40: cell 13+334 27|27 content 51+283 8|27 line  header 0+390 70|40",
    ])
    window.isHidden = true
}

@MainActor func runCollectionScrollPlaceTests() {
    let window = placeWindow()
    checkPlaces(collectionScrollLines(window), [
        "given top: 0 320 0 0 0",
        "given centre: 175 320 175 175 175",
        "given bottom: 350 350 350 190 350",
        "given none: 0 350 0 0 350",
        "given, pinned top: 40 320 40 40 40",
        "given, pinned centre: 175 320 175 175 175",
        "given, pinned bottom: 320 320 320 190 320",
        "given, pinned none: 40 320 40 40 320",
        "estimated top: 0 310 0 0 0",
        "estimated centre: 165 310 165 155 155",
        "estimated bottom: 330 310 330 230 310",
        "estimated none: 0 310 0 0 310",
        "estimated, pinned top: 40 280 40 40 40",
        "estimated, pinned centre: 165 280 165 155 155",
        "estimated, pinned bottom: 300 280 300 270 280",
        "estimated, pinned none: 40 280 40 40 280",
        "flow, pinned top: 0 320 0 0 0",
        "flow, pinned centre: 175 320 175 175 175",
        "flow, pinned bottom: 350 350 350 190 350",
        "flow, pinned none: 0 350 0 0 350",
    ])
    checkPlaces(positionLines(window), [
        "down: left 0 0 middle 0 0 right 0 0 none 0 1030 top 0 1350 bottom 0 1030",
        "across: left 990 0 middle 880 0 right 770 0 none 770 0 top 0 0 bottom 0 0",
        "compositional: left 0 0 middle 0 0 right 0 0 none 0 2360 top 0 2700 bottom 0 2360",
    ])
    window.isHidden = true
}

@MainActor func runCollectionUpdatePlaceTests() {
    let window = placeWindow()
    checkPlaces(collectionUpdateLines(window), [
        "given 0 0: 0@0 of 0, add 100@0 of 0, delete 0@0 of 0, reload 0@0 of 0",
        "given 0 20: 1@30 of 20, add 1@30 of 120, delete 1@30 of 20, reload 1@30 of 20",
        "given 0 200: 4@0 of 200, add 4@0 of 300, delete 4@0 of 200, reload 4@0 of 200",
        "given 40 0: 0@40 of -40, add 100@40 of -40, delete 0@40 of -40, reload 0@40 of -40",
        "given 40 20: 0@20 of -20, add 0@20 of 80, delete 0@20 of -20, reload 0@20 of -20",
        "given 40 200: 4@40 of 160, add 4@40 of 260, delete 4@40 of 160, reload 4@40 of 160",
        "estimated 0 0: 0@0, add 100@0, delete 0@0, reload 0@0",
        "estimated 0 20: 1@50, add 1@50, delete 1@50, reload 1@50",
        "estimated 0 200: 3@30, add 3@30, delete 3@30, reload 3@30",
        "estimated 40 0: 0@40, add 100@40, delete 0@40, reload 0@40",
        "estimated 40 20: 0@20, add 0@20, delete 0@20, reload 0@20",
        "estimated 40 200: 2@0, add 2@0, delete 2@0, reload 2@0",
        "flow 0 0: 0@0 of 0, add 100@0 of 0, delete 0@0 of 0, reload 0@0 of 0",
        "flow 0 20: 1@30 of 20, add 1@30 of 120, delete 1@30 of 20, reload 1@30 of 20",
        "flow 0 200: 4@0 of 200, add 4@0 of 300, delete 4@0 of 200, reload 4@0 of 200",
        "flow 40 0: 0@40 of -40, add 100@40 of -40, delete 0@40 of -40, reload 0@40 of -40",
        "flow 40 20: 0@20 of -20, add 0@20 of 80, delete 0@20 of -20, reload 0@20 of -20",
        "flow 40 200: 4@40 of 160, add 4@40 of 260, delete 4@40 of 160, reload 4@40 of 160",
        "flow, estimated 0 0: 0@0, add 100@0, delete 0@0, reload 0@0",
        "flow, estimated 0 20: 1@50, add 1@50, delete 1@50, reload 1@50",
        "flow, estimated 0 200: 3@30, add 3@30, delete 3@30, reload 3@30",
        "flow, estimated 40 0: 0@40, add 100@40, delete 0@40, reload 0@40",
        "flow, estimated 40 20: 0@20, add 0@20, delete 0@20, reload 0@20",
        "flow, estimated 40 200: 2@0, add 2@0, delete 2@0, reload 2@0",
    ])
    checkPlaces(updateOffsetLines(window), [
        "flow 0 add: 0 of 5100 nothing 0 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 0",
        "flow 0 add twice: 0 of 5100 nothing 0 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 0",
        "flow 0 delete: 0 of 4850 nothing 0 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 0",
        "flow 0 delete many: 0 of 500 nothing 0",
        "flow 30 add: 130 of 5100 nothing 130 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 130",
        "flow 30 add twice: 130 of 5100 nothing 130 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 130",
        "flow 30 delete: 0 of 4850 nothing 0 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 0",
        "flow 30 delete many: 30 of 500 nothing 30",
        "flow 2000 add: 2100 of 5100 nothing 2100 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 2100",
        "flow 2000 add twice: 2100 of 5100 nothing 2100 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 2100",
        "flow 2000 delete: 1850 of 4850 nothing 1850 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 1850",
        "flow 2000 delete many: 100 of 500 nothing 100",
        "flow 4600 add: 4700 of 5100 nothing 4700 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 4700",
        "flow 4600 add twice: 4700 of 5100 nothing 4700 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 4700",
        "flow 4600 delete: 4450 of 4850 nothing 4450 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 4450",
        "flow 4600 delete many: 100 of 500 nothing 100",
        "list 0 add: 0 of 5100 nothing 0 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 0",
        "list 0 add twice: 0 of 5100 nothing 0 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 0",
        "list 0 delete: 0 of 4850 nothing 0 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 0",
        "list 0 delete many: 0 of 500 nothing 0",
        "list 30 add: 130 of 5100 nothing 130 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 130",
        "list 30 add twice: 130 of 5100 nothing 130 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 130",
        "list 30 delete: 0 of 4850 nothing 0 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 0",
        "list 30 delete many: 30 of 500 nothing 30",
        "list 2000 add: 2100 of 5100 nothing 2100 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 2100",
        "list 2000 add twice: 2100 of 5100 nothing 2100 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 2100",
        "list 2000 delete: 1850 of 4850 nothing 1850 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 1850",
        "list 2000 delete many: 100 of 500 nothing 100",
        "list 4600 add: 4700 of 5100 nothing 4700 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 4700",
        "list 4600 add twice: 4700 of 5100 nothing 4700 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 4700",
        "list 4600 delete: 4450 of 4850 nothing 4450 0 0 30 30 1000 1000 2000 2000 3000 3000 set 0 rectangle 0 item 0 loaded again 4450",
        "list 4600 delete many: 100 of 500 nothing 100",
    ])
    window.isHidden = true
}

@MainActor func runContentInsetsReferenceTests() {
    let window = placeWindow()
    checkPlaces(insetReferenceLines(window), [
        "automatic 600 false: 35+508 header 35+508",
        "automatic 600 true: 55+508 header 55+508",
        "automatic 1200 false: 35+1108 header 35+1108",
        "none 600 false: 5+588 header 5+588",
        "none 600 true: 5+588 header 5+588",
        "none 1200 false: 5+1188 header 5+1188",
        "safe area 600 false: 35+508 header 35+508",
        "safe area 600 true: 55+508 header 55+508",
        "safe area 1200 false: 35+1108 header 35+1108",
        "margins 600 false: 43+492 header 43+492",
        "margins 600 true: 63+492 header 63+492",
        "margins 1200 false: 43+1092 header 43+1092",
        "readable 600 false: 43+492 header 43+492",
        "readable 600 true: 63+492 header 63+492",
        "readable 1200 false: 135+908 header 135+908",
        "flow content 0 false: 9 from 5+50 at 3 to 543+50 content 600",
        "flow content 0 true: 9 from 545+50 at 3 to 7+50 content 600",
        "flow content 1 false: 6 from 5+50 at 3 to 5+50 content 302",
        "flow safe area 0 false: 8 from 35+50 at 3 to 493+50 content 600",
        "flow safe area 0 true: 8 from 515+50 at 3 to 57+50 content 600",
        "flow safe area 1 false: 6 from 5+50 at 3 to 5+50 content 302",
        "flow margins 0 false: 8 from 43+50 at 11 to 485+50 content 600",
        "flow margins 0 true: 8 from 507+50 at 11 to 65+50 content 600",
        "flow margins 1 false: 6 from 13+50 at 11 to 13+50 content 318",
    ])
    window.isHidden = true
}

@MainActor func runSectionScrollingTests() {
    let window = placeWindow()
    checkPlaces(sectionScrollingLines(window), [
        "continuous first: 0@12 1@172 2@332 / 1 told 4 at 0",
        "continuous content: 1910 80 in 12+366 of 390 layout 332 3",
        "continuous set to 0: 0@12 1@172 2@332 / 1 told 4 at 0",
        "continuous set to 100: 0@-76 1@84 2@244 / 1 told 4 at 88",
        "continuous set to 250: 1@-66 2@94 3@254 / 2 told 5 at 238",
        "continuous set to 800: 4@-136 5@24 6@184 7@344 / 6 told 8 at 788",
        "continuous left: 812 1556 12 172 652",
        "continuous right: 596 1556 12 12 436",
        "continuous none: 596 1556 12 12 436",
        "continuous top: 436 436 436 436 436",
        "continuous away and back: 1@-116 2@44 3@204 4@364 / -",
        "continuous reloaded: 1@-116 2@44 3@204 4@364 / -",
        "continuous added to: 1@-116 2@44 3@204 4@364 / - 2070",
        "continuous section reloaded: 0@12 1@172 2@332 / 1",
        "continuous from right to left: 5@12",
        "leading first: 0@12 1@172 2@332 / 1 told 4 at 0",
        "leading content: 1910 80 in 12+366 of 390 layout 332 3",
        "leading set to 0: 0@12 1@172 2@332 / 1 told 4 at 0",
        "leading set to 100: 0@-148 1@12 2@172 3@332 / 2 told 5 at 160",
        "leading set to 250: 0@-148 1@12 2@172 3@332 / 2 told 5 at 160",
        "leading set to 800: 4@-148 5@12 6@172 7@332 / 6 told 8 at 800",
        "leading left: 812 1556 12 172 652",
        "leading right: 652 1556 12 12 492",
        "leading none: 652 1556 12 12 492",
        "leading top: 652 1556 12 12 492",
        "leading away and back: 1@-148 2@12 3@172 4@332 / 3",
        "leading reloaded: 1@-148 2@12 3@172 4@332 / 3",
        "leading added to: 1@-148 2@12 3@172 4@332 / 3 2070",
        "leading section reloaded: 0@12 1@172 2@332 / 1",
        "leading from right to left: 5@12",
        "group first: 0@12 1@172 2@332 / 1 told 4 at 0",
        "group content: 1910 80 in 12+366 of 390 layout 332 3",
        "group set to 0: 0@12 1@172 2@332 / 1 told 4 at 0",
        "group set to 100: 0@-148 1@12 2@172 3@332 / 2 told 5 at 160",
        "group set to 250: 0@-148 1@12 2@172 3@332 / 2 told 5 at 160",
        "group set to 800: 4@-148 5@12 6@172 7@332 / 6 told 8 at 800",
        "group left: 812 1556 12 172 652",
        "group right: 652 1556 12 12 492",
        "group none: 652 1556 12 12 492",
        "group top: 652 1556 12 12 492",
        "group away and back: 1@-148 2@12 3@172 4@332 / 3",
        "group reloaded: 1@-148 2@12 3@172 4@332 / 3",
        "group added to: 1@-148 2@12 3@172 4@332 / 3 2070",
        "group section reloaded: 0@12 1@172 2@332 / 1",
        "group from right to left: 5@12",
        "centered first: 0@-40 1@120 2@280 / 1 told 4 at 52",
        "centered content: 1910 80 in 12+366 of 390 layout 332 3",
        "centered set to 0: 0@-40 1@120 2@280 / 1 told 4 at 52",
        "centered set to 100: 0@-40 1@120 2@280 / 1 told 4 at 52",
        "centered set to 250: 1@-40 2@120 3@280 / 2 told 5 at 212",
        "centered set to 800: 5@-40 6@120 7@280 / 6 told 7 at 852",
        "centered left: 704 1664 -96 64 544",
        "centered right: 704 1664 -96 64 544",
        "centered none: 704 1664 -96 64 544",
        "centered top: 704 1664 -96 64 544",
        "centered away and back: 1@-40 2@120 3@280 / 2",
        "centered reloaded: 1@-40 2@120 3@280 / 2",
        "centered added to: 1@-40 2@120 3@280 / 2 2070",
        "centered section reloaded: 0@-40 1@120 2@280 / 1",
        "centered from right to left: 5@120",
        "page first: 0@12 1@172 2@332 / 1 told 4 at 0",
        "page content: 1910 80 in 12+366 of 390 layout 332 3",
        "page set to 0: 0@12 1@172 2@332 / 1 told 4 at 0",
        "page set to 100: 0@12 1@172 2@332 / 1 told 4 at 0",
        "page set to 250: 2@-34 3@126 4@286 / 3 told 6 at 366",
        "page set to 800: 4@-80 5@80 6@240 / 5 told 7 at 732",
        "page left: 744 1476 12 12 378",
        "page right: 744 1556 12 12 744",
        "page none: 744 1556 12 12 744",
        "page top: 744 1556 12 12 744",
        "page away and back: 2@-34 3@126 4@286 / 3",
        "page reloaded: 2@-34 3@126 4@286 / 3",
        "page added to: 2@-34 3@126 4@286 / 3 2070",
        "page section reloaded: 0@12 1@172 2@332 / 1",
        "page from right to left: 5@80",
    ])
    window.isHidden = true
}

@MainActor func runSectionLayoutChangeTests() {
    let window = placeWindow()
    checkPlaces(sectionLayoutChangeLines(window), [
        "flow: 8@0,0 9@100,0 10@200,0 in 1 near 0.8, then 0@0,0 1@100,0 2@200,0 3@0,50 4@100,50 5@200,50 6@0,100 7@100,100 8@200,100 9@0,150 10@100,150 11@200,150 in 0 near 0.0 true, reloaded 0@0,0 1@100,0 2@200,0 3@0,50 4@100,50 5@200,50 6@0,100 7@100,100 8@200,100 9@0,150 10@100,150 11@200,150 in 0 near 0.0, back 0@0,0 1@100,0 2@200,0 in 1 near 0.0",
        "the same: 8@0,0 9@100,0 10@200,0 in 1 near 0.8, then 0@0,0 1@100,0 2@200,0 in 1 near 0.0, reloaded 0@0,0 1@100,0 2@200,0 in 1 near 0.0, back 0@0,0 1@100,0 2@200,0 in 1 near 0.0",
        "wider: 8@0,0 9@100,0 10@200,0 in 1 near 0.8, then 0@0,0 1@150,0 in 1 near 0.0, reloaded 0@0,0 1@150,0 in 1 near 0.0, back 0@0,0 1@100,0 2@200,0 in 1 near 0.0",
        "by groups: 8@0,0 9@100,0 10@200,0 in 1 near 0.8, then 0@0,0 1@150,0 in 1 near 0.0, reloaded 0@0,0 1@150,0 in 1 near 0.0, back 0@0,0 1@100,0 2@200,0 in 1 near 0.0",
    ])
    window.isHidden = true
}

@MainActor func runSectionScrollToTests() {
    let window = placeWindow()
    checkPlaces(sectionScrollToLines(window), [
        "continuous left and top 12.6: 720 6@0,0 7@100,0 8@200,0",
        "continuous left and top 0.6: 0 6@0,0 7@100,0 8@200,0",
        "continuous left and top 19.11: 800 9@0,340 10@100,340 11@200,340",
        "continuous middle 12.6: 550 5@0,170 6@100,170 7@200,170",
        "continuous middle 0.6: 0 5@0,0 6@100,0 7@200,0",
        "continuous middle 19.11: 800 9@0,340 10@100,340 11@200,340",
        "continuous top 12.6: 720 0@0,0 1@100,0 2@200,0",
        "continuous top 0.6: 0 0@0,0 1@100,0 2@200,0",
        "continuous top 19.11: 800 0@0,340 1@100,340 2@200,340",
        "continuous none 12.6: 380 4@0,340 5@100,340 6@200,340",
        "continuous none 0.6: 0 4@0,0 5@100,0 6@200,0",
        "continuous none 19.11: 800 9@0,340 10@100,340 11@200,340",
        "group left and top 12.6: 720 6@0,0 7@100,0 8@200,0",
        "group left and top 0.6: 0 6@0,0 7@100,0 8@200,0",
        "group left and top 19.11: 800 9@0,340 10@100,340 11@200,340",
        "group middle 12.6: 550 5@0,170 6@100,170 7@200,170",
        "group middle 0.6: 0 5@0,0 6@100,0 7@200,0",
        "group middle 19.11: 800 9@0,340 10@100,340 11@200,340",
        "group top 12.6: 720 4@0,0 5@100,0 6@200,0",
        "group top 0.6: 0 4@0,0 5@100,0 6@200,0",
        "group top 19.11: 800 9@0,340 10@100,340 11@200,340",
        "group none 12.6: 380 4@0,340 5@100,340 6@200,340",
        "group none 0.6: 0 4@0,0 5@100,0 6@200,0",
        "group none 19.11: 800 9@0,340 10@100,340 11@200,340",
    ])
    window.isHidden = true
}
