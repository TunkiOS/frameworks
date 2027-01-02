import Foundation
import UIKit

// UINavigationController and UITabBarController as state and containment. Results marked "system" were
// read from the system's UIKit on Mac Catalyst, with no window (so nothing was on screen).

final class Page: UIViewController {
    var log: [String] = []
    override init(nibName: String?, bundle: Bundle?) { super.init(nibName: nibName, bundle: bundle) }
    required init?(coder: NSCoder) { fatalError("archives are not read") }
    override func viewDidLoad() { super.viewDidLoad(); log.append("load") }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); log.append("willAppear") }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); log.append("didAppear") }
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); log.append("willDisappear") }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); log.append("didDisappear") }
    override func willMove(toParent parent: UIViewController?) { log.append(parent == nil ? "willMoveOut" : "willMove") }
    override func didMove(toParent parent: UIViewController?) { log.append(parent == nil ? "didMoveOut" : "didMove") }
    func take() -> [String] { defer { log = [] }; return log }
}

final class Watcher: NSObject, UINavigationControllerDelegate, UITabBarControllerDelegate {
    var log: [String] = []
    var allow = true
    func navigationController(_ navigationController: UINavigationController, willShow viewController: UIViewController, animated: Bool) {
        log.append("willShow \(viewController.title ?? "?") \(animated)")
    }
    func navigationController(_ navigationController: UINavigationController, didShow viewController: UIViewController, animated: Bool) {
        log.append("didShow \(viewController.title ?? "?") \(animated)")
    }
    func tabBarController(_ tabBarController: UITabBarController, shouldSelect viewController: UIViewController) -> Bool {
        log.append("should \(viewController.title ?? "?")")
        return allow
    }
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        log.append("did \(viewController.title ?? "?")")
    }
    func take() -> [String] { defer { log = [] }; return log }
}

func page(_ title: String) -> Page {
    let controller = Page()
    controller.title = title
    return controller
}

func runContainerTests() {
    runNavigationStateTests()
    runNavigationScreenTests()
    runTabStateTests()
    runTabScreenTests()
}

func runNavigationStateTests() {
    let empty = UINavigationController()
    check(empty.viewControllers.isEmpty && empty.topViewController == nil && empty.visibleViewController == nil, "an empty stack (system)")
    check(!empty.isNavigationBarHidden && empty.isToolbarHidden, "the bar shows, the toolbar is hidden (system)")
    empty.setNavigationBarHidden(true, animated: false)
    empty.isToolbarHidden = false
    check(empty.isNavigationBarHidden && !empty.isToolbarHidden, "the bars' state is kept")

    let a = page("a"), b = page("b"), c = page("c")
    let nav = UINavigationController(rootViewController: a)
    check(nav.viewControllers.count == 1 && nav.topViewController === a && a.parent === nav, "the root is the stack and a child")
    check(a.take() == ["willMove"] && !a.isViewLoaded, "the root is told it will move; no didMove, no view yet (system)")
    check(a.navigationController === nav && nav.navigationController == nil, "navigationController (system)")
    check(page("loose").navigationController == nil, "none outside one")

    nav.pushViewController(b, animated: false)
    check(nav.viewControllers.count == 2 && nav.topViewController === b && nav.children.count == 2, "push puts it on top and makes it a child")
    check(b.take() == ["willMove"] && !b.isViewLoaded, "pushing off screen only tells it it will move (system)")
    nav.pushViewController(c, animated: false)
    check(nav.viewControllers.map { $0.title! } == ["a", "b", "c"], "the stack, root first")
    check(nav.viewControllers.count == 3, "viewControllers hands out a copy")

    let popped = nav.popViewController(animated: false)
    check(popped === c && nav.topViewController === b && c.parent == nil && c.navigationController == nil, "pop returns the top and lets go of it")
    check(c.take() == ["willMove", "willMoveOut", "didMoveOut"], "a popped controller is told it is leaving, then that it left (system)")
    check(nav.children.count == 2, "its place among the children is gone")
    check(nav.popViewController(animated: false) === b && nav.popViewController(animated: false) == nil, "the root is not popped")
    check(nav.viewControllers.count == 1 && nav.popToRootViewController(animated: false) == nil, "popping to the root with nothing above it is nil (system)")

    nav.pushViewController(b, animated: false)
    nav.pushViewController(c, animated: false)
    check(nav.popToViewController(c, animated: false) == nil && nav.viewControllers.count == 3, "popping to the top is nil")
    check(nav.popToViewController(page("stranger"), animated: false) == nil, "popping to a stranger is nil")
    let gone = nav.popToViewController(a, animated: false)
    check(gone?.count == 2 && gone?[0] === b && gone?[1] === c && nav.viewControllers.count == 1, "everything above is returned (system: count)")
    nav.pushViewController(b, animated: false)
    nav.pushViewController(c, animated: false)
    check(nav.popToRootViewController(animated: false)?.count == 2 && nav.topViewController === a, "pop to root")

    // Replacing the stack.
    a.log = []; b.log = []; c.log = []
    let d = page("d")
    nav.setViewControllers([c, a, d], animated: false)
    check(nav.viewControllers.map { $0.title! } == ["c", "a", "d"] && nav.children.count == 3, "set replaces the stack")
    check(c.take() == ["willMove", "didMove"] && d.take() == ["willMove"], "new controllers below the top are done moving at once; the top waits to be shown (system)")
    check(a.take().isEmpty, "one that stays is not told")
    nav.setViewControllers([a], animated: false)
    check(c.take() == ["willMoveOut", "didMoveOut"] && d.take() == ["willMoveOut", "didMoveOut"], "those that are gone leave (system)")
    check(raisesInChild { nav.setViewControllers([a, a], animated: false) }, "a controller cannot be in the stack twice (system)")
    nav.viewControllers = []
    check(nav.topViewController == nil && a.parent == nil, "an empty list empties the stack")

    // The visible controller is what the top presented.
    nav.viewControllers = [a, b]
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 400))
    window.rootViewController = nav
    window.makeKeyAndVisible()
    finishChanges()
    defer { window.isHidden = true }
    let sheet = page("sheet")
    b.present(sheet, animated: false, completion: nil)
    check(nav.topViewController === b && nav.visibleViewController === sheet, "visible follows a presentation")
    finishChanges()
    sheet.dismiss(animated: false, completion: nil)
    finishChanges()
    check(nav.visibleViewController === b, "and comes back")
}

func runNavigationScreenTests() {
    let a = page("a"), b = page("b"), c = page("c")
    let nav = UINavigationController(rootViewController: a)
    let watcher = Watcher()
    nav.delegate = watcher
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 400))
    window.rootViewController = nav
    window.makeKeyAndVisible()
    check(a.take() == ["willMove"], "its root waits for the layout (system)")
    finishChanges()
    check(a.take() == ["load", "willAppear", "didAppear", "didMove"], "on screen the root loads, appears and is done moving (system)")
    check(watcher.take() == ["willShow a false", "didShow a false"], "the delegate hears the root shown")
    check(a.view.superview === nav.view && a.view.frame == nav.view.bounds, "its view fills the navigation controller's")

    nav.pushViewController(b, animated: true)
    // It has happened once the new view has slid in.
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.6))
    check(a.take() == ["willDisappear", "didDisappear"], "the old top disappears")
    check(b.take() == ["willMove", "load", "willAppear", "didAppear", "didMove"], "the new one appears and is done moving")
    check(watcher.take() == ["willShow b true", "didShow b true"], "the delegate hears it, with the animated flag as asked")
    check(a.view.superview == nil && b.view.superview === nav.view, "only the top's view is in place")
    check(nav.children.count == 2 && !a.isViewAppeared && b.isViewAppeared, "the controller below is not appeared")

    nav.pushViewController(c, animated: false)
    finishChanges()
    _ = b.take(); _ = c.take(); _ = a.take(); watcher.log = []
    check(nav.popViewController(animated: false) === c, "pop")
    finishChanges()
    check(c.take() == ["willMoveOut", "willDisappear", "didDisappear", "didMoveOut"], "the popped one is told it will leave, disappears, then has left")
    check(b.take() == ["willAppear", "didAppear"] && watcher.take() == ["willShow b false", "didShow b false"], "the one below appears again, with no second didMove")
    check(c.view.superview == nil && b.view.superview === nav.view, "the popped view is out")

    _ = nav.popToRootViewController(animated: false)
    finishChanges()
    check(a.view.superview === nav.view && b.view.superview == nil && nav.topViewController === a, "pop to root shows the root")
    check(b.parent == nil, "the popped controller is not a child")

    // Setting the top to what is shown changes nothing.
    _ = a.take(); watcher.log = []
    nav.setViewControllers([a], animated: false)
    finishChanges()
    check(a.take().isEmpty && watcher.take().isEmpty, "the same top is not shown again")
    // Replacing the whole stack.
    nav.setViewControllers([c, b], animated: false)
    finishChanges()
    check(b.view.superview === nav.view && a.view.superview == nil && nav.topViewController === b, "a new top replaces the shown one")
    check(watcher.take() == ["willShow b false", "didShow b false"], "the delegate hears it")

    // Disappearing with the navigation controller takes only the top.
    _ = a.take(); _ = b.take(); _ = c.take()
    nav._compatDisappear(animated: false)
    check(b.take() == ["willDisappear", "didDisappear"] && c.take().isEmpty, "only the top disappears with it")
    window.rootViewController = nil
}

func runTabStateTests() {
    let tabs = UITabBarController()
    check(tabs.viewControllers == nil && tabs.selectedViewController == nil, "no tabs (system)")
    check(tabs.selectedIndex == NSNotFound, "no selection is the largest integer (system)")
    let a = page("a"), b = page("b"), c = page("c")
    tabs.viewControllers = [a, b, c]
    check(tabs.viewControllers?.count == 3 && tabs.children.count == 3 && a.parent === tabs, "tabs are children")
    check(tabs.selectedIndex == 0 && tabs.selectedViewController === a, "the first is selected (system)")
    check(a.take() == ["willMove", "didMove", "load"] && b.take() == ["willMove", "didMove"], "tabs are done moving at once, and the selected one's view loads (system)")
    check(!b.isViewLoaded, "the others stay unloaded")
    check(a.tabBarController === tabs && tabs.tabBarController == nil && page("x").tabBarController == nil, "tabBarController (system)")

    tabs.selectedIndex = 7
    check(tabs.selectedIndex == 0, "an index out of range is ignored (system)")
    tabs.selectedViewController = c
    check(tabs.selectedIndex == 2 && c.isViewLoaded, "selecting a controller selects its index, and loads it (system: index)")
    tabs.selectedIndex = 1
    check(tabs.selectedViewController === b, "selecting an index")
    check(raisesInChild { tabs.selectedViewController = nil } && tabs.selectedIndex == 1, "none cannot be selected (system)")

    tabs.selectedIndex = 2
    tabs.viewControllers = [b, a]
    check(tabs.selectedIndex == 0 && tabs.selectedViewController === b, "if the selected one is gone the first is selected (system)")
    check(c.take().contains("willMoveOut") && c.parent == nil && tabs.children.count == 2, "a removed tab leaves")
    tabs.selectedIndex = 1
    tabs.viewControllers = [c, a, b]
    check(tabs.selectedViewController === a && tabs.selectedIndex == 1, "the selected one stays selected where it moved to")
    tabs.viewControllers = [a, a, b]
    check(tabs.viewControllers?.count == 2, "a controller twice counts once")
    tabs.viewControllers = nil
    check(tabs.viewControllers?.isEmpty == true && tabs.selectedIndex == NSNotFound && tabs.children.isEmpty, "nil empties the tabs, and they read as an empty list (system)")

    // The delegate hears user selections only.
    let watcher = Watcher()
    tabs.delegate = watcher
    tabs.viewControllers = [a, b, c]
    a.title = "a"
    tabs.selectedIndex = 1
    check(watcher.take().isEmpty, "choosing in code does not ask the delegate (system)")
    check(tabs._compatUserSelect(2) && tabs.selectedIndex == 2, "a user choice selects")
    check(watcher.take() == ["should c", "did c"], "the delegate is asked first, then told")
    watcher.allow = false
    check(!tabs._compatUserSelect(0) && tabs.selectedIndex == 2, "the delegate can refuse")
    check(watcher.take() == ["should a"], "and then hears nothing more")
    watcher.allow = true
    check(!tabs._compatUserSelect(9), "no such tab")
    check(watcher.take().isEmpty, "the delegate is not asked about it")

    // Choosing the selected tab again takes a navigation controller back to its root.
    let root = page("root"), top = page("top")
    let nav = UINavigationController(rootViewController: root)
    nav.pushViewController(top, animated: false)
    nav.title = "nav"
    tabs.viewControllers = [a, nav]
    tabs.selectedIndex = 1
    check(root.tabBarController === tabs && root.navigationController === nav, "a tab bar controller above a navigation controller")
    _ = watcher.take()
    check(tabs._compatUserSelect(1) && nav.viewControllers.count == 1, "choosing the selected tab pops to the root")
    check(watcher.take() == ["should nav", "did nav"], "and the delegate is told")
}

func runTabScreenTests() {
    let a = page("a"), b = page("b"), c = page("c")
    let tabs = UITabBarController()
    tabs.viewControllers = [a, b, c]
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 400))
    _ = a.take(); _ = b.take(); _ = c.take()
    window.rootViewController = tabs
    window.makeKeyAndVisible()
    finishChanges()
    check(a.take() == ["willAppear", "didAppear"] && b.take().isEmpty && c.take().isEmpty, "only the selected tab appears")
    check(a.view.superview === tabs.view && a.view.frame == tabs.view.bounds && !b.isViewLoaded, "only its view is in place")

    tabs.selectedIndex = 1
    finishChanges()
    check(a.take() == ["willDisappear", "didDisappear"] && b.take() == ["load", "willAppear", "didAppear"], "selecting swaps the tabs on screen")
    check(a.view.superview == nil && b.view.superview === tabs.view, "the views swap")
    tabs.selectedViewController = b
    check(b.take().isEmpty, "selecting the selected tab does nothing")

    // Replacing the tabs with the selected one gone shows that in its place.
    tabs.viewControllers = [c, a]
    finishChanges()
    let heard = b.take()
    check(heard == ["willDisappear", "didDisappear"], "the selected tab removed disappears (system): \(heard)")
    check(a.view.superview === tabs.view && a.isViewAppeared && !b.isViewAppeared, "the tab in the same place is shown instead (system)")

    _ = a.take()
    tabs._compatDisappear(animated: false)
    check(a.take() == ["willDisappear", "didDisappear"] && c.take().isEmpty, "only the selected tab disappears with it")
    window.rootViewController = nil
}
