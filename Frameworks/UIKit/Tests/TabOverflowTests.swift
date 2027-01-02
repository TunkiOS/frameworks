import Foundation
import UIKit

// The More list and the sidebar of a tab bar controller, "(system)" as in a window on Mac Catalyst 27.0.

private final class TabLog: NSObject, UITabBarControllerDelegate, UINavigationControllerDelegate {
    var log: [String] = []
    func tabBarController(_ tabs: UITabBarController, shouldSelect viewController: UIViewController) -> Bool { log.append("should \(viewController === tabs.moreNavigationController ? "More" : viewController.title ?? "-")"); return true }
    func tabBarController(_ tabs: UITabBarController, didSelect viewController: UIViewController) { log.append("did \(viewController === tabs.moreNavigationController ? "More" : viewController.title ?? "-")") }
    func tabBarController(_ tabs: UITabBarController, willBeginCustomizing viewControllers: [UIViewController]) { log.append("begin \(viewControllers.count)") }
    func tabBarController(_ tabs: UITabBarController, willEndCustomizing viewControllers: [UIViewController], changed: Bool) { log.append("willEnd \(names(viewControllers)) \(changed)") }
    func tabBarController(_ tabs: UITabBarController, didEndCustomizing viewControllers: [UIViewController], changed: Bool) { log.append("didEnd \(names(viewControllers)) \(changed)") }
    func navigationController(_ nav: UINavigationController, didShow viewController: UIViewController, animated: Bool) { log.append("didShow \(viewController.title ?? "-")") }
    func take() -> [String] { defer { log = [] }; return log }
}

private func names(_ list: [UIViewController]?) -> String { (list ?? []).map { $0.title ?? "-" }.joined() }

@MainActor func runMoreListTests() {
    let pages = (0..<7).map { page("\($0)") }, log = TabLog()
    let tabs = UITabBarController()
    tabs.viewControllers = pages
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 700))
    window.rootViewController = tabs
    window.makeKeyAndVisible()
    finishChanges()
    window.layoutIfNeeded()
    let more = tabs.moreNavigationController
    check(tabs.tabBar.items?.count == 5 && tabs.tabBar.items?.last === more.tabBarItem, "four tabs and More (system)")

    tabs.selectedIndex = 6
    finishChanges()
    check(names(more.viewControllers) == "More6" && pages[6].parent === more, "a tab with no room is on the More list's stack (system): \(names(more.viewControllers))")
    check(tabs.selectedIndex == 6 && tabs.selectedViewController === pages[6] && pages[6].tabBarController === tabs, "it is the selected tab (system)")
    check(more.parent === tabs && more.view.superview === tabs.view && pages[6].log.contains("didAppear"), "and on screen")
    check(tabs.tabBar.selectedItem === more.tabBarItem, "the More item is selected")
    tabs.selectedIndex = 5
    check(names(more.viewControllers) == "More5" && pages[6].parent === tabs, "the one before is the tab bar controller's again (system)")
    tabs.selectedIndex = 1
    check(names(more.viewControllers) == "More5" && more.view.superview == nil && pages[1].view.superview === tabs.view, "another tab leaves the stack as it is (system)")

    tabs.delegate = log
    tabs.tabBar(tabs.tabBar, didSelect: more.tabBarItem)
    check(log.take() == ["should More", "did More"] && tabs.selectedIndex == 5, "the More item shows it again: \(tabs.selectedIndex)")
    more.popToRootViewController(animated: false)
    finishChanges()
    check(tabs.selectedIndex == UInt(Int.max) && tabs.selectedViewController === more && pages[5].parent === tabs, "the list itself is no tab (system)")

    guard let list = more.viewControllers.first as? UITableViewController else { check(false, "the list is a table"); return }
    window.layoutIfNeeded()
    let rows = (0..<list.tableView.numberOfRows(inSection: 0)).compactMap { list.tableView.cellForRow(at: IndexPath(row: $0, section: 0)) }
    check(list.title == "More" && rows.map { $0.textLabel?.text ?? "-" } == ["4", "5", "6"] && rows.allSatisfy { $0.accessoryType == .disclosureIndicator },
          "it lists the tabs with no room (system): \(rows.map { $0.textLabel?.text ?? "-" })")
    more.delegate = log
    list.tableView(list.tableView, didSelectRowAt: IndexPath(row: 1, section: 0))
    // The row's controller slides in.
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.6))
    check(tabs.selectedIndex == 5 && log.take() == ["didShow 5"], "a row shows its tab, and the list's delegate hears it (system)")
    more.popToRootViewController(animated: false)
    finishChanges()
    _ = log.take()

    // Editing.
    guard let edit = list.navigationItem.rightBarButtonItem else { check(false, "an Edit button"); return }
    check(edit.title == "Edit" && edit.action == NSSelectorFromString("beginCustomizingTabBar:"), "the list has an Edit button (system)")
    _ = edit._compatPerformFromSender(nil)
    check(log.take() == ["begin 7"] && tabs.tabBar.isCustomizing && list.tableView.isEditing && list.tableView.numberOfRows(inSection: 0) == 7,
          "it lets the user rearrange all the tabs")
    list.tableView(list.tableView, moveRowAt: IndexPath(row: 6, section: 0), to: IndexPath(row: 0, section: 0))
    _ = list.navigationItem.rightBarButtonItem?._compatPerformFromSender(nil)
    check(log.take() == ["willEnd 6012345 true", "didEnd 6012345 true"], "the delegate hears the new order")
    check(names(tabs.viewControllers) == "6012345" && !tabs.tabBar.isCustomizing && tabs.tabBar.items?.first === pages[6].tabBarItem, "which the tabs have")
    check(tabs.selectedViewController === more && list.tableView.numberOfRows(inSection: 0) == 3, "with the list still there")
    tabs.customizableViewControllers = [pages[0], pages[1]]
    _ = list.navigationItem.rightBarButtonItem?._compatPerformFromSender(nil)
    list.tableView(list.tableView, moveRowAt: IndexPath(row: 0, section: 0), to: IndexPath(row: 1, section: 0))
    _ = list.navigationItem.rightBarButtonItem?._compatPerformFromSender(nil)
    check(names(tabs.viewControllers) == "6102345" && tabs.customizableViewControllers?.count == 2, "tabs that may not be moved keep their places: \(names(tabs.viewControllers))")
    tabs.customizableViewControllers = nil
    check(list.navigationItem.rightBarButtonItem == nil, "with none to move there is no Edit button (system)")

    // Room for all.
    tabs.selectedIndex = 6
    window.frame.size.width = 1000
    finishChanges()
    check(tabs.tabBar.items?.count == 7 && pages[5].parent === tabs && pages[5].view.superview === tabs.view && names(more.viewControllers) == "More",
          "a wider window has the tab in the bar")
    check(pages[5].view.safeAreaInsets.bottom == tabs.tabBar.frame.height, "over which its safe area ends")
    window.isHidden = true
}

@available(iOS 18.0, macCatalyst 18.0, *)
private final class SidebarLog: NSObject, UITabBarControllerDelegate, UITabBarController.Sidebar.Delegate {
    var log: [String] = []
    func tabBarController(_ tabs: UITabBarController, shouldSelectTab tab: UITab) -> Bool { log.append("should \(tab.identifier)"); return true }
    func tabBarController(_ tabs: UITabBarController, didSelectTab selectedTab: UITab, previousTab: UITab?) {
        log.append("did \(selectedTab.identifier) from \(previousTab?.identifier ?? "-")")
    }
    func tabBarController(_ tabs: UITabBarController, sidebar: UITabBarController.Sidebar, itemFor request: UITabSidebarItem.Request) -> UITabSidebarItem {
        log.append("item \(request.__tab?.identifier ?? request.__action?.title ?? "-")")
        return UITabSidebarItem._compatItem(from: request)
    }
    func tabBarController(_ tabs: UITabBarController, sidebarVisibilityWillChange sidebar: UITabBarController.Sidebar, animator: any UITabBarController.Sidebar.Animating) {
        log.append("visibility \(sidebar.isHidden)")
        animator.addCompletion { self.log.append("completion") }
        animator.addAnimations { self.log.append("animations") }
    }
    func take() -> [String] { defer { log = [] }; return log }
}

/// Which child a chosen group selects, as observed on Mac Catalyst 27.0.
@MainActor func runTabGroupDefaultTests() {
    guard #available(iOS 18.0, macCatalyst 18.0, *) else { return }
    for (named, expected) in [(nil, "X"), ("Y", "Y"), ("none of them", "X")] as [(String?, String)] {
        func tab(_ name: String) -> UITab { UITab(title: name, image: nil, identifier: name) { _ in page(name) } }
        let a = tab("A"), last = tab("Z")
        let group = UITabGroup(title: "G", image: nil, identifier: "G", children: [tab("X"), tab("Y"), last]) { _ in page("G") }
        group.defaultChildIdentifier = named
        let tabs = UITabBarController(tabs: [a, group])
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 700))
        window.rootViewController = tabs
        window.makeKeyAndVisible()
        check(group.selectedChild == nil, "no child is selected before the group is chosen (system)")
        tabs.selectedTab = group
        check(tabs.selectedTab?.identifier == expected && group.selectedChild?.identifier == expected,
              "a chosen group selects its default child, or its first: \(tabs.selectedTab?.identifier ?? "none") for \(named ?? "nil") (system)")
        group.selectedChild = last
        tabs.selectedTab = a
        tabs.selectedTab = group
        check(tabs.selectedTab === last, "and later the child selected last (system)")
        group.selectedChild = nil
        tabs.selectedTab = a
        check(tabs._compatUserSelect(1) && tabs.selectedTab?.identifier == expected, "the user's choice of the group in the bar does the same")
        window.isHidden = true
    }
}

@MainActor func runTabSidebarTests() {
    runTabGroupDefaultTests()
    guard #available(iOS 18.0, macCatalyst 18.0, *) else { return }
    func tab(_ name: String) -> UITab { UITab(title: name, image: nil, identifier: name) { _ in page(name) } }
    let a = tab("A"), c = tab("C"), hidden = tab("H"), g1 = tab("G1"), g2 = tab("G2"), log = SidebarLog()
    hidden.isHidden = true
    var acted = 0
    let group = UITabGroup(title: "G", image: nil, identifier: "G", children: [g1, g2]) { _ in page("G") }
    group.sidebarActions = [UIAction(title: "Act") { _ in acted += 1 }]
    let tabs = UITabBarController(tabs: [a, group, c, hidden])
    let sidebar = tabs.sidebar
    sidebar.delegate = log
    if #available(iOS 27.0, macCatalyst 27.0, *) { check(!sidebar.isAvailable, "no sidebar without a window (system)") }
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 1000, height: 700))
    window.rootViewController = tabs
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    if #available(iOS 27.0, macCatalyst 27.0, *) { check(sidebar.isAvailable, "one in a wide window (system)") }
    let first = a.viewController!
    check(tabs.tabBar.window == nil && !tabs.tabBar.isHidden && first.view.frame == window.bounds && first.view.safeAreaInsets.left == 286 && first.view.safeAreaInsets.bottom == 0,
          "the sidebar takes the bar's place, over the content (system): \(first.view.safeAreaInsets)")
    guard let list = find(UICollectionView.self, in: tabs.view) else { check(false, "the sidebar is a list"); return }
    check(list.convert(list.bounds, to: window).minX == 0 && list.frame.width == 286, "it is 286 points wide at the leading edge (system)")
    let asked = log.take()
    check(["A", "C", "G", "G1", "G2", "Act"].allSatisfy { asked.contains("item \($0)") } && !asked.contains("item H"), "the delegate makes an item for each row (system): \(asked)")
    check(asked.filter { $0 == "item A" || $0 == "item C" || $0 == "item G" || $0 == "item G1" }.prefix(4) == ["item A", "item C", "item G", "item G1"],
          "the tabs outside groups come first (system)")
    check(list.numberOfItems(inSection: 0) == 6 && list.indexPathsForSelectedItems == [IndexPath(item: 0, section: 0)], "the selected tab's row is selected")
    sidebar.reconfigureItem(for: c)
    check(log.take() == ["item C"], "an item is asked for again (system)")

    tabs.delegate = log
    list.delegate?.collectionView?(list, didSelectItemAt: IndexPath(item: 4, section: 0))
    check(log.take() == ["should G2", "did G2 from A"] && tabs.selectedTab === g2 && group.selectedChild === g2 && tabs.selectedIndex == 1,
          "a row in a group selects the tab in its group (system)")
    check(group.viewController!.view.superview === tabs.view, "and shows the group's controller (system)")
    tabs.selectedTab = c
    check(log.take() == ["did C from G2"] && tabs.selectedIndex == 2, "the program's choice is told and not asked (system)")
    check(list.indexPathsForSelectedItems == [IndexPath(item: 1, section: 0)], "its row is selected: \(list.indexPathsForSelectedItems ?? [])")
    list.delegate?.collectionView?(list, didSelectItemAt: IndexPath(item: 5, section: 0))
    check(acted == 1 && tabs.selectedTab === c, "an action's row performs it")
    list.delegate?.collectionView?(list, didSelectItemAt: IndexPath(item: 2, section: 0))
    check(list.numberOfItems(inSection: 0) == 3, "a group's row hides its tabs")

    _ = log.take()
    let parts = tabs.view.subviews.count
    sidebar.isHidden = true
    check(tabs.view.subviews.count == parts + 1, "the bar takes the sidebar's place, whose picture slides away: \(parts) \(tabs.view.subviews.count)")
    check(log.take() == ["visibility true", "animations", "completion"], "the delegate hears of the sidebar's hiding (system)")
    window.layoutIfNeeded()
    check(tabs.tabBar.window === window && c.viewController!.view.safeAreaInsets.left == 0 && list.window == nil, "the bar is back")
    check(c.viewController!.view.safeAreaInsets.bottom == tabs.tabBar.frame.height, "and the content ends over it")
    sidebar.isHidden = false
    check(tabs.tabBar.window == nil, "and gone again")
    tabs.tabBar.isHidden = true
    sidebar.isHidden = true
    window.layoutIfNeeded()
    check(tabs.tabBar.isHidden && c.viewController!.view.safeAreaInsets.bottom == 0, "a bar the program hid stays so when the sidebar goes (system)")
    tabs.tabBar.isHidden = false
    sidebar.isHidden = false
    sidebar.preferredLayout = .overlap
    check(c.viewController!.view.safeAreaInsets.left == 0, "a sidebar over the content leaves its safe area")
    tabs.mode = .tabBar
    check(tabs.tabBar.window === window, "a controller that wants a tab bar has one (system)")
    tabs.mode = .automatic
    window.frame.size.width = 400
    window.layoutIfNeeded()
    check(tabs.tabBar.window === window, "as a narrow one does (system)")
    window.isHidden = true
}

/// The bars of a navigation controller beside the sidebar.
@MainActor func runSidebarBarTests() {
    guard #available(iOS 18.0, macCatalyst 18.0, *) else { return }
    var done: [String] = []
    func item(_ name: String) -> UIBarButtonItem { UIBarButtonItem(title: name, image: nil, primaryAction: UIAction(title: name) { _ in done.append(name) }, menu: nil) }
    let root = UIViewController(), lead = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 20))
    let search = UISearchController(searchResultsController: nil)
    root.navigationItem.leftBarButtonItems = [UIBarButtonItem(customView: lead), item("Leading item")]
    root.navigationItem.searchController = search
    root.navigationItem.preferredSearchBarPlacement = .stacked
    root.navigationItem.hidesSearchBarWhenScrolling = false
    root.toolbarItems = [item("Tool item")]
    let nav = UINavigationController(rootViewController: root)
    nav.navigationBar.prefersLargeTitles = true
    nav.isToolbarHidden = false
    let tabs = UITabBarController(tabs: [UITab(title: "A", image: nil, identifier: "A") { _ in nav }, UITab(title: "B", image: nil, identifier: "B") { _ in page("B") }])
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 1000, height: 700))
    window.rootViewController = tabs
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    let bar = nav.navigationBar
    check(bar.frame == CGRect(x: 0, y: 0, width: 1000, height: 160), "the bar goes under the sidebar (system): \(bar.frame)")
    check(lead.frame.minX >= 286 && lead.frame.minX < 310, "and its leading item is beside it (system): \(lead.frame)")
    check(window.hitTest(CGPoint(x: lead.frame.midX, y: 27), with: nil) === lead, "where a touch finds it")
    check(search.searchBar.convert(search.searchBar.bounds, to: window) == CGRect(x: 286, y: 106, width: 714, height: 54), "as is the search bar: \(search.searchBar.convert(search.searchBar.bounds, to: window))")
    func tap(_ x: CGFloat, _ y: CGFloat, at time: TimeInterval) { Finger(window, x, y, at: time).up(at: time + 0.05) }
    tap(lead.frame.maxX + 25, 27, at: 920_000)
    tap(310, 680, at: 920_001)
    check(done == ["Leading item", "Tool item"], "and the drawn items of both bars (system): \(done)")
    bar.largeTitleTextAttributes = [.foregroundColor: UIColor.red]
    root.navigationItem.title = "Large"
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    func red() -> [Int] {
        let image = UIGraphicsImageRenderer(size: bar.bounds.size, format: format).image { _ in bar.draw(bar.bounds) }
        return (0..<1000).filter { x in (54..<106).contains { let dot = pixel(image, x, $0); return dot[0] > 200 && dot[1] < 100 } }
    }
    let beside = red()
    check((beside.first ?? 0) >= 306 && (beside.first ?? 0) < 316, "the large title starts there too (system): \(beside.first ?? -1)")
    tabs.sidebar.isHidden = true
    window.layoutIfNeeded()
    check(lead.frame.minX < 30 && (red().first ?? 1000) < 30, "they are at the edge once the sidebar is gone (system): \(lead.frame)")
    window.isHidden = true
}

/// A tab bar the program hides itself.
@MainActor func runHiddenTabBarTests() {
    let pages = [page("0"), page("1")], tabs = UITabBarController()
    tabs.viewControllers = pages
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 700))
    window.rootViewController = tabs
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    let bar = tabs.tabBar
    check(pages[0].view.safeAreaInsets.bottom == bar.frame.height, "the content ends over the bar")
    bar.isHidden = true
    window.layoutIfNeeded()
    check(bar.isHidden && !tabs.isTabBarHidden && pages[0].view.safeAreaInsets.bottom == 0, "a bar the program hides gives no inset (system)")
    tabs.selectedIndex = 1
    window.layoutIfNeeded()
    check(bar.isHidden && pages[1].view.safeAreaInsets.bottom == 0, "it stays hidden over another tab (system)")
    window.frame.size.height = 600
    window.layoutIfNeeded()
    check(bar.isHidden && pages[1].view.safeAreaInsets.bottom == 0, "and at another size (system)")
    if #available(iOS 18.0, macCatalyst 18.0, *) {
        tabs.isTabBarHidden = false
        check(bar.isHidden, "a controller that says it is not hidden already leaves it (system)")
        tabs.isTabBarHidden = true
        tabs.isTabBarHidden = false
        window.layoutIfNeeded()
        check(!bar.isHidden && pages[1].view.safeAreaInsets.bottom == bar.frame.height, "and shows it after hiding it (system)")
        let unloaded = UITabBarController()
        unloaded.viewControllers = [page("0")]
        _ = unloaded.tabBar
        unloaded.isTabBarHidden = true
        check(unloaded.tabBar.isHidden && unloaded.view.window == nil, "the bar is hidden before it is on screen")
    }
    window.isHidden = true
}

@MainActor private func find<V: UIView>(_ type: V.Type, in view: UIView) -> V? {
    if let view = view as? V { return view }
    for each in view.subviews { if let found = find(type, in: each) { return found } }
    return nil
}
