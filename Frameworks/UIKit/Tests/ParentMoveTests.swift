import Foundation
import UIKit

// When a controller says it is moving to or from its parent, being presented or being dismissed: inside its appearance
// callbacks only, as observed on Mac Catalyst 27.0, "(system)".

private var moves: [String] = []
private func take() -> [String] { defer { moves = [] }; return moves }

/// Writes down what it says of itself in each appearance callback: T and F for to and from a parent, P and D for presented
/// and dismissed.
private final class Mover: UIViewController {
    init(_ title: String) { super.init(nibName: nil, bundle: nil); self.title = title }
    required init?(coder: NSCoder) { nil }
    var flags: String {
        (isMovingToParentViewController ? "T" : "") + (isMovingFromParentViewController ? "F" : "") + (isBeingPresented ? "P" : "") + (isBeingDismissed ? "D" : "")
    }
    private func hear(_ what: String) { moves.append("\(title!) \(what) \(flags)") }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); hear("will+") }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); hear("did+") }
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); hear("will-") }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); hear("did-") }
}

@MainActor func runParentMoveTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 1000, height: 700)), root = UIViewController()
    window.rootViewController = root
    window.makeKeyAndVisible()
    finishChanges()
    defer { window.isHidden = true }
    func join(_ child: UIViewController) {
        root.addChild(child)
        root.view.addSubview(child.view)
        child.didMove(toParent: root)
        finishChanges()
    }
    func leave(_ child: UIViewController) {
        child.willMove(toParent: nil)
        child.view.removeFromSuperview()
        child.removeFromParent()
        finishChanges()
    }

    // A program's own container.
    let a = Mover("a")
    root.addChild(a)
    check(a.flags == "", "a child that was added does not say it moves until it appears (system)")
    root.view.addSubview(a.view)
    a.didMove(toParent: root)
    finishChanges()
    var heard = take()
    check(heard == ["a will+ T", "a did+ T"] && a.flags == "", "it does as it appears (system): \(heard)")
    leave(a)
    finishChanges()
    heard = take()
    check(heard == ["a will- F", "a did- F"] && a.flags == "", "a child told that it leaves says so as it disappears (system): \(heard)")
    join(a)
    moves = []
    a.view.removeFromSuperview()
    a.removeFromParent()
    finishChanges()
    heard = take()
    check(heard == ["a will- ", "a did- "], "one that was not told does not (system): \(heard)")
    join(a)
    moves = []
    a.willMove(toParent: nil)
    a.didMove(toParent: root)
    a.view.removeFromSuperview()
    finishChanges()
    heard = take()
    check(heard == ["a will- ", "a did- "], "nor one that stays after all (system): \(heard)")
    a.removeFromParent()

    // The children of one that moves stay with it.
    let outer = Mover("outer"), inner = Mover("inner")
    outer.addChild(inner)
    outer.view.addSubview(inner.view)
    inner.didMove(toParent: outer)
    join(outer)
    finishChanges()
    heard = take()
    check(heard.contains("outer will+ T") && heard.contains("inner will+ ") && heard.contains("inner did+ "), "a child of the one that moves does not move (system): \(heard)")
    leave(outer)
    finishChanges()
    heard = take()
    check(heard.contains("outer did- F") && heard.contains("inner will- ") && heard.contains("inner did- "), "nor as it leaves (system): \(heard)")

    // A navigation controller.
    let first = Mover("1"), stack = UINavigationController(rootViewController: first), second = Mover("2")
    join(stack)
    moves = []
    stack.pushViewController(second, animated: false)
    finishChanges()
    heard = take()
    check(Set(heard) == ["1 will- ", "1 did- ", "2 will+ T", "2 did+ T"], "one pushed moves to its parent, and the one under it stays (system): \(heard)")
    stack.popViewController(animated: false)
    finishChanges()
    heard = take()
    check(Set(heard) == ["2 will- F", "2 did- F", "1 will+ ", "1 did+ "], "one popped moves from it, and the one under it only comes back (system): \(heard)")
    let over = Mover("over")
    over.modalPresentationStyle = .fullScreen
    stack.present(over, animated: false)
    finishChanges()
    heard = take()
    check(heard.contains("over will+ P") && heard.contains("over did+ P") && heard.contains("1 did- ") && over.flags == "", "one presented says that (system): \(heard)")
    stack.dismiss(animated: false)
    finishChanges()
    heard = take()
    check(heard.contains("over will- D") && heard.contains("over did- D") && heard.contains("1 did+ ") && over.flags == "", "and dismissed (system): \(heard)")
    leave(stack)
    finishChanges()
    heard = take()
    check(heard == ["1 will- ", "1 did- "], "the stack goes with its controllers in it (system): \(heard)")

    // Tabs do not move.
    let tabs = UITabBarController()
    tabs.viewControllers = [Mover("t1"), Mover("t2")]
    join(tabs)
    moves = []
    tabs.selectedIndex = 1
    finishChanges()
    heard = take()
    check(Set(heard) == ["t1 will- ", "t1 did- ", "t2 will+ ", "t2 did+ "], "choosing a tab moves nothing (system): \(heard)")
    leave(tabs)

    // A split view's columns.
    let split = UISplitViewController(style: .doubleColumn), old = Mover("old"), new = Mover("new")
    split.setViewController(Mover("side"), for: .primary)
    split.setViewController(old, for: .secondary)
    join(split)
    window.layoutIfNeeded()
    moves = []
    split.setViewController(new, for: .secondary)
    finishChanges()
    heard = take()
    check(Set(heard) == ["old will- F", "old did- F", "new will+ T", "new did+ T"], "a column's controller leaves for the next one (system): \(heard)")
    leave(split)

    // Pages.
    for style in [UIPageViewController.TransitionStyle.pageCurl, .scroll] {
        let pages = UIPageViewController(transitionStyle: style, navigationOrientation: .horizontal), curls = style == .pageCurl
        moves = []
        pages.setViewControllers([Mover("p1")], direction: .forward, animated: false)
        finishChanges()
    heard = take()
        check(heard == (curls ? ["p1 will+ T", "p1 did+ T"] : []), "a curling page controller off screen has its page appear at once (system): \(heard)")
        pages.setViewControllers([Mover("p2")], direction: .forward, animated: false)
        finishChanges()
    heard = take()
        check(Set(heard) == (curls ? ["p1 will- F", "p1 did- F", "p2 will+ T", "p2 did+ T"] : []), "and one replaced disappear (system): \(heard)")
        join(pages)
        window.layoutIfNeeded()
        finishChanges()
    heard = take()
        check(heard == (curls ? [] : ["p2 will+ ", "p2 did+ "]), "coming on screen then tells it nothing more (system): \(heard)")
        pages.setViewControllers([Mover("p3")], direction: .forward, animated: false)
        window.layoutIfNeeded()
        finishChanges()
    heard = take()
        check(heard.contains("p2 did- F") && heard.contains(curls ? "p3 did+ T" : "p3 did+ "), "on screen the one replaced moves from its parent (system): \(heard)")
        leave(pages)
        finishChanges()
    heard = take()
        check(heard == ["p3 will- ", "p3 did- "], "and the page goes with its controller (system): \(heard)")
    }
}
