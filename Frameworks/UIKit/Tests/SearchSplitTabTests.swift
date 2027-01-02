import Foundation
import UIKit

// Search, split view and tabs. Results marked "system" were read from the system's UIKit on Mac
// Catalyst 27.0 by black-box programs, with no window.

final class SearchWatcher: NSObject, UISearchBarDelegate, UISearchControllerDelegate, UISearchResultsUpdating {
    var log: [String] = []
    var presents = false
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) { log.append("textDidChange") }
    func searchBar(_ searchBar: UISearchBar, selectedScopeButtonIndexDidChange selectedScope: Int) { log.append("scope") }
    func updateSearchResults(for searchController: UISearchController) { log.append("update \(searchController.searchBar.text ?? "")") }
    func take() -> [String] { defer { log = [] }; return log }
}

final class PresentingSearchWatcher: NSObject, UISearchControllerDelegate {
    var log: [String] = []
    func presentSearchController(_ searchController: UISearchController) { log.append("present") }
}

final class TabWatcher: NSObject, UITabBarControllerDelegate {
    var log: [String] = []
    var allow = true
    func tabBarController(_ tabBarController: UITabBarController, shouldSelectTab tab: UITab) -> Bool {
        log.append("should \(tab.identifier)")
        return allow
    }
    func tabBarController(_ tabBarController: UITabBarController, didSelectTab selectedTab: UITab, previousTab: UITab?) {
        log.append("did \(selectedTab.identifier) from \(previousTab?.identifier ?? "-")")
    }
}

func runSearchSplitTabTests() {
    runSearchBarTests()
    runSearchControllerTests()
    runSplitViewControllerTests()
    runTabTests()
}

func runSearchBarTests() {
    let bar = UISearchBar()
    check(bar.text == "" && bar.placeholder == nil && bar.prompt == nil, "a fresh search bar's text (system)")
    check(!bar.showsCancelButton && !bar.showsBookmarkButton && !bar.showsSearchResultsButton && !bar.showsScopeBar,
          "no buttons and no scope bar at first (system)")
    check(bar.searchBarStyle == .default && bar.barStyle == .default && bar.isTranslucent && bar.barPosition == .top,
          "styles, translucency and position (system)")
    check(bar.scopeButtonTitles == nil && bar.selectedScopeButtonIndex == 0, "no scope buttons (system)")
    bar.text = nil
    check(bar.text == "", "nil text reads back empty (system)")

    check(bar.sizeThatFits(CGSize(width: 320, height: 0)).height == 54, "the plain height (system)")
    bar.scopeButtonTitles = ["A", "B"]
    bar.showsScopeBar = true
    check(bar.sizeThatFits(CGSize(width: 320, height: 0)).height == 101, "the height with a scope bar (system)")
    bar.prompt = "p"
    check(bar.sizeThatFits(CGSize(width: 320, height: 0)).height == 135, "the height with a prompt as well (system)")

    let watcher = SearchWatcher()
    bar.delegate = watcher
    bar.text = "abc"
    bar.selectedScopeButtonIndex = 5
    check(watcher.take().isEmpty, "code's changes do not reach the delegate (system)")
    check(bar.selectedScopeButtonIndex == 5, "a scope index past the buttons is kept (system)")

    let image = UIImage()
    check(bar.image(for: .search, state: .normal) == nil, "no icon image at first (system)")
    bar.setImage(image, for: .clear, state: .normal)
    check(bar.image(for: .clear, state: .normal) === image && bar.image(for: .search, state: .normal) == nil, "icon images per icon (system)")
    check(bar.image(for: .clear, state: .highlighted) === image, "the clear icon's normal image serves highlighted (system)")
    bar.setImage(image, for: .search, state: .normal)
    check(bar.image(for: .search, state: .highlighted) == nil, "other icons have no highlighted fallback (system)")

    bar.setPositionAdjustment(UIOffset(horizontal: 3, vertical: 4), for: .bookmark)
    check(bar.positionAdjustment(for: .bookmark).horizontal == 3 && bar.positionAdjustment(for: .search).horizontal == 0,
          "position adjustments per icon (system)")
    bar.setScopeBarButtonTitleTextAttributes([.kern: 1], for: .normal)
    check(bar.scopeBarButtonTitleTextAttributes(for: .normal) != nil && bar.scopeBarButtonTitleTextAttributes(for: .selected) == nil,
          "scope title attributes per state")
}

func runSearchControllerTests() {
    let search = UISearchController(searchResultsController: nil)
    check(!search.isActive && search.searchResultsController == nil, "inactive with no results controller (system)")
    check(!search.obscuresBackgroundDuringPresentation && !search.dimsBackgroundDuringPresentation
          && !search.hidesNavigationBarDuringPresentation, "nothing dimmed or hidden (system)")
    check(!search.automaticallyShowsCancelButton && !search.automaticallyShowsScopeBar
          && search.automaticallyShowsSearchResultsController && !search.showsSearchResultsController,
          "what shows by itself (system)")
    check(search.searchBar.delegate == nil && search.modalPresentationStyle == .custom && search.scopeBarActivation == .manual,
          "the search bar's delegate, presentation style and scope activation (system)")

    let results = UIViewController()
    let withResults = UISearchController(searchResultsController: results)
    check(withResults.searchResultsController === results && results.parent == nil, "the results controller is not a child (system)")

    let watcher = SearchWatcher()
    search.searchResultsUpdater = watcher
    search.searchBar.text = "abc"
    check(watcher.take() == ["update abc"], "code's text changes reach the updater (system)")
    search.isActive = false
    check(search.searchBar.text == "" && watcher.take() == ["update "], "setting inactive clears the text (system)")

    let presenter = PresentingSearchWatcher()
    search.delegate = presenter
    search.isActive = true
    check(presenter.log == ["present"] && !search.isActive, "the delegate presents, and the search is not active yet (system)")
    search.delegate = nil
    search.isActive = true
    check(!search.isActive, "with no window the search does not start (system)")
}

func runSplitViewControllerTests() {
    let split = UISplitViewController()
    check(split.style == .unspecified && split.viewControllers.isEmpty && !split.isCollapsed, "a classic split view (system)")
    check(split.preferredDisplayMode == .automatic && split.displayMode == .secondaryOnly && split.presentsWithGesture,
          "display modes and the gesture (system)")
    let automatic = UISplitViewController.automaticDimension
    check(split.preferredPrimaryColumnWidthFraction == automatic && split.preferredPrimaryColumnWidth == automatic
          && split.minimumPrimaryColumnWidth == automatic && split.maximumPrimaryColumnWidth == automatic,
          "automatic widths (system)")
    check(split.primaryColumnWidth > 0 && split.primaryEdge == .leading && split.primaryBackgroundStyle == .sidebar,
          "the primary column (system)")
    let button = split.displayModeButtonItem
    check(button.target == nil && button.action == nil && split.displayModeButtonItem !== button,
          "a new display mode item each time, with no target (system)")

    let primary = UIViewController(), secondary = UIViewController()
    split.viewControllers = [primary, secondary]
    check(split.viewControllers.count == 2 && primary.parent == nil, "with no window the controllers are not children yet (system)")
    check(split.viewControllers[0] === primary && split.viewControllers[1] === secondary
          && raisesInChild { _ = split.viewController(for: .primary) }, "the classic controllers, which are in no named column (system)")

    let columns = UISplitViewController(style: .doubleColumn)
    let list = UIViewController()
    columns.setViewController(list, for: .primary)
    check(columns.style == .doubleColumn && columns.viewController(for: .primary) === list, "the column keeps the controller given")
    check(columns.viewControllers == [list] && list.parent == nil && list.navigationController == nil,
          "and lists it, in no navigation controller before it is laid out (system)")
    check(columns.preferredSplitBehavior == .automatic && columns.splitBehavior == .tile && columns.displayModeButtonVisibility == .automatic,
          "column-style behaviors")
    if #available(iOS 26.0, macCatalyst 26.0, *) {
        columns.hide(.primary)
        check(!columns.isShowing(.primary), "a hidden column is not showing")
        columns.show(.primary)
        check(columns.isShowing(.primary), "a shown column is showing")
    }
}

func runTabTests() {
    let first = UIViewController(), second = UIViewController()
    let tabA = UITab(title: "A", image: nil, identifier: "a") { _ in first }
    let tabB = UITab(title: "B", image: nil, identifier: "b") { _ in second }
    check(tabA.viewController === first && first.tab === tabA, "the provider makes the controller (system)")
    check(!tabA.isHidden && !tabA.allowsHiding && tabA.preferredPlacement == .automatic && tabA.parent == nil && tabA.badgeValue == nil,
          "a fresh tab (system)")

    let controller = UITabBarController(tabs: [tabA, tabB])
    check(controller.viewControllers == nil && controller.selectedTab === tabA, "tabs leave the controller list empty (system)")
    check(controller.tab(forIdentifier: "b") === tabB && controller.tab(forIdentifier: "c") == nil, "tabs by identifier (system)")
    check(controller.tabBar.items?.map { $0.title ?? "" } == ["A", "B"], "the bar shows the tabs' titles (system)")
    check(controller.mode == .automatic && !controller.isTabBarHidden, "mode and the bar (system)")
    check(tabA.tabBarController === controller, "a tab knows its controller")

    let watcher = TabWatcher()
    controller.delegate = watcher
    check(controller._compatUserSelect(1) && controller.selectedTab === tabB, "the user selects a tab")
    check(watcher.log == ["should b", "did b from a"], "the delegate hears about tabs")
    watcher.allow = false
    check(!controller._compatUserSelect(0) && controller.selectedTab === tabB, "the delegate may refuse a tab")

    tabA.title = "AA"
    check(controller.tabBar.items?.first?.title == "AA", "the bar follows a tab's title")
    tabA.isHidden = true
    check(controller.tabBar.items?.count == 1 && controller.selectedTab === tabB, "a hidden tab leaves the bar")
    controller.selectedTab = tabA
    // Corrected to what was observed on Mac Catalyst 27.0 (runHiddenTabTests).
    check(controller.selectedTab === tabA, "a hidden tab can be selected in code (system)")

    let plain = UITabBarController()
    plain.viewControllers = [UIViewController()]
    check(plain.tabs.isEmpty, "a controller list leaves the tabs empty (system)")

    let child1 = UITab(title: "1", image: nil, identifier: "1", viewControllerProvider: nil)
    let child2 = UITab(title: "2", image: nil, identifier: "2", viewControllerProvider: nil)
    let group = UITabGroup(title: "G", image: nil, identifier: "g", children: [child1, child2], viewControllerProvider: nil)
    check(child1.parent === group && group.selectedChild == nil && group.displayOrderIdentifiers.isEmpty,
          "a group's children and selection (system)")
    check(group.tab(forIdentifier: "2") === child2, "a group finds a child")
    group.displayOrderIdentifiers = ["2"]
    check(group.displayOrder.map(\.identifier) == ["2", "1"], "the display order puts the named ones first")
    group.selectedChild = tabA
    check(group.selectedChild == nil, "a tab that is not a child is not selected")
    group.children = [child2]
    check(child1.parent == nil && child2.parent === group, "a child that leaves loses its parent")
}
