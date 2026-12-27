import Foundation
import CoreGraphics
import UIKitPrivate

// What a tab bar controller has besides its bar and content: the accessory over the bar, the guide around the free
// part of its view, the prominent tab, the bar shrinking as a finger scrolls, and a controller on a navigation stack
// keeping the bar away. TabAccessoryLayout has the places.

/// Holds a bottom accessory's content, which learns where the accessory is from its traits.
final class TabAccessoryHost: UIView {
    let content: UIView
    private var told: Int?

    init(_ content: UIView) {
        self.content = content
        super.init(frame: .zero)
        addSubview(content)
    }

    required init?(coder: NSCoder) { nil }

    /// The content is as large as the accessory.
    override func layoutSubviews() {
        super.layoutSubviews()
        if content.superview === self { content.frame = bounds }
    }

    /// The size the content wants within a room, asked of it at that size: a view with no size of its own takes it all.
    func fitting(_ room: CGSize) -> CGSize {
        if content.bounds.size != room { content.frame = CGRect(origin: .zero, size: room) }
        return content.sizeThatFits(room)
    }

    /// Tells the content where it is.
    @available(iOS 26.0, macCatalyst 26.0, *)
    func tell(_ environment: UITabAccessory.Environment) {
        guard told != environment.rawValue else { return }
        told = environment.rawValue
        __traitOverrides.tabAccessoryEnvironment = environment
    }
}

/// The guide a tab bar controller gives for its content, held by constraints to its view's sides.
@MainActor
final class TabContentGuide {
    let guide = UILayoutGuide()
    private var sides: [NSLayoutConstraint] = []

    init(in view: UIView) {
        guide.identifier = "UITabBarController.contentLayoutGuide"
        view.addLayoutGuide(guide)
        sides = [guide.topAnchor.constraint(equalTo: view.topAnchor), guide.leftAnchor.constraint(equalTo: view.leftAnchor),
                 view.bottomAnchor.constraint(equalTo: guide.bottomAnchor), view.rightAnchor.constraint(equalTo: guide.rightAnchor)]
        for side in sides { side.isActive = true }
    }

    /// Puts the guide inside insets of the view; its frame is right at once, before the next layout.
    func place(_ insets: UIEdgeInsets, in bounds: CGRect) {
        for (side, inset) in zip(sides, [insets.top, insets.left, insets.bottom, insets.right]) where side.constant != inset { side.constant = inset }
        guide.solvedFrame = bounds.inside(insets)
    }
}

/// Follows a finger over the content and says whether the bar is shrunken. The system's bar shrinks only on an iPhone,
/// which could not be observed: in which widths and how it looks is this implementation's.
@MainActor
final class TabBarMinimizer: NSObject, UIGestureRecognizerDelegate {
    var behavior = TabBarMinimizing.automatic
    private(set) var isMinimized = false
    weak var tabs: UITabBarController?
    private lazy var pan: UIPanGestureRecognizer = {
        let pan = UIPanGestureRecognizer(target: self, action: #selector(moved(_:)))
        pan.delegate = self
        pan.cancelsTouchesInView = false
        return pan
    }()

    nonisolated override init() { super.init() }

    /// Starts or stops following the finger.
    func follow(_ view: UIView, _ follows: Bool) {
        if follows { if pan.view !== view { view.addGestureRecognizer(pan) } } else { pan.view?.removeGestureRecognizer(pan) }
    }

    func set(_ minimized: Bool) {
        guard minimized != isMinimized else { return }
        isMinimized = minimized
        UIView.animate(withDuration: UIView.slideDuration) { self.tabs?.minimizedChanged() }
    }

    @objc func moved(_ pan: UIPanGestureRecognizer) {
        guard let view = pan.view, let tabs, BarSizes.isCompactWidth(view.bounds.width) else { return }
        let down = pan.translation(in: view).y, minimized = behavior.isMinimized(moved: down, minimized: isMinimized)
        // The next change counts from here.
        if abs(down) >= TabBarMinimizing.threshold { pan.setTranslation(.zero, in: view) }
        if tabs.tabBar.superview != nil, !tabs.tabBar.isHidden { set(minimized) }
    }

    /// Only a finger on something that scrolls counts.
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        var view = touch.view
        while let current = view, current !== gestureRecognizer.view {
            if let scroll = current as? UIScrollView { return scroll.isScrollEnabled }
            view = current.superview
        }
        return false
    }

    /// The content scrolls under the same finger.
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { true }
}

extension UITabBarController {
    // MARK: Accessory

    /// Shows an accessory in place of the one there was.
    @available(iOS 26.0, macCatalyst 26.0, *)
    @nonobjc func showAccessory(_ accessory: UITabAccessory?, animated: Bool) {
        guard record.accessory !== accessory else { return }
        record.accessory = accessory
        let old = record.accessoryHost
        record.accessoryHost = accessory.map { TabAccessoryHost($0.contentView) }
        old?.removeFromSuperview()
        old?.content.removeFromSuperview()
        guard let container = viewIfLoaded else { return }
        guard animated, isViewAppeared, let host = record.accessoryHost else {
            if animated, isViewAppeared { UIView.animate(withDuration: UIView.slideDuration) { self.layoutTabs() } } else { layoutTabs() }
            return
        }
        host.frame = accessoryLayout(side: record.sidebarView?.frame.width ?? 0, bar: tabBar.isHidden ? 0 : BarSizes.tabBar, in: container).accessory(fitting: nil)
        host.alpha = 0
        UIView.animate(withDuration: UIView.slideDuration) { host.alpha = 1; self.layoutTabs() }
    }

    @nonobjc private func accessoryLayout(side: CGFloat, bar: CGFloat, in container: UIView) -> TabAccessoryLayout {
        let around = container.safeAreaInsets, left = max(around.left, side), size = container.bounds.size
        return TabAccessoryLayout(minX: left, width: max(0, size.width - left - around.right), bottom: size.height - around.bottom,
                                  bar: bar, compact: BarSizes.isCompactWidth(size.width))
    }

    /// Places the accessory and shrinks the bar or not; returns how much of the content's bottom both cover.
    ///
    /// QUIRK: an accessory over a compact bar has the regular environment; under a hidden bar, or in a regular width, it
    /// has the inline one; observed on Mac Catalyst 27.0, pinned by runTabAccessoryTests.
    @nonobjc func placeAccessory(side: CGFloat, bar height: CGFloat, in container: UIView) -> CGFloat {
        let layout = accessoryLayout(side: side, bar: height, in: container)
        let minimized = record.minimizing.isMinimized && layout.compact && height > 0
        tabBar.isMinimized = minimized
        tabBar.restore = { [weak self] in self?.record.minimizing.set(false) }
        guard #available(iOS 26.0, macCatalyst 26.0, *), let host = record.accessoryHost else { return height }
        // The bar is placed over the bottom of the view; the accessory over the bar.
        if record.displayed != nil, host.superview !== container { container.addSubview(host) }
        if host.content.superview !== host { host.addSubview(host.content) }
        let frame = minimized ? layout.inlineAccessory(prominent: tabBar.prominentItem != nil)
            : layout.accessory(fitting: layout.compact ? nil : host.fitting(layout.offered))
        host.tell(minimized || !layout.compact || height == 0 ? .inline : .regular)
        if host.frame != frame { host.frame = frame }
        host.setNeedsLayout()
        host.layoutIfNeeded()
        return layout.covered(accessory: frame)
    }

    // MARK: Prominent tab

    /// The tab on its own at the end of a compact bar: the one named, or a search tab that starts its search itself.
    ///
    /// QUIRK: a named tab comes before a search tab, and a name of no tab leaves none prominent; observed through the
    /// items' `frame(in:)` on Mac Catalyst 27.0, pinned by runTabBarItemTests.
    @nonobjc var prominentTab: UITab? {
        let shown = visibleTabs(record.tabList ?? [])
        if let name = record.prominentIdentifier { return shown.first { $0.identifier == name } }
        guard #available(iOS 26.0, macCatalyst 26.0, *) else { return nil }
        return shown.first { ($0 as? UISearchTab)?.automaticallyActivatesSearch == true }
    }

    // MARK: Shrinking

    /// Follows the finger while the behavior asks for it; a bar that no longer shrinks is whole again.
    @nonobjc func minimizingChanged() {
        let minimizing = record.minimizing, shrinks = minimizing.behavior == .onScrollDown || minimizing.behavior == .onScrollUp
        minimizing.tabs = self
        if let view = viewIfLoaded { minimizing.follow(view, shrinks) }
        if !shrinks { minimizing.set(false) }
    }

    @nonobjc fileprivate func minimizedChanged() { layoutTabs() }

    // MARK: Controllers that keep the bar away

    /// Hides the bar while a controller on the shown navigation stack has `hidesBottomBarWhenPushed`.
    ///
    /// QUIRK: any controller on the stack counts, the root too, and `isTabBarHidden` stays as the program set it while
    /// the bar's own `isHidden` is true. When the last one leaves, a bar the program hid itself is shown in a compact
    /// width, and stays hidden in a regular one. Observed on Mac Catalyst 27.0, pinned by runHiddenByPushTests.
    @nonobjc func followStack() {
        let stack = (record.displayed as? UINavigationController)?.viewControllers ?? record.displayed.map { [$0] } ?? []
        let hides = record.displayed is UINavigationController && stack.contains(where: \.hidesBottomBarWhenPushed)
        guard hides != record.barHiddenByStack else { return }
        record.barHiddenByStack = hides
        guard let bar = record.bar else { return }
        if hides { record.barWasHidden = bar.isHidden && !record.barHidden }
        // The program may have shown the bar meanwhile.
        let staysHidden = record.barWasHidden && bar.isHidden && !BarSizes.isCompactWidth(viewIfLoaded?.bounds.width ?? 0)
        bar.isHidden = hides || record.barHidden || staysHidden
    }
}
