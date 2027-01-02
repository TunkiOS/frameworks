import Foundation
import CoreGraphics
import UIKitPrivate

// What a tab bar controller does as its tabs change: the delegate's animations between tabs, the More list with the
// tabs that do not fit in the bar, and the places of the bar, the sidebar and the content.

extension UITab {
    /// The tab itself, or in a group the child it selects, or else its default child, or else its first, down to a tab.
    ///
    /// QUIRK: a group chosen with no child selected selects its default child, or its first when it names none it has;
    /// observed on Mac Catalyst 27.0, pinned by runTabGroupDefaultTests.
    @nonobjc var firstShown: UITab {
        guard let group = self as? UITabGroup,
              let child = group.selectedChild ?? group.children.first(where: { $0.identifier == group.defaultChildIdentifier }) ?? group.children.first
        else { return self }
        return child.firstShown
    }
}

extension UITabBarController {
    // MARK: Selection

    /// Selects a tab, in its groups if it is in some, and shows its controller or the outermost group's. Returns
    /// whether it is one of the tabs shown.
    @nonobjc func select(_ tab: UITab) -> Bool {
        var top = tab
        while let group = top.parentGroup { top = group }
        guard let index = (record.tabList ?? []).firstIndex(where: { $0 === top }) else { return false }
        var child = tab.firstShown
        while let group = child.parentGroup { group.selectedChild = child; child = group }
        if index != record.index { selectedIndex = UInt(index) }
        record.sidebarView?.showSelection()
        return true
    }

    /// Whether some tabs are only in the More list.
    @nonobjc var overflows: Bool { fit.needsMore }

    /// What to show for a tab: its controller, or on screen the More navigation controller for one past the bar's.
    @nonobjc func target(for index: Int) -> UIViewController? {
        let list = record.list ?? []
        let onScreen = viewIfLoaded?.window != nil || isShown
        if record.showsMoreList, index == record.index { return overflows ? record.more : nil }
        guard list.indices.contains(index) else { return nil }
        return onScreen && overflowing.contains { $0 === list[index] } ? moreNavigationController : list[index]
    }

    // MARK: Animated changes

    /// The animation the delegate gives for showing another controller on screen.
    @nonobjc func animator(to controller: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? {
        guard isShown, let shown = record.displayed, shown !== controller else { return nil }
        return delegate?.tabBarController?(self, animationControllerForTransitionFrom: shown, to: controller)
    }

    /// Changes what is shown with the delegate's animation, which it may drive interactively. A cancelled change
    /// selects the old tab again.
    ///
    /// QUIRK: the tab is the selected one and the coordinator is there in the call, and the animation starts in the next
    /// pass of the run loop; observed on Mac Catalyst 27.0, pinned by runContainerTransitionTests. The system starts it also
    /// where this controller has left the window by then, and tells both controllers so; here they hear only what is so: the
    /// old one that it went, and the new one that it comes as this controller is back (runInterruptedChangeTests).
    @nonobjc func run(_ animator: any UIViewControllerAnimatedTransitioning, from old: UIViewController, to new: UIViewController, oldIndex: Int) {
        guard let container = viewIfLoaded else { return }
        let interaction = delegate?.tabBarController?(self, interactionControllerForAnimationController: animator)
        let transition = ContainerTransition(from: old, to: new, of: self, animator: animator, interaction: interaction)
        record.transition = transition
        transition.start = { [weak self, weak transition] in
            guard let self, let transition else { return }
            guard self.isShown else {
                self.record.transition = nil
                return transition.drop()
            }
            self.start(transition, in: container, from: old, to: new, oldIndex: oldIndex, interaction)
        }
        ChangeTurn.begin { [weak transition] in transition?.startIfWaiting() }
    }

    @nonobjc private func start(_ transition: ContainerTransition, in container: UIView, from old: UIViewController, to new: UIViewController, oldIndex: Int,
                                _ interaction: (any UIViewControllerInteractiveTransitioning)?) {
        transition.enter(container)
        new.beginAppearance(true)
        old.beginDisappearance(true)
        install(new)
        transition.run(interaction) { [weak self] completed in
            guard let self else { return }
            self.record.transition = nil
            // There is no going back to a controller that is no longer among the tabs.
            let returns = old === self.record.more || (self.record.list ?? []).contains { $0 === old }
            if completed || !returns {
                self.install(new)
                new.endAppearance(true)
                old.endDisappearance(true)
            } else {
                // Off screen by now, the old one appears as this controller is back, as in a navigation controller.
                let isSeen = self.isShown
                if new.isShown { new.beginDisappearance(true) }
                new.endDisappearance(true)
                self.record.index = oldIndex
                if isSeen { old.beginAppearance(true) }
                self.install(old)
                if isSeen { old.endAppearance(true) } else { old.endDisappearance(true) }
            }
        }
    }

    // MARK: The More list

    /// The list at the root of the More navigation controller, if it was made.
    @nonobjc var moreList: MoreListController? { record.more?.viewControllers.first as? MoreListController }

    /// The controllers of the tabs only the More list has.
    @nonobjc var overflowing: [UIViewController] {
        let fit = fit
        guard fit.needsMore, let list = record.list else { return [] }
        return barTabs.dropFirst(fit.shown).map { list[$0] }
    }

    /// Puts the selected controller on the More list's stack when its tab does not fit in the bar, and gives back
    /// those on it when all fit.
    @nonobjc func stackMoreIfNeeded() {
        guard viewIfLoaded?.window != nil || isShown else { return }
        guard overflows else { return unstackMore() }
        guard !record.showsMoreList, let list = record.list, list.indices.contains(record.index), overflowing.contains(where: { $0 === list[record.index] }) else { return }
        let more = moreNavigationController, chosen = list[record.index]
        guard !more.viewControllers.contains(where: { $0 === chosen }), let root = more.viewControllers.first else { return }
        arrangeMore { more.setViewControllers([root, chosen], animated: false); more.settleStack() }
    }

    /// Takes the controllers off the More list's stack.
    @nonobjc func unstackMore() {
        guard let more = record.more, more.viewControllers.count > 1, let root = more.viewControllers.first else { return }
        arrangeMore { more.setViewControllers([root], animated: false); more.settleStack() }
    }

    @nonobjc private func arrangeMore(_ change: () -> Void) {
        record.arrangingMore = true
        change()
        record.arrangingMore = false
        moreStackChanged()
    }

    /// Follows the More list's stack: controllers that left it are this controller's children again, and what is on
    /// it is the selected tab, or none when only the list is.
    ///
    /// QUIRK: with only the list there, no tab has the selected index, and the selected controller is the More
    /// navigation controller; observed on Mac Catalyst 27.0, pinned by runMoreListTests.
    @nonobjc func moreStackChanged() {
        guard !record.arrangingMore, let more = record.more, let list = record.list else { return }
        for controller in list where controller.parent == nil {
            addChild(controller)
            controller.didMove(toParent: self)
        }
        guard record.displayed === more, overflows else { return }
        let chosen = more.viewControllers.dropFirst().first.flatMap { chosen in list.firstIndex { $0 === chosen } }
        record.showsMoreList = chosen == nil
        record.index = chosen ?? Int.max
        syncTabBar(animated: false)
    }

    /// Shows the More navigation controller, as its stack was left.
    @nonobjc func selectMore() {
        let more = moreNavigationController
        guard record.displayed !== more else { return }
        record.transition?.settle()
        let old = record.index, animator = animator(to: more)
        let chosen = more.viewControllers.dropFirst().first.flatMap { chosen in record.list?.firstIndex { $0 === chosen } }
        record.showsMoreList = chosen == nil
        record.index = chosen ?? Int.max
        syncTabBar(animated: false)
        updateDisplay(animated: false, animator: animator, from: old)
    }

    /// Does what choosing the More item does: asks the delegate, shows the More navigation controller or, when it is
    /// shown already, goes back to its list, then tells the delegate.
    @nonobjc func userSelectMore(_ more: UINavigationController) {
        guard delegate?.tabBarController?(self, shouldSelect: more) ?? true else { return }
        if record.displayed === more { _ = more.popToRootViewController(animated: true) } else { selectMore() }
        delegate?.tabBarController?(self, didSelect: more)
    }

    // MARK: Layout

    /// Whether the tabs can be in a sidebar as things are.
    @nonobjc var canShowSidebar: Bool {
        guard #available(iOS 18.0, macCatalyst 18.0, *), let view = viewIfLoaded else { return false }
        return TabSidebar.isAvailable(hasTabs: record.tabList != nil, onScreen: view.window != nil,
                                      compact: BarSizes.isCompactWidth(view.bounds.width),
                                      tabBarOnly: mode == .tabBar || sidebar.placementValue == 2)
    }

    /// Places the bar, the sidebar and the content, whose safe area leaves out what they cover.
    ///
    /// The sidebar takes the bar's place, at the leading edge over the content's whole height; both are the
    /// system's on Mac Catalyst 27.0, pinned by runTabSidebarTests.
    ///
    /// QUIRK: the sidebar takes the bar out of the view and leaves its `isHidden` as the program set it, and a bar the
    /// program hid gives the content no inset; observed by reading and setting it with and without the sidebar on Mac
    /// Catalyst 27.0, pinned by runTabSidebarTests and runHiddenTabBarTests.
    @nonobjc func layoutTabs() {
        arrangeTabs()
        guard let container = viewIfLoaded, !record.layingOut else { return }
        record.layingOut = true
        defer { record.layingOut = false }
        let around = container.safeAreaInsets, bounds = container.bounds
        var side: CGFloat = 0, available = false
        if #available(iOS 18.0, macCatalyst 18.0, *) {
            available = canShowSidebar
            side = placeSidebar(shown: available && !sidebar.hiddenValue, in: container, around: around)
        }
        // The bar leaves the view while the sidebar has its place; whether it is hidden is the program's to say.
        followStack()
        let bar = tabBar, coversBottom = side == 0 && !bar.isHidden
        if side > 0 { bar.removeFromSuperview() } else if record.displayed != nil, bar.superview !== container { container.addSubview(bar) }
        let frame = CGRect(x: 0, y: bounds.height - around.bottom - BarSizes.tabBar, width: bounds.width, height: BarSizes.tabBar)
        if bar.frame != frame {
            let resized = bar.frame.width != frame.width
            bar.frame = frame
            bar.setNeedsDisplay()
            if resized {
                syncTabBar(animated: false)
                // The list may have other tabs now.
                if let moreList, moreList.isViewLoaded { moreList.tableView.reloadData() }
            }
        }
        let covered = placeAccessory(side: side, bar: coversBottom ? BarSizes.tabBar : 0, in: container)
        if let shown = record.displayed, record.transition == nil {
            let overlaps: Bool
            if #available(iOS 18.0, macCatalyst 18.0, *) { overlaps = sidebar.preferredLayout == .overlap } else { overlaps = false }
            shown.viewIfLoaded?.setBarInsets(UIEdgeInsets(top: 0, left: overlaps ? 0 : side, bottom: covered, right: 0))
            shown.viewIfLoaded?.reportSafeAreaChanges()
        }
        record.guide?.place(UIEdgeInsets(top: around.top, left: max(around.left, side), bottom: around.bottom + covered, right: around.right), in: bounds)
        if available != record.sidebarWasAvailable {
            record.sidebarWasAvailable = available
            if #available(iOS 27.0, macCatalyst 27.0, *) { sidebar.delegate?.tabBarController?(self, sidebarAvailabilityDidChange: sidebar) }
        }
        // A width with room for other tabs moves the selected one in or out of the More list.
        if isShown, !record.arrangingMore, record.transition == nil, record.displayed !== target(for: record.index) {
            record.layingOut = false
            if record.showsMoreList, !overflows { record.showsMoreList = false; record.index = 0 }
            updateDisplay(animated: false)
        }
    }

    /// Shows or hides the sidebar's view, and returns the width it takes.
    @available(iOS 18.0, macCatalyst 18.0, *)
    @nonobjc private func placeSidebar(shown: Bool, in container: UIView, around: UIEdgeInsets) -> CGFloat {
        guard shown else {
            record.sidebarView?.endEditing()
            record.sidebarView?.removeFromSuperview()
            record.sidebarView = nil
            return 0
        }
        let view = record.sidebarView ?? TabSidebarView(tabs: self, sidebar: sidebar)
        if record.sidebarView == nil {
            record.sidebarView = view
            view.reload()
        }
        view.frame = CGRect(x: around.left, y: 0, width: TabSidebar.width, height: container.bounds.height)
        container.addSubview(view)
        return TabSidebar.width
    }

    /// Tells the sidebar's delegate that the sidebar was shown or hidden, with an animator for what changes beside
    /// it, and shows or hides it.
    @available(iOS 18.0, macCatalyst 18.0, *)
    @nonobjc func sidebarVisibilityChanged() {
        guard canShowSidebar else { return }
        let animator = SidebarAnimator()
        sidebar.delegate?.tabBarController?(self, sidebarVisibilityWillChange: sidebar, animator: animator)
        let width = record.sidebarView?.frame.width ?? 0, leading = view.effectiveUserInterfaceLayoutDirection == .rightToLeft ? 1.0 : -1.0
        if sidebar.isHidden { record.sidebarView?.slideOutPicture(by: CGPoint(x: leading * width, y: 0)) }
        let wasThere = record.sidebarView != nil
        UIView.animate(withDuration: UIView.slideDuration, delay: 0, options: .allowUserInteraction, animations: {
            self.layoutTabs()
            animator.run()
        }, completion: nil)
        if !wasThere, let shown = record.sidebarView {
            shown.layer.removeAllAnimations()
            shown.slideIn(from: CGPoint(x: leading * shown.frame.width, y: 0))
        }
    }
}

/// Runs what a sidebar's delegate adds to its showing or hiding, beside the slide.
@available(iOS 18.0, macCatalyst 18.0, *)
final class SidebarAnimator: NSObject, UITabBarController.Sidebar.Animating {
    private var animations: [() -> Void] = []
    private var completions: [() -> Void] = []

    func addAnimations(_ animations: @escaping () -> Void) { self.animations.append(animations) }
    func addCompletion(_ completion: @escaping () -> Void) { completions.append(completion) }

    /// QUIRK: the completions are called at once, before the slide is over; observed on Mac Catalyst 27.0, pinned by
    /// runTabSidebarTests.
    func run() {
        for each in animations { each() }
        for each in completions { each() }
    }
}
