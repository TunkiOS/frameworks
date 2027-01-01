import Foundation
import CoreGraphics
import UIKitPrivate

// The user's arrangement of a tab bar controller's tabs: editing it in the sidebar, telling the delegate, and keeping it
// between launches, as the documentation of UITab.allowsHiding, UITabGroup.allowsReordering and
// UITabBarController.customizationIdentifier describes. How the editing looks, and the form it is saved in, are our own.

/// What a provider of the sidebar's list finds the sidebar through, which is made after the list.
final class TabSidebarOwner {
    weak var view: TabSidebarView?
}

/// How the tabs were when the user began to edit them.
struct TabArrangementEditing {
    var hidden: [(tab: UITab, hidden: Bool)]
    var orders: [(group: UITabGroup, order: [String])]
}

/// The arrangements in the program's user defaults, by customization identifier.
enum TabArrangement {
    static let key = "UIKitTabArrangements"

    /// Which tabs are hidden or shown by the user, and the order of each group, by their identifiers.
    static func saved(_ name: String?) -> (hidden: [String: Bool], orders: [String: [String]]) {
        let one = (UserDefaults.standard.dictionary(forKey: key)?[name ?? ""] as? [String: Any]) ?? [:]
        return (one["hidden"] as? [String: Bool] ?? [:], one["orders"] as? [String: [String]] ?? [:])
    }

    static func save(_ name: String?, hidden: [String: Bool], orders: [String: [String]]) {
        var all = UserDefaults.standard.dictionary(forKey: key) ?? [:]
        all[name ?? ""] = ["hidden": hidden, "orders": orders]
        UserDefaults.standard.set(all, forKey: key)
    }

    /// Tabs with all in their groups.
    static func all(_ tabs: [UITab]) -> [UITab] { tabs.flatMap { [$0] + (($0 as? UITabGroup).map { all($0.children) } ?? []) } }
}

extension UITabBarController {
    /// Gives tabs the user may arrange what is saved of them, once each, when the controller is in a window.
    @nonobjc final func arrangeTabs() {
        guard viewIfLoaded?.window != nil, let list = record.tabList else { return }
        let new = TabArrangement.all(list).filter { !record.arranged.contains($0.identifier) }
        guard !new.isEmpty else { return }
        record.arranged.formUnion(new.map(\.identifier))
        let saved = TabArrangement.saved(record.customizationIdentifier)
        for tab in new {
            if let group = tab as? UITabGroup, group.allowsReordering, let order = saved.orders[tab.identifier] { group.displayOrderIdentifiers = order }
            if tab.allowsHiding, let hidden = saved.hidden[tab.identifier], tab.isHidden != hidden { tab.isHidden = hidden }
        }
    }
}

extension TabSidebarView {
    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil { endEditing() }
    }

    /// Whether there is a tab the user may hide, or a group he may reorder.
    var canEdit: Bool {
        TabArrangement.all(tabs?.tabs ?? []).contains { $0.allowsHiding || ($0 as? UITabGroup)?.allowsReordering == true }
    }

    func toggleEditing() {
        if editing == nil { beginEditing() } else { endEditing() }
    }

    private func beginEditing() {
        guard #available(iOS 18.0, macCatalyst 18.0, *), let tabs else { return }
        tabs.delegate?.tabBarControllerWillBeginEditing?(tabs)
        let all = TabArrangement.all(tabs.tabs)
        editing = TabArrangementEditing(hidden: all.filter(\.allowsHiding).map { ($0, $0.isHidden) },
                                        orders: all.compactMap { $0 as? UITabGroup }.filter(\.allowsReordering).map { ($0, $0.displayOrder.map(\.identifier)) })
        reload()
    }

    /// Ends the editing, if there is one: saves the arrangement, and tells the delegate of what changed.
    func endEditing() {
        guard #available(iOS 18.0, macCatalyst 18.0, *), let changes = editing, let tabs else { return }
        editing = nil
        reload()
        let hidden = changes.hidden.filter { $0.tab.isHidden != $0.hidden }.map(\.tab)
        let moved = changes.orders.filter { $0.group.displayOrder.map(\.identifier) != $0.order }.map(\.group)
        if !hidden.isEmpty || !moved.isEmpty {
            var saved = TabArrangement.saved(tabs.customizationIdentifier)
            for tab in hidden { saved.hidden[tab.identifier] = tab.isHidden }
            for group in moved { saved.orders[group.identifier] = group.displayOrderIdentifiers }
            TabArrangement.save(tabs.customizationIdentifier, hidden: saved.hidden, orders: saved.orders)
        }
        if !hidden.isEmpty { tabs.delegate?.tabBarController?(tabs, visibilityDidChangeFor: hidden) }
        for group in moved { tabs.delegate?.tabBarController?(tabs, displayOrderDidChangeFor: group) }
        tabs.delegate?.tabBarControllerDidEndEditing?(tabs)
    }

    /// A mark that says whether a tab shows, and a handle to move it by.
    func editingAccessories(_ tab: UITab) -> [__UICellAccessory] {
        var list: [__UICellAccessory] = []
        if tab.allowsHiding {
            let mark = UIImageView(image: UIImage(systemName: tab.isHidden ? "circle" : "checkmark.circle.fill"))
            mark.sizeToFit()
            list.append(__UICellAccessoryCustomView(customView: mark, placement: .leading))
        }
        if let path = path(of: tab), movable(at: path) != nil {
            let handle = __UICellAccessoryReorder()
            handle.displayedState = .always
            list.append(handle)
        }
        return list
    }

    /// Hides a tab or shows it again.
    func editingChoice(at path: IndexPath) {
        guard let tab = tab(at: path), tab.allowsHiding else { return showSelection() }
        tab.isHidden.toggle()
        reload()
    }

    /// The rows a tab may be moved among: the tabs beside it in a group that allows it, while editing.
    func movable(at path: IndexPath) -> Range<Int>? {
        guard editing != nil, let tab = tab(at: path), !(tab is UITabGroup), let group = tab.parent, group.allowsReordering else { return nil }
        let places = rows.indices.filter {
            guard case .tab(let other, _) = rows[$0] else { return false }
            return other.parent === group && !(other is UITabGroup)
        }
        guard places.count > 1, let first = places.first else { return nil }
        return first..<first + places.count
    }

    /// Puts a tab in the place of another of its group.
    func move(from: IndexPath, to: IndexPath) {
        guard let places = movable(at: from), places.contains(to[1]), let group = tab(at: from)?.parent else { return }
        let shown = places.compactMap { tab(at: IndexPath(RowPath(section: 0, row: $0)))?.identifier }
        group.displayOrderIdentifiers = TabSidebar.order(group.displayOrder.map(\.identifier), shown: shown,
                                                         from: from[1] - places.lowerBound, to: to[1] - places.lowerBound)
        reload()
    }

    /// The row whose handle a point is on.
    func handle(at point: CGPoint) -> IndexPath? {
        guard editing != nil, let path = list.indexPathForItem(at: point), movable(at: path) != nil else { return nil }
        let atEnd = effectiveUserInterfaceLayoutDirection == .rightToLeft ? point.x < 56 : point.x > list.bounds.width - 56
        return atEnd ? path : nil
    }
}

extension UIPanGestureRecognizer {
    /// Where the finger came down.
    @nonobjc final func start(in view: UIView) -> CGPoint {
        let now = location(in: view), moved = translation(in: view)
        return CGPoint(x: now.x - moved.x, y: now.y - moved.y)
    }
}

// MARK: Dragging tabs and dropping on them

extension TabSidebarView: UICollectionViewDragDelegate, UICollectionViewDropDelegate {
    func collectionView(_ collectionView: UICollectionView, itemsForBeginning session: any UIDragSession, at indexPath: IndexPath) -> [UIDragItem] {
        guard #available(iOS 18.4, macCatalyst 18.4, *), editing == nil, let tab = tab(at: indexPath) else { return [] }
        return asking { $2.tabBarController?($0, sidebar: $1, itemsForBeginning: session, tab: tab) } ?? []
    }

    func collectionView(_ collectionView: UICollectionView, itemsForAddingTo session: any UIDragSession, at indexPath: IndexPath, point: CGPoint) -> [UIDragItem] {
        guard #available(iOS 18.4, macCatalyst 18.4, *), editing == nil, let tab = tab(at: indexPath) else { return [] }
        return asking { $2.tabBarController?($0, sidebar: $1, itemsForAddingTo: session, tab: tab) } ?? []
    }

    func collectionView(_ collectionView: UICollectionView, canHandle session: any UIDropSession) -> Bool { editing == nil }

    /// What the tab bar controller's delegate does with items dropped on a tab, and the sidebar's with those on an action.
    private func operation(_ session: any UIDropSession, at path: IndexPath?) -> UIDropOperation {
        guard #available(iOS 18.0, macCatalyst 18.0, *), let tabs, let path, path.count > 1, rows.indices.contains(path[1]) else { return .cancel }
        switch rows[path[1]] {
        case .tab(let tab, _): return tabs.delegate?.tabBarController?(tabs, tab: tab, operationForAcceptingItemsFrom: session) ?? .cancel
        case .action(let action, let group, _):
            guard #available(iOS 18.4, macCatalyst 18.4, *) else { return .cancel }
            return asking { $2.tabBarController?($0, sidebar: $1, sidebarAction: action, group: group, operationForAcceptingItemsFrom: session) } ?? .cancel
        }
    }

    func collectionView(_ collectionView: UICollectionView, dropSessionDidUpdate session: any UIDropSession,
                        withDestinationIndexPath destinationIndexPath: IndexPath?) -> UICollectionViewDropProposal {
        UICollectionViewDropProposal(operation: operation(session, at: destinationIndexPath), intent: .insertIntoDestinationIndexPath)
    }

    func collectionView(_ collectionView: UICollectionView, performDropWith coordinator: any UICollectionViewDropCoordinator) {
        guard #available(iOS 18.0, macCatalyst 18.0, *), let tabs, let path = coordinator.destinationIndexPath, path.count > 1, rows.indices.contains(path[1]) else { return }
        switch rows[path[1]] {
        case .tab(let tab, _): tabs.delegate?.tabBarController?(tabs, tab: tab, acceptItemsFrom: coordinator.session)
        case .action(let action, let group, _):
            guard #available(iOS 18.4, macCatalyst 18.4, *) else { return }
            _ = asking { $2.tabBarController?($0, sidebar: $1, sidebarAction: action, group: group, acceptItemsFrom: coordinator.session) }
        }
    }
}
