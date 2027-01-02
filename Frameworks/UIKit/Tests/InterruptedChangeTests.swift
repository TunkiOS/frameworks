import Foundation
import UIKit

// Changes of a container that it is taken away from, covered in or brought back with before they are shown: two calls in one
// turn of the run loop. The expected calls are those recorded from the system on Mac Catalyst 27.0, unless a check's name
// does not say so; README.md says where the two differ and why.

/// A delegate of both containers, which writes down what it is told and may give an animator.
@MainActor private final class Interrupted: NSObject, UINavigationControllerDelegate, UITabBarControllerDelegate {
    var fades = false
    /// The animator for the stack, if there is to be one.
    var stackFade: Fade?
    var tabFade: Fade?
    func navigationController(_ navigationController: UINavigationController, willShow viewController: UIViewController, animated: Bool) { hear("will(\(viewController.title ?? "-"))\(animated ? 1 : 0)") }
    func navigationController(_ navigationController: UINavigationController, didShow viewController: UIViewController, animated: Bool) { hear("did(\(viewController.title ?? "-"))\(animated ? 1 : 0)") }
    func navigationController(_ navigationController: UINavigationController, animationControllerFor operation: UINavigationController.Operation,
                              from fromVC: UIViewController, to toVC: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? {
        hear("anim(\(fromVC.title ?? "-")>\(toVC.title ?? "-"))")
        return stackFade
    }
    func tabBarController(_ tabBarController: UITabBarController, animationControllerForTransitionFrom fromVC: UIViewController, to toVC: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? {
        guard fades else { return nil }
        hear("anim(\(fromVC.title ?? "-")>\(toVC.title ?? "-"))")
        return tabFade ?? Fade()
    }
}

@MainActor private final class Fade: NSObject, UIViewControllerAnimatedTransitioning {
    /// Whether the change happens only where its animation ran to its end.
    var needsEnd = false
    func transitionDuration(using transitionContext: (any UIViewControllerContextTransitioning)?) -> TimeInterval { 0.2 }
    func animateTransition(using context: any UIViewControllerContextTransitioning) {
        hear("run")
        if let view = context.view(forKey: .to) { context.containerView.addSubview(view) }
        UIView.animate(withDuration: 0.2, animations: { context.view(forKey: .to)?.alpha = 0.9 }, completion: { finished in
            hear("over")
            context.completeTransition(self.needsEnd ? finished : !context.transitionWasCancelled)
        })
    }
}

/// Checks what is heard at each of some calls and as the run loop goes on after it, which nothing but the run loop lays out.
@MainActor private func steps(_ name: String, wait: TimeInterval = 0.8, _ expected: [String], _ changes: () -> Void...) {
    for (index, change) in changes.enumerated() {
        change()
        let now = heardCalls()
        check(now == expected[index * 2], "\(name), at call \(index + 1): \(now)")
        finishChanges(wait)
        let later = heardCalls()
        check(later == expected[index * 2 + 1], "\(name), after call \(index + 1): \(later)")
    }
}

@MainActor func runInterruptedChangeTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 800)), listener = Interrupted()
    window.makeKeyAndVisible()
    defer { window.isHidden = true; finishChanges(); _ = heardCalls() }
    runInterruptedStackTests(window, listener)
    runInterruptedTabTests(window, listener)
    runUnfinishedAnimatorTests(window, listener)
}

/// Animators that complete their change only if their animation finished, which it does not where the container leaves the
/// window while it runs: the change is cancelled out of sight. After a push and another tab the system tells the pages the
/// same; after a pop, and with another root, it says that the page that stays appeared out of sight, which it did not.
@MainActor private func runUnfinishedAnimatorTests(_ window: UIWindow, _ listener: Interrupted) {
    var a = HeardPage("A"), b = a, c = a, x = a, other = a, cover = a, nav = UINavigationController(), tabs = UITabBarController()
    let fade = Fade()
    fade.needsEnd = true
    defer { (listener.stackFade, listener.tabFade, listener.fades) = (nil, nil, false) }
    /// Starts a change of the stack, or of the tabs, and has it run for a moment.
    func begin(_ change: () -> Void) {
        (a, b, c, x, other, cover) = (HeardPage("A"), HeardPage("B"), HeardPage("C"), HeardPage("X"), HeardPage("O"), HeardPage("F", .fullScreen))
        (listener.stackFade, listener.tabFade, listener.fades) = (nil, nil, false)
        nav = UINavigationController(rootViewController: a)
        nav.delegate = listener
        nav.pushViewController(b, animated: false)
        tabs = UITabBarController()
        tabs.viewControllers = [nav, x]
        window.rootViewController = tabs
        finishChanges(0.1)
        tabs.delegate = listener
        (listener.stackFade, listener.tabFade, listener.fades) = (fade, fade, true)
        _ = heardCalls()
        change()
        window.layoutIfNeeded()
        // The tab bar controller's starts in the next turn.
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.03))
        listener.fades = false
        let began = heardCalls()
        check(began.contains("run") && !began.contains("over"), "the animator runs: \(began)")
    }
    /// Checks that a change was cancelled out of sight without a word of the page that stays but that it disappeared.
    func settled(_ name: String, _ stays: HeardPage, _ goes: HeardPage) {
        let heard = heardCalls()
        check(heard.contains("over") && !heard.contains("\(stays.name).wA") && !heard.contains("\(stays.name).dA") && !heard.contains("will(") && !heard.contains("did("),
              "\(name): the page that stays does not appear out of sight: \(heard)")
        check(heard.contains("\(stays.name).dD") && heard.contains("\(goes.name).dD"), "\(name): both have disappeared: \(heard)")
        check(!stays.isViewAppeared && !goes.isViewAppeared && nav.transitionCoordinator == nil && tabs.transitionCoordinator == nil && goes.viewIfLoaded?.superview == nil, "\(name): neither is there")
    }
    /// The page that stays appears once as its container is back.
    func returned(_ name: String, _ stays: HeardPage) {
        finishChanges(0.1)
        let heard = heardCalls()
        check(heard.components(separatedBy: "\(stays.name).wA0").count == 2 && heard.components(separatedBy: "\(stays.name).dA0").count == 2, "\(name): it appears as they are back (system): \(heard)")
        check(stays.isViewAppeared && stays.view.window === window, "\(name): and is there (system)")
    }
    for pops in [false, true] {
        let name = pops ? "a pop" : "a push"
        func change() { if pops { nav.popViewController(animated: true) } else { nav.pushViewController(c, animated: true) } }
        begin(change)
        tabs.selectedIndex = 1
        finishChanges(0.3)
        settled("\(name) and another tab", b, pops ? a : c)
        check(nav.viewControllers == [a, b], "\(name): the stack is as it was (system)")
        tabs.selectedIndex = 0
        returned("\(name) and another tab", b)
        begin(change)
        window.rootViewController = other
        finishChanges(0.3)
        settled("\(name) and another root", b, pops ? a : c)
        window.rootViewController = tabs
        returned("\(name) and another root", b)
    }
    begin { nav.pushViewController(c, animated: true) }
    nav.present(cover, animated: false)
    finishChanges(0.3)
    let covered = heardCalls()
    check(!covered.contains("B.wA") && covered.contains("C.dD") && covered.contains("B.dD") && !b.isViewAppeared, "a push and a full-screen presentation: nobody appears under it: \(covered)")
    nav.dismiss(animated: false)
    returned("a push and a full-screen presentation", b)
    // And here.
    begin { tabs.selectedIndex = 1 }
    window.rootViewController = other
    finishChanges(0.3)
    settled("a tab and another root", b, x)
    check(tabs.selectedIndex == 0, "the old tab is the one selected (system)")
    window.rootViewController = tabs
    returned("a tab and another root", b)
}

/// The stack of a navigation controller in the first of two tabs, with A and B on it.
@MainActor private func runInterruptedStackTests(_ window: UIWindow, _ listener: Interrupted) {
    var a = HeardPage("A"), b = a, c = a, x = a, other = a, cover = a, nav = UINavigationController(), tabs = UITabBarController()
    func fresh() {
        (a, b, c, x, other, cover) = (HeardPage("A"), HeardPage("B"), HeardPage("C"), HeardPage("X"), HeardPage("O"), HeardPage("F", .fullScreen))
        nav = UINavigationController(rootViewController: a)
        nav.delegate = listener
        nav.pushViewController(b, animated: false)
        tabs = UITabBarController()
        tabs.viewControllers = [nav, x]
        window.rootViewController = tabs
        finishChanges(0.1)
        _ = heardCalls()
    }
    func hide(_ animated: Bool) { nav.present(cover, animated: animated) { hear("done") } }
    func reveal(_ animated: Bool = false) { nav.dismiss(animated: animated) { hear("gone") } }

    // Away before the change is shown.
    fresh()
    steps("a push and another tab (system)",
          ["C.wM+ anim(B>C) X.load X.wA0 B.wD0", "X.iA0 B.dD0 X.dA0", "X.wD0", "C.load C.wA0M will(C)1 did(C)1 C.iA0M X.dD0 C.dA0M C.dM+ did(C)0"],
          { nav.pushViewController(c, animated: true); tabs.selectedIndex = 1 }, { tabs.selectedIndex = 0 })
    check(c.isViewAppeared && !b.isViewAppeared && c.view.window === window && nav.viewControllers == [a, b, c] && nav.transitionCoordinator == nil, "the one pushed is there then (system)")
    fresh()
    steps("a push and another root (system)",
          ["C.wM+ anim(B>C) B.wD0 O.load O.wA0", "O.iA0 B.dD0 O.dA0", "O.wD0", "C.load C.wA0M will(C)1 did(C)1 C.iA0M O.dD0 C.dA0M C.dM+"],
          { nav.pushViewController(c, animated: true); window.rootViewController = other }, { window.rootViewController = tabs })
    fresh()
    steps("a push at once and another tab (system)",
          ["C.wM+ X.load X.wA0 B.wD0", "X.iA0 B.dD0 X.dA0", "X.wD0", "C.load C.wA0M will(C)0 did(C)0 C.iA0M X.dD0 C.dA0M C.dM+ did(C)0"],
          { nav.pushViewController(c, animated: false); tabs.selectedIndex = 1 }, { tabs.selectedIndex = 0 })
    fresh()
    steps("a push at once and another root (system)",
          ["C.wM+ B.wD0 O.load O.wA0", "O.iA0 B.dD0 O.dA0", "O.wD0", "C.load C.wA0M will(C)0 did(C)0 C.iA0M O.dD0 C.dA0M C.dM+"],
          { nav.pushViewController(c, animated: false); window.rootViewController = other }, { window.rootViewController = tabs })
    // The system says that A disappears, which nobody saw.
    fresh()
    steps("a pop and another tab",
          ["B.wM- anim(B>A) X.load X.wA0 B.wD0M", "X.iA0 B.dD0M B.dM- X.dA0", "X.wD0", "A.load A.wA0M will(A)1 did(A)1 A.iA0M X.dD0 A.dA0M did(A)0"],
          { nav.popViewController(animated: true); tabs.selectedIndex = 1 }, { tabs.selectedIndex = 0 })
    check(a.isViewAppeared && b.parent == nil && b.view.superview == nil, "the one popped is gone")
    fresh()
    steps("a push, a pop that waits for it, and another tab (system)",
          ["C.wM+ anim(B>C) X.load X.wA0 B.wD0", "X.iA0 B.dD0 X.dA0", "X.wD0", "C.load C.wA0M will(C)1 did(C)1 C.iA0M X.dD0 C.dA0M C.dM+ did(C)0"],
          { nav.pushViewController(c, animated: true); nav.popViewController(animated: true); tabs.selectedIndex = 1 }, { tabs.selectedIndex = 0 })
    // The system has D's move between the other calls.
    fresh()
    let d = HeardPage("D")
    steps("a push at once, one that waits for it, and another tab",
          ["C.wM+ X.load X.wA0 B.wD0", "X.iA0 B.dD0 X.dA0 D.wM+", "X.wD0", "D.load D.wA0M will(D)0 did(D)0 D.iA0M X.dD0 D.dA0M D.dM+ did(D)0"],
          { nav.pushViewController(c, animated: false); nav.pushViewController(d, animated: true); tabs.selectedIndex = 1 }, { tabs.selectedIndex = 0 })
    // What the program gave the coordinator of a push that does not come is run all the same, which the system never does.
    fresh()
    nav.pushViewController(c, animated: true)
    _ = nav.transitionCoordinator?.animate(alongsideTransition: { _ in hear("along") }, completion: { _ in hear("after") })
    tabs.selectedIndex = 1
    finishChanges(0.1)
    let given = heardCalls()
    check(given.contains("along after") && nav.transitionCoordinator == nil, "the coordinator ends with the change: \(given)")

    // Under a presentation.
    fresh()
    steps("a push and a full-screen presentation",
          ["C.wM+ anim(B>C) F.load B.wD1 F.wA1P", "F.iA1P F.dA1P B.dD1 C.load done", "", "F.wD0P C.wA0 C.iA0 C.dA0 C.dM+ F.dD0P gone"],
          { nav.pushViewController(c, animated: true); hide(true) }, { reveal() })
    check(c.isViewAppeared && c.view.window === window && nav.viewControllers == [a, b, c], "the one pushed is there when it goes (system)")
    fresh()
    steps("a push at once and a presentation (system)",
          ["C.wM+ F.load", "C.load B.wD0 C.wA0 will(C)0 B.dD0 C.iA0 C.dA0 C.dM+ did(C)0 C.wD0 F.wA0P F.iA0P F.dA0P C.dD0 done", "", "F.wD0P C.wA0 C.iA0 C.dA0 F.dD0P gone"],
          { nav.pushViewController(c, animated: false); hide(false) }, { reveal() })
    fresh()
    hide(false)
    finishChanges(0.1)
    _ = heardCalls()
    steps("a push under a presentation (system)", ["C.wM+", "", "", "F.wD0P C.load C.wA0 will(C)0 did(C)0 C.iA0 C.dA0 C.dM+ F.dD0P gone"],
          { nav.pushViewController(c, animated: true) }, { reveal() })
    for animated in [false, true] {
        fresh()
        hide(false)
        finishChanges(0.1)
        _ = heardCalls()
        let one = animated ? 1 : 0
        steps("a push as a presentation goes, \(one) (system)", ["C.wM+ C.load", "F.wD\(one)P C.wA\(one) C.iA0 C.dA\(one) C.dM+ F.dD\(one)P gone"],
              { reveal(animated); nav.pushViewController(c, animated: true) })
    }

    // Brought back and changed at once.
    fresh()
    tabs.selectedIndex = 1
    finishChanges(0.1)
    _ = heardCalls()
    steps("the tab and a push (system)",
          ["B.wA0 will(B)0 X.wD0 B.iA0 C.wM+ anim(B>C)", "C.load B.wD1 C.wA1M will(C)1 C.iA1M X.dD0 B.dD1 C.dA1M C.dM+ did(C)1"],
          { tabs.selectedIndex = 0; nav.pushViewController(c, animated: true); check(nav.transitionCoordinator != nil, "a push with the tab has a coordinator (system)") })
    fresh()
    tabs.selectedIndex = 1
    finishChanges(0.1)
    _ = heardCalls()
    steps("the tab and a pop (system)",
          ["B.wA0 will(B)0 X.wD0 B.iA0 B.wM- anim(B>A)", "A.load B.wD1M A.wA1M will(A)1 A.iA1M X.dD0 B.dD1M B.dM- A.dA1M did(A)1"],
          { tabs.selectedIndex = 0; nav.popViewController(animated: true) })
    fresh()
    window.rootViewController = other
    finishChanges(0.1)
    _ = heardCalls()
    steps("the root and a push (system)",
          ["O.wD0 B.wA0 will(B)0 B.iA0 C.wM+ anim(B>C)", "C.load B.wD1 C.wA1M will(C)1 C.iA1M O.dD0 B.dD1 C.dA1M C.dM+ did(C)1"],
          { window.rootViewController = tabs; nav.pushViewController(c, animated: true) })
    // One that was never seen shows what is on top at once.
    let first = HeardPage("A"), second = HeardPage("B"), stack = UINavigationController(rootViewController: first)
    stack.delegate = listener
    _ = heardCalls()
    steps("a new stack and a push (system)", ["C.wD0 B.wM+", "B.load B.wA0M will(B)0 did(B)0 B.iA0M C.dD0 B.dA0M B.dM+"],
          { window.rootViewController = stack; stack.pushViewController(second, animated: true) })

    // Changes that wait for each other on screen.
    let third = HeardPage("C"), fourth = HeardPage("D"), fifth = HeardPage("E")
    steps("pushes one after the other (system)", wait: 1.5,
          ["C.wM+ anim(B>C)", "C.load B.wD1 C.wA1M will(C)1 C.iA1M B.dD1 C.dA1M C.dM+ did(C)1 D.wM+ D.load C.wD0 D.wA0M will(D)0 C.dD0 D.iA0M D.dA0M D.dM+ did(D)0 "
           + "E.wM+ anim(D>E) E.load D.wD1 E.wA1M will(E)1 E.iA1M D.dD1 E.dA1M E.dM+ did(E)1"],
          {
              stack.pushViewController(third, animated: true)
              stack.pushViewController(fourth, animated: false)
              stack.pushViewController(fifth, animated: true)
          })
    check(stack.viewControllers == [first, second, third, fourth, fifth], "all are there in the end (system)")
}

/// Three tabs.
@MainActor private func runInterruptedTabTests(_ window: UIWindow, _ listener: Interrupted) {
    var a = HeardPage("A"), b = a, c = a, other = a, cover = a, tabs = UITabBarController()
    func fresh(fades: Bool = false) {
        (a, b, c, other, cover) = (HeardPage("A"), HeardPage("B"), HeardPage("C"), HeardPage("O"), HeardPage("F", .fullScreen))
        tabs = UITabBarController()
        tabs.viewControllers = [a, b, c]
        listener.fades = fades
        tabs.delegate = listener
        window.rootViewController = tabs
        finishChanges(0.1)
        _ = heardCalls()
    }
    func hide(_ animated: Bool) { tabs.present(cover, animated: animated) { hear("done") } }
    func reveal() { tabs.dismiss(animated: false) { hear("gone") } }

    for animated in [false, true] {
        fresh()
        let one = animated ? 1 : 0
        steps("a tab and a presentation, \(one) (system)",
              ["B.load B.wA0 A.wD0 F.load", "B.iA0 A.dD0 B.dA0 B.wD\(one) F.wA\(one)P F.iA\(one)P F.dA\(one)P B.dD\(one) done", "", "F.wD0P B.wA0 B.iA0 B.dA0 F.dD0P gone"],
              { tabs.selectedIndex = 1; hide(animated) }, { reveal() })
    }
    fresh()
    steps("two tabs and a presentation (system)",
          ["B.load B.wA0 A.wD0 C.load C.wA0 B.iA0 B.wD0 F.load", "C.iA0 A.dD0 B.dD0 C.dA0 C.wD0 F.wA0P F.iA0P F.dA0P C.dD0 done"],
          { tabs.selectedIndex = 1; tabs.selectedIndex = 2; hide(false) })
    fresh()
    steps("a root and a presentation (system)", ["A.wD0 O.load O.wA0 F.load", "O.iA0 O.wD0 F.wA0P F.iA0P A.dD0 O.dD0 F.dA0P done"],
          { window.rootViewController = other; other.present(cover, animated: false) { hear("done") } })
    other.dismiss(animated: false)
    finishChanges(0.1)
    // The system has O's viewIsAppearing first.
    fresh()
    steps("a tab and another root", ["B.load B.wA0 A.wD0 B.iA0 B.wD0 O.load O.wA0", "A.dD0 B.dD0 O.iA0 O.dA0", "O.wD0 B.wA0", "B.iA0 O.dD0 B.dA0"],
          { tabs.selectedIndex = 1; window.rootViewController = other }, { window.rootViewController = tabs })

    // With an animator. The system runs it out of the window, and leaves A without its viewDidDisappear until then.
    fresh(fades: true)
    steps("an animated tab and another root", ["anim(A>B) B.load A.wD0 O.load O.wA0", "O.iA0 A.dD0 O.dA0", "O.wD0 B.wA0", "B.iA0 O.dD0 B.dA0"],
          { tabs.selectedIndex = 1; window.rootViewController = other }, { window.rootViewController = tabs })
    check(tabs.selectedIndex == 1 && b.isViewAppeared && !a.isViewAppeared && b.view.window === window && a.view.window == nil && tabs.transitionCoordinator == nil, "the tab is the one chosen (system)")
    fresh(fades: true)
    tabs.selectedIndex = 1
    window.rootViewController = other
    window.rootViewController = tabs
    finishChanges(0.5)
    let heard = heardCalls()
    check(b.isViewAppeared && !a.isViewAppeared && heard.components(separatedBy: "A.wD").count == heard.components(separatedBy: "A.dD").count, "one that went and came back at once has told both: \(heard)")
    // The tabs change as they would, under the presentation that comes.
    fresh(fades: true)
    tabs.selectedIndex = 1
    hide(false)
    check(heardCalls() == "anim(A>B) B.load F.load", "a presentation waits for an animated tab (system)")
    finishChanges(0.8)
    let all = heardCalls()
    check(all.hasPrefix("B.wA1 A.wD1 run ") && all.contains(" B.wD0 F.wA0P F.iA0P F.dA0P B.dD0 done") && all.contains("A.dD1") && !all.contains("B.dA"), "and starts after it has (system): \(all)")
    reveal()
    finishChanges(0.1)
    check(heardCalls() == "F.wD0P B.wA0 B.iA0 B.dA0 F.dD0P gone" && b.isViewAppeared, "the new tab is there when it goes (system)")
    listener.fades = false
}

/// The pages of a page view controller in the first of two tabs.
@MainActor func runInterruptedPageTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 800))
    window.makeKeyAndVisible()
    defer { window.isHidden = true; finishChanges(); _ = heardCalls() }
    var a = HeardPage("A"), b = a, c = a, d = a, x = a, other = a, cover = a, pages = UIPageViewController(), tabs = UITabBarController()
    func fresh(_ style: UIPageViewController.TransitionStyle) {
        (a, b, c, d) = (HeardPage("A"), HeardPage("B"), HeardPage("C"), HeardPage("D"))
        (x, other, cover) = (HeardPage("X"), HeardPage("O"), HeardPage("F", .fullScreen))
        pages = UIPageViewController(transitionStyle: style, navigationOrientation: .horizontal)
        pages.setViewControllers([a], direction: .forward, animated: false)
        tabs = UITabBarController()
        tabs.viewControllers = [pages, x]
        window.rootViewController = tabs
        finishChanges(0.1)
        _ = heardCalls()
    }
    func set(_ page: HeardPage, _ animated: Bool) { pages.setViewControllers([page], direction: .forward, animated: animated) { hear("\(page.name)=\($0 ? 1 : 0)") } }

    // Scrolling, a turn that has not begun as the pages go is not heard of but by the page that is gone.
    fresh(.scroll)
    steps("a page to scroll to and another root (system)",
          ["A.wM- B.wM+ B.dM+ B.load O.load O.wA0", "O.iA0 O.dA0 A.wD1M A.dD1M B=1 A.wM- A.dM-", "O.wD0 B.wA0", "B.iA0 O.dD0 B.dA0"],
          { set(b, true); window.rootViewController = other }, { window.rootViewController = tabs })
    check(b.isViewAppeared && !a.isViewAppeared && b.view.window === window && pages.children == [b], "the page is there when they are back (system)")
    fresh(.scroll)
    steps("a page to scroll to and another tab (system)",
          ["A.wM- B.wM+ B.dM+ B.load X.load X.wA0", "X.iA0 X.dA0 A.wD1M A.dD1M B=1 A.wM- A.dM-", "B.wA0 X.wD0", "B.iA0 X.dD0 B.dA0"],
          { set(b, true); tabs.selectedIndex = 1 }, { tabs.selectedIndex = 0 })
    // The system does not say that A moves while it disappears.
    fresh(.scroll)
    steps("a page to scroll to and a presentation",
          ["A.wM- B.wM+ B.dM+ B.load F.load", "F.wA0P F.iA0P F.dA0P done A.wD1M A.dD1M B=1 A.wM- A.dM-", "", "F.wD0P B.wA0 B.iA0 B.dA0 F.dD0P"],
          { set(b, true); pages.present(cover, animated: false) { hear("done") } }, { pages.dismiss(animated: false) })
    // Pages set as their controller comes back. The system says that A moves here, which was done moving long before.
    for animated in [false, true] {
        fresh(.scroll)
        tabs.selectedIndex = 1
        finishChanges(0.1)
        _ = heardCalls()
        steps("the tab and a page to scroll to, \(animated ? 1 : 0)", animated
              ? ["A.wA0 X.wD0 A.iA0 A.wM- B.wM+ B.dM+ B.load", "X.dD0 B.wA1 A.wD1M B.iA1 B.dA1 A.dD1M B=1 A.wM- A.dM-"]
              : ["A.wA0 X.wD0 A.iA0 A.wM- B.wM+ B.dM+ B.load B.wA0 A.wD0M A.dD0M A.wM- A.dM- B.iA0 B.dA0 B=1", "X.dD0"],
              { tabs.selectedIndex = 0; set(b, animated) })
    }

    // Curling, one that is not animated ends all that goes on or waits.
    fresh(.pageCurl)
    steps("three pages to curl to, the last at once",
          ["B.load B.wA1 B.wM+ B.dM+ A.wD1 A.wM- A.dD1 A.dM- B.iA1 B.dA1 B=0 C=0 B.wM- B.wD0M B.dD0M B.dM- D.wM+ D.load D.wA0M D.iA0M D.dA0M D.dM+ D=1", ""],
          { set(b, true); set(c, true); set(d, false) })
    check(pages.viewControllers == [d] && pages.children == [d] && d.isViewAppeared && ![a, b, c].contains(where: \.isViewAppeared) && d.view.window === window && !c.isViewLoaded, "the last one alone is there")
    // What a completion asks for comes before the change that ended its own.
    fresh(.pageCurl)
    pages.setViewControllers([b], direction: .forward, animated: true) { _ in set(c, true) }
    set(d, false)
    finishChanges(0.8)
    check(pages.viewControllers == [d] && pages.children == [d] && d.isViewAppeared && !c.isViewAppeared, "a page asked for by a completion is replaced too")
    _ = heardCalls()
    // The system has the second page's calls in the first one's, and has it hear them as it waits.
    fresh(.pageCurl)
    steps("two pages to curl to and another root",
          ["B.load B.wA1 B.wM+ B.dM+ A.wD1 B.iA0 B.wD0 O.load O.wA0", "O.iA0 A.dD0 B.dD0 O.dA0 A.wM- A.dM- B=0 B.wM- B.dM- C.wM+ C.load C.dM+ C=0", "O.wD0 C.wA0", "C.iA0 O.dD0 C.dA0"],
          { set(b, true); set(c, true); window.rootViewController = other }, { window.rootViewController = tabs })
    fresh(.pageCurl)
    tabs.selectedIndex = 1
    finishChanges(0.1)
    _ = heardCalls()
    steps("the tab and a page curled to (system)", ["A.wA0 X.wD0 A.iA0 A.wM- A.wD0M A.dD0M A.dM- B.wM+ B.load B.wA0M B.iA0M B.dA0M B.dM+ B=1", "X.dD0"],
          { tabs.selectedIndex = 0; set(b, false) })
}

/// Whether controllers that were presented are let go, and what their presentation controllers are then.
@MainActor func runPresentationReleaseTests() {
    final class Maker: NSObject, UIViewControllerTransitioningDelegate {
        final class Own: UIPresentationController {}
        func presentationController(forPresented presented: UIViewController, presenting: UIViewController?, source: UIViewController) -> UIPresentationController? {
            hear("make(\(presenting?.title ?? "nil"),\(source === presented ? "self" : source.title ?? "-"))")
            return Own(presentedViewController: presented, presenting: presenting)
        }
    }
    let root = HeardPage("R"), window = heardWindow(root), maker = Maker()
    defer { window.isHidden = true; finishChanges(); _ = heardCalls() }
    let styles: [(String, UIModalPresentationStyle)] = [("full screen", .fullScreen), ("over full screen", .overFullScreen), ("page sheet", .pageSheet), ("form sheet", .formSheet),
                                                        ("current context", .currentContext), ("custom", .custom), ("popover", .popover)]
    for (name, style) in styles {
        for (animated, read) in [(false, false), (false, true), (true, false)] {
            weak var page: HeardPage?
            weak var view: UIView?
            weak var presentation: UIPresentationController?
            autoreleasepool {
                let shown = HeardPage("P", style)
                (page, view) = (shown, shown.view)
                if style == .custom { shown.transitioningDelegate = maker }
                shown.popoverPresentationController?.sourceView = root.view
                if read { _ = shown.presentationController }
                root.present(shown, animated: animated)
                finishChanges(animated ? 0.6 : 0.1)
                presentation = shown.presentationController
                check(presentation?.presentedViewController === shown && shown.view.window === window, "\(name): it is shown")
                root.dismiss(animated: animated)
                finishChanges(animated ? 0.6 : 0.1)
            }
            finishChanges()
            check(page == nil && view == nil && presentation == nil, "\(name), \(animated ? "animated" : "at once")\(read ? ", asked before" : ""): it is gone once dismissed (system)")
        }
        weak var unused: HeardPage?
        weak var presentation: UIPresentationController?
        autoreleasepool {
            let page = HeardPage("P", style)
            if style == .custom { page.transitioningDelegate = maker }
            (unused, presentation) = (page, page.presentationController)
            _ = page.popoverPresentationController?.adaptiveSheetPresentationController
            check(presentation != nil && presentation === page.presentationController, "\(name): one made when asked for stays (system)")
        }
        finishChanges()
        check(unused == nil && presentation == nil, "\(name): nor does one that was only asked for keep its controller (system)")
    }

    // Two over each other, an alert, and one whose window gets another root.
    weak var lower: HeardPage?
    weak var upper: HeardPage?
    weak var alert: UIAlertController?
    autoreleasepool {
        let one = HeardPage("1", .fullScreen), two = HeardPage("2", .pageSheet), asks = UIAlertController(title: "a", message: "b", preferredStyle: .alert)
        asks.addAction(UIAlertAction(title: "c", style: .default))
        (lower, upper, alert) = (one, two, asks)
        root.present(one, animated: false)
        finishChanges(0.1)
        one.present(two, animated: false)
        finishChanges(0.1)
        two.present(asks, animated: false)
        finishChanges(0.1)
        window.rootViewController = HeardPage("S")
        finishChanges(0.1)
    }
    finishChanges()
    check(lower == nil && upper == nil && alert == nil, "all over a root are gone with it (system)")

    // The presentation controller of each presentation is another one.
    window.rootViewController = root
    finishChanges()
    let sheet = HeardPage("P", .pageSheet), before = sheet.sheetPresentationController
    before?.prefersGrabberVisible = true
    root.present(sheet, animated: false)
    finishChanges(0.1)
    check(sheet.presentationController === before && sheet.sheetPresentationController?.prefersGrabberVisible == true, "one set up before is the one that presents (system)")
    var seen: UIPresentationController?
    root.dismiss(animated: false) { seen = sheet.presentationController }
    check(sheet.presentationController === before, "as long as it goes on (system)")
    finishChanges(0.1)
    check(seen != nil && seen !== before && sheet.presentationController === seen && sheet.sheetPresentationController?.prefersGrabberVisible == false, "the completion finds a new one, set up as any (system)")
    check(before?.presentedViewController === sheet && before?.containerView == nil, "the old one still has its controller (system)")

    // A presentation controller that is kept for a controller that never came.
    var kept: UIPresentationController?
    weak var gone: HeardPage?
    autoreleasepool {
        let page = HeardPage("P", .pageSheet)
        (kept, gone) = (page.presentationController, page)
    }
    check(gone == nil && kept?.value(forKey: "presentedViewController") == nil, "does not keep that one (system)")
    kept = nil

    // A custom style asks the transitioning delegate, once for each presentation.
    _ = heardCalls()
    let custom = HeardPage("P", .custom)
    check(custom.presentationController == nil, "without a delegate there is none (system)")
    let split = UISplitViewController(), box = UIAlertController(title: "a", message: nil, preferredStyle: .alert), search = UISearchController(searchResultsController: nil)
    check(split.modalPresentationStyle == .custom && split.sheetPresentationController != nil && split.presentationController === split.sheetPresentationController, "but a split view controller has a sheet's (system)")
    for own in [split, box, search] {
        own.modalPresentationStyle = .custom
        check(own.presentationController != nil, "\(type(of: own)) always has one (system)")
    }
    custom.transitioningDelegate = maker
    let made = custom.presentationController
    check(made is Maker.Own && heardCalls() == "make(nil,self)" && custom.presentationController === made && heardCalls() == "", "with one it is the delegate's, asked once (system)")
    root.present(custom, animated: false)
    finishChanges(0.1)
    let calls = heardCalls()
    check(custom.presentationController === made && !calls.contains("make"), "which presents (system): \(calls)")
    root.dismiss(animated: false)
    finishChanges(0.1)
    _ = heardCalls()
    root.present(custom, animated: false)
    check(heardCalls() == "make(nil,R)", "and the next time it is asked again (system)")
    finishChanges(0.1)
    root.dismiss(animated: false)
    finishChanges(0.1)
}
