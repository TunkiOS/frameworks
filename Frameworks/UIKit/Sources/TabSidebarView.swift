import Foundation
import CoreGraphics
import UIKitPrivate

/// A tab bar controller's sidebar on screen: a list of its tabs, groups and the groups' actions, with the header and
/// footer the program gives above and below it, and the bottom bar view at the end.
///
/// The rows are UITabSidebarItems, which the sidebar's delegate may give; what they show follows Apple's description
/// of UITabBarController.Sidebar.
final class TabSidebarView: UIView, UICollectionViewDataSource, UICollectionViewDelegate, UIGestureRecognizerDelegate {
    enum Row {
        case tab(UITab, level: Int)
        case action(UIAction, group: UITabGroup, level: Int)
    }

    private(set) weak var tabs: UITabBarController?
    private weak var sidebar: AnyObject?
    private(set) var rows: [Row] = []
    /// The groups whose tabs the user hid or showed, which their own setting no longer decides.
    private var toggled: [ObjectIdentifier: Bool] = [:]
    let list: UICollectionView
    private var header: UIView?, footer: UIView?, bottom: UIView?
    /// What the user is changing of the tabs, while he is.
    var editing: TabArrangementEditing?
    /// Starts and ends the editing, where there is something to change.
    private(set) lazy var editButton: UIButton = {
        let button = UIButton(type: .system)
        button.addAction(menuAction { [weak self] _ in self?.toggleEditing() }, for: .touchUpInside)
        return button
    }()
    private(set) lazy var mover = UIPanGestureRecognizer(target: self, action: #selector(moved(_:)))

    @available(iOS 18.0, macCatalyst 18.0, *)
    init(tabs: UITabBarController, sidebar: UITabBarController.Sidebar) {
        self.tabs = tabs
        self.sidebar = sidebar
        let configuration = __UICollectionLayoutListConfiguration(appearance: .sidebar), owner = TabSidebarOwner()
        configuration.leadingSwipeActionsConfigurationProvider = { path in owner.view?.swipeActions(at: path, leading: true) }
        configuration.trailingSwipeActionsConfigurationProvider = { path in owner.view?.swipeActions(at: path, leading: false) }
        let layout = UICollectionViewCompositionalLayout(__listConfiguration: configuration)
        list = UICollectionView(frame: .zero, collectionViewLayout: layout)
        super.init(frame: .zero)
        owner.view = self
        backgroundColor = .secondarySystemBackground
        list.backgroundColor = nil
        list.register(UICollectionViewListCell.self, forCellWithReuseIdentifier: "row")
        list.dataSource = self
        list.delegate = self
        list.dragDelegate = self
        list.dropDelegate = self
        list.dragInteractionEnabled = true
        mover.delegate = self
        list.addGestureRecognizer(mover)
        addSubview(list)
        reloadEnds()
    }

    required init?(coder: NSCoder) { nil }

    // MARK: Rows

    /// Lists the tabs there are now.
    func reload() {
        guard let tabs else { return }
        var all: [UITab] = []
        func node(_ tab: UITab) -> TabSidebar.Node {
            all.append(tab)
            let id = all.count - 1
            guard let group = tab as? UITabGroup else { return .init(id: id) }
            return .init(id: id, children: listed(group.displayOrder).map(node), actions: editing == nil ? group.sidebarActions.count : 0,
                         collapsed: editing == nil && toggled[ObjectIdentifier(group)] ?? group.collapsedByDefaultValue)
        }
        let nodes = listed(tabs.tabs).map(node)
        rows = TabSidebar.rows(nodes).map { row in
            switch row {
            case .tab(let id, let level), .group(let id, let level): return .tab(all[id], level: level)
            case .action(let index, let group, let level): 
                let group = all[group] as! UITabGroup
                return .action(group.sidebarActions[index], group: group, level: level)
            }
        }
        list.reloadData()
        showSelection()
        setNeedsLayout()
    }

    /// The tabs to list: those not hidden, and while the user is editing also those he may show.
    private func listed(_ tabs: [UITab]) -> [UITab] { tabs.filter { !$0.hiddenValue || (editing != nil && $0.allowsHiding) } }

    /// Marks the selected tab's row.
    func showSelection() {
        guard let tabs else { return }
        let selected = tabs.selectedTab.flatMap(path(of:))
        for path in list.indexPathsForSelectedItems ?? [] where path != selected { list.deselectItem(at: path, animated: false) }
        if let selected { list.selectItem(at: selected, animated: false, scrollPosition: []) }
    }

    /// The place of a tab's row.
    func path(of tab: UITab) -> IndexPath? {
        rows.firstIndex { if case .tab(let each, _) = $0 { return each === tab } else { return false } }.map { IndexPath(RowPath(section: 0, row: $0)) }
    }

    /// Asks for a tab's item again.
    func reconfigure(_ tab: UITab) {
        guard let path = path(of: tab) else { return }
        list.reconfigureItems(at: [path])
    }

    /// What a row shows: the item the delegate makes for it, or the usual one, which the delegate may then update.
    private func item(for row: Row) -> UITabSidebarItem? {
        guard #available(iOS 18.0, macCatalyst 18.0, *), let tabs, let sidebar = sidebar as? UITabBarController.Sidebar else { return nil }
        let request: UITabSidebarItem.Request
        switch row {
        case .tab(let tab, _): request = .init(forCompatTab: tab, action: nil)
        case .action(let action, _, _): request = .init(forCompatTab: nil, action: action)
        }
        let item = sidebar.delegate?.tabBarController?(tabs, sidebar: sidebar, itemFor: request) ?? UITabSidebarItem._compatItem(from: request)
        sidebar.delegate?.tabBarController?(tabs, sidebar: sidebar, update: item)
        return item
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { rows.count }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "row", for: indexPath) as! UICollectionViewListCell
        let row = rows[indexPath[1]]
        if let item = item(for: row) {
            cell.__contentConfiguration = item.__contentConfiguration
            cell.__backgroundConfiguration = item.__backgroundConfiguration
            cell.__accessories = item.__accessories
        }
        switch row { case .tab(_, let level), .action(_, _, let level): cell.indentationLevel = level }
        if editing != nil, case .tab(let tab, _) = row { cell.__accessories = editingAccessories(tab) }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let tabs, rows.indices.contains(indexPath[1]) else { return }
        if editing != nil { return editingChoice(at: indexPath) }
        switch rows[indexPath[1]] {
        case .action(let action, _, _): action.perform(sender: tabs)
        case .tab(let group as UITabGroup, _) where !isDestination(group):
            toggled[ObjectIdentifier(group)] = !(toggled[ObjectIdentifier(group)] ?? group.collapsedByDefaultValue)
            return reload()
        case .tab(let tab, _):
            let previous = tabs.selectedTab
            guard tabs.delegate?.tabBarController?(tabs, shouldSelectTab: tab) ?? true else { break }
            tabs.record.changingTabs += 1
            let found = tabs.select(tab)
            tabs.record.changingTabs -= 1
            if found {
                tabs.delegate?.tabBarController?(tabs, didSelectTab: tab, previousTab: previous)
            }
        }
        showSelection()
    }

    /// The sidebar while it has a delegate, for what is asked of that.
    @available(iOS 18.0, macCatalyst 18.0, *)
    func asking<T>(_ ask: (UITabBarController, UITabBarController.Sidebar, any UITabBarController.Sidebar.Delegate) -> T?) -> T? {
        guard let tabs, let sidebar = sidebar as? UITabBarController.Sidebar, let delegate = sidebar.delegate else { return nil }
        return ask(tabs, sidebar, delegate)
    }

    /// The tab a row is of.
    func tab(at path: IndexPath) -> UITab? {
        guard path.count > 1, rows.indices.contains(path[1]), case .tab(let tab, _) = rows[path[1]] else { return nil }
        return tab
    }

    /// The swipe actions the delegate has for a tab.
    private func swipeActions(at path: IndexPath, leading: Bool) -> UISwipeActionsConfiguration? {
        guard #available(iOS 18.0, macCatalyst 18.0, *), editing == nil, let tab = tab(at: path) else { return nil }
        return asking { leading ? $2.tabBarController?($0, sidebar: $1, leadingSwipeActionsConfigurationFor: tab) ?? nil
            : $2.tabBarController?($0, sidebar: $1, trailingSwipeActionsConfigurationFor: tab) ?? nil }
    }

    /// The menu the delegate has for a tab.
    func collectionView(_ collectionView: UICollectionView, contextMenuConfigurationForItemsAt indexPaths: [IndexPath], point: CGPoint) -> UIContextMenuConfiguration? {
        guard #available(iOS 18.0, macCatalyst 18.0, *), editing == nil, let tab = indexPaths.first.flatMap(tab(at:)) else { return nil }
        return asking { $2.tabBarController?($0, sidebar: $1, contextMenuConfigurationFor: tab) ?? nil }
    }

    /// A tab is moved only among the tabs beside it in its group.
    func collectionView(_ collectionView: UICollectionView, targetIndexPathForMoveOfItemFromOriginalIndexPath originalIndexPath: IndexPath,
                        atCurrentIndexPath currentIndexPath: IndexPath, toProposedIndexPath proposedIndexPath: IndexPath) -> IndexPath {
        guard let places = movable(at: originalIndexPath) else { return originalIndexPath }
        return IndexPath(RowPath(section: 0, row: min(max(proposedIndexPath[1], places.lowerBound), places.upperBound - 1)))
    }

    func collectionView(_ collectionView: UICollectionView, canMoveItemAt indexPath: IndexPath) -> Bool { movable(at: indexPath) != nil }

    func collectionView(_ collectionView: UICollectionView, moveItemAt sourceIndexPath: IndexPath, to destinationIndexPath: IndexPath) {
        move(from: sourceIndexPath, to: destinationIndexPath)
    }

    /// Only the handle of a tab that can be moved starts moving it.
    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard gestureRecognizer === mover else { return super.gestureRecognizerShouldBegin(gestureRecognizer) }
        return handle(at: mover.start(in: list)) != nil
    }

    /// The list does not scroll while a tab is moved.
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldBeRequiredToFailBy otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        gestureRecognizer === mover && otherGestureRecognizer === list.panGestureRecognizer
    }

    @objc private func moved(_ gesture: UIPanGestureRecognizer) {
        switch gesture.state {
        case .began:
            guard let path = handle(at: gesture.start(in: list)) else { return }
            _ = list.beginInteractiveMovementForItem(at: path)
        case .changed: list.updateInteractiveMovementTargetPosition(CGPoint(x: list.bounds.midX, y: gesture.location(in: list).y))
        case .ended: list.endInteractiveMovement()
        default: list.cancelInteractiveMovement()
        }
    }

    /// Whether choosing a group's row shows its own controller, instead of showing or hiding its tabs.
    private func isDestination(_ group: UITabGroup) -> Bool {
        if #available(iOS 26.0, macCatalyst 26.0, *) { return group.isSidebarDestination }
        return false
    }

    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        displaying(indexPath) { $2.tabBarController?($0, sidebar: $1, willBeginDisplaying: $3) }
    }

    func collectionView(_ collectionView: UICollectionView, didEndDisplaying cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        displaying(indexPath) { $2.tabBarController?($0, sidebar: $1, didEndDisplaying: $3) }
    }

    private func displaying(_ path: IndexPath, _ tell: (UITabBarController, UITabBarController.Sidebar, any UITabBarController.Sidebar.Delegate, UITab) -> Void) {
        guard let tabs, let sidebar = sidebar as? UITabBarController.Sidebar, let delegate = sidebar.delegate,
              rows.indices.contains(path[1]), case .tab(let tab, _) = rows[path[1]] else { return }
        tell(tabs, sidebar, delegate, tab)
    }

    /// Scrolls to a tab's row, or to the end the header or the footer is at.
    @available(iOS 18.0, macCatalyst 18.0, *)
    func scroll(to target: __UITabSidebarScrollTarget, animated: Bool) {
        layoutIfNeeded()
        let top = -list.adjustedContentInset.top
        switch target._compatKind {
        case 0: list.setContentOffset(CGPoint(x: 0, y: top), animated: animated)
        case 1: list.setContentOffset(CGPoint(x: 0, y: max(top, list.contentSize.height - list.bounds.height + list.adjustedContentInset.bottom)), animated: animated)
        default: if let path = target._compatTab.flatMap(path(of:)) { list.scrollToItem(at: path, at: .centeredVertically, animated: animated) }
        }
    }

    // MARK: Header, footer and bottom bar

    /// Shows the header, the footer and the bottom bar there are now.
    func reloadEnds() {
        for view in [header, footer, bottom] { view?.removeFromSuperview() }
        guard let sidebar = sidebar as? UITabBarController.Sidebar else { return }
        header = sidebar.header?.makeContentView()
        footer = sidebar.footer?.makeContentView()
        bottom = sidebar.bottomBarView
        for view in [header, footer, bottom] { if let view { addSubview(view) } }
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let insets = safeAreaInsets
        var top = insets.top, end = bounds.height - insets.bottom
        func height(_ view: UIView) -> CGFloat {
            let fitting = view.systemLayoutSizeFitting(CGSize(width: bounds.width, height: 0), withHorizontalFittingPriority: .required,
                                                       verticalFittingPriority: .fittingSizeLevel).height
            return fitting > 0 ? fitting : view.bounds.height
        }
        if editing != nil || canEdit {
            editButton.setTitle(editing == nil ? "Edit" : "Done", for: .normal)
            let size = editButton.sizeThatFits(.zero), leads = effectiveUserInterfaceLayoutDirection == .rightToLeft
            editButton.frame = CGRect(x: leads ? 16 : bounds.width - 16 - size.width, y: top, width: size.width, height: 34)
            if editButton.superview !== self { addSubview(editButton) }
            top += 34
        } else {
            editButton.removeFromSuperview()
        }
        if let header { let h = height(header); header.frame = CGRect(x: 0, y: top, width: bounds.width, height: h); top += h }
        if let bottom { let h = height(bottom); end -= h; bottom.frame = CGRect(x: 0, y: end, width: bounds.width, height: h) }
        if let footer { let h = height(footer); end -= h; footer.frame = CGRect(x: 0, y: end, width: bounds.width, height: h) }
        list.contentInsetAdjustmentBehavior = .never
        list.frame = CGRect(x: 0, y: top, width: bounds.width, height: max(end - top, 0))
    }
}
