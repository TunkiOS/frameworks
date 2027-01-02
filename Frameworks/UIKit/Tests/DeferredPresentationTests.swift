import Foundation
import UIKit

// When presentations and dismissals happen, and what a program reads and hears meanwhile. The expected calls are those
// recorded from the system on Mac Catalyst 27.0.

/// Writes down what a presentation controller of a program hears.
private final class HeardPresentation: UIPresentationController {
    override func presentationTransitionWillBegin() { super.presentationTransitionWillBegin(); hear("begin\(containerView == nil ? "-" : "+")") }
    override func presentationTransitionDidEnd(_ completed: Bool) { super.presentationTransitionDidEnd(completed); hear("end\(completed ? 1 : 0)") }
    override func dismissalTransitionWillBegin() { super.dismissalTransitionWillBegin(); hear("leave") }
    override func dismissalTransitionDidEnd(_ completed: Bool) { super.dismissalTransitionDidEnd(completed); hear("left\(completed ? 1 : 0)\(containerView == nil ? "-" : "+")") }
}

private final class HeardTransitions: NSObject, UIViewControllerTransitioningDelegate {
    func presentationController(forPresented presented: UIViewController, presenting: UIViewController?, source: UIViewController) -> UIPresentationController? {
        HeardPresentation(presentedViewController: presented, presenting: presenting)
    }
}

/// Checks what is heard at the call and as the run loop goes on.
@MainActor private func stages(_ name: String, _ now: String, _ later: String, wait: TimeInterval = 0.1, _ change: () -> Void) {
    change()
    var heard = heardCalls()
    check(heard == now, "\(name), at the call (system): \(heard)")
    finishChanges(wait)
    heard = heardCalls()
    check(heard == later, "\(name), later (system): \(heard)")
}

@MainActor func runDeferredPresentationTests() {
    let a = HeardPage("A"), b = HeardPage("B", .fullScreen), c = HeardPage("C", .overFullScreen), d = HeardPage("D", .overFullScreen)
    let window = heardWindow(a)
    defer { window.isHidden = true }
    /// Who presents whom, and who is coming (+) or going (-).
    func state() -> String {
        [a, b, c, d].compactMap { page in
            guard page.presentedViewController != nil || page.isBeingPresented || page.isBeingDismissed else { return nil }
            return page.name + (page.isBeingPresented ? "+" : "") + (page.isBeingDismissed ? "-" : "") + ((page.presentedViewController as? HeardPage).map { ">" + $0.name } ?? "")
        }.joined(separator: " ")
    }
    func present(_ from: UIViewController, _ to: UIViewController, animated: Bool = false) { from.present(to, animated: animated) { hear("done") } }
    func dismiss(_ from: UIViewController, animated: Bool = false) { from.dismiss(animated: animated) { hear("gone") } }

    stages("a full screen", "B.load", "A.wD0 B.wA0P B.iA0P B.dA0P A.dD0 done") {
        present(a, b)
        check(state() == "A>B B+" && b.view.window == nil && a.view.window === window && a.transitionCoordinator?.transitionDuration == 0
              && a.transitionCoordinator?.isAnimated == false, "both know of it at once, and the views are as they were (system): \(state())")
        check(b.presentationController?.containerView == nil, "there is no container yet (system)")
    }
    let container = b.presentationController?.containerView
    check(container != nil && container !== window && container?.superview === window && b.view.superview != nil && b.view.isDescendant(of: container!), "the container is a view of its own in the window (system)")
    check(a.view.window == nil && a.view.superview == nil && state() == "A>B", "what it covers is out of the window (system): \(state())")
    stages("its dismissal", "", "B.wD0P A.wA0 A.iA0 A.dA0 B.dD0P gone") {
        dismiss(a)
        check(state() == "A>B B-" && b.view.window === window && a.view.window == nil, "nor does a dismissal change the views at once (system): \(state())")
    }
    check(a.view.window === window && b.view.window == nil && state() == "" && container?.window == nil, "and then all is back (system): \(state())")

    // One after the other.
    stages("one presented and dismissed", "", "A.wD0 B.wA0P B.iA0P B.dA0P A.dD0 done B.wD0P A.wA0 A.iA0 A.dA0 B.dD0P gone") { present(a, b); dismiss(a) }
    stages("a chain in one go", "", "A.wD0 B.wA0P B.iA0P B.dA0P A.dD0 done C.load C.wA0P C.iA0P C.dA0P done") {
        present(a, b)
        present(b, c)
        check(state() == "A>B B+", "the second waits for the first (system): \(state())")
    }
    check(state() == "A>B B>C" && b.view.window === window && c.view.window === window, "both are there (system): \(state())")
    stages("both dismissed", "", "C.wD0P B.wD0P A.wA0 A.iA0 C.dD0P A.dA0 B.dD0P gone") {
        dismiss(a)
        check(state() == "A>B B->C C-", "all that go say so (system): \(state())")
    }
    check(state() == "" && a.view.window === window && b.view.window == nil && c.view.window == nil, "in one change (system)")
    stages("the last one by itself", "A.wD0 B.wA0P B.iA0P B.dA0P A.dD0 done C.wA0P C.iA0P C.dA0P done", "C.wD0P C.dD0P gone") { present(a, b); present(b, c); finishChanges(); dismiss(c) }
    stages("replaced", "", "B.wD0P A.wA0 A.iA0 A.dA0 B.dD0P gone D.load D.wA0P D.iA0P D.dA0P done") { dismiss(a); present(a, d) }
    check(state() == "A>D", "what is asked for during a dismissal comes after it (system): \(state())")
    stages("dismissed twice", "", "D.wD0P D.dD0P gone gone") { dismiss(a); dismiss(a) }
    stages("nothing to dismiss", "gone", "") { dismiss(a) }
    // A chain, of which one covers the other, goes in one change as well.
    (b.modalPresentationStyle, c.modalPresentationStyle) = (.overFullScreen, .fullScreen)
    stages("one that covers another", "", "B.wA0P B.iA0P B.dA0P done B.wD0 C.wA0P C.iA0P C.dA0P B.dD0 done") { present(a, b); present(b, c) }
    stages("dismissed in one go", "", "C.wD0P B.wA0P B.iA0P B.wD0P B.dD0P C.dD0P gone") { dismiss(a) }
    (b.modalPresentationStyle, c.modalPresentationStyle) = (.fullScreen, .overFullScreen)

    // Animated.
    stages("animated", "", "A.wD1 B.wA1P B.iA1P") { present(a, b, animated: true); check(a.transitionCoordinator?.transitionDuration == 0, "no duration before it runs (system)") }
    check(a.transitionCoordinator?.transitionDuration == 0.4 && a.transitionCoordinator?.containerView === b.presentationController?.containerView && state() == "A>B B+",
          "0.4 seconds then (system): \(a.transitionCoordinator?.transitionDuration ?? -1)")
    finishChanges(0.5)
    check(heardCalls() == "B.dA1P A.dD1 done" && state() == "A>B", "which it takes (system)")
    stages("its animated dismissal", "", "B.wD1P A.wA1 A.iA1") { dismiss(a, animated: true) }
    finishChanges(0.5)
    check(heardCalls() == "A.dA1 B.dD1P gone" && state() == "", "as long (system)")

    // A presentation controller of the program.
    let transitions = HeardTransitions(), own = HeardPage("P", .custom)
    own.transitioningDelegate = transitions
    stages("a program's own", "P.load", "begin+ P.wA0P P.iA0P end1 P.dA0P done") { present(a, own) }
    stages("and its dismissal", "", "leave P.wD0P left1+ P.dD0P gone") { dismiss(a) }

    // Another root takes what the old one presented with it, at once.
    present(a, b)
    finishChanges()
    _ = heardCalls()
    window.rootViewController = d
    check(heardCalls() == "B.wD0P A.wA0 A.iA0 A.dA0 B.dD0P A.wD0 D.wA0 D.iA0" && state() == "", "another root dismisses at once (system)")
    finishChanges()
    _ = heardCalls()

    // Out of a window there is nowhere to present.
    let e = HeardPage("E"), f = HeardPage("F"), g = HeardPage("G", .fullScreen)
    stages("a controller in no window", "E.load", "") { present(e, f) }
    stages("one that would fill the window", "G.load", "") { present(e, g) }
    check(e.presentedViewController == nil && f.presentingViewController == nil && g.presentingViewController == nil, "presents nothing (system)")

    // During a presentation a stack changes at once.
    let first = HeardPage("1"), second = HeardPage("2"), nav = UINavigationController(rootViewController: first)
    window.rootViewController = nav
    finishChanges()
    _ = heardCalls()
    stages("a push with a presentation", "2.wM+ 2.load 1.wD0 2.wA0 1.dD0 2.iA0 2.dA0 2.dM+", "D.wA0P D.iA0P D.dA0P done") {
        present(nav, d)
        nav.pushViewController(second, animated: false)
    }
    dismiss(nav)
    finishChanges()
    _ = heardCalls()
}
