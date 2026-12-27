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

    /// Every item, shown or not.
    var all: [UIBarButtonItem] { leading + center + trailing + overflowed }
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
            show(self?.bar?.topItem?.titleMenuProvider?([])?.children ?? [])
        }])
    }

    private var overflowElements: [UIMenuElement] {
        overflowed.map(\.overflowElement) + (bar?.topItem?.additionalOverflowItems.map { [$0] } ?? [])
    }
}

extension UIBarButtonItem {
    /// What stands for the item in an overflow menu: what the program gave for it, its menu, or its action.
    @nonobjc fileprivate var overflowElement: UIMenuElement {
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
        (leftBarButtonItems ?? []) + (rightBarButtonItems ?? []) + everyGroup.flatMap(\.barButtonItems)
    }

    /// Whether the title is at the leading side: as the program says, or for the styles that leave the middle to items.
    @nonobjc var hasLeadingTitle: Bool { titleAlignmentValue == 1 || titleAlignmentValue == 0 && style != .navigator }

    /// The items for a bar in which they may take some room.
    ///
    /// QUIRK: the groups in the middle show for the browser and editor styles only, and are behind the overflow button in the
    /// navigator's; items that do not fit, or `additionalOverflowItems`, make that button appear at the trailing end; and no
    /// representative item is shown in their place. Observed on Mac Catalyst 27.0, pinned by runItemGroupTests.
    @nonobjc func shownItems(room: CGFloat, own: NavigationBarOwnItems, width: (UIBarButtonItem) -> CGFloat) -> NavigationBarItems {
        var result = NavigationBarItems()
        let pinned = pinnedTrailingGroup.map { Self.shown([$0]) } ?? []
        let leading = leadingItemGroups.isEmpty ? leftBarButtonItems?.filter { !$0.isHidden } ?? [] : Self.shown(leadingItemGroups)
        let trailing = trailingItemGroups.isEmpty ? rightBarButtonItems?.filter { !$0.isHidden }.reversed() ?? [] : Self.shown(trailingItemGroups)
        let center = Self.shown(centerItemGroups), centered = style != .navigator
        // The first of the list is the last to leave.
        let candidates = leading + trailing + (centered ? center : [])
        let sizes = candidates.map { item in
            BarOverflow.Item(width: width(item), priority: item.leavingOrder, stays: item.group == nil || item.group?.alwaysAvailable == true)
        }
        let additional = additionalOverflowItems != nil || (!centered && !center.isEmpty)
        let taken = pinned.reduce(0) { $0 + width($1) + BarSizes.itemSpacing }
        let leaving = BarOverflow.leaving(sizes, room: room - taken, spacing: BarSizes.itemSpacing, button: NavigationBarOwnItems.overflowWidth, always: additional)
        let gone = candidates.indices.filter(leaving.contains).map { candidates[$0] }
        func stays(_ item: UIBarButtonItem) -> Bool { !gone.contains { $0 === item } }
        result.leading = leading.filter(stays)
        result.center = centered ? center.filter(stays) : []
        result.overflowed = gone + (centered ? [] : center)
        result.trailing = pinned.reversed() + (additional || !gone.isEmpty ? [own.overflow] : []) + trailing.filter(stays).reversed()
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
