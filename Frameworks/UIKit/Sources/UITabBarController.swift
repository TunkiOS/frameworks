import Foundation
import CoreGraphics
import UIKitPrivate

@objc @implementation
extension UITabBarController {
    /// A tab bar controller read from an archive or a storyboard: its bar and tabs, on top of a
    /// controller's own values. No tab is selected until the controller appears.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        decodeTabs(from: coder)
    }

    /// Writes the bar and the tabs after a controller's own values.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(tabBar, forKey: "UITabBar")
        if let customizable = record.customizable { coder.encode(customizable, forKey: "UICustomizableViewControllers") }
        if record.tabList == nil, let list = record.list { coder.encode(list, forKey: "UIViewControllers") }
    }

    /// A tab bar controller with no record.
    @objc override init() { super.init() }

    /// A tab bar controller with no tabs; the nib is not read.
    @objc(initWithNibName:bundle:) override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }

    /// A tab bar controller showing tabs, with the first selected.
    @objc(initWithTabs:) init(tabs: [UITab]) {
        super.init(nibName: nil, bundle: nil)
        setTabs(tabs, animated: false)
    }

    @nonobjc final let record = TabRecord()

    /// The delegate, which is not retained.
    @objc weak var delegate: (any UITabBarControllerDelegate)?

    /// The tabs in order; nil until some are set, and an empty list after they are removed.
    @objc var viewControllers: [UIViewController]? {
        get { record.tabList == nil ? record.list : nil }
        set { setViewControllers(newValue, animated: false) }
    }

    /// Replaces the record. Controllers no longer there leave as children, new ones join and are done
    /// moving at once; the selected controller stays selected if it is still a tab, else the first is.
    @objc(setViewControllers:animated:) func setViewControllers(_ viewControllers: [UIViewController]?, animated: Bool) {
        record.tabList = nil
        show(viewControllers, animated: animated)
    }

    /// Whether a tab bar or a sidebar shows; automatic at first.
    @objc var mode: UITabBarController.Mode = .automatic {
        didSet { layoutTabs() }
    }

    /// The identifiers of the tabs shown in a compact width.
    @objc var compactTabIdentifiers: [String]?

    /// The selected tab: the tab itself, or inside a selected group the child it selects, down to a tab. Nil with no
    /// record. Setting a tab in a group selects it there, and shows the group.
    ///
    /// QUIRK: setting it on screen tells the delegate it was selected, as the user's choice would, without asking it
    /// first; observed on Mac Catalyst 27.0, pinned by runTabSidebarTests.
    @objc var selectedTab: UITab? {
        get {
            guard let list = record.tabList else { return nil }
            let shown = visibleTabs(list)
            var tab = shown.indices.contains(record.index) ? shown[record.index] : nil
            while let group = tab as? UITabGroup, let child = group.selectedChild { tab = child }
            return tab
        }
        set {
            let previous = selectedTab
            guard let newValue, select(newValue), isViewAppeared, previous !== newValue else { return }
            delegate?.tabBarController?(self, didSelectTab: newValue, previousTab: previous)
        }
    }

    /// The tabs; empty when the controller shows a list of controllers.
    @objc var tabs: [UITab] {
        get { record.tabList ?? [] }
        set { setTabs(newValue, animated: false) }
    }

    /// Replaces the tabs, each shown by its controller; the selected tab stays selected if it is still
    /// there, else the first is.
    @objc(setTabs:animated:) func setTabs(_ newTabs: [UITab], animated: Bool) {
        let kept = selectedTab
        for old in record.tabList ?? [] where !newTabs.contains(where: { $0 === old }) { old.controller = nil }
        record.tabList = newTabs
        for tab in newTabs { tab.controller = self }
        refreshTabs(keeping: kept, animated: animated)
    }

    /// The tab with an identifier, among the tabs and inside their groups.
    @objc(tabForIdentifier:) func tab(forIdentifier identifier: String) -> UITab? {
        for tab in record.tabList ?? [] {
            if tab.identifier == identifier { return tab }
            if let group = tab as? UITabGroup, let found = group.tab(forIdentifier: identifier) { return found }
        }
        return nil
    }

    /// Whether the tab bar is hidden.
    @objc(tabBarHidden) var isTabBarHidden: Bool {
        @objc(isTabBarHidden) get { record.barHidden }
        set { setTabBarHidden(newValue, animated: false) }
    }

    /// Hides or shows the tab bar.
    ///
    /// QUIRK: saying again what `isTabBarHidden` is already leaves the bar's own `isHidden` alone; observed by hiding the
    /// bar itself before on Mac Catalyst 27.0, pinned by runHiddenTabBarTests.
    @objc(setTabBarHidden:animated:) func setTabBarHidden(_ hidden: Bool, animated: Bool) {
        guard record.barHidden != hidden else { return }
        record.barHidden = hidden
        record.bar?.isHidden = hidden
        layoutTabs()
    }

    /// The position of the selected tab; the largest integer (as `NSNotFound`) with no record.
    @objc var selectedIndex: UInt {
        get { UInt(record.index) }
        set {
            guard newValue < UInt(record.list?.count ?? 0) else { return }
            record.transition?.settle()
            let index = Int(newValue), old = record.index, asked = target(for: index)
            // The delegate is asked while the old tab is still the selected one, as on the system.
            let animator = asked.flatMap(animator(to:))
            record.index = index
            record.showsMoreList = false
            syncTabBar(animated: false)
            updateDisplay(animated: false, animator: animator, from: old)
        }
    }

    /// The selected controller, read and set through selectedViewController
    /// (UnretainedReferences.m). Setting a controller that is not a tab raises
    /// an exception.
    @objc(_compatSelectedViewController) private var compatSelectedViewController: UIViewController? {
        get {
            if record.showsMoreList { return record.more }
            guard let list = record.list, list.indices.contains(record.index) else { return nil }
            return list[record.index]
        }
        set {
            guard let newValue else { return }
            if newValue === record.more, overflows { return selectMore() }
            guard let index = record.list?.firstIndex(where: { $0 === newValue }) else {
                NSException(name: .invalidArgumentException,
                            reason: "only a view controller in the tab bar controller's list of view controllers can be selected",
                            userInfo: nil).raise()
                return
            }
            selectedIndex = UInt(index)
        }
    }

    /// Does what choosing a tab does: asks the delegate, selects, then tells the delegate. Choosing the
    /// tab that is selected already takes a navigation controller there back to its root.
    @objc(_compatUserSelectIndex:) func _compatUserSelect(_ index: UInt) -> Bool {
        guard let list = record.list, index < UInt(list.count) else { return false }
        let controller = list[Int(index)]
        if let list = record.tabList {
            let shown = visibleTabs(list)
            let tab = shown[Int(index)]
            let previous = selectedTab
            if !(delegate?.tabBarController?(self, shouldSelectTab: tab) ?? true) { return false }
            if Int(index) != record.index { selectedIndex = index }
            layoutTabs()
            delegate?.tabBarController?(self, didSelectTab: tab, previousTab: previous)
            return true
        }
        if !(delegate?.tabBarController?(self, shouldSelect: controller) ?? true) { return false }
        if Int(index) == record.index {
            _ = (controller as? UINavigationController)?.popToRootViewController(animated: false)
        } else {
            selectedIndex = index
        }
        delegate?.tabBarController?(self, didSelect: controller)
        return true
    }

    /// The bar along the bottom, made on first use with this controller as its delegate.
    @objc var tabBar: UITabBar {
        if let bar = record.bar { return bar }
        let bar = UITabBar(frame: .zero)
        record.bar = bar
        bar.isHidden = record.barHidden
        bar.delegate = self
        syncTabBar(animated: false)
        return bar
    }

    /// The navigation controller listing the tabs that do not fit, made on first use; it is never a tab, and becomes a
    /// child of this controller once it shows.
    @objc var moreNavigationController: UINavigationController {
        if let more = record.more { return more }
        let more = UINavigationController(rootViewController: MoreListController(tabs: self))
        more.tabBarItem = UITabBarItem(tabBarSystemItem: .more, tag: 0)
        more.nav.stackChanged = { [weak self] in self?.moreStackChanged() }
        record.more = more
        return more
    }

    /// The tab bar's delegate is this controller: a tapped item is the user's choice of its tab.
    @objc(tabBar:didSelectItem:) func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
        if let more = record.more, more.tabBarItem === item { return userSelectMore(more) }
        guard let index = (record.list ?? []).firstIndex(where: { $0.tabBarItem === item }) else { return }
        _ = _compatUserSelect(UInt(index))
    }

    /// The tabs the user may rearrange: nil until tabs are set, then all of them.
    @objc var customizableViewControllers: [UIViewController]? {
        get { record.customizable }
        set { record.customizable = newValue; moreList?.refresh() }
    }

    /// Only the selected controller takes part in this one's appearance.
    @objc(_compatAppearingChildren) public override func _compatAppearingChildren() -> [UIViewController] {
        record.displayed.map { [$0] } ?? []
    }

    /// As the controller is about to appear, the selected controller's view is put in place.
    @objc(viewWillAppear:) public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // QUIRK: a controller read from an archive selects its first tab only as it appears; observed by
        // showing a decoded tab bar controller on Mac Catalyst 27.0, pinned by runContainerArchivingTests.
        if record.index == Int.max, let list = record.list, !list.isEmpty {
            record.index = 0
            syncTabBar(animated: false)
        }
        install(target(for: record.index))
    }

    /// The bar, the sidebar and the content follow the view's size and safe area.
    @objc(viewDidLayoutSubviews) public override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        layoutTabs()
    }
}

// A tab bar controller in an archive. The keys, and which values are written and read, were recorded
// from the system's UIKit on Mac Catalyst 27.0 by archiving and decoding tab bar controllers and by
// reading storyboards compiled by ibtool; Tests/ContainerArchivingTests.swift pins them.
extension UITabBarController {
    /// Reads the bar, the tabs and the ones the user may rearrange; nothing is selected yet.
    @nonobjc fileprivate func decodeTabs(from coder: NSCoder) {
        if let bar = coder.decodeObject(forKey: "UITabBar") as? UITabBar {
            bar.delegate = self
            record.bar = bar
        }
        if let list = coder.decodeObject(forKey: "UIViewControllers") as? [UIViewController] {
            var wanted: [UIViewController] = []
            for controller in list where controller !== self && !wanted.contains(where: { $0 === controller }) { wanted.append(controller) }
            for controller in wanted {
                if children.contains(where: { $0 === controller }) { controller.state.parent = self } else { addChild(controller) }
            }
            record.list = wanted
        }
        // QUIRK: the tabs the user may rearrange are only those the archive lists, and the bar keeps the
        // items of its own archive until the controller appears; observed by decoding tab bar controllers
        // on Mac Catalyst 27.0, pinned by runContainerArchivingTests.
        record.customizable = coder.decodeObject(forKey: "UICustomizableViewControllers") as? [UIViewController]
    }
}

extension UITabBarController {
    /// Shows a list of controllers as the record.
    @nonobjc fileprivate func show(_ viewControllers: [UIViewController]?, animated: Bool) {
        var wanted: [UIViewController] = []
        for controller in viewControllers ?? [] where !wanted.contains(where: { $0 === controller }) { wanted.append(controller) }
        record.transition?.settle()
        let kept = selectedViewController
        let old = record.list ?? []
        let leaving = old.filter { controller in !wanted.contains { $0 === controller } }
        if let more = record.more, leaving.contains(where: { $0.parent === more }) { unstackMore() }
        for controller in leaving { controller.willMove(toParent: nil) }
        record.list = wanted
        let listed = record.showsMoreList
        for controller in wanted where !old.contains(where: { $0 === controller }) {
            addChild(controller)
            controller.didMove(toParent: self)
        }
        if let kept, let index = wanted.firstIndex(where: { $0 === kept }) ?? keptIndex(kept) {
            record.index = index
            record.showsMoreList = false
        } else if !(listed && overflows) {
            record.index = wanted.isEmpty ? Int.max : 0
            record.showsMoreList = false
        }
        record.customizable = wanted
        moreList?.refresh()
        syncTabBar(animated: animated)
        updateDisplay(animated: animated, animator: target(for: record.index).flatMap(animator(to:)), from: record.index)
        record.sidebarView?.reload()
        for controller in leaving {
            if record.displayed === controller {
                controller.viewIfLoaded?.removeFromSuperview()
                record.displayed = nil
            }
            controller.removeFromParent()
        }
    }

    /// The tabs that are not hidden.
    @nonobjc func visibleTabs(_ list: [UITab]) -> [UITab] {
        list.filter { !$0.hiddenValue }
    }

    /// A tab's controller, with a tab bar item that follows the tab.
    @nonobjc fileprivate func controller(for tab: UITab) -> UIViewController {
        let controller = tab.viewController ?? UIViewController()
        if tab.item == nil || controller.barItems.tabBarItem !== tab.item {
            let item = UITabBarItem(title: tab.title, image: tab.image, tag: 0)
            if #available(iOS 26.1, macCatalyst 26.1, *) { item.selectedImage = tab.selectedImage }
            item.badgeValue = tab.badgeValue
            item.isEnabled = tab.enabledValue
            tab.item = item
            controller.tabBarItem = item
        }
        return controller
    }

    /// Shows the visible tabs' controllers, keeping a tab selected if it is still shown.
    @nonobjc fileprivate func refreshTabs(keeping kept: UITab?, animated: Bool) {
        guard let list = record.tabList else { return }
        let shown = visibleTabs(list)
        record.keptTab = kept
        show(shown.map { controller(for: $0) }, animated: animated)
        record.keptTab = nil
    }

    /// The index of a kept tab among the visible tabs, when the controllers are those of record.
    @nonobjc fileprivate func keptIndex(_ controller: UIViewController) -> Int? {
        guard let list = record.tabList, let kept = record.keptTab else { return nil }
        return visibleTabs(list).firstIndex { $0 === kept }
    }

    /// Shows the tabs again after one was hidden or a group's children changed.
    @nonobjc func tabsDidChange() {
        let current = selectedViewController
        refreshTabs(keeping: (record.tabList ?? []).first { $0.made != nil && $0.made === current }, animated: false)
    }
}

extension UITabBarController {
    /// Puts a controller's view in this one, in place of the view that was there.
    @nonobjc final func install(_ selected: UIViewController?) {
        if record.transition == nil, let shown = record.displayed, shown !== selected { shown.viewIfLoaded?.removeFromSuperview() }
        record.displayed = selected
        guard let selected else { return }
        let content = selected.view!
        guard let container = viewIfLoaded else { return }
        if selected === record.more, selected.parent == nil { addChild(selected); selected.didMove(toParent: self) }
        content.frame = container.bounds
        content.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        if record.transition == nil, content.superview !== container { container.addSubview(content) }
        if record.sidebarView == nil { container.addSubview(tabBar) }
        layoutTabs()
        syncTabBar(animated: false)
    }

    /// Gives the bar the tabs' items, with a More item in place of those past the fourth when the
    /// width is compact and there are more than five, and selects the selected tab's item.
    @nonobjc final func syncTabBar(animated: Bool) {
        guard let bar = record.bar else { return }
        // A controller read from an archive has tabs and no selection until it appears; its bar waits too.
        if record.index == Int.max, !record.showsMoreList, record.tabList == nil, record.list?.isEmpty == false { return }
        let list = record.list ?? []
        let fit = fit
        var items = list.prefix(fit.shown).map(\.tabBarItem!)
        if fit.needsMore { items.append(moreNavigationController.tabBarItem) }
        bar.setItems(record.list == nil ? nil : items, animated: animated)
        if let selected = selectedViewController {
            bar.selectedItem = record.index < fit.shown && !record.showsMoreList ? selected.tabBarItem : moreNavigationController.tabBarItem
        }
    }

    /// How many tabs the bar shows, and whether the others go behind a More item.
    @nonobjc final var fit: (shown: Int, needsMore: Bool) {
        let width = viewIfLoaded?.bounds.width ?? UIScreen.main.bounds.width
        return TabBarLayout.overflow(count: record.list?.count ?? 0, limit: BarSizes.isCompactWidth(width) ? TabBarLayout.compactLimit : nil)
    }

    /// Loads the selected controller's view, and while this controller is on screen swaps what is shown,
    /// with the appearance of the two controllers, or with the animation the delegate gave.
    @nonobjc final func updateDisplay(animated: Bool, animator: (any UIViewControllerAnimatedTransitioning)? = nil, from index: Int = Int.max) {
        selectedViewController?.loadViewIfNeeded()
        stackMoreIfNeeded()
        let selected = target(for: record.index)
        guard isViewAppeared, record.displayed !== selected else { return }
        let old = record.displayed
        if let animator, let old, let selected { return run(animator, from: old, to: selected, oldIndex: index) }
        old?._compatDisappear(animated: animated)
        install(selected)
        selected?._compatAppear(animated: animated)
    }
}

@objc(UITabBarControllerItem) @implementation
extension UIViewController {
    /// The controller's tab bar item, made on first use with the controller's title.
    @objc var tabBarItem: UITabBarItem! {
        get {
            let bars = barItems
            if let item = bars.tabBarItem { return item }
            let item = UITabBarItem()
            item.title = title
            bars.tabBarItem = item
            return item
        }
        set { barItems.tabBarItem = newValue }
    }

    /// The nearest tab bar controller above this one, itself if it is one.
    @objc var tabBarController: UITabBarController? {
        var current: UIViewController? = self
        while let controller = current {
            if let found = controller as? UITabBarController { return found }
            current = controller.parent
        }
        return nil
    }
}

/// A tab bar controller's values, in an object of their own.
final class TabRecord {
    var list: [UIViewController]?
    var index = Int.max
    var displayed: UIViewController?
    var bar: UITabBar?
    var more: UINavigationController?
    var customizable: [UIViewController]?
    /// The tabs given, nil when the controller shows a list of controllers.
    var tabList: [UITab]?
    var keptTab: UITab?
    var barHidden = false
    /// Whether the More list itself is what is selected, with no tab chosen in it.
    var showsMoreList = false
    /// Whether the More list's stack is being arranged by the tab bar controller.
    var arrangingMore = false
    /// The change of tabs the delegate is animating.
    var transition: ContainerTransition?
    /// The sidebar on screen.
    var sidebarView: TabSidebarView?
    var layingOut = false
    /// Whether the sidebar could be shown when last laid out.
    var sidebarWasAvailable = false
}
