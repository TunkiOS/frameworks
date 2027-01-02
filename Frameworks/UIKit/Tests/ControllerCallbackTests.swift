import Foundation
import UIKit

// The calls that controllers and the delegates of their containers get as what is shown changes, in order and with what the
// controllers say of it meanwhile. The orders are those of the system's UIKit in a window on Mac Catalyst 27.0. The system
// makes most changes at the next layout of the window and here they are made at once, so that only the order is compared.

private nonisolated(unsafe) var calls: [String] = []
@MainActor private func take() -> [String] { defer { calls = [] }; return calls }
@MainActor private func run(_ seconds: TimeInterval = 0.7) { RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds)) }

/// Logs each call as the controller's title, the call, whether it is animated, and M while it moves between parents or P
/// while it is presented or dismissed.
private class Told: UIViewController {
    init(_ title: String) { super.init(nibName: nil, bundle: nil); self.title = title }
    required init?(coder: NSCoder) { nil }
    private func log(_ call: String, _ animated: Bool? = nil) {
        let moves = isMovingToParentViewController || isMovingFromParentViewController, presents = isBeingPresented || isBeingDismissed
        calls.append("\(title!).\(call)" + (animated.map { ($0 ? "1" : "0") + (moves ? "M" : "") + (presents ? "P" : "") } ?? ""))
    }
    override func viewDidLoad() { super.viewDidLoad(); log("load") }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); log("willAppear", animated) }
    override func viewIsAppearing(_ animated: Bool) { super.viewIsAppearing(animated); log("isAppearing", animated) }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); log("didAppear", animated) }
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); log("willDisappear", animated) }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); log("didDisappear", animated) }
    override func willMove(toParent parent: UIViewController?) { super.willMove(toParent: parent); log(parent == nil ? "willLeave" : "willMove") }
    override func didMove(toParent parent: UIViewController?) { super.didMove(toParent: parent); log(parent == nil ? "didLeave" : "didMove") }
}

private final class TabListener: NSObject, UITabBarControllerDelegate {
    func tabBarController(_ tabs: UITabBarController, shouldSelectTab tab: UITab) -> Bool { calls.append("should \(tab.identifier)"); return true }
    func tabBarController(_ tabs: UITabBarController, didSelectTab tab: UITab, previousTab: UITab?) { calls.append("did \(tab.identifier) from \(previousTab?.identifier ?? "-")") }
}

/// A delegate that has the method to present the search itself, and presents nothing.
private final class SearchListener: NSObject, UISearchControllerDelegate {
    func presentSearchController(_ search: UISearchController) { calls.append("present \(search.isActive)") }
    func willPresentSearchController(_ search: UISearchController) { calls.append("willPresent") }
    func didPresentSearchController(_ search: UISearchController) { calls.append("didPresent") }
    func willDismissSearchController(_ search: UISearchController) { calls.append("willDismiss") }
    func didDismissSearchController(_ search: UISearchController) { calls.append("didDismiss") }
}

private final class Listener: NSObject, UINavigationControllerDelegate, UITabBarControllerDelegate {
    func navigationController(_ nav: UINavigationController, willShow controller: UIViewController, animated: Bool) { calls.append("nav.willShow \(controller.title!)\(animated ? 1 : 0)") }
    func navigationController(_ nav: UINavigationController, didShow controller: UIViewController, animated: Bool) { calls.append("nav.didShow \(controller.title!)\(animated ? 1 : 0)") }
    func tabBarController(_ tabs: UITabBarController, didSelect controller: UIViewController) { calls.append("tabs.did \(controller.title!)") }
}

@MainActor private func onScreen(_ controller: UIViewController) -> UIWindow {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 800, height: 700))
    window.rootViewController = controller
    window.makeKeyAndVisible()
    finishChanges()
    return window
}

@MainActor func runControllerCallbackTests() {
    navigationCalls()
    tabCalls()
    presentationCalls()
    windowCalls()
    childCalls()
    looseCalls()
    tabsOffScreen()
    searchCalls()
    _ = take()
}

/// A controller with no parent, whose view goes in a view or in the window.
@MainActor private func looseCalls() {
    let root = Told("R"), loose = Told("K"), holder = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
    let window = onScreen(root)
    defer { window.isHidden = true }
    root.view.addSubview(holder)
    loose.loadViewIfNeeded()
    _ = take()
    for (place, name) in [(holder, "a view"), (window, "the window")] {
        place.addSubview(loose.view)
        window.layoutIfNeeded()
        finishChanges()
        check(take() == ["K.willAppear0", "K.isAppearing0", "K.didAppear0"], "a controller without a parent appears with its view in \(name) (system)")
        loose.view.removeFromSuperview()
        finishChanges()
        check(take() == ["K.willDisappear0", "K.didDisappear0"], "and disappears with it (system)")
    }
}

/// What the delegate hears of tabs while the controller is in no window.
@MainActor private func tabsOffScreen() {
    let listener = TabListener()
    func tab(_ name: String) -> UITab { UITab(title: name, image: nil, identifier: name) { _ in UIViewController() } }
    let x = tab("x"), y = tab("y"), z = tab("z"), q = tab("q"), tabs = UITabBarController(tabs: [x, y, z])
    tabs.delegate = listener
    _ = take()
    tabs.selectedTab = y
    check(take() == ["did y from x"], "another tab is told of off screen (system)")
    tabs.selectedTab = y
    tabs.selectedIndex = 1
    check(take().isEmpty, "the same one is not (system)")
    tabs.selectedIndex = 2
    check(take() == ["did z from y"], "nor is one by its index forgotten (system)")
    tabs.selectedViewController = x.viewController
    check(take() == ["did x from z"], "or by its controller (system)")
    tabs.setTabs([q, x, z], animated: false)
    check(take().isEmpty && tabs.selectedTab === x, "new tabs with the selected one among them change nothing (system)")
    tabs.setTabs([y, z], animated: false)
    check(take() == ["did \(tabs.selectedTab?.identifier ?? "-") from x"], "without it another one is selected, and told of (system)")
    let made = UITabBarController()
    made.delegate = listener
    made.tabs = [tab("a"), tab("b")]
    check(take() == ["did a from -"], "and so is the first of the first tabs (system)")
    check(made._compatUserSelect(1), "the user can choose")
    check(take() == ["should b", "did b from a"], "what the user chooses is told of once")
}

@MainActor private func searchCalls() {
    let page = UIViewController(), search = UISearchController(searchResultsController: nil), listener = SearchListener()
    search.delegate = listener
    page.navigationItem.searchController = search
    page.navigationItem.hidesSearchBarWhenScrolling = false
    let window = onScreen(UINavigationController(rootViewController: page))
    defer { window.isHidden = true }
    _ = take()
    search.isActive = true
    finishChanges(0.5)
    check(take() == ["present false", "willPresent", "didPresent"] && search.isActive, "a search its delegate does not present starts all the same (system)")
    search.isActive = false
    finishChanges(0.5)
    check(take() == ["willDismiss", "didDismiss"] && !search.isActive, "and ends (system)")
}

@MainActor private func navigationCalls() {
    let a = Told("A"), b = Told("B"), c = Told("C"), d = Told("D"), listener = Listener()
    let nav = UINavigationController(rootViewController: a)
    nav.delegate = listener
    let window = onScreen(nav)
    defer { window.isHidden = true }
    let first = take()
    check(first.filter { $0 != "A.load" && $0 != "A.willMove" } == ["A.willAppear0M", "nav.willShow A0", "nav.didShow A0", "A.isAppearing0M", "A.didAppear0M", "A.didMove"],
          "the delegate hears both before the first one has appeared (system): \(first)")
    b.loadViewIfNeeded()
    d.loadViewIfNeeded()
    _ = take()
    for animated in [false, true] {
        let n = animated ? 1 : 0
        func change(_ work: () -> Void) -> [String] { work(); window.layoutIfNeeded(); finishChanges(animated ? 0.7 : 0.05); return take() }
        var seen = change { nav.pushViewController(b, animated: animated) }
        // One whose view was not laid out before comes at once only as that is, after the old one is gone.
        let middle = animated ? ["B.isAppearing1M", "A.didDisappear1"] : ["A.didDisappear0", "B.isAppearing0M"]
        check(seen == ["B.willMove", "A.willDisappear\(n)", "B.willAppear\(n)M", "nav.willShow B\(n)"] + middle + ["B.didAppear\(n)M", "B.didMove", "nav.didShow B\(n)"],
              "a push (system): \(seen)")
        _ = change { nav.pushViewController(c, animated: animated) }
        seen = change { _ = nav.popToViewController(a, animated: animated) }
        check(seen == ["B.willLeave", "B.didLeave", "C.willLeave", "C.willDisappear\(n)M", "A.willAppear\(n)", "nav.willShow A\(n)", "A.isAppearing\(n)",
                       "C.didDisappear\(n)M", "C.didLeave", "A.didAppear\(n)", "nav.didShow A\(n)"], "a pop past one that does not show (system): \(seen)")
        seen = change { nav.setViewControllers([a, b, c], animated: animated) }
        check(seen == ["B.willMove", "B.didMove", "C.willMove", "A.willDisappear\(n)", "C.willAppear\(n)M", "nav.willShow C\(n)", "C.isAppearing\(n)M",
                       "A.didDisappear\(n)", "C.didAppear\(n)M", "C.didMove", "nav.didShow C\(n)"], "a stack with a new top (system): \(seen)")
        seen = change { nav.setViewControllers([a, c], animated: animated) }
        check(seen == ["B.willLeave", "B.didLeave"], "one that does not show goes alone (system): \(seen)")
        check(change { nav.setViewControllers([a, c], animated: animated) }.isEmpty, "the same stack is no change (system)")
        _ = change { nav.setViewControllers([a], animated: animated) }
    }
    nav.setViewControllers([d], animated: false)
    finishChanges()
    let seen = take()
    check(seen == ["A.willLeave", "D.willMove", "A.willDisappear0M", "D.willAppear0M", "nav.willShow D0", "A.didDisappear0M", "A.didLeave",
                   "D.isAppearing0M", "D.didAppear0M", "D.didMove", "nav.didShow D0"], "another root (system): \(seen)")
    check(raisesInChild { nav.pushViewController(d, animated: false) }, "a controller that is in the stack is not pushed (system)")
    check(raisesInChild { nav.pushViewController(UINavigationController(), animated: false) },
          "nor is another navigation controller (system)")
    check(!raisesInChild { nav.pushViewController(UIViewController(), animated: false) }, "another is")
}

@MainActor private func tabCalls() {
    let a = Told("A"), b = Told("B"), c = Told("C"), listener = Listener()
    let tabs = UITabBarController()
    tabs.viewControllers = [a, b, c]
    tabs.delegate = listener
    let window = onScreen(tabs)
    defer { window.isHidden = true }
    _ = take()
    tabs.selectedIndex = 1
    finishChanges()
    var seen = take()
    check(seen == ["B.load", "B.willAppear0", "A.willDisappear0", "B.isAppearing0", "A.didDisappear0", "B.didAppear0"], "a tab by its index (system): \(seen)")
    tabs.selectedViewController = a
    finishChanges()
    seen = take()
    check(seen == ["A.willAppear0", "B.willDisappear0", "A.isAppearing0", "B.didDisappear0", "A.didAppear0"], "and by its controller (system): \(seen)")
    tabs.selectedIndex = 9
    tabs.selectedIndex = 0
    check(take().isEmpty && tabs.selectedIndex == 0, "no change for an index there is not, nor for the same (system)")
    tabs.selectedIndex = 1
    tabs.viewControllers = [c, a]
    check(tabs.selectedViewController === a, "with the selected one gone that in its place is selected (system)")
    tabs.viewControllers = [b]
    check(tabs.selectedIndex == 0, "or the first when there is none (system)")
    check(raisesInChild { tabs.selectedViewController = nil } && raisesInChild { tabs.selectedViewController = UIViewController() },
          "neither none nor a stranger can be selected (system)")
}

@MainActor private func presentationCalls() {
    let a = Told("A"), b = Told("B"), c = Told("C")
    let window = onScreen(a)
    defer { window.isHidden = true }
    _ = take()
    b.modalPresentationStyle = .fullScreen
    a.present(b, animated: false) { calls.append("done") }
    finishChanges()
    var seen = take()
    check(seen == ["B.load", "A.willDisappear0", "B.willAppear0P", "B.isAppearing0P", "B.didAppear0P", "A.didDisappear0", "done"], "a presentation over all (system): \(seen)")
    check(a.presentedViewController === b && b.presentingViewController === a, "both know the other")
    c.modalPresentationStyle = .overFullScreen
    b.present(c, animated: false)
    finishChanges()
    seen = take()
    check(seen == ["C.load", "C.willAppear0P", "C.isAppearing0P", "C.didAppear0P"], "one over what stays leaves it (system): \(seen)")
    c.dismiss(animated: false) { calls.append("done") }
    finishChanges()
    seen = take()
    check(seen == ["C.willDisappear0P", "C.didDisappear0P", "done"], "as its dismissal does (system): \(seen)")
    b.dismiss(animated: false) { calls.append("done") }
    finishChanges()
    seen = take()
    check(seen == ["B.willDisappear0P", "A.willAppear0", "A.isAppearing0", "A.didAppear0", "B.didDisappear0P", "done"], "and back (system): \(seen)")
    a.dismiss(animated: false) { calls.append("done") }
    check(take() == ["done"], "nothing to dismiss is done at once (system)")
    b.modalPresentationStyle = .pageSheet
    a.present(b, animated: true)
    run()
    seen = take()
    check(seen == ["B.willAppear1P", "B.isAppearing1P", "B.didAppear1P"], "a sheet leaves the presenter on screen (system): \(seen)")
    a.dismiss(animated: true)
    run()
    _ = take()

    // From a child: the one that covers the window presents, unless a context is asked for.
    let child = Told("K")
    a.addChild(child)
    a.view.addSubview(child.view)
    child.didMove(toParent: a)
    b.modalPresentationStyle = .fullScreen
    child.present(b, animated: false)
    finishChanges()
    check(b.presentingViewController === a && child.presentedViewController === b && a.presentedViewController === b, "the root presents for its child (system)")
    child.dismiss(animated: false)
    finishChanges()
    check(a.presentedViewController == nil, "and the child can dismiss it (system)")
    child.definesPresentationContext = true
    b.modalPresentationStyle = .currentContext
    child.present(b, animated: false)
    finishChanges()
    check(b.presentingViewController === child && a.presentedViewController == nil, "one that is a context presents itself (system)")
    child.dismiss(animated: false)
    check(raisesInChild { a.present(a, animated: false) }, "a controller does not present itself (system)")
    typealias Present = @convention(c) (UIViewController, Selector, UIViewController?, Bool, (() -> Void)?) -> Void
    let present = #selector(UIViewController.present(_:animated:completion:))
    let send = unsafeBitCast(class_getMethodImplementation(UIViewController.self, present), to: Present.self)
    check(raisesInChild { send(a, present, nil, false, nil) }, "nor none, which Objective-C can pass (system)")
    check(!raisesInChild { send(a, present, UIViewController(), false, nil) }, "another it does, sent the same way")
}

@MainActor private func windowCalls() {
    let a = Told("A"), b = Told("B")
    let window = onScreen(a)
    defer { window.isHidden = true }
    _ = take()
    window.rootViewController = b
    finishChanges()
    let seen = take()
    check(seen == ["A.willDisappear0", "B.load", "B.willAppear0", "B.isAppearing0", "A.didDisappear0", "B.didAppear0"], "another root controller (system): \(seen)")
    window.rootViewController = nil
    finishChanges()
    check(take() == ["B.willDisappear0", "B.didDisappear0"], "and none")
}

@MainActor private func childCalls() {
    let parent = Told("R"), a = Told("A"), b = Told("B")
    let window = onScreen(parent)
    defer { window.isHidden = true }
    for child in [a, b] { parent.addChild(child) }
    parent.view.addSubview(a.view)
    a.didMove(toParent: parent)
    finishChanges()
    _ = take()
    var finished: Bool?
    parent.transition(from: a, to: b, duration: 0.1, options: [], animations: { calls.append("animations") }) { finished = $0 }
    check(b.view.superview === parent.view, "the new view is there as the animation starts")
    run(0.4)
    let seen = take()
    check(finished == true && a.view.superview == nil, "it ends with the old view gone")
    check(seen == ["B.load", "A.willDisappear1", "B.willAppear1M", "animations", "B.isAppearing1M", "B.didAppear1M", "A.didDisappear1"], "a change between children (system): \(seen)")
}
