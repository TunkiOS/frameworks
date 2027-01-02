import Foundation
import UIKit

// When containers make the changes a program asks for: what is so after the call, after the next layout, and after
// the run loop went on. The expected calls are those recorded from the system on Mac Catalyst 27.0.

/// Lays the windows out and lets the run loop go on, so that what waits for either is done: a change that is
/// not animated with the default, an animated one with about 0.6 seconds.
func finishChanges(_ seconds: TimeInterval = 0.06) {
    MainActor.assumeIsolated { heardStage?.layoutIfNeeded() }
    // However busy the machine is, what the main queue has to do by now and what that adds to it come first.
    nonisolated(unsafe) var turns = 0
    @Sendable func turn() { turns += 1; if turns < 8 { DispatchQueue.main.async(execute: turn) } }
    DispatchQueue.main.async(execute: turn)
    let limit = Date(timeIntervalSinceNow: 5)
    while turns < 8, Date() < limit { RunLoop.main.run(mode: .default, before: Date(timeIntervalSinceNow: 0.01)) }
    RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds))
    MainActor.assumeIsolated { heardStage?.layoutIfNeeded() }
}

/// The window of the test that runs, which no program lays out here by itself.
@MainActor private weak var heardStage: UIWindow?

@MainActor private var calls: [String] = []

/// What was heard since the last time, in one line.
@MainActor func heardCalls() -> String { defer { calls = [] }; return calls.joined(separator: " ") }
@MainActor func hear(_ call: String) { calls.append(call) }

/// Writes down what it hears: wA, iA, dA, wD and dD for its appearance with whether that is animated, M while it moves and
/// P while it is presented or dismissed, and wM and dM for the moves.
class HeardPage: UIViewController {
    private(set) var name: String
    init(_ name: String, _ style: UIModalPresentationStyle = .automatic) {
        self.name = name
        super.init(nibName: nil, bundle: nil)
        title = name
        if style != .automatic { modalPresentationStyle = style }
    }
    /// One of a storyboard has its title for a name.
    required init?(coder: NSCoder) {
        name = "-"
        super.init(coder: coder)
        name = title ?? "-"
    }
    private func says(_ what: String, _ animated: Bool, _ shown: Bool, _ moves: Bool) {
        hear("\(name).\(what)\(animated ? 1 : 0)\(shown ? "P" : "")\(moves ? "M" : "")")
    }
    override func loadView() { super.loadView(); hear("\(name).load") }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); says("wA", animated, isBeingPresented, isMovingToParentViewController) }
    override func viewIsAppearing(_ animated: Bool) { super.viewIsAppearing(animated); says("iA", animated, isBeingPresented, isMovingToParentViewController) }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); says("dA", animated, isBeingPresented, isMovingToParentViewController) }
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); says("wD", animated, isBeingDismissed, isMovingFromParentViewController) }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); says("dD", animated, isBeingDismissed, isMovingFromParentViewController) }
    override func willMove(toParent parent: UIViewController?) { super.willMove(toParent: parent); hear("\(name).wM\(parent == nil ? "-" : "+")") }
    override func didMove(toParent parent: UIViewController?) { super.didMove(toParent: parent); hear("\(name).dM\(parent == nil ? "-" : "+")") }
}

/// Has the methods of a navigation controller's delegate. It does not say so, as Swift does not take an optional controller there.
@MainActor private final class StackListener: NSObject {
    @objc(navigationController:willShowViewController:animated:)
    func shows(_ nav: UINavigationController, _ controller: UIViewController, _ animated: Bool) { hear("will(\(controller.title ?? "-"))\(animated ? 1 : 0)") }
    // The system calls it for an emptied stack too, with no controller.
    @objc(navigationController:didShowViewController:animated:)
    func shown(_ nav: UINavigationController, _ controller: UIViewController?, _ animated: Bool) { hear("did(\(controller?.title ?? "nil"))\(animated ? 1 : 0)") }
}

/// A shown window with a controller that appeared.
@MainActor func heardWindow(_ root: UIViewController, width: CGFloat = 390, height: CGFloat = 800) -> UIWindow {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: width, height: height))
    window.rootViewController = root
    window.makeKeyAndVisible()
    heardStage = window
    finishChanges()
    _ = heardCalls()
    return window
}

/// Checks what is heard at the call, in the next layout, and as the run loop goes on.
@MainActor private func stages(_ name: String, _ window: UIWindow, _ now: String, _ layout: String, _ later: String, wait: TimeInterval = 0.06, _ change: () -> Void) {
    change()
    var heard = heardCalls()
    check(heard == now, "\(name), at the call (system): \(heard)")
    window.layoutIfNeeded()
    heard = heardCalls()
    check(heard == layout, "\(name), in the layout (system): \(heard)")
    finishChanges(wait)
    heard = heardCalls()
    check(heard == later, "\(name), later (system): \(heard)")
}

@MainActor func runDeferredChangeTests() {
    runRootChangeTests()
    runChildChangeTests()
    runTabChangeTests()
}

/// The root controller of a window.
@MainActor private func runRootChangeTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 800)), a = HeardPage("A"), b = HeardPage("B"), c = HeardPage("C")
    window.rootViewController = a
    window.layoutIfNeeded()
    check(heardCalls() == "" && !a.isViewLoaded, "a window that is not shown leaves its root's view alone (system)")
    stages("a window shown", window, "A.load A.wA0", "A.iA0", "A.dA0") { window.isHidden = false }
    defer { window.isHidden = true }
    stages("another root", window, "A.wD0 B.load B.wA0", "B.iA0", "A.dD0 B.dA0") {
        window.rootViewController = b
        check(a.view.window == nil && b.view.window === window, "the views change places at once (system)")
    }
    stages("one that was laid out before", window, "B.wD0 A.wA0 A.iA0", "", "B.dD0 A.dA0") { window.rootViewController = a }
    stages("none", window, "A.wD0", "", "A.dD0") { window.rootViewController = nil }
    stages("two at once", window, "A.wA0 A.iA0 A.wD0 B.wA0 B.iA0", "", "A.dD0 B.dA0") { window.rootViewController = a; window.rootViewController = b }
    // Nothing has to lay the window out for it.
    window.rootViewController = c
    finishChanges()
    check(heardCalls() == "B.wD0 C.load C.wA0 C.iA0 B.dD0 C.dA0", "the run loop lays the window out")
}

/// A child a program adds, and a controller without a parent whose view it puts somewhere.
@MainActor private func runChildChangeTests() {
    let root = HeardPage("R"), window = heardWindow(root), loose = HeardPage("K"), child = HeardPage("C")
    defer { window.isHidden = true }
    stages("a loose view", window, "K.load K.wA0", "K.iA0", "K.dA0") { root.view.addSubview(loose.view) }
    stages("taken away", window, "K.wD0", "", "K.dD0") { loose.view.removeFromSuperview() }
    stages("a child", window, "C.wM+ C.load C.wA0M C.dM+", "C.iA0M", "C.dA0M C.dM+") {
        root.addChild(child)
        root.view.addSubview(child.view)
        child.didMove(toParent: root)
    }
    stages("a child taken away", window, "C.wM- C.wD0M C.dM-", "", "C.dD0M C.dM-") {
        child.willMove(toParent: nil)
        child.view.removeFromSuperview()
        child.removeFromParent()
    }
}

/// The tabs of a tab bar controller.
@MainActor private func runTabChangeTests() {
    let a = HeardPage("A"), b = HeardPage("B"), c = HeardPage("C"), first = HeardPage("I"), window = heardWindow(first)
    defer { window.isHidden = true }
    let tabs = UITabBarController()
    tabs.viewControllers = [a, b, c]
    check(heardCalls() == "A.wM+ A.dM+ B.wM+ B.dM+ C.wM+ C.dM+ A.load", "the tabs move in as they are set, and the first loads its view (system)")
    tabs.selectedIndex = 1
    check(heardCalls() == "B.load" && tabs.selectedViewController === b, "one selected off screen loads its view (system)")
    tabs.selectedIndex = 0
    stages("the tabs in the window", window, "I.wD0 A.wA0", "A.iA0", "I.dD0 A.dA0") { window.rootViewController = tabs }
    stages("a tab by its index", window, "B.wA0 A.wD0", "B.iA0", "A.dD0 B.dA0") {
        tabs.selectedIndex = 1
        check(tabs.selectedViewController === b && a.view.window == nil && b.view.window === window, "it is there at once (system)")
    }
    stages("two at once", window, "A.wA0 B.wD0 A.iA0 C.load C.wA0 A.wD0", "C.iA0", "B.dD0 A.dD0 C.dA0") { tabs.selectedIndex = 0; tabs.selectedIndex = 2 }
    stages("a tab by its controller", window, "A.wA0 C.wD0 A.iA0", "", "C.dD0 A.dA0") { tabs.selectedViewController = a }

    // A tab that another takes the place of hears nothing, and one past the end of the new list that it goes.
    let d = HeardPage("D"), e = HeardPage("E")
    stages("one tab less", window, "", "", "") { tabs.viewControllers = [a, c] }
    check(b.parent == nil && tabs.children == [a, c], "which is no child any more (system)")
    stages("the last one gone", window, "C.wM- C.dM-", "", "") { tabs.viewControllers = [a] }
    stages("others", window, "D.wM+ D.dM+ E.wM+ E.dM+ D.load D.wA0 A.wD0", "D.iA0", "A.dD0 D.dA0") { tabs.viewControllers = [d, e] }
    stages("the one that shows gone", window, "E.load E.wA0 D.wD0", "E.iA0", "D.dD0 E.dA0") { tabs.viewControllers = [e] }
    check(d.parent == nil && d.view.window == nil && tabs.selectedViewController === e, "the one left is selected (system)")
}

/// Tabs that are hidden.
///
/// QUIRK: hiding a tab changes neither the index nor what is selected, and a hidden one can be selected in code. The
/// system's bar on the Mac goes on naming a hidden tab too, which here it does not, as iOS documents.
@MainActor func runHiddenTabTests() {
    guard #available(iOS 18.0, macCatalyst 18.0, *) else { return }
    let pages = ["a", "b", "c"].map { HeardPage($0) }
    let tabs = pages.map { page in UITab(title: page.name, image: nil, identifier: page.name) { _ in page } }
    let bar = UITabBarController(tabs: tabs), window = heardWindow(bar)
    defer { window.isHidden = true }
    func state() -> String { "\(bar.selectedTab?.identifier ?? "-")\(bar.selectedIndex)\((bar.selectedViewController as? HeardPage)?.name ?? "-")" }
    bar.selectedTab = tabs[1]
    finishChanges()
    check(state() == "b1b" && heardCalls() == "b.load b.wA0 a.wD0 b.iA0 a.dD0 b.dA0", "a tab is selected (system): \(state())")
    tabs[1].isHidden = true
    finishChanges()
    check(state() == "b1b" && heardCalls() == "" && pages[1].view.window === window, "hiding the selected tab leaves it selected (system): \(state())")
    check(bar.tabBar.items?.map { $0.title ?? "-" } == ["a", "c"], "the bar has the others")
    tabs[0].isHidden = true
    finishChanges()
    check(state() == "b1b" && heardCalls() == "", "hiding another one before it leaves the index (system): \(state())")
    bar.selectedTab = tabs[0]
    finishChanges()
    check(state() == "a0a" && heardCalls() == "a.wA0 b.wD0 a.iA0 b.dD0 a.dA0", "a hidden one can be selected (system): \(state())")
    tabs[2].isHidden = true
    finishChanges()
    check(state() == "a0a" && heardCalls() == "", "with all hidden it stays (system): \(state())")
    bar.selectedTab = tabs[2]
    tabs[2].isHidden = false
    finishChanges()
    check(state() == "c2c" && bar.tabBar.items?.map { $0.title ?? "-" } == ["c"] && bar.tabBar.selectedItem?.title == "c", "one shown again is in the bar: \(state())")
}

/// The stack of a navigation controller.
@MainActor func runNavigationChangeTests() {
    let a = HeardPage("A"), b = HeardPage("B"), c = HeardPage("C"), d = HeardPage("D"), listener = StackListener()
    let window = heardWindow(HeardPage("I")), nav = UINavigationController(rootViewController: a)
    defer { window.isHidden = true }
    nav.delegate = unsafeBitCast(listener, to: (any UINavigationControllerDelegate).self)
    _ = heardCalls()
    stages("the stack in the window", window, "I.wD0", "A.load A.wA0M will(A)0 did(A)0 A.iA0M", "I.dD0 A.dA0M A.dM+") { window.rootViewController = nav }
    stages("a push", window, "B.wM+", "B.load A.wD0 B.wA0M will(B)0 A.dD0 B.iA0M B.dA0M B.dM+ did(B)0", "") {
        nav.pushViewController(b, animated: false)
        check(nav.topViewController === b && nav.visibleViewController === b && nav.navigationBar.items?.count == 2 && nav.transitionCoordinator == nil
              && !b.isViewLoaded && a.view.window === window, "the stack and the bar change at once, and the views do not (system)")
    }
    stages("two pushes", window, "C.wM+ D.wM+", "D.load B.wD0 D.wA0M will(D)0 B.dD0 D.iA0M D.dA0M D.dM+ did(D)0", "") {
        nav.pushViewController(c, animated: false)
        nav.pushViewController(d, animated: false)
    }
    check(!c.isViewLoaded, "one that is never on top is not loaded (system)")
    stages("a push and a pop", window, "D.wM- C.wM- C.dM-", "D.wD0M B.wA0 will(B)0 B.iA0 D.dD0M D.dM- B.dA0 did(B)0", "") {
        nav.popViewController(animated: false)
        nav.popViewController(animated: false)
    }
    stages("none", window, "A.wM- A.dM- B.wM-", "B.wD0M B.dD0M B.dM- did(nil)0", "") { nav.viewControllers = [] }
    stages("one again", window, "A.wM+", "A.wA0M will(A)0 A.iA0M A.dA0M A.dM+ did(A)0", "") { nav.viewControllers = [a] }
    // An animated one has its coordinator at once, and its views in the layout.
    stages("an animated push", window, "B.wM+", "A.wD1 B.wA1M will(B)1 B.iA1M", "A.dD1 B.dA1M B.dM+ did(B)1", wait: 0.7) {
        nav.pushViewController(b, animated: true)
        check(nav.topViewController === b && nav.transitionCoordinator != nil && b.view.window == nil, "with its coordinator at the call (system)")
    }
    // A change asked for before an animated one is over waits for it, and is not in the stack before that.
    stages("a push and a pop, animated", window, "C.wM+", "C.load B.wD1 C.wA1M will(C)1 C.iA1M",
           "B.dD1 C.dA1M C.dM+ did(C)1 C.wM- C.wD1M B.wA1 will(B)1 B.iA1 C.dD1M C.dM- B.dA1 did(B)1", wait: 1.2) {
        nav.pushViewController(c, animated: true)
        check(nav.popViewController(animated: true) === c && nav.viewControllers.count == 3, "a pop before the push started waits (system)")
    }
    nav.pushViewController(c, animated: true)
    window.layoutIfNeeded()
    _ = heardCalls()
    nav.popViewController(animated: false)
    check(heardCalls() == "B.dD1 C.dA1M C.dM+ did(C)1 C.wM-" && nav.topViewController === b, "a change during a push ends the push first (system)")
    finishChanges()
    check(heardCalls() == "C.wD0M B.wA0 will(B)0 B.iA0 C.dD0M C.dM- B.dA0 did(B)0", "and comes after it (system)")
    // Off screen nothing is heard of the appearance.
    window.rootViewController = d
    finishChanges()
    _ = heardCalls()
    nav.pushViewController(c, animated: false)
    finishChanges()
    check(heardCalls() == "C.wM+", "a push out of the window tells only of the move (system)")
    window.rootViewController = nav
    finishChanges()
    let rest = heardCalls()
    check(rest == "D.wD0 C.wA0M will(C)0 C.iA0M did(C)0 D.dD0 C.dA0M C.dM+", "the rest comes with the window (system): \(rest)")
}

/// A page that says when it is asked for its orientations.
private final class TurningPage: HeardPage {
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { hear("\(name).turns"); return super.supportedInterfaceOrientations }
}

/// Which controllers are asked for their orientations as they are shown..
@MainActor func runOrientationAskingTests() {
    let window = heardWindow(HeardPage("Start")), a = TurningPage("A"), c = TurningPage("C"), d = TurningPage("D")
    defer { window.isHidden = true; finishChanges(); _ = heardCalls() }
    func asked(_ name: String, _ expected: String, _ change: () -> Void) {
        change()
        finishChanges(0.7)
        let calls = heardCalls().split(separator: " ").filter { $0.hasSuffix(".turns") || $0.contains(".wA") || $0.contains(".iA") }.joined(separator: " ")
        check(calls == expected, "\(name): \(calls)")
    }
    asked("a root (system)", "A.wA0 A.turns A.iA0") { window.rootViewController = a }
    let nav = UINavigationController(rootViewController: c)
    asked("a navigation controller's (system)", "C.wA0M C.turns C.iA0M") { window.rootViewController = nav }
    asked("a push (system)", "D.wA0M D.turns D.iA0M") { nav.pushViewController(d, animated: false) }
    asked("an animated pop (system)", "C.wA1 C.iA1") { nav.popViewController(animated: true) }
    let tabs = UITabBarController()
    tabs.viewControllers = [TurningPage("T0"), TurningPage("T1")]
    asked("a tab bar controller's (system)", "T0.wA0 T0.turns T0.iA0") { window.rootViewController = tabs }
    asked("another tab (system)", "T1.wA0 T1.turns T1.iA0") { tabs.selectedIndex = 1 }
    let host = TurningPage("H"), part = TurningPage("K")
    host.addChild(part)
    host.view.addSubview(part.view)
    part.didMove(toParent: host)
    _ = heardCalls()
    asked("a container's, the child first (system)", "H.wA0 K.wA0 K.turns H.turns H.iA0 K.iA0") { window.rootViewController = host }

    // A navigation controller's delegate has the answer for it.
    final class Turner: NSObject, UINavigationControllerDelegate {
        func navigationControllerSupportedInterfaceOrientations(_ navigationController: UINavigationController) -> UIInterfaceOrientationMask { .landscape }
        func navigationControllerPreferredInterfaceOrientation(forPresentation navigationController: UINavigationController) -> UIInterfaceOrientation { .landscapeLeft }
    }
    let turner = Turner()
    check(nav.supportedInterfaceOrientations == .all && nav.preferredInterfaceOrientationForPresentation == .portrait, "a navigation controller turns to all")
    nav.delegate = turner
    check(nav.supportedInterfaceOrientations == .landscape && nav.preferredInterfaceOrientationForPresentation == .landscapeLeft, "unless its delegate says otherwise (system)")
}

/// When the columns of a split view join it, and what a program reads before.
@MainActor func runSplitStartTests() {
    let window = heardWindow(HeardPage("Start"), width: 1000, height: 700), away = HeardPage("Away")
    defer { window.isHidden = true; finishChanges(); _ = heardCalls() }
    window.traitOverrides.horizontalSizeClass = .regular
    for columns in [2, 3] {
        let split = UISplitViewController(style: columns == 2 ? .doubleColumn : .tripleColumn), list = HeardPage("P"), middle = HeardPage("U"), detail = HeardPage("S"), name = "\(columns) columns"
        split.preferredDisplayMode = columns == 2 ? .oneBesideSecondary : .twoBesideSecondary
        split.setViewController(list, for: .primary)
        if columns == 3 { split.setViewController(middle, for: .supplementary) }
        split.setViewController(detail, for: .secondary)
        check(heardCalls() == "" && list.parent == nil && list.navigationController == nil && list.splitViewController == nil && split.children.isEmpty && !list.isViewLoaded,
              "\(name): a controller given is alone before the first layout (system)")
        check(split.viewControllers == (columns == 2 ? [list, detail] : [list, middle, detail]), "\(name): and is listed (system)")
        let first = window.rootViewController as! HeardPage
        stages("\(name): the start", window, "\(first.name).wD0 P.load",
               columns == 2 ? "P.wM+ S.wM+ S.load P.wA0M S.wA0M P.iA0M S.iA0M" : "U.wM+ U.load P.wM+ S.wM+ S.load P.wA0M U.wA0M S.wA0M P.iA0M U.iA0M S.iA0M",
               "\(first.name).dD0 " + (columns == 2 ? "" : "U.dA0M U.dM+ ") + "P.dA0M P.dM+ S.dA0M S.dM+") { window.rootViewController = split }
        check(list.navigationController != nil && list.navigationController?.parent === split && split.children.count == columns && split.viewControllers.first === list,
              "\(name): each is on a navigation controller then, and the list is as it was (system)")
        let all = columns == 2 ? ["P", "S"] : ["U", "P", "S"], back = columns == 2 ? "S.iA0 P.iA0" : "S.iA0 U.iA0 P.iA0"
        stages("\(name): gone", window, all.map { $0 + ".wD0 " }.joined() + "\(columns == 2 ? "Away.load Away.wA0" : "Away.wA0 Away.iA0")", columns == 2 ? "Away.iA0" : "", all.map { $0 + ".dD0 " }.joined() + "Away.dA0") { window.rootViewController = away }
        stages("\(name): and back", window, "Away.wD0 " + all.map { $0 + ".wA0 " }.joined() + back, "", "Away.dD0 " + all.map { $0 + ".dA0" }.joined(separator: " ")) { window.rootViewController = split }
        window.rootViewController = away
        finishChanges()
        _ = heardCalls()
    }
}
