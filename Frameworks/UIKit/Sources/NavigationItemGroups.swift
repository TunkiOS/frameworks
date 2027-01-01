import Foundation
import UIKitPrivate

// The groups of items of a navigation item in its bar: at the sides, in the middle, and, when they do not fit, behind an
// overflow button with a menu; and the title that opens a menu. Which items leave, and the look of the title that opens a
// menu, are this implementation's.

/// The items of a navigation item as its bar shows them.
struct NavigationBarItems {
    /// In order from the leading edge.
    var leading: [UIBarButtonItem] = []
    /// In reading order, in the middle of the bar.
    var center: [UIBarButtonItem] = []
    /// In order from the trailing edge, the overflow button among them.
    var trailing: [UIBarButtonItem] = []
    /// Those behind the overflow button.
    var overflowed: [UIBarButtonItem] = []
    /// The groups in whose place their representative item shows.
    var represented: [UIBarButtonItemGroup] = []
}

/// The buttons a navigation bar makes itself.
final class NavigationBarOwnItems {
    /// What the items that do not fit are behind.
    let overflow = UIBarButtonItem(title: nil, image: UIImage(systemName: "ellipsis"), target: nil, action: nil, menu: nil)
    /// A title that opens a menu.
    let title = UIBarButtonItem(title: nil, image: nil, target: nil, action: nil, menu: nil)
    var overflowed: [UIBarButtonItem] = []
    private weak var bar: UINavigationBar?

    /// The width and height of the overflow button, as on Mac Catalyst 27.0, and the room of the mark beside a title.
    static let overflowWidth: CGFloat = 36, mark: CGFloat = 16

    init(_ bar: UINavigationBar) {
        self.bar = bar
        if overflow.image == nil { overflow.title = "•••" }
        overflow.width = Self.overflowWidth
        overflow.accessibilityLabel = "More"
        overflow.holder = bar
        title.holder = bar
        overflow.menu = plainMenu(of: [UIDeferredMenuElement.uncached { [weak self] show in show(self?.overflowElements ?? []) }])
        title.menu = plainMenu(of: [UIDeferredMenuElement.uncached { [weak self] show in
            guard let bar = self?.bar, let item = bar.topItem else { return show([]) }
            show(item.titleMenuElements(for: self?.title.menuResponder ?? bar))
        }])
    }

    private var overflowElements: [UIMenuElement] {
        overflowed.map(\.overflowElement) + (bar?.topItem?.additionalOverflowItems.map { [$0] } ?? [])
    }
}

extension UIBarButtonItem {
    /// What stands for the item in an overflow menu: what the program gave for it, its menu, or its action.
    @nonobjc var overflowElement: UIMenuElement {
        if let menuRepresentation { return menuRepresentation }
        let name = title ?? primaryAction?.title ?? accessibilityLabel ?? ""
        if let menu, primaryAction == nil, action == nil { return UIMenu(_compatTitle: name, image: image, identifier: nil, options: [], children: menu.children) }
        let action = menuAction(name) { [weak self] _ in _ = self?._compatPerformFromSender(self) }
        action.image = image
        action.attributes = isEnabled ? [] : .disabled
        return action
    }
}

extension UIBarButtonItem {
    /// How long the item stays in a crowded bar: its priority, on a system that has them.
    @nonobjc fileprivate var leavingOrder: Double {
        if #available(iOS 27.0, macCatalyst 27.0, *) { return Double(visibilityPriority.rawValue) }
        return 0
    }
}

extension UINavigationItem {
    /// The items of groups that are not hidden, in reading order.
    @nonobjc private static func shown(_ groups: [UIBarButtonItemGroup]) -> [UIBarButtonItem] {
        groups.filter { !$0.isHidden }.flatMap(\.barButtonItems).filter { !$0.isHidden }
    }

    /// Every group the bar is to hear changes of, empty and hidden ones too.
    @nonobjc var everyGroup: [UIBarButtonItemGroup] {
        leadingItemGroups + centerItemGroups + trailingItemGroups + (pinnedTrailingGroup.map { [$0] } ?? [])
    }

    /// Every item the bar is to hear changes of, hidden ones too.
    @nonobjc var everyItem: [UIBarButtonItem] {
        (leftBarButtonItems ?? []) + (rightBarButtonItems ?? []) + everyGroup.flatMap { $0.barButtonItems + ($0.representativeItem.map { [$0] } ?? []) }
    }

    /// Whether the title is at the leading side: as the program says, or for the styles that leave the middle to items.
    @nonobjc var hasLeadingTitle: Bool { titleAlignmentValue == 1 || titleAlignmentValue == 0 && style != .navigator }

    /// The items for a bar in which they may take some room, and what the title takes when they can do with it.
    ///
    /// QUIRK: the groups in the middle show for the browser and editor styles only, and are behind the overflow button in the
    /// navigator's; items that do not fit, or `additionalOverflowItems`, make that button appear at the trailing end. Before
    /// that, the groups at the sides that have a representative item are shown by it, or not at all, as `BarOverflow.grouping`
    /// says. Observed on Mac Catalyst 27.0, pinned by runItemGroupTests and runRepresentativeItemTests.
    @nonobjc func shownItems(room: CGFloat, title: CGFloat, own: NavigationBarOwnItems, width: (UIBarButtonItem) -> CGFloat) -> NavigationBarItems {
        var result = NavigationBarItems()
        let pinned = pinnedTrailingGroup.map { Self.shown([$0]) } ?? []
        let leading = leadingItemGroups.isEmpty ? leftBarButtonItems?.filter { !$0.isHidden } ?? [] : Self.shown(leadingItemGroups)
        let trailing = trailingItemGroups.isEmpty ? rightBarButtonItems?.filter { !$0.isHidden }.reversed() ?? [] : Self.shown(trailingItemGroups)
        let center = Self.shown(centerItemGroups), centered = style != .navigator
        // The first of the list is the last to leave.
        var candidates = leading + trailing + (centered ? center : [])
        func size(_ item: UIBarButtonItem, in group: UIBarButtonItemGroup?) -> BarOverflow.Item {
            BarOverflow.Item(width: width(item), priority: item.leavingOrder, stays: group == nil || group?.alwaysAvailable == true)
        }
        let additional = additionalOverflowItems != nil || (!centered && !center.isEmpty), button = NavigationBarOwnItems.overflowWidth
        let free = room - pinned.reduce(0) { $0 + width($1) + BarSizes.itemSpacing }
        // First the groups that can be shown by one item, then what goes behind the button.
        let groups = (leadingItemGroups + trailingItemGroups).filter { $0.representativeItem != nil }
        let members = groups.map { group in candidates.indices.filter { candidates[$0].group === group } }
        let sizes = candidates.map { size($0, in: $0.group) }
        // Items that are in no such group, or that stay, leave by their own order.
        let isPlain = !groups.isEmpty && members.reduce(0) { $0 + $1.count } == candidates.count && members.allSatisfy { !$0.isEmpty }
            && !groups.contains(where: \.alwaysAvailable)
        let grouping = BarOverflow.grouping(zip(members, groups).map { members, group in
            BarOverflow.Group(items: members.map { sizes[$0].width }, representative: width(group.representativeItem!), priority: members.map { sizes[$0].priority }.max() ?? 0)
        }, room: free, bare: free + title, spacing: BarSizes.itemSpacing, button: button, always: additional)
        let collapsed = isPlain ? grouping.represented : BarOverflow.represented(sizes, groups: zip(members, groups).map { ($0, width($1.representativeItem!)) },
                                                                                 room: free, spacing: BarSizes.itemSpacing, button: button, always: additional)
        let absent = isPlain ? grouping.gone.map { groups[$0] } : []
        result.represented = groups.indices.filter(collapsed.contains).map { groups[$0] }
        /// A list with each group that is shown by one item as that one.
        func shown(_ items: [UIBarButtonItem]) -> [UIBarButtonItem] {
            var done: [UIBarButtonItemGroup] = []
            return items.compactMap { item in
                guard let group = item.group, result.represented.contains(where: { $0 === group }) else { return item }
                guard !done.contains(where: { $0 === group }) else { return nil }
                done.append(group)
                return group.representativeItem
            }
        }
        func represented(by item: UIBarButtonItem) -> UIBarButtonItemGroup? { result.represented.first { $0.representativeItem === item } }
        candidates = shown(candidates)
        let leaving = isPlain ? Set(candidates.indices.filter { index in absent.contains { $0 === candidates[index].group } })
            : BarOverflow.leaving(candidates.map { size($0, in: represented(by: $0) ?? $0.group) }, room: free, spacing: BarSizes.itemSpacing,
                                  button: button, always: additional)
        let gone = candidates.indices.filter(leaving.contains).map { candidates[$0] }
        func stays(_ item: UIBarButtonItem) -> Bool { !gone.contains { $0 === item } }
        result.leading = shown(leading).filter(stays)
        result.center = centered ? center.filter(stays) : []
        let kept = shown(trailing).filter(stays)
        // Behind the button a group is its items again.
        result.overflowed = gone.flatMap { represented(by: $0).map { Self.shown([$0]) } ?? [$0] } + (centered ? [] : center)
        result.represented.removeAll { group in gone.contains { $0 === group.representativeItem } }
        result.trailing = pinned.reversed() + (additional || (isPlain ? grouping.button : !gone.isEmpty) ? [own.overflow] : []) + kept.reversed()
        return result
    }

    /// The item lists and groups of one side stand in for each other.
    ///
    /// QUIRK: setting groups makes the list of items nil, and setting items empties the groups, but no items, or an empty
    /// list, leave the groups there; observed on Mac Catalyst 27.0, pinned by runItemGroupTests.
    @nonobjc func leadingItemsSet() { if leftBarButtonItems?.isEmpty == false, !leadingItemGroups.isEmpty { leadingItemGroups = [] } }
    @nonobjc func trailingItemsSet() { if rightBarButtonItems?.isEmpty == false, !trailingItemGroups.isEmpty { trailingItemGroups = [] } }
    @nonobjc func leadingGroupsSet() { if !leadingItemGroups.isEmpty, leftBarButtonItems != nil { leftBarButtonItems = nil } }
    @nonobjc func trailingGroupsSet() { if !trailingItemGroups.isEmpty, rightBarButtonItems != nil { rightBarButtonItems = nil } }
}
