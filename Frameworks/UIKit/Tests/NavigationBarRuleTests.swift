import Foundation
import UIKit

// What the navigation bar of a navigation controller does to the content under it as the large title comes and goes, where a
// search bar goes in a compact width, and what the More list tells its delegate. "(system)" marks what was observed on Mac
// Catalyst 27.0.

private final class Compact: UINavigationController {
    override var traitCollection: UITraitCollection {
        UITraitCollection(traitsFrom: [super.traitCollection, UITraitCollection(horizontalSizeClass: .compact)])
    }
}

private final class Heard: NSObject, UIScrollViewDelegate, UITabBarControllerDelegate {
    var offsets: [CGFloat] = [], listed: [String] = []
    func scrollViewDidScroll(_ scrollView: UIScrollView) { offsets.append(scrollView.contentOffset.y) }
    func tabBarController(_ tabs: UITabBarController, willBeginCustomizing controllers: [UIViewController]) { listed = controllers.map { $0.title! } }
}

@MainActor private func show(_ controller: UIViewController, width: CGFloat = 800) -> UIWindow {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: width, height: 700))
    window.rootViewController = controller
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    return window
}

@MainActor func runLargeTitleShiftTests() {
    let scroll = UIScrollView(frame: CGRect(x: 0, y: 0, width: 100, height: 100)), page = UIViewController(), heard = Heard()
    scroll.contentSize = CGSize(width: 100, height: 3000)
    page.view = scroll
    page.title = "Large"
    let nav = UINavigationController(rootViewController: page)
    nav.navigationBar.prefersLargeTitles = true
    let window = show(nav)
    defer { window.isHidden = true }
    let bar = nav.navigationBar
    check(bar.frame.height == 106 && scroll.contentOffset.y == -106, "a large title over content at its top")
    scroll.delegate = heard
    scroll.contentOffset.y = -54
    check(bar.frame.height == 54 && scroll.adjustedContentInset.top == 54 && scroll.contentOffset.y == -2,
          "as the title goes the content goes up with the bar's edge (system): \(scroll.contentOffset.y)")
    check(heard.offsets == [-54, -2], "the delegate hears of both (system): \(heard.offsets)")
    scroll.contentOffset.y = -106
    check(scroll.contentOffset.y == -158, "whatever distance it is set to (system): \(scroll.contentOffset.y)")
    scroll.contentOffset.y = 300
    check(scroll.contentOffset.y == 352, "either way (system): \(scroll.contentOffset.y)")
    scroll.contentOffset.y = 300
    check(scroll.contentOffset.y == 300, "no shift while the title stays away (system)")
    scroll.contentOffset.y = -55
    check(bar.frame.height == 106 && scroll.contentOffset.y == -107, "it comes down with the title (system): \(scroll.contentOffset.y)")
}

@MainActor func runCompactSearchTests() {
    func place(_ preferred: UINavigationItem.SearchBarPlacement, toolbar: Bool = false, _ set: (UIViewController) -> Void = { _ in }) -> (UINavigationItem.SearchBarPlacement, UISearchBar, Compact, UIWindow) {
        let page = UIViewController(), search = UISearchController(searchResultsController: nil)
        page.title = "T"
        page.navigationItem.searchController = search
        page.navigationItem.preferredSearchBarPlacement = preferred
        set(page)
        let nav = Compact(rootViewController: page), window = show(nav, width: 390)
        nav.setToolbarHidden(!toolbar, animated: false)
        window.layoutIfNeeded()
        return (page.navigationItem.searchBarPlacement, search.searchBar, nav, window)
    }
    var (placement, search, nav, window) = place(.automatic)
    check(placement == .stacked && search.convert(search.bounds, to: nav.navigationBar).minY >= 54, "by itself it is under the title (system)")
    window.isHidden = true
    guard #available(iOS 26.0, macCatalyst 26.0, *) else { return }
    (placement, search, nav, window) = place(.integrated)
    check(placement == .integrated && search.isDescendant(of: nav.navigationBar) && search.convert(search.bounds, to: nav.navigationBar).midY < 54,
          "an integrated one is in the row (system)")
    window.isHidden = true
    (placement, search, nav, window) = place(.integratedCentered)
    check(placement == .stacked, "a centered one is not (system)")
    window.isHidden = true

    // A toolbar that shows takes it, where the program says or at the end.
    let one = UIBarButtonItem(title: "one", style: .plain, target: nil, action: nil)
    (placement, search, nav, window) = place(.integrated, toolbar: true) { $0.toolbarItems = [one] }
    check(search.isDescendant(of: nav.toolbar) && nav.toolbar.items?.count == 2 && nav.toolbar.items?.first === one, "in a toolbar that shows, after the items")
    nav.topViewController?.navigationItem.searchBarPlacementAllowsToolbarIntegration = false
    window.layoutIfNeeded()
    check(search.isDescendant(of: nav.navigationBar) && nav.toolbar.items?.count == 1, "unless the program does not allow it")
    window.isHidden = true
    (placement, search, nav, window) = place(.integrated, toolbar: true) { page in page.toolbarItems = [page.navigationItem.searchBarPlacementBarButtonItem, one] }
    check(search.isDescendant(of: nav.toolbar) && nav.toolbar.items?.count == 2 && nav.toolbar.items?.last === one, "or in the place the program has for it")
    window.isHidden = true
}

@MainActor func runMoreListOrderTests() {
    let pages = ["a", "b", "c", "d", "e", "f", "g"].map { name in let page = UIViewController(); page.title = name; page.tabBarItem.title = name; return page }
    let tabs = UITabBarController(), heard = Heard()
    tabs.viewControllers = pages
    tabs.delegate = heard
    tabs.customizableViewControllers = [pages[5], pages[0], pages[4], pages[1]]
    let window = show(tabs, width: 400)
    defer { window.isHidden = true }
    tabs.selectedViewController = tabs.moreNavigationController
    window.layoutIfNeeded()
    guard let list = tabs.moreNavigationController.viewControllers.first as? UITableViewController else { return check(false, "the list is a table") }
    _ = list.navigationItem.rightBarButtonItem?._compatPerformFromSender(nil)
    check(heard.listed == ["a", "b", "c", "d", "e", "f", "g"], "the delegate hears of every tab (system): \(heard.listed)")
    list.tableView.layoutIfNeeded()
    let rows = (0..<list.tableView.numberOfRows(inSection: 0)).map { list.tableView(list.tableView, cellForRowAt: IndexPath(row: $0, section: 0)).textLabel?.text ?? "-" }
    check(rows == ["a", "b", "e", "f"], "those that may be moved are in the tabs' order (system): \(rows)")
    check(tabs.customizableViewControllers?.map { $0.title! } == ["f", "a", "e", "b"], "and read back as the program gave them (system)")
}
