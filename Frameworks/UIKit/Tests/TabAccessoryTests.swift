import Foundation
import UIKit

// The accessory, the content guide, the prominent tab, the tabs of a compact width and the shrinking bar of a tab bar
// controller. "(system)" marks what was read in a window on Mac Catalyst 27.0.

@MainActor private func shown(_ tabs: UITabBarController, width: CGFloat = 390, height: CGFloat = 800) -> UIWindow {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: width, height: height))
    window.rootViewController = tabs
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    return window
}

private func settle(_ time: TimeInterval = 0.6) { RunLoop.main.run(until: Date(timeIntervalSinceNow: time)) }

/// Where a bar has an item.
@MainActor private func spot(_ item: UITabBarItem?, in view: UIView) -> CGRect { item?.frame(in: view) ?? .null }

/// A view that says how large it wants to be, and what it was asked.
private final class Sized: UIView {
    var wants = CGSize(width: 300, height: 20)
    var asked: CGSize?
    override func sizeThatFits(_ size: CGSize) -> CGSize { asked = size; return wants }
}

@MainActor private func makeTabs(_ names: [String]) -> UITabBarController {
    UITabBarController(tabs: names.map { name in UITab(title: name, image: nil, identifier: name) { _ in page(name) } })
}

@MainActor func runTabAccessoryTests() {
    guard #available(iOS 26.0, macCatalyst 26.0, *) else { return }
    let tabs = makeTabs(["a", "b"])
    check(tabs.bottomAccessory == nil && tabs.tabBarMinimizeBehavior == .automatic && tabs.customizationIdentifier == nil, "no accessory at first (system)")
    check(tabs.isViewLoaded, "the view is loaded as the controller is made (system)")
    let guide = tabs.contentLayoutGuide
    check(tabs.isViewLoaded && guide.owningView === tabs.view && tabs.view.layoutGuides.contains(guide) && guide === tabs.contentLayoutGuide,
          "the content guide is the view's (system)")
    check(guide.identifier == "UITabBarController.contentLayoutGuide", "it has a name (system): \(guide.identifier)")
    tabs.customizationIdentifier = "mine"
    check(tabs.customizationIdentifier == "mine", "a customization identifier is kept (system)")

    let window = shown(tabs), top = tabs.view.safeAreaInsets.top, bar = tabs.tabBar
    check(guide.layoutFrame == CGRect(x: 0, y: top, width: 390, height: 800 - top - 64), "the guide is around what the bar leaves (system): \(guide.layoutFrame)")

    // A view held by the guide.
    let held = UIView()
    held.translatesAutoresizingMaskIntoConstraints = false
    tabs.view.addSubview(held)
    NSLayoutConstraint.activate([held.topAnchor.constraint(equalTo: guide.topAnchor), held.bottomAnchor.constraint(equalTo: guide.bottomAnchor),
                                 held.leadingAnchor.constraint(equalTo: guide.leadingAnchor), held.trailingAnchor.constraint(equalTo: guide.trailingAnchor)])
    window.layoutIfNeeded()
    check(held.frame == guide.layoutFrame, "a view can be held to it: \(held.frame)")

    let content = UIView(), accessory = UITabAccessory(contentView: content)
    tabs.bottomAccessory = accessory
    check(tabs.bottomAccessory === accessory, "the accessory is kept (system)")
    check(guide.layoutFrame.height == 800 - top - 120, "the guide makes room for it at once (system): \(guide.layoutFrame)")
    window.layoutIfNeeded()
    check(content.convert(content.bounds, to: tabs.view) == CGRect(x: 38, y: 800 - 64 - 8 - 48, width: 390 - 76, height: 48),
          "it is over a compact bar (system): \(content.convert(content.bounds, to: tabs.view))")
    check(content.window === window && tabs.selectedViewController?.view.safeAreaInsets.bottom == 120, "and the content's safe area ends there (system)")
    check(content.traitCollection.tabAccessoryEnvironment == .regular, "whose environment is regular (system)")
    check(held.frame == guide.layoutFrame, "what the guide holds follows: \(held.frame)")

    tabs.setTabBarHidden(true, animated: false)
    window.layoutIfNeeded()
    check(content.convert(content.bounds, to: tabs.view) == CGRect(x: 10, y: 800 - 58, width: 370, height: 48),
          "without the bar it is at the bottom (system): \(content.convert(content.bounds, to: tabs.view))")
    check(content.traitCollection.tabAccessoryEnvironment == .inline && tabs.selectedViewController?.view.safeAreaInsets.bottom == 58,
          "with an inline environment (system)")
    tabs.setTabBarHidden(false, animated: false)

    let sized = Sized(), other = UITabAccessory(contentView: sized)
    tabs.setBottomAccessory(other, animated: true)
    check(content.window == nil && sized.window === window && tabs.bottomAccessory === other, "another takes its place (system)")
    settle()
    check(sized.superview?.alpha == 1, "having faded in")
    tabs.mode = .tabBar
    window.frame.size.width = 1000
    window.layoutIfNeeded()
    check(sized.asked == CGSize(width: 980, height: 64), "in a regular width it is asked how large it wants to be (system): \(String(describing: sized.asked))")
    var frame = sized.convert(sized.bounds, to: tabs.view)
    check(frame.size == CGSize(width: 300, height: 48) && frame.midX == 500 && frame.maxY == bar.frame.minY - 10, "and is that, in the middle (system): \(frame)")
    sized.wants = CGSize(width: 2000, height: 200)
    tabs.view.setNeedsLayout()
    window.layoutIfNeeded()
    frame = sized.convert(sized.bounds, to: tabs.view)
    check(frame.size == CGSize(width: 980, height: 64), "within bounds (system): \(frame)")
    let plain = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
    tabs.bottomAccessory = UITabAccessory(contentView: plain)
    window.layoutIfNeeded()
    check(plain.bounds.size == CGSize(width: 980, height: 64), "one with no size of its own takes it all (system): \(plain.bounds.size)")
    tabs.bottomAccessory = nil
    window.layoutIfNeeded()
    check(plain.window == nil && tabs.selectedViewController?.view.safeAreaInsets.bottom == bar.frame.height, "without one the room is the content's again")
    window.isHidden = true
}

@MainActor func runTabBarItemTests() {
    let tabs = makeTabs(["a", "b", "c", "d"])
    let window = shown(tabs), bar = tabs.tabBar
    let all = (bar.items ?? []).map { spot($0, in: tabs.view) }
    check(all.count == 4 && all.allSatisfy { $0.width > 0 && bar.frame.contains($0) }, "a bar's items have places on screen (system): \(all)")
    check(tabs.tabs[0].frame(in: tabs.view) == .zero, "a tab itself has none (system)")
    let loose = UITabBarItem(title: "x", image: nil, tag: 0)
    check(spot(loose, in: tabs.view) == .zero, "nor has an item in no bar (system)")
    bar.isHidden = true
    check(spot(bar.items?.first, in: tabs.view) == .zero, "or in a hidden one (system)")
    bar.isHidden = false

    // The tabs of a compact width.
    func shownNames() -> String { (bar.items ?? []).map { $0.title ?? "-" }.joined() }
    tabs.compactTabIdentifiers = ["c", "a"]
    check(shownNames() == "ca" && tabs.tabs.count == 4 && tabs.selectedIndex == 0 && bar.selectedItem?.title == "a", "a compact bar shows the tabs named, in their order (system): \(shownNames())")
    tabs.selectedIndex = 1
    check(tabs.selectedTab?.identifier == "b" && bar.selectedItem == nil && tabs.selectedViewController?.view.window != nil, "another can be selected, and none of the bar's is (system)")
    tabs.compactTabIdentifiers = []
    check(shownNames() == "abcd" && bar.selectedItem?.title == "b", "an empty list is all of them (system): \(shownNames())")
    tabs.compactTabIdentifiers = ["z"]
    check(shownNames() == "", "names of no tab show none (system): \(shownNames())")
    window.frame.size.width = 1000
    window.layoutIfNeeded()
    check(shownNames() == "abcd", "a regular width shows them all: \(shownNames())")
    window.frame.size.width = 390
    tabs.compactTabIdentifiers = nil
    window.layoutIfNeeded()

    if #available(iOS 27.0, macCatalyst 27.0, *) {
        check(tabs.prominentTabIdentifier == nil, "no prominent tab at first (system)")
        tabs.prominentTabIdentifier = "b"
        let frames = (bar.items ?? []).map { spot($0, in: bar) }
        check(frames[1] == CGRect(x: 390 - 38 - 44, y: 10, width: 44, height: 44), "the prominent tab is alone at the end (system): \(frames[1])")
        check(frames[0].minX == 38 && frames[0].maxX == frames[2].minX && frames[2].maxX == frames[3].minX && frames[3].maxX <= frames[1].minX, "the others close up (system): \(frames)")
        tabs.prominentTabIdentifier = "z"
        let second = spot(bar.items?[1], in: tabs.view)
        check(tabs.prominentTabIdentifier == "z" && second == all[1], "a name of no tab is kept and does nothing (system)")
        let search = UISearchTab { _ in page("s") }
        search.automaticallyActivatesSearch = true
        tabs.tabs = [search] + tabs.tabs
        tabs.setProminentTabIdentifier(nil, animated: false)
        check(spot(bar.items?[0], in: bar).minX == 308, "with none named it is the search tab (system): \(spot(bar.items?[0], in: bar))")
        tabs.setProminentTabIdentifier("a", animated: false)
        check(spot(bar.items?[1], in: bar).minX == 308 && spot(bar.items?[0], in: bar).minX == 38, "a named one comes first (system)")
    }
    window.isHidden = true
}

@MainActor func runTabBarMinimizingTests() {
    guard #available(iOS 26.0, macCatalyst 26.0, *) else { return }
    let tabs = makeTabs(["a", "b", "c"]), window = shown(tabs), bar = tabs.tabBar
    let scroll = UIScrollView(frame: tabs.view.bounds)
    scroll.contentSize = CGSize(width: 390, height: 4000)
    tabs.selectedViewController?.view.addSubview(scroll)
    let content = UIView()
    tabs.bottomAccessory = UITabAccessory(contentView: content)
    window.layoutIfNeeded()
    func drag(_ distance: CGFloat, at time: TimeInterval, x: CGFloat = 200) {
        let finger = Finger(window, x, 400, at: time)
        for step in 1...5 { finger.move(x, 400 + distance * CGFloat(step) / 5, at: time + Double(step) / 60) }
        finger.up(at: time + 0.5)
        settle(0.4)
    }
    func items() -> Int { (bar.items ?? []).filter { !spot($0, in: bar).isEmpty }.count }
    drag(-100, at: 5000)
    check(items() == 3 && scroll.contentOffset.y > 0, "the automatic behavior leaves the bar as it is: \(items())")
    tabs.tabBarMinimizeBehavior = .onScrollDown
    check(tabs.tabBarMinimizeBehavior == .onScrollDown, "the behavior is kept")
    scroll.contentOffset.y += 300
    settle(0.1)
    check(items() == 3, "the program's own scrolling changes nothing (system)")
    drag(-100, at: 5010)
    check(items() == 1 && spot(bar.selectedItem, in: bar).minX == 10, "scrolling down leaves the selected tab: \(items())")
    window.layoutIfNeeded()
    check(content.traitCollection.tabAccessoryEnvironment == .inline && content.convert(content.bounds, to: bar).midY == 32,
          "with the accessory in the bar's row: \(content.convert(content.bounds, to: bar))")
    check(tabs.selectedViewController?.view.safeAreaInsets.bottom == bar.frame.height, "and more room for the content")
    drag(100, at: 5020)
    check(items() == 3 && content.traitCollection.tabAccessoryEnvironment == .regular, "scrolling up brings the others back: \(items())")
    drag(-100, at: 5030)
    let place = bar.convert(CGPoint(x: 30, y: 32), to: nil)
    let finger = Finger(window, place.x, place.y, at: 5040)
    finger.up(at: 5040.1)
    settle(0.4)
    check(items() == 3 && tabs.selectedIndex == 0, "so does a tap on the one left: \(items())")
    tabs.tabBarMinimizeBehavior = .onScrollUp
    drag(-100, at: 5050)
    check(items() == 3, "the other way round, scrolling down does nothing")
    drag(100, at: 5060)
    check(items() == 1, "and scrolling up shrinks the bar")
    tabs.tabBarMinimizeBehavior = .never
    settle(0.4)
    check(items() == 3, "which it no longer is with a behavior that never does")
    window.isHidden = true
}

@MainActor func runHiddenByPushTests() {
    let root = page("root"), next = page("next"), last = page("last"), stack = UINavigationController(rootViewController: root)
    let tabs = UITabBarController()
    tabs.viewControllers = [stack, page("other")]
    let window = shown(tabs)
    next.hidesBottomBarWhenPushed = true
    stack.pushViewController(next, animated: false)
    window.layoutIfNeeded()
    check(tabs.tabBar.isHidden && !tabs.isTabBarHidden, "a pushed controller can hide the bar (system)")
    check(next.view.safeAreaInsets.bottom == tabs.view.safeAreaInsets.bottom, "and has its room: \(next.view.safeAreaInsets.bottom)")
    stack.pushViewController(last, animated: false)
    check(tabs.tabBar.isHidden, "as long as it is on the stack (system)")
    tabs.selectedIndex = 1
    check(!tabs.tabBar.isHidden, "another tab has the bar (system)")
    tabs.selectedIndex = 0
    check(tabs.tabBar.isHidden, "and that one has not (system)")
    stack.popToRootViewController(animated: false)
    window.layoutIfNeeded()
    check(!tabs.tabBar.isHidden && root.view.safeAreaInsets.bottom == tabs.view.safeAreaInsets.bottom + tabs.tabBar.frame.height, "it comes back with the root (system)")

    // A bar the program hid itself.
    tabs.tabBar.isHidden = true
    stack.pushViewController(next, animated: false)
    stack.popViewController(animated: false)
    window.layoutIfNeeded()
    check(!tabs.tabBar.isHidden, "in a compact width it comes back even if the program had hidden it (system)")
    window.frame.size.width = 1000
    window.layoutIfNeeded()
    tabs.tabBar.isHidden = true
    stack.pushViewController(next, animated: false)
    window.layoutIfNeeded()
    check(tabs.tabBar.isHidden, "in a regular width it is hidden")
    stack.popViewController(animated: false)
    window.layoutIfNeeded()
    check(tabs.tabBar.isHidden, "and stays so (system)")
    stack.pushViewController(next, animated: false)
    window.layoutIfNeeded()
    tabs.tabBar.isHidden = false
    stack.popViewController(animated: false)
    window.layoutIfNeeded()
    check(!tabs.tabBar.isHidden, "unless the program shows it meanwhile (system)")
    tabs.setTabBarHidden(true, animated: false)
    stack.pushViewController(next, animated: false)
    window.layoutIfNeeded()
    tabs.setTabBarHidden(false, animated: false)
    stack.popViewController(animated: false)
    window.layoutIfNeeded()
    check(!tabs.tabBar.isHidden, "or the controller does (system)")
    window.isHidden = true
}
