import Foundation
import UIKit

// Pushes and pops that slide, and a pop that follows a finger.

private final class SlidingPage: UIViewController {
    var log: [String] = []
    init(_ title: String) { super.init(nibName: nil, bundle: nil); self.title = title }
    required init?(coder: NSCoder) { nil }
    override func viewWillAppear(_ animated: Bool) { log.append("will appear \(animated)") }
    override func viewDidAppear(_ animated: Bool) { log.append("did appear") }
    override func viewWillDisappear(_ animated: Bool) { log.append("will disappear") }
    override func viewDidDisappear(_ animated: Bool) { log.append("did disappear") }
}

@MainActor private func wait() { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.6)) }

@MainActor func runNavigationMotionTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 400))
    window.windowLevel = .alert
    let a = SlidingPage("a"), b = SlidingPage("b"), c = SlidingPage("c")
    let nav = UINavigationController(rootViewController: a)
    window.rootViewController = nav
    window.makeKeyAndVisible()
    finishChanges()
    window.layoutIfNeeded()
    defer { window.isHidden = true }

    // A push.
    a.log = []
    nav.pushViewController(b, animated: true)
    finishChanges()
    check(nav.topViewController === b && a.log == ["will disappear"] && b.log == ["will appear true"], "a push starts: \(a.log) \(b.log)")
    check(a.view.window === window && b.view.window === window && b.view.layer.animation(forKey: "position") != nil, "with both views on screen while one slides in")
    check(b.view.safeAreaInsets.top > 0, "laid out for the bar already: \(b.view.safeAreaInsets)")
    wait()
    check(a.log.last == "did disappear" && b.log.last == "did appear" && a.view.window == nil && b.view.superview === nav.view, "and ends: \(a.log) \(b.log)")
    check(b.view.frame == nav.view.bounds, "with the new view in place: \(b.view.frame)")

    // Another change before it is over.
    nav.pushViewController(c, animated: true)
    finishChanges()
    _ = nav.popViewController(animated: false)
    finishChanges()
    check(nav.topViewController === b && c.log == ["will appear true", "did appear", "will disappear", "did disappear"] && c.parent == nil,
          "a change ends a slide that is going on: \(c.log)")
    wait()
    check(b.view.superview === nav.view && b.view.frame == nav.view.bounds, "which moves nothing afterwards: \(b.view.frame)")

    // A finger takes a pop along.
    var time: TimeInterval = 100_000
    func drag(from start: CGPoint, to ends: [CGFloat], y: CGFloat? = nil) -> Finger {
        time += 10
        let finger = Finger(window, start.x, start.y, at: time)
        for x in ends { time += 0.2; finger.move(x, y ?? start.y, at: time) }
        return finger
    }
    a.log = []; b.log = []
    let back = drag(from: CGPoint(x: 2, y: 200), to: [30, 90])
    check(nav.topViewController === a && a.log == ["will appear true"], "a drag from the edge starts the pop: \(a.log)")
    let moved = b.view.frame.minX
    check(moved > 50 && moved <= 90 && a.view.frame.minX < 0 && a.view.frame.minX > -90, "with the views where the finger has them: \(moved) \(a.view.frame.minX)")
    // What a program animates along waits for the finger too, in the bar as anywhere.
    let inBar = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    nav.navigationBar.addSubview(inBar)
    defer { inBar.removeFromSuperview() }
    _ = nav.transitionCoordinator?.animate(alongsideTransition: { _ in inBar.center.x = 105 }, completion: nil)
    wait()
    let along = inBar.layer.presentation()?.position.x ?? 0
    check(along > 5 && along < 60 && inBar.center.x == 105, "an animation along with the pop is held with it: \(along)")
    // It rests before it lifts, not far enough.
    time += 1
    back.move(90, 200, at: time)
    back.up(at: time + 0.5)
    wait()
    check(nav.topViewController === b && b.view.superview === nav.view && b.view.frame == nav.view.bounds && nav.viewControllers.count == 2,
          "lifted before the middle it goes back: \(nav.viewControllers.count)")
    check(inBar.center.x == 5 && inBar.layer.animationKeys()?.isEmpty ?? true, "what went along goes back: \(inBar.center.x)")
    check(a.log.last == "did disappear" && b.log.last == "did appear" && b.parent === nav, "and says so: \(a.log) \(b.log)")
    let on = drag(from: CGPoint(x: 2, y: 200), to: [30, 200])
    on.up(at: time + 0.5)
    wait()
    check(nav.viewControllers.count == 1 && a.view.superview === nav.view && a.view.frame == nav.view.bounds && b.parent == nil, "past it the pop is done")
    let root = drag(from: CGPoint(x: 2, y: 200), to: [30, 200])
    root.up(at: time + 0.5)
    check(nav.viewControllers.count == 1 && nav.topViewController === a, "the root stays")

    // The pan over the content goes one way only.
    nav.pushViewController(b, animated: false)
    finishChanges()
    let down = drag(from: CGPoint(x: 150, y: 100), to: [152, 154], y: 300)
    down.up(at: time + 0.1)
    let left = drag(from: CGPoint(x: 250, y: 200), to: [200, 50])
    left.up(at: time + 0.1)
    wait()
    check(nav.topViewController === b, "a pan down or back over the content pops nothing")

    // Where the layout runs from right to left, the pop starts at the right edge and goes left.
    let edge = nav.interactivePopGestureRecognizer as? UIScreenEdgePanGestureRecognizer
    let content = nav.view.gestureRecognizers?.first { $0 is UIPanGestureRecognizer && $0 !== edge }
    check(edge != nil && content != nil, "a pop from the edge, and one from the content")
    check(edge?.edges == .left, "the pop starts at the left edge")
    nav.view.semanticContentAttribute = .forceRightToLeft
    check(edge?.edges == .right, "and at the right one as soon as the layout is turned around")
    content?.isEnabled = false
    a.log = []; b.log = []
    let wrong = drag(from: CGPoint(x: 2, y: 200), to: [30, 200])
    wrong.up(at: time + 0.5)
    wait()
    check(nav.topViewController === b && a.log.isEmpty && b.log.isEmpty, "a drag from the left edge then starts nothing: \(a.log) \(b.log)")
    let turned = drag(from: CGPoint(x: 298, y: 200), to: [270, 210])
    check(nav.topViewController === a && b.view.frame.minX < -50 && a.view.frame.minX > 0, "one from the right edge takes the pop along: \(b.view.frame.minX) \(a.view.frame.minX)")
    turned.move(100, 200, at: time + 0.2)
    turned.up(at: time + 0.7)
    wait()
    check(nav.viewControllers.count == 1 && a.view.frame == nav.view.bounds && b.parent == nil, "and past the middle it is done")
    nav.pushViewController(b, animated: false)
    finishChanges()
    content?.isEnabled = true
    let over = drag(from: CGPoint(x: 250, y: 200), to: [200, 50])
    over.up(at: time + 0.5)
    wait()
    check(nav.viewControllers.count == 1, "the pan over the content goes left too")
    nav.view.semanticContentAttribute = .unspecified
    nav.pushViewController(b, animated: false)
    finishChanges()

    // Bars that slide.
    let shown = nav.navigationBar.frame, inset = b.view.safeAreaInsets.top
    let count = nav.view.subviews.count
    nav.setNavigationBarHidden(true, animated: true)
    check(nav.isNavigationBarHidden && nav.navigationBar.isHidden && b.view.safeAreaInsets.top < inset, "a bar is hidden at once")
    check(nav.view.subviews.count == count + 1, "while its picture slides away: \(nav.view.subviews.count)")
    let picture = nav.view.subviews.first { $0 !== b.view && $0 !== nav.navigationBar && $0 !== nav.toolbar }
    check(picture?.layer.animation(forKey: "position") != nil && (picture?.frame.maxY ?? 1) <= 0, "over the top edge: \(String(describing: picture?.frame))")
    wait()
    check(nav.view.subviews.count == count, "the picture goes")
    nav.setNavigationBarHidden(false, animated: true)
    check(!nav.navigationBar.isHidden && nav.navigationBar.frame == shown, "and shows where it was: \(nav.navigationBar.frame)")
    check(nav.navigationBar.layer.animation(forKey: "transform") != nil, "after sliding in")
    wait()
    nav.setToolbarHidden(false, animated: true)
    let foot = nav.toolbar.frame
    check(!nav.toolbar.isHidden && foot.maxY == nav.view.bounds.maxY - nav.view.safeAreaInsets.bottom && nav.toolbar.layer.animation(forKey: "transform") != nil,
          "a toolbar slides in to the bottom edge: \(foot)")
    wait()
    nav.setToolbarHidden(true, animated: true)
    let last = nav.view.subviews.first { $0 !== b.view && $0 !== nav.navigationBar && $0 !== nav.toolbar }
    check(nav.toolbar.isHidden && last?.layer.animation(forKey: "position") != nil && (last?.frame.minY ?? 0) >= nav.view.bounds.maxY,
          "and its picture out over it: \(String(describing: last?.frame))")
    wait()
    check(nav.view.subviews.count == count, "which goes as well")

    // A bar shows other items by dissolving to them.
    let bar = nav.navigationBar
    let row = bar.frame.height
    nav.pushViewController(c, animated: false)
    finishChanges()
    check(bar.layer.animation(forKey: "transition") == nil, "a change that is not animated dissolves nothing")
    nav.setViewControllers([a, b], animated: true)
    finishChanges()
    check((bar.layer.animation(forKey: "transition") as? CATransition)?.type == .fade, "one that is dissolves the bar")
    wait()
    let alone = UINavigationBar(frame: CGRect(x: 0, y: 100, width: 300, height: 44))
    window.addSubview(alone)
    alone.setItems([UINavigationItem(title: "one")], animated: false)
    check(alone.layer.animation(forKey: "transition") == nil, "as in a bar of its own")
    alone.setItems([UINavigationItem(title: "two")], animated: true)
    check((alone.layer.animation(forKey: "transition") as? CATransition)?.type == .fade && alone.topItem?.title == "two", "which has its new items at once")
    alone.removeFromSuperview()

    // The bar grows for a large title, and shrinks back.
    let large = SlidingPage("large")
    bar.prefersLargeTitles = true
    a.navigationItem.largeTitleDisplayMode = .never
    b.navigationItem.largeTitleDisplayMode = .never
    large.navigationItem.largeTitleDisplayMode = .always
    nav.view.setNeedsLayout()
    window.layoutIfNeeded()
    wait()
    check(bar.frame.height == row && bar.layer.animation(forKey: "bounds") == nil, "a small title's bar: \(bar.frame)")
    nav.pushViewController(large, animated: true)
    finishChanges()
    check(bar.frame.height > row && bar.layer.animation(forKey: "bounds") != nil, "grows during a push: \(bar.frame)")
    wait()
    _ = nav.popViewController(animated: true)
    finishChanges()
    check(bar.frame.height == row && bar.layer.animation(forKey: "bounds") != nil, "and shrinks during a pop: \(bar.frame)")
    wait()
}

/// Columns, sidebars and searches that move, and are where they belong at once.
@MainActor func runColumnMotionTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 1000, height: 600))
    window.windowLevel = .alert
    defer { window.isHidden = true }
    let split = UISplitViewController(style: .doubleColumn), side = SlidingPage("side"), main = SlidingPage("main")
    split.setViewController(side, for: .primary)
    split.setViewController(main, for: .secondary)
    split.preferredDisplayMode = .oneBesideSecondary
    // With the sidebar look the other column goes on under this one, and has nothing to take.
    split.primaryBackgroundStyle = .none
    window.rootViewController = split
    window.makeKeyAndVisible()
    finishChanges()
    window.layoutIfNeeded()
    let frame = side.view.frame, wide = main.view.frame, count = split.view.subviews.count
    split.hide(.primary)
    check(side.view.window == nil && main.view.frame.width == 1000, "a hidden column is gone at once: \(main.view.frame)")
    check(split.view.subviews.count == count, "while its picture slides away: \(split.view.subviews.count)")
    check(main.view.layer.animationKeys()?.isEmpty == false, "and the other column takes the room")
    wait()
    check(split.view.subviews.count == count - 1, "the picture goes")
    split.show(.primary)
    check(side.view.frame == frame && main.view.frame == wide && side.navigationController?.view.layer.animation(forKey: "transform") != nil, "a shown one slides in: \(side.view.frame)")
    wait()
    check(side.view.transform == .identity && side.view.frame == frame, "to its place")
    UIView.setAnimationsEnabled(false)
    split.hide(.primary)
    check(split.view.subviews.count == count - 1, "without animations nothing slides")
    UIView.setAnimationsEnabled(true)
}
