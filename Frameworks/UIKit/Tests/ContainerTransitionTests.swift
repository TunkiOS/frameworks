import Foundation
import UIKit

// The animations a tab bar or navigation controller's delegate gives. What the context holds and the order of the
// calls are those of the system's UIKit in a window on Mac Catalyst 27.0, "(system)".

private var events: [String] = []
private func take() -> [String] { defer { events = [] }; return events }

private final class Loud: UIViewController {
    init(_ title: String) { super.init(nibName: nil, bundle: nil); self.title = title }
    required init?(coder: NSCoder) { nil }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); events.append("\(title!) willAppear \(animated)") }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); events.append("\(title!) didAppear") }
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); events.append("\(title!) willDisappear \(animated)") }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); events.append("\(title!) didDisappear") }
}

private final class Animator: NSObject, UIViewControllerAnimatedTransitioning {
    var context: (any UIViewControllerContextTransitioning)?
    func transitionDuration(using transitionContext: (any UIViewControllerContextTransitioning)?) -> TimeInterval { 0.2 }
    func animateTransition(using transitionContext: any UIViewControllerContextTransitioning) {
        context = transitionContext
        events.append("animate")
        if let view = transitionContext.view(forKey: .to) { transitionContext.containerView.addSubview(view) }
    }
    func animationEnded(_ transitionCompleted: Bool) { events.append("ended \(transitionCompleted)") }
}

private final class Director: NSObject, UITabBarControllerDelegate, UINavigationControllerDelegate {
    var animator: Animator?
    var interaction: UIPercentDrivenInteractiveTransition?
    func tabBarController(_ tabBarController: UITabBarController, animationControllerForTransitionFrom fromVC: UIViewController,
                          to toVC: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? {
        events.append("animator \(fromVC.title!) \(toVC.title!) at \(tabBarController.selectedIndex)")
        return animator
    }
    func tabBarController(_ tabs: UITabBarController, interactionControllerForAnimationController animator: any UIViewControllerAnimatedTransitioning) -> (any UIViewControllerInteractiveTransitioning)? { interaction }
    func navigationController(_ nav: UINavigationController, animationControllerFor operation: UINavigationController.Operation,
                              from fromVC: UIViewController, to toVC: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? {
        events.append("animator \(operation.rawValue) \(fromVC.title!) \(toVC.title!) of \(nav.viewControllers.count)")
        return animator
    }
    func navigationController(_ nav: UINavigationController, interactionControllerForAnimationController animator: any UIViewControllerAnimatedTransitioning) -> (any UIViewControllerInteractiveTransitioning)? { interaction }
    func navigationController(_ nav: UINavigationController, willShow viewController: UIViewController, animated: Bool) { events.append("willShow \(viewController.title!)") }
    func navigationController(_ nav: UINavigationController, didShow viewController: UIViewController, animated: Bool) { events.append("didShow \(viewController.title!)") }
}

private func onScreen(_ controller: UIViewController) -> UIWindow {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 1000, height: 700))
    window.rootViewController = controller
    window.makeKeyAndVisible()
    finishChanges()
    return window
}

@MainActor func runContainerTransitionTests() {
    runTabTransitionTests()
    runNavigationTransitionTests()
}

@MainActor private func runTabTransitionTests() {
    let a = Loud("a"), b = Loud("b"), c = Loud("c"), director = Director(), animator = Animator()
    let tabs = UITabBarController()
    tabs.viewControllers = [a, b, c]
    let window = onScreen(tabs)
    tabs.delegate = director
    _ = take()
    tabs.selectedIndex = 1
    finishChanges()
    check(take() == ["animator a b at 0", "b willAppear false", "a willDisappear false", "a didDisappear", "b didAppear"], "without an animator the change is at once")
    tabs.selectedIndex = 1
    check(take().isEmpty, "the selected tab asks for nothing (system)")

    director.animator = animator
    tabs.selectedIndex = 0
    check(take() == ["animator b a at 1"], "the delegate is asked in the call (system)")
    finishChanges()
    let started = take()
    check(started == ["a willAppear true", "b willDisappear true", "animate"], "and its animation starts as the window is laid out (system): \(started)")
    guard let context = animator.context else { check(false, "the animator has a context"); return }
    check(tabs.selectedIndex == 0 && b.view.superview === context.containerView && a.view.superview === context.containerView, "both views are in the container")
    check(context.isAnimated && !context.isInteractive && context.presentationStyle == .none, "an animated change of no presentation (system)")
    check(context.viewController(forKey: .from) === b && context.viewController(forKey: .to) === a, "between the two controllers")
    check(context.initialFrame(for: b) == tabs.view.bounds && context.finalFrame(for: b) == .zero && context.initialFrame(for: a) == .zero
          && context.finalFrame(for: a) == tabs.view.bounds, "the frames known (system)")
    context.completeTransition(true)
    check(take() == ["a didAppear", "b didDisappear", "ended true"], "it is over when the animator says so (system)")
    check(a.view.superview === tabs.view && b.view.superview == nil && context.containerView.superview == nil, "with the new view in place")
    context.completeTransition(true)
    check(take().isEmpty, "saying so again does nothing")

    // Driven interactively, then cancelled.
    let interaction = UIPercentDrivenInteractiveTransition()
    director.interaction = interaction
    tabs.selectedIndex = 2
    finishChanges()
    _ = take()
    check(animator.context?.isInteractive == true && tabs.selectedIndex == 2, "an interaction drives it (system)")
    interaction.update(0.5)
    interaction.cancel()
    check(animator.context?.transitionWasCancelled == true, "the context knows it was cancelled")
    animator.context?.completeTransition(false)
    check(take() == ["c willDisappear true", "c didDisappear", "a willAppear true", "a didAppear", "ended false"], "the change is undone (system)")
    check(tabs.selectedIndex == 0 && tabs.tabBar.selectedItem === a.tabBarItem && a.view.superview === tabs.view && c.view.superview == nil, "to the old tab (system)")

    // A change in the middle of one ends it first.
    director.interaction = nil
    tabs.selectedIndex = 1
    tabs.selectedIndex = 2
    finishChanges()
    animator.context?.completeTransition(true)
    check(tabs.selectedIndex == 2 && c.view.superview === tabs.view && b.view.superview == nil && a.view.superview == nil, "one change after another")

    // The tabs replaced in the middle of a change, with an animation of their own and without.
    let d = Loud("d"), e = Loud("e")
    tabs.selectedIndex = 0
    finishChanges()
    let first = animator.context!.containerView
    tabs.viewControllers = [d, e]
    finishChanges()
    let second = animator.context!.containerView
    check(first !== second && first.superview == nil && second.superview === tabs.view && d.view.superview === second, "new tabs end the change under way and start theirs")
    animator.context?.completeTransition(true)
    check(d.view.superview === tabs.view && second.superview == nil && [a, b, c].allSatisfy { $0.view.window == nil && $0.parent == nil }, "and end it too")
    tabs.selectedIndex = 1
    finishChanges()
    let third = animator.context!.containerView
    director.animator = nil
    tabs.viewControllers = [a, b]
    finishChanges()
    check(b.view.superview === tabs.view && third.superview == nil && d.view.window == nil && e.view.window == nil, "without an animation they are there at once, the one in the same place selected (system)")
    director.animator = animator
    _ = take()
    tabs.selectedIndex = 0
    finishChanges()
    animator.context?.completeTransition(true)
    check(take().filter { $0.contains("did") } == ["a didAppear", "b didDisappear"], "and hear of the changes after")
    tabs.viewControllers = [c]
    finishChanges()
    animator.context?.completeTransition(false)
    check(tabs.selectedViewController === c && c.view.superview === tabs.view && b.view.window == nil, "a cancelled change does not go back to a tab that is gone")
    window.isHidden = true
    _ = take()
}

@MainActor private func runNavigationTransitionTests() {
    let a = Loud("a"), b = Loud("b"), director = Director(), animator = Animator()
    let nav = UINavigationController(rootViewController: a)
    let window = onScreen(nav)
    nav.delegate = director
    director.animator = animator
    _ = take()
    nav.pushViewController(b, animated: true)
    finishChanges()
    check(take() == ["animator 1 a b of 2", "a willDisappear true", "b willAppear true", "willShow b", "animate"], "a push is animated (system)")
    check(nav.navigationBar.topItem === b.navigationItem && nav.topViewController === b, "the stack is the new one")
    animator.context?.completeTransition(true)
    check(take() == ["a didDisappear", "b didAppear", "didShow b", "ended true"], "and over (system)")
    check(b.view.superview === nav.view && a.view.superview == nil, "with the new view in place")

    nav.popViewController(animated: false)
    finishChanges()
    check(!events.contains { $0.hasPrefix("animator") } && nav.topViewController === a, "a change at once does not ask (system)")
    nav.pushViewController(b, animated: false)
    finishChanges()
    _ = take()

    let interaction = UIPercentDrivenInteractiveTransition()
    director.interaction = interaction
    nav.popViewController(animated: true)
    finishChanges()
    check(take().first == "animator 2 b a of 1", "a pop asks after the stack changed (system)")
    check(b.parent == nil && nav.viewControllers == [a], "the controller leaving is no child any more (system)")
    interaction.cancel()
    animator.context?.completeTransition(false)
    check(take() == ["a willDisappear true", "a didDisappear", "b willAppear true", "b didAppear", "willShow b", "didShow b", "ended false"], "a cancelled pop is undone (system)")
    check(nav.viewControllers.count == 2 && nav.topViewController === b && nav.navigationBar.items?.count == 2 && b.parent === nav
          && b.view.superview === nav.view && a.view.superview == nil, "the stack and the bar are as before (system)")

    let c = Loud("c")
    nav.pushViewController(c, animated: true)
    finishChanges()
    animator.context?.completeTransition(false)
    check(c.parent == nil && nav.topViewController === b, "a push that is cancelled leaves nothing behind")
    window.isHidden = true
    _ = take()
}
