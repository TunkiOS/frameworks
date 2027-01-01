import Foundation
import UIKit

// Bars and navigation. Results marked "system" were read from the system's UIKit on Mac Catalyst 27.0
// by black-box programs, with no window.

final class BarWatcher: NSObject, UINavigationBarDelegate, UITabBarDelegate {
    var log: [String] = []
    var allowPop = true
    func navigationBar(_ navigationBar: UINavigationBar, shouldPush item: UINavigationItem) -> Bool { log.append("shouldPush \(item.title ?? "")"); return true }
    func navigationBar(_ navigationBar: UINavigationBar, didPush item: UINavigationItem) { log.append("didPush \(item.title ?? "")") }
    func navigationBar(_ navigationBar: UINavigationBar, shouldPop item: UINavigationItem) -> Bool { log.append("shouldPop \(item.title ?? "")"); return allowPop }
    func navigationBar(_ navigationBar: UINavigationBar, didPop item: UINavigationItem) { log.append("didPop \(item.title ?? "")") }
    func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) { log.append("select \(item.title ?? "")") }
    func tabBar(_ tabBar: UITabBar, willBeginCustomizing items: [UITabBarItem]) { log.append("willBegin \(items.count)") }
    func tabBar(_ tabBar: UITabBar, willEndCustomizing items: [UITabBarItem], changed: Bool) { log.append("willEnd \(changed)") }
    func tabBar(_ tabBar: UITabBar, didEndCustomizing items: [UITabBarItem], changed: Bool) { log.append("didEnd \(changed)") }
    func take() -> [String] { defer { log = [] }; return log }
}

final class BarActionTarget: NSObject {
    var hits = 0
    @objc func fire(_ sender: Any?) { hits += 1 }
}

func runBarTests() {
    runBarItemTests()
    runAppearanceTests()
    runNavigationItemTests()
    runNavigationBarTests()
    runToolbarAndTabBarTests()
    runBarControllerTests()
}

func runBarItemTests() {
    let item = UIBarButtonItem()
    check(item.isEnabled && item.title == nil && item.style == .plain && item.width == 0, "a fresh item's defaults (system)")
    check(!item.isHidden && !item.isSelected && item.possibleTitles == nil, "not hidden or selected (system)")
    if #available(iOS 26.0, macCatalyst 26.0, *) {
        check(UIBarButtonItem(barButtonSystemItem: .done, target: nil, action: nil).style == .prominent, "Done is prominent (system)")
        check(UIBarButtonItem(barButtonSystemItem: .save, target: nil, action: nil).style == .prominent, "Save is prominent (system)")
    }
    let add = UIBarButtonItem(barButtonSystemItem: .add, target: nil, action: nil)
    check(add.style == .plain && add.title == nil, "other system items are plain with no title (system)")
    check(UIBarButtonItem.fixedSpace(12).width == 12 && UIBarButtonItem.flexibleSpace().width == 0, "space widths (system)")

    item.setTitleTextAttributes([.kern: 1], for: .normal)
    check(item.titleTextAttributes(for: .normal) != nil && item.titleTextAttributes(for: .highlighted) == nil, "attributes per state, no fallback (system)")
    let image = UIImage()
    item.setBackgroundImage(image, for: .normal, barMetrics: .default)
    check(item.backgroundImage(for: .normal, style: .plain, barMetrics: .default) === image, "the plain style's background (system)")
    check(item.backgroundImage(for: .normal, barMetrics: .compact) == nil, "backgrounds per metrics (system)")
    item.setTitlePositionAdjustment(UIOffset(horizontal: 2, vertical: 3), for: .default)
    check(item.titlePositionAdjustment(for: .default).vertical == 3 && item.titlePositionAdjustment(for: .compact).vertical == 0,
          "title adjustments per metrics, zero by default (system)")

    let a = UIBarButtonItem(), b = UIBarButtonItem()
    let first = UIBarButtonItemGroup(barButtonItems: [a, b], representativeItem: nil)
    check(a.buttonGroup === first && !first.isDisplayingRepresentativeItem && !first.alwaysAvailable, "items know their group (system)")
    let second = UIBarButtonItemGroup(barButtonItems: [b], representativeItem: nil)
    check(b.buttonGroup === second && first.barButtonItems.count == 1, "an item moves to its new group (system)")
    check(a.creatingFixedGroup().barButtonItems.count == 1, "a fixed group of one (system)")

    let target = BarActionTarget()
    let fire = UIBarButtonItem(title: "Go", style: .plain, target: target, action: #selector(BarActionTarget.fire(_:)))
    check(fire._compatPerformFromSender(nil) && target.hits == 1, "the action goes to the target")
    fire.isEnabled = false
    check(!fire._compatPerformFromSender(nil) && target.hits == 1, "a disabled item does nothing")

    let tab = UITabBarItem(tabBarSystemItem: .more, tag: 3)
    check(tab.title == "More" && tab.tag == 3 && tab.badgeValue == nil && tab.badgeColor == nil, "the More system item (system)")
    check(UITabBarItem(tabBarSystemItem: .favorites, tag: 0).title == "Favorites", "the Favorites system item (system)")
    let selected = UIImage()
    check(UITabBarItem(title: "t", image: nil, selectedImage: selected).selectedImage === selected, "the selected image (system)")
}

func runAppearanceTests() {
    let plain = UIBarAppearance()
    check(plain.idiom == .pad && plain.backgroundColor == nil && plain.shadowColor != nil && plain.backgroundEffect != nil,
          "a fresh appearance has the default background, pad idiom (system)")
    check(UIBarAppearance(idiom: .phone).idiom == .phone, "the idiom given (system)")
    plain.configureWithOpaqueBackground()
    check(plain.backgroundColor != nil && plain.shadowColor != nil, "the opaque background (system)")
    plain.configureWithTransparentBackground()
    check(plain.backgroundColor == nil && plain.shadowColor == nil, "the transparent background (system)")

    let nav = UINavigationBarAppearance()
    check((nav.titleTextAttributes[.font] as? UIFont)?.pointSize == 17, "the title is 17 points (system)")
    check((nav.largeTitleTextAttributes[.font] as? UIFont)?.pointSize == 34, "the large title is 34 points (system)")
    check(nav.doneButtonAppearance === nav.prominentButtonAppearance, "done is prominent (system)")
    check(nav.buttonAppearance === nav.buttonAppearance, "the button appearance is kept, not copied on get (system)")
    let buttons = UIBarButtonItemAppearance()
    nav.buttonAppearance = buttons
    check(nav.buttonAppearance !== buttons, "setting keeps a copy (system)")
    nav.backgroundColor = .red
    let copy = nav.copy()
    check(copy !== nav && copy.backgroundColor == .red && copy.buttonAppearance !== nav.buttonAppearance, "a deep copy of the same class (system)")
    check(UINavigationBarAppearance(barAppearance: nav).backgroundColor == .red, "made from another (system)")

    let tab = UITabBarItemAppearance()
    check(tab.normal.badgeBackgroundColor == .systemRed && tab.normal.iconColor == nil, "a red badge, no icon color (system)")
    check((tab.normal.titleTextAttributes[.font] as? UIFont)?.pointSize == 10, "tab titles are 10 points (system)")
    let tabs = UITabBarAppearance()
    check(tabs.stackedItemPositioning == .automatic && tabs.stackedItemWidth == 0 && tabs.selectionIndicatorTintColor == nil,
          "tab bar appearance defaults (system)")
}

func runNavigationItemTests() {
    let item = UINavigationItem(title: "Inbox")
    check(item.title == "Inbox" && item.backButtonTitle == nil && item.backBarButtonItem == nil, "the title given (system)")
    check(item.leftBarButtonItems == nil && item.rightBarButtonItems == nil && item.leadingItemGroups.isEmpty, "no items (system)")
    check(item.backButtonDisplayMode == .default && item.largeTitleDisplayMode == .automatic, "display modes (system)")
    check(item.hidesSearchBarWhenScrolling && item.searchBarPlacement == .stacked && item.preferredSearchBarPlacement == .automatic,
          "search bar defaults (system)")
    if #available(iOS 26.0, macCatalyst 26.0, *) {
        check(item.searchBarPlacementAllowsToolbarIntegration && !item.searchBarPlacementAllowsExternalIntegration, "integration (system)")
    }
    let a = UIBarButtonItem(), b = UIBarButtonItem()
    item.leftBarButtonItems = [a, b]
    check(item.leftBarButtonItem === a && item.leadingItemGroups.isEmpty, "the first item; groups stay apart (system)")
    item.leftBarButtonItems = []
    check(item.leftBarButtonItems?.isEmpty == true && item.leftBarButtonItem == nil, "an empty list stays empty (system)")
    item.leftBarButtonItem = nil
    check(item.leftBarButtonItems == nil, "nil clears the list (system)")
    if #available(iOS 26.0, macCatalyst 26.0, *) {
        check(item.searchBarPlacementBarButtonItem === item.searchBarPlacementBarButtonItem, "one placement item (system)")
    }
    let look = UINavigationBarAppearance()
    item.standardAppearance = look
    check(item.standardAppearance !== look && item.compactAppearance == nil, "the item keeps a copy (system)")
}

func runNavigationBarTests() {
    let bar = UINavigationBar()
    check(bar.items?.isEmpty == true && bar.topItem == nil && bar.backItem == nil, "an empty bar (system)")
    check(bar.barStyle == .default && bar.isTranslucent && !bar.prefersLargeTitles && bar.barPosition == .top, "bar defaults (system)")
    check(bar.sizeThatFits(CGSize(width: 320, height: 10)) == CGSize(width: 320, height: 54), "54 points tall (system)")
    check(bar.compactAppearance == nil && bar.scrollEdgeAppearance == nil, "no compact or scroll edge look (system)")

    let watcher = BarWatcher()
    bar.delegate = watcher
    let one = UINavigationItem(title: "one"), two = UINavigationItem(title: "two"), three = UINavigationItem(title: "three")
    bar.pushItem(one, animated: false)
    bar.pushItem(two, animated: false)
    check(watcher.take() == ["shouldPush one", "didPush one", "shouldPush two", "didPush two"], "pushes ask and tell (system)")
    check(bar.topItem === two && bar.backItem === one, "top and back items (system)")
    bar.pushItem(three, animated: false)
    _ = watcher.take()
    watcher.allowPop = false
    check(bar.popItem(animated: false) === three && bar.items?.count == 3, "a refused pop still answers the top item (system)")
    watcher.allowPop = true
    check(bar._compatTapBackButton() && bar.topItem === two, "the back button pops")
    check(watcher.take() == ["shouldPop three", "shouldPop three", "didPop three"], "pops ask and tell (system)")
    _ = bar.popItem(animated: false); _ = bar.popItem(animated: false)
    check(bar.items?.isEmpty == true && bar.popItem(animated: false) == nil, "popping the root empties the bar (system)")

    bar.setBackgroundImage(UIImage(), for: .default)
    check(bar.backgroundImage(for: .any, barMetrics: .default) != nil && bar.backgroundImage(for: .top, barMetrics: .default) == nil,
          "backgrounds kept per position (system)")
    bar.setTitleVerticalPositionAdjustment(4, for: .compact)
    check(bar.titleVerticalPositionAdjustment(for: .compact) == 4 && bar.titleVerticalPositionAdjustment(for: .default) == 0, "per metrics (system)")
    let look = UINavigationBarAppearance()
    look.backgroundColor = .blue
    bar.standardAppearance = look
    check(bar.standardAppearance !== look && bar.standardAppearance.backgroundColor == .blue, "the bar keeps a copy (system)")
    bar.barTintColor = .red
    check(bar.standardAppearance.backgroundColor == .blue, "old values do not reach the appearance (system)")
}

func runToolbarAndTabBarTests() {
    let toolbar = UIToolbar()
    check(toolbar.items == nil && toolbar.barPosition == .bottom && toolbar.isTranslucent, "toolbar defaults (system)")
    check(toolbar.sizeThatFits(CGSize(width: 320, height: 0)).height == 44, "44 points tall (system)")
    toolbar.items = []
    check(toolbar.items?.isEmpty == true, "an empty list is kept (system)")
    let shadow = UIImage()
    toolbar.setShadowImage(shadow, forToolbarPosition: .any)
    check(toolbar.shadowImage(forToolbarPosition: .bottom) === shadow, "the shadow for any position serves the bottom (system)")

    let bar = UITabBar()
    check(bar.items == nil && bar.selectedItem == nil && !bar.isCustomizing && bar.itemPositioning == .automatic, "tab bar defaults (system)")
    check(bar.sizeThatFits(CGSize(width: 320, height: 0)).height == 64, "64 points tall (system)")
    let watcher = BarWatcher()
    bar.delegate = watcher
    let a = UITabBarItem(title: "a", image: nil, tag: 0), b = UITabBarItem(title: "b", image: nil, tag: 1)
    bar.items = [a, b]
    bar.selectedItem = a
    check(bar._compatSelectItem(b) && bar.selectedItem === b && watcher.take() == ["select b"], "a tap selects and tells")
    bar.items = [a]
    check(bar.selectedItem == nil, "removing the selected item clears the selection (system)")
    bar.beginCustomizingItems([a])
    check(bar.isCustomizing && watcher.take() == ["willBegin 1"], "customizing begins (system)")
    check(bar.endCustomizing(animated: false) && !bar.isCustomizing && watcher.take() == ["willEnd false", "didEnd false"], "and ends")
    check(!bar.endCustomizing(animated: false), "ending when not customizing")
}

func runBarControllerTests() {
    let a = page("a"), b = page("b")
    check(a.navigationItem.title == "a" && a.tabBarItem.title == "a", "items take the title (system)")
    a.title = "A"
    check(a.navigationItem.title == "A" && a.tabBarItem.title == "A", "and follow it (system)")
    a.navigationItem.title = "x"
    check(a.title == "A", "the item's title does not change the controller's (system)")
    check(a.toolbarItems == nil && !a.hidesBottomBarWhenPushed, "no toolbar items (system)")

    let nav = UINavigationController(rootViewController: a)
    check(nav.navigationBar.delegate === nav && nav.navigationBar.items?.count == 1, "the bar follows the stack (system)")
    nav.pushViewController(b, animated: false)
    check(nav.navigationBar.topItem === b.navigationItem && nav.navigationBar.backItem === a.navigationItem, "pushed (system)")
    check(nav.navigationBar._compatTapBackButton() && nav.topViewController === a && nav.navigationBar.items?.count == 1,
          "the back button pops the controller")
    nav.isNavigationBarHidden = true
    check(nav.navigationBar.isHidden, "hiding the bar hides the view (system)")
    nav.loadViewIfNeeded()
    check(nav.interactivePopGestureRecognizer?.isEnabled == true, "a pop gesture, once the view is loaded (system)")
    check(!nav.hidesBarsOnSwipe && nav.barHideOnSwipeGestureRecognizer.view == nil, "no swipe gesture in the view (system)")
    nav.show(b, sender: nil)
    check(nav.topViewController === b, "show pushes (system)")
    check(nav._compatInteractivePop() && nav.topViewController === a, "the interactive pop")
    check(!nav._compatInteractivePop(), "not past the root")

    let custom = UINavigationController(navigationBarClass: UINavigationBar.self, toolbarClass: nil)
    check(custom.viewControllers.isEmpty && custom.toolbar != nil, "an empty stack with bars (system)")

    let tabs = UITabBarController()
    // A phone's width: the main screen of Mac Catalyst is wide enough for every tab.
    tabs.view.frame = CGRect(x: 0, y: 0, width: 390, height: 844)
    check(tabs.tabBar.delegate === tabs && tabs.customizableViewControllers == nil, "the tab bar (system)")
    let pages = (0..<7).map { page("t\($0)") }
    tabs.viewControllers = pages
    check(tabs.customizableViewControllers?.count == 7, "all customizable (system)")
    check(tabs.moreNavigationController.parent == nil, "More is not a child (system)")
    check(tabs.tabBar.items?.count == 5 && tabs.tabBar.items?.last === tabs.moreNavigationController.tabBarItem,
          "four tabs and More on a compact width")
    check(tabs.tabBar.selectedItem === pages[0].tabBarItem, "the first tab's item is selected")
    tabs.selectedIndex = 6
    check(tabs.tabBar.selectedItem === tabs.moreNavigationController.tabBarItem, "a tab past the fourth selects More")
    tabs.tabBar(tabs.tabBar, didSelect: pages[1].tabBarItem)
    check(tabs.selectedIndex == 1, "tapping an item selects its tab")
}
