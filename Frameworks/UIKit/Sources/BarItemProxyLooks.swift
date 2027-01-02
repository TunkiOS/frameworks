import Foundation

// What appearance proxies give a bar item. It is kept apart from the item's own values, and shows where the item has none.
//
// QUIRK: the system leaves an item's properties as the program set them, and draws the title's attributes key by key, the
// item's own over its proxies'; observed on Mac Catalyst 27.0 with the labels of a navigation bar, pinned by
// runAppearanceBarItemTests and runAppearanceBarItemDrawingTests. There a toolbar and a tab bar draw nothing of it, which
// the documentation marks as styled as well, and here they are.
extension UIBarItem {
    /// An item that has the values of the proxies, and nothing else; made when it is first asked for.
    @objc(_compatProxyLook) func proxyLook() -> UIBarItem {
        if let proxied { return proxied }
        let look: UIBarItem = self is UITabBarItem ? UITabBarItem() : UIBarButtonItem()
        proxied = look
        return look
    }

    /// Lets the bar draw the item with what its proxies gave it.
    @objc(_compatProxyLookChanged) func proxyLookChanged() { itemChanged() }

    /// The attributes of a state's title: the item's own over those of its proxies.
    @nonobjc final func shownTitleAttributes(for state: UIControl.State) -> [NSAttributedString.Key: Any] {
        func kept(_ item: UIBarItem?) -> [NSAttributedString.Key: Any] {
            item.flatMap { $0.titleAttributes[state.rawValue] ?? $0.titleAttributes[UIControl.State.normal.rawValue] } ?? [:]
        }
        return kept(proxied).merging(kept(self)) { $1 }
    }
}

extension UITabBarItem {
    @nonobjc private var look: UITabBarItem? { proxied as? UITabBarItem }

    /// The attributes of a state's badge, the color of any, and how far the title moves.
    @nonobjc final func shownBadgeAttributes(for state: UIControl.State) -> [NSAttributedString.Key: Any] {
        func kept(_ item: UITabBarItem?) -> [NSAttributedString.Key: Any] {
            item.flatMap { $0.badgeAttributes[state.rawValue] ?? $0.badgeAttributes[UIControl.State.normal.rawValue] } ?? [:]
        }
        return kept(look).merging(kept(self)) { $1 }
    }
    @nonobjc final var shownBadgeColor: UIColor? { badgeColor ?? look?.badgeColor }
    @nonobjc final var shownTitleOffset: UIOffset { titlePositionAdjustment.moves ? titlePositionAdjustment : look?.titlePositionAdjustment ?? .zero }
    /// The looks of the bar while the item is selected.
    @nonobjc final var shownStandardAppearance: UITabBarAppearance? { standardAppearance ?? look?.standardAppearance }
    @nonobjc final var shownScrollEdgeAppearance: UITabBarAppearance? { scrollEdgeAppearance ?? look?.scrollEdgeAppearance }
}

extension UIBarButtonItem {
    @nonobjc private var look: UIBarButtonItem? { proxied as? UIBarButtonItem }

    @nonobjc final var shownTintColor: UIColor? { tintColor ?? look?.tintColor }
    /// The background of a state, or else that of the normal one.
    @nonobjc final func shownBackground(for state: UIControl.State) -> UIImage? {
        func kept(_ item: UIBarButtonItem?) -> UIImage? { item?.backgroundImage(for: state, barMetrics: .default) ?? item?.backgroundImage(for: .normal, barMetrics: .default) }
        return kept(self) ?? kept(look)
    }
    /// How far the background and the title move.
    @nonobjc final var shownBackgroundOffset: CGFloat {
        let own = backgroundVerticalPositionAdjustment(for: .default)
        return own == 0 ? look?.backgroundVerticalPositionAdjustment(for: .default) ?? 0 : own
    }
    @nonobjc final var shownTitleOffset: UIOffset {
        let own = titlePositionAdjustment(for: .default)
        return own.moves ? own : look?.titlePositionAdjustment(for: .default) ?? .zero
    }
}

private extension UIOffset {
    /// Whether it is another offset than none.
    var moves: Bool { horizontal != 0 || vertical != 0 }
}
