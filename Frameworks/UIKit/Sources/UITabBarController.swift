import Foundation
import CoreGraphics
import UIKitPrivate

@objc @implementation
extension UITabBarController {
    /// A tab bar controller read from an archive or a storyboard: its bar and tabs, on top of a
    /// controller's own values. No tab is selected until the controller appears.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUpAsContainer(from: coder)
        decodeTabs(from: coder)
    }

    /// Writes the bar and the tabs after a controller's own values.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(tabBar, forKey: "UITabBar")
        if let customizable = record.customizable { coder.encode(customizable, forKey: "UICustomizableViewControllers") }
        if record.tabList == nil, let list = record.list { coder.encode(list, forKey: "UIViewControllers") }
    }

    /// A tab bar controller with no tabs; the nib is not read.
    ///
    /// QUIRK: a tab bar controller made in code has its view loaded, and hears `viewDidLoad`, before this returns;
    /// observed on Mac Catalyst 27.0, pinned by runControllerDefaultTests.
    @objc(initWithNibName:bundle:) override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        setUpAsContainer()
        loadViewIfNeeded()
    }

    /// A tab bar controller showing tabs, with the first selected.
    @objc(initWithTabs:) init(tabs: [UITab]) {
        super.init(nibName: nil, bundle: nil)
        setUpAsContainer()
        loadViewIfNeeded()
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

    /// The identifiers of the tabs a compact bar shows, in the order it shows them; nil or none for all.
    @objc var compactTabIdentifiers: [String]? {
        didSet { syncTabBar(animated: false) }
    }

    /// A view shown over the tab bar, or beside it while it is shrunken; nil at first.
    @available(iOS 26.0, macCatalyst 26.0, *)
    @objc var bottomAccessory: UITabAccessory? {
        get { record.accessory as? UITabAccessory }
        set { showAccessory(newValue, animated: false) }
    }

    /// The part of the controller's view that no tab bar, sidebar or accessory covers.
    ///
    /// QUIRK: the view owns it, and it is called `UITabBarController.contentLayoutGuide`;
    /// observed on Mac Catalyst 27.0, pinned by runTabAccessoryTests.
    @available(iOS 26.0, macCatalyst 26.0, *)
    @objc var contentLayoutGuide: UILayoutGuide {
        loadViewIfNeeded()
        if let guide = record.guide { return guide.guide }
        let made = TabContentGuide(in: view)
        record.guide = made
        layoutTabs()
        return made.guide
    }

    /// The name the user's arrangement of the tabs is saved under in the program's user defaults; nil for the one they share.
    @available(iOS 18.0, macCatalyst 18.0, *)
    @objc(customizationIdentifier) var customizationIdentifier: String? {
        get { record.customizationIdentifier }
        set { record.customizationIdentifier = newValue; record.arranged = []; arrangeTabs() }
    }

    /// The identifier of the tab shown on its own at the end of a compact bar; kept as given, even if it names no tab.
    @available(iOS 27.0, macCatalyst 27.0, *)
    @objc var prominentTabIdentifier: String? {
        get { record.prominentIdentifier }
        set {
            record.prominentIdentifier = newValue
            syncTabBar(animated: false)
        }
    }

    /// When the tab bar shrinks to the selected tab as a finger scrolls the content, in a compact width; automatic at
    /// first, which here leaves it as it is.
    ///
    /// QUIRK: scrolling the program does itself changes nothing in any of the behaviors; observed on Mac Catalyst 27.0,
    /// pinned by runTabBarMinimizingTests.
    @available(iOS 26.0, macCatalyst 26.0, *)
    @objc var tabBarMinimizeBehavior: UITabBarController.MinimizeBehavior {
        get { UITabBarController.MinimizeBehavior(rawValue: record.minimizing.behavior.rawValue) ?? .automatic }
        set {
            record.minimizing.behavior = TabBarMinimizing(rawValue: newValue.rawValue) ?? .automatic
            minimizingChanged()
        }
    }

    /// The selected tab: the tab itself, or inside a selected group the child it selects, down to a tab. Nil with no
    /// record. Setting a tab in a group selects it there, and shows the group.
    ///
    /// QUIRK: whatever changes the selected tab tells the delegate that it was selected, as the user's choice would, on
    /// screen or not, and without asking it first; observed on Mac Catalyst 27.0, pinned by runTabSidebarTests and
    /// runControllerCallbackTests.
    @objc var selectedTab: UITab? {
        get {
            guard let list = record.tabList else { return nil }
            var tab = list.indices.contains(record.index) ? list[record.index] : nil
            while let group = tab as? UITabGroup, let child = group.selectedChild { tab = child }
            return tab
        }
        set {
            let previous = selectedTab
            guard let newValue else { return }
            record.changingTabs += 1
            let found = select(newValue)
            record.changingTabs -= 1
            if found { tellTab(previous) }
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
        defer { tellTab(kept) }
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
        record.bar?.isHidden = hidden || record.barHiddenByStack
        layoutTabs()
    }

    /// The position of the selected tab; the largest integer (as `NSNotFound`) with no record.
    @objc var selectedIndex: UInt {
        get { UInt(record.index) }
        set {
            guard newValue < UInt(record.list?.count ?? 0) else { return }
            record.transition?.settle()
            let previous = selectedTab
            defer { tellTab(previous) }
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
            // QUIRK: none raises too; observed on Mac Catalyst 27.0, pinned by runControllerCallbackTests.
            guard let newValue else {
                NSException(name: .invalidArgumentException, reason: "\(self) was given no view controller to select", userInfo: nil).raise()
                return
            }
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
            let tab = list[Int(index)]
            let previous = selectedTab
            if !(delegate?.tabBarController?(self, shouldSelectTab: tab) ?? true) { return false }
            record.changingTabs += 1
            if Int(index) != record.index {
                selectedIndex = index
                // A group chosen shows one of its tabs.
                _ = select(tab)
            }
            layoutTabs()
            record.changingTabs -= 1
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
        bar.isHidden = record.barHidden || record.barHiddenByStack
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

    /// The tabs' controllers get their appearance callbacks from this one, not from their parent's rule.
    @objc public override var shouldAutomaticallyForwardAppearanceMethods: Bool { false }

    /// The selected controller, then the view.
    @objc public override var preferredFocusEnvironments: [any UIFocusEnvironment] {
        (selectedViewController.map { [$0] } ?? []) + super.preferredFocusEnvironments
    }

    // The selected controller decides for the system's interface; observed on Mac Catalyst 27.0 and pinned by
    // runControllerDefaultTests.

    /// The selected controller.
    @objc(childViewControllerForStatusBarStyle) public override var childForStatusBarStyle: UIViewController? { selectedViewController }
    /// The selected controller.
    @objc(childViewControllerForStatusBarHidden) public override var childForStatusBarHidden: UIViewController? { selectedViewController }
    /// The selected controller.
    @objc(childViewControllerForScreenEdgesDeferringSystemGestures) public override var childForScreenEdgesDeferringSystemGestures: UIViewController? { selectedViewController }
    /// The selected controller.
    @objc(childViewControllerForHomeIndicatorAutoHidden) public override var childForHomeIndicatorAutoHidden: UIViewController? { selectedViewController }
    /// The selected controller.
    @objc public override var childViewControllerForPointerLock: UIViewController? { selectedViewController }

    /// As the controller is about to appear, the selected controller's view is put in place.
    @objc(viewWillAppear:) public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        minimizingChanged()
        // QUIRK: a controller read from an archive selects its first tab only as it appears; observed by
        // showing a decoded tab bar controller on Mac Catalyst 27.0, pinned by runContainerArchivingTests.
        if record.index == Int.max, let list = record.list, !list.isEmpty {
            record.index = 0
            syncTabBar(animated: false)
        }
        let selected = target(for: record.index)
        adopt(selected)
        // One that was to go with an animation that did not come is gone by now.
        if let old = record.displayed, old !== selected { old.endDisappearance(old.state.animatesChange) }
        if let selected, !selected.isShown { selected.beginAppearance(animated, with: self) }
        install(selected)
    }

    /// The selected controller is in place with this one.
    @objc(viewIsAppearing:) public override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)
        record.displayed?.announceWhenPlaced()
    }

    /// The selected controller appeared with this one.
    @objc(viewDidAppear:) public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if record.transition == nil { record.displayed?.endAppearance(animated) }
    }

    /// The selected controller disappears with this one.
    @objc(viewWillDisappear:) public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if let shown = record.displayed, shown.isShown { shown.beginDisappearance(animated) }
    }

    /// The selected controller disappeared with this one.
    @objc(viewDidDisappear:) public override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        record.displayed?.endDisappearance(animated)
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
        record.list = wanted
        let listed = record.showsMoreList
        for controller in wanted where !old.contains(where: { $0 === controller }) {
            addChild(controller)
            controller.didMove(toParent: self)
        }
        // QUIRK: a tab that another takes the place of is no child any more without a word, and only one past the end of the
        // new list hears that it moves; observed on Mac Catalyst 27.0, pinned by runDeferredChangeTests.
        for (index, controller) in old.enumerated() where leaving.contains(where: { $0 === controller }) {
            if index < wanted.count {
                state.children.removeAll { $0 === controller }
                controller.state.parent = nil
            } else {
                controller.willMove(toParent: nil)
                controller.removeFromParent()
            }
        }
        if let kept, let index = wanted.firstIndex(where: { $0 === kept }) ?? keptIndex(kept) {
            record.index = index
            record.showsMoreList = false
        } else if !(listed && overflows) {
            // QUIRK: the tab at the same place is selected, or the first when there is none; observed on Mac Catalyst 27.0,
            // pinned by runControllerCallbackTests.
            record.index = wanted.isEmpty ? Int.max : wanted.indices.contains(record.index) ? record.index : 0
            record.showsMoreList = false
        }
        record.customizable = wanted
        moreList?.refresh()
        syncTabBar(animated: animated)
        updateDisplay(animated: animated, animator: target(for: record.index).flatMap(animator(to:)), from: record.index)
        record.sidebarView?.reload()
        for controller in leaving where record.displayed === controller {
            controller.viewIfLoaded?.removeFromSuperview()
            record.displayed = nil
        }
    }

    /// Tells the delegate of another selected tab than there was, unless the one that changes it does.
    @nonobjc fileprivate func tellTab(_ previous: UITab?) {
        guard record.changingTabs == 0, let tab = selectedTab, tab !== previous else { return }
        delegate?.tabBarController?(self, didSelectTab: tab, previousTab: previous)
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
            item.springLoadedValue = tab.springLoadedValue
            item.tab = tab
            tab.item = item
            controller.tabBarItem = item
        }
        return controller
    }

    /// Shows the tabs' controllers, keeping a tab selected if it is still there. The bar leaves the hidden ones out.
    ///
    /// QUIRK: a hidden tab has its place among the others, for `selectedIndex` too, and one that is selected stays so and is
    /// still shown; observed on Mac Catalyst 27.0, pinned by runHiddenTabTests. There the bar's `items` name the hidden ones
    /// as well; here they are what the bar shows, which Apple's description of `isHidden` says such a tab is not in.
    @nonobjc fileprivate func refreshTabs(keeping kept: UITab?, animated: Bool) {
        guard let list = record.tabList else { return }
        record.keptTab = kept
        show(list.map { controller(for: $0) }, animated: animated)
        record.keptTab = nil
    }

    /// The index of a kept tab among the tabs, when the controllers are those of record.
    @nonobjc fileprivate func keptIndex(_ controller: UIViewController) -> Int? {
        guard let list = record.tabList, let kept = record.keptTab else { return nil }
        return list.firstIndex { $0 === kept }
    }

    /// Shows the tabs again after one was hidden or a group's children changed.
    @nonobjc func tabsDidChange() {
        let current = selectedViewController
        refreshTabs(keeping: (record.tabList ?? []).first { $0.made != nil && $0.made === current }, animated: false)
        arrangeTabs()
    }
}

extension UITabBarController {
    /// Makes the More navigation controller a child as it shows.
    @nonobjc fileprivate func adopt(_ controller: UIViewController?) {
        guard let controller, controller === record.more, controller.parent == nil else { return }
        addChild(controller)
        controller.didMove(toParent: self)
    }

    /// Puts a controller's view in this one, in place of the view that was there.
    @nonobjc final func install(_ selected: UIViewController?) {
        if record.transition == nil, let shown = record.displayed, shown !== selected { shown.viewIfLoaded?.removeFromSuperview() }
        record.displayed = selected
        guard let selected else { return }
        let content = selected.view!
        guard let container = viewIfLoaded else { return }
        adopt(selected)
        content.frame = container.bounds
        content.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        if record.transition == nil, content.superview !== container { container.addSubview(content) }
        if record.sidebarView == nil { container.addSubview(tabBar) }
        if let host = record.accessoryHost { container.addSubview(host) }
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
        let fit = fit, shown = barTabs.prefix(fit.shown)
        var items = shown.map { list[$0].tabBarItem! }
        if fit.needsMore { items.append(moreNavigationController.tabBarItem) }
        bar.setItems(record.list == nil ? nil : items, animated: animated)
        if let selected = selectedViewController {
            // A tab a compact bar leaves out is selected all the same, and none of the bar's items is.
            bar.selectedItem = record.showsMoreList || overflowing.contains { $0 === selected } ? moreNavigationController.tabBarItem
                : shown.contains(record.index) ? selected.tabBarItem : nil
        }
        bar.prominentItem = prominentTab?.item
    }

    /// The positions of the tabs that are for the bar: all of them, or in a compact width those the program chose.
    @nonobjc final var barTabs: [Int] {
        let count = record.list?.count ?? 0
        guard let tabs = record.tabList else { return Array(0..<count) }
        let shown = tabs.indices.filter { !tabs[$0].hiddenValue }
        guard BarSizes.isCompactWidth(viewIfLoaded?.bounds.width ?? UIScreen.main.bounds.width) else { return shown }
        return TabBarLayout.compactTabs(shown.map { tabs[$0].identifier }, named: compactTabIdentifiers).map { shown[$0] }
    }

    /// How many tabs the bar shows, and whether the others go behind a More item.
    @nonobjc final var fit: (shown: Int, needsMore: Bool) {
        let width = viewIfLoaded?.bounds.width ?? UIScreen.main.bounds.width
        return TabBarLayout.overflow(count: barTabs.count, limit: BarSizes.isCompactWidth(width) ? TabBarLayout.compactLimit : nil)
    }

    /// Loads the selected controller's view, and while this controller is on screen swaps what is shown,
    /// with the appearance of the two controllers, or with the animation the delegate gave.
    @nonobjc final func updateDisplay(animated: Bool, animator: (any UIViewControllerAnimatedTransitioning)? = nil, from index: Int = Int.max) {
        selectedViewController?.loadViewIfNeeded()
        stackMoreIfNeeded()
        let selected = target(for: record.index)
        guard isShown, record.displayed !== selected else { return }
        let old = record.displayed
        if let animator, let old, let selected { return run(animator, from: old, to: selected, oldIndex: index) }
        // QUIRK: the new one hears that it will appear before the old one that it will disappear, in the call, and in the run
        // loop both hear that they did, the new one last; observed on Mac Catalyst 27.0, pinned by runControllerCallbackTests
        // and runDeferredChangeTests.
        selected?.beginAppearance(animated)
        if let old, old.isShown { old.beginDisappearance(animated) }
        let barWasHidden = record.barHiddenByStack
        install(selected)
        selected?.announceAsRoot()
        // QUIRK: where the bar comes or goes with the change all is laid out in the call; observed on Mac Catalyst 27.0, pinned
        // by runContainerProgramTests.
        followStack()
        if record.barHiddenByStack != barWasHidden { viewIfLoaded?.layoutIfNeeded() }
        ChangeTurn.settle([old, selected].compactMap { $0 }, beforePresenting: true)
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

    /// The nearest tab bar controller above this one; a tab bar controller is not its own.
    @objc var tabBarController: UITabBarController? {
        var current = parent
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
    /// How many changes go on whose end tells the delegate of the selected tab.
    var changingTabs = 0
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
    /// The bottom accessory, a `UITabAccessory`, and the view that holds its content.
    var accessory: AnyObject?
    var accessoryHost: TabAccessoryHost?
    /// The guide around what the bar and the accessory leave of the content.
    var guide: TabContentGuide?
    var customizationIdentifier: String?
    /// The identifiers of the tabs that have been given what is saved of them.
    var arranged: Set<String> = []
    var prominentIdentifier: String?
    /// When the bar shrinks, and whether it is shrunken.
    let minimizing = TabBarMinimizer()
    /// Whether a controller on the stack shown keeps the bar away.
    var barHiddenByStack = false
    /// Whether the program had hidden the bar itself when that controller took it away.
    var barWasHidden = false
}
