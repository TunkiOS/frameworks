import Foundation
import UIKit

// The margins of a controller's view, and the safe area of views that go past their superview. Values "(system)" are those of
// the system's UIKit on Mac Catalyst 27.0, whose window has a title bar 41 points high over the content; the tests' has none.

private final class MarginView: UIView {
    static var calls: [String] = []
    override func layoutMarginsDidChange() { super.layoutMarginsDidChange(); Self.calls.append("margins") }
    override func safeAreaInsetsDidChange() { super.safeAreaInsetsDidChange(); Self.calls.append("safe") }
}

private final class Marked: UIViewController {
    override func loadView() { view = MarginView(frame: CGRect(x: 0, y: 0, width: 100, height: 100)) }
    override func viewLayoutMarginsDidChange() { super.viewLayoutMarginsDidChange(); MarginView.calls.append("controller margins") }
    override func viewSafeAreaInsetsDidChange() { super.viewSafeAreaInsetsDidChange(); MarginView.calls.append("controller safe") }
}

private func insets(_ top: CGFloat, _ left: CGFloat, _ bottom: CGFloat, _ right: CGFloat) -> UIEdgeInsets {
    UIEdgeInsets(top: top, left: left, bottom: bottom, right: right)
}

@MainActor func runControllerMarginTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 600, height: 500))
    window.makeKeyAndVisible()
    defer { window.isHidden = true }
    func root(_ width: CGFloat, _ controller: UIViewController = UIViewController()) -> UIViewController {
        window.frame.size.width = width
        window.rootViewController = controller
        window.layoutIfNeeded()
        return controller
    }
    for (width, side) in [(337, 16), (402, 16), (411, 20), (635, 20)] as [(CGFloat, CGFloat)] {
        let margins = root(width).view.layoutMargins
        check(margins == insets(0, side, 0, side), "a window's controller has margins at the sides only (system): \(width) \(margins)")
    }
    let page = root(600)
    check(page.systemMinimumLayoutMargins == NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20), "the system's least (system)")

    // The program's own, and without the system's least.
    page.view.layoutMargins = insets(1, 2, 3, 4)
    check(page.view.layoutMargins == insets(1, 20, 3, 20), "the program's are at least those (system): \(page.view.layoutMargins)")
    page.viewRespectsSystemMinimumLayoutMargins = false
    check(page.view.layoutMargins == insets(1, 2, 3, 4), "unless it says otherwise (system): \(page.view.layoutMargins)")
    page.viewRespectsSystemMinimumLayoutMargins = true
    page.additionalSafeAreaInsets = insets(10, 0, 5, 0)
    check(page.view.layoutMargins == insets(11, 20, 8, 20), "the safe area adds to them: \(page.view.layoutMargins)")
    let plain = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 200))
    page.view.addSubview(plain)
    check(plain.layoutMargins == insets(18, 8, 8, 8), "a plain view has its own (system): \(plain.layoutMargins)")

    // A child's depend on where it is.
    let wide = root(600), child = UIViewController()
    wide.addChild(child)
    wide.view.addSubview(child.view)
    child.didMove(toParent: wide)
    for (x, left) in [(0, 20), (10, 10), (20, 0), (40, 0)] as [(CGFloat, CGFloat)] {
        child.view.frame = CGRect(x: x, y: 100, width: 300, height: 200)
        window.layoutIfNeeded()
        check(child.view.layoutMargins == insets(0, left, 0, 0), "a child's are what reaches into it (system): \(x) \(child.view.layoutMargins)")
    }
    child.view.frame = CGRect(x: 0, y: 100, width: 600, height: 200)
    window.layoutIfNeeded()
    check(child.view.layoutMargins == insets(0, 20, 0, 20), "both sides where it fills its parent (system): \(child.view.layoutMargins)")

    // A navigation controller's top has the bar too.
    let top = UIViewController(), nav = UINavigationController(rootViewController: top)
    _ = root(600, nav)
    check(top.view.layoutMargins.left == 20 && top.view.layoutMargins.top == top.view.safeAreaInsets.top && top.view.safeAreaInsets.top > 0,
          "a pushed one has them below the bar (system): \(top.view.layoutMargins)")

    // Who hears of a change.
    let marked = Marked()
    _ = root(600, marked)
    MarginView.calls = []
    marked.additionalSafeAreaInsets = insets(7, 0, 0, 0)
    window.layoutIfNeeded()
    check(MarginView.calls == ["margins", "controller margins", "safe", "controller safe"] || MarginView.calls == ["controller margins", "margins", "safe", "controller safe"],
          "the margins change before the safe area (system): \(MarginView.calls)")

    // Views past the edge of theirs.
    let holder = root(600)
    holder.additionalSafeAreaInsets = insets(41, 0, 0, 0)
    let tested = UIView()
    holder.view.addSubview(tested)
    for (y, height, want) in [(-10, 100, 41), (0, 100, 41), (10, 100, 31), (50, 100, 0), (-50, 20, 41)] as [(CGFloat, CGFloat, CGFloat)] {
        tested.frame = CGRect(x: 0, y: y, width: 100, height: height)
        check(tested.safeAreaInsets.top == want, "a view past the edge has no more than its superview's inset (system): \(y) \(height) \(tested.safeAreaInsets.top)")
    }
}
