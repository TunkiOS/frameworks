import Foundation
import UIKit

// What coordinates a program's animations with a change of controllers. "(system)" marks what was observed on Mac Catalyst
// 27.0. There the duration of a presentation reads 0 until it runs, and then 0.4; here it is that of the change all along.

private nonisolated(unsafe) var notes: [String] = []

private final class Asking: UIViewController {
    init(_ title: String) { super.init(nibName: nil, bundle: nil); self.title = title }
    required init?(coder: NSCoder) { nil }
    private func ask(_ call: String) {
        guard let coordinator = transitionCoordinator else { return notes.append("\(title!).\(call) none") }
        let from = coordinator.viewController(forKey: .from)?.title ?? "-", to = coordinator.viewController(forKey: .to)?.title ?? "-"
        notes.append("\(title!).\(call) \(from)>\(to) \(coordinator.isAnimated ? 1 : 0)")
        guard call.hasPrefix("will") else { return }
        let name = title!
        coordinator.animate(alongsideTransition: { _ in notes.append("\(name).along") }, completion: { notes.append("\(name).done \($0.isCancelled)") })
    }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); ask("willAppear") }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); ask("didAppear") }
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); ask("willDisappear") }
}

/// Moves the new view in, and ends when its animation does.
private final class Fader: NSObject, UIViewControllerAnimatedTransitioning, UINavigationControllerDelegate {
    let interaction = UIPercentDrivenInteractiveTransition()
    var drives = false, ended: [Bool] = []
    func transitionDuration(using context: (any UIViewControllerContextTransitioning)?) -> TimeInterval { 0.2 }
    func animateTransition(using context: any UIViewControllerContextTransitioning) {
        let to = context.view(forKey: .to)!
        context.containerView.addSubview(to)
        to.alpha = 0
        UIView.animate(withDuration: 0.2, animations: { to.alpha = 1 }) { _ in context.completeTransition(!context.transitionWasCancelled) }
    }
    func animationEnded(_ completed: Bool) { ended.append(completed) }
    func navigationController(_ nav: UINavigationController, animationControllerFor operation: UINavigationController.Operation,
                              from: UIViewController, to: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? { self }
    func navigationController(_ nav: UINavigationController, interactionControllerForAnimationController animator: any UIViewControllerAnimatedTransitioning) -> (any UIViewControllerInteractiveTransitioning)? {
        drives ? interaction : nil
    }
}

@MainActor private func run(_ seconds: TimeInterval = 0.7) { RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds)) }
@MainActor private func take() -> [String] { defer { notes = [] }; return notes }

@MainActor func runTransitionCoordinatorTests() {
    let a = Asking("A"), b = Asking("B"), c = Asking("C"), nav = UINavigationController(rootViewController: a)
    nav.title = "N"
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 600, height: 500))
    window.rootViewController = nav
    window.makeKeyAndVisible()
    finishChanges()
    window.layoutIfNeeded()
    defer { window.isHidden = true }
    check(nav.transitionCoordinator == nil && a.transitionCoordinator == nil, "none while nothing changes (system)")
    _ = take()

    nav.pushViewController(b, animated: true)
    check(nav.transitionCoordinator != nil && a.transitionCoordinator != nil && b.transitionCoordinator != nil, "a push has one from the call on (system)")
    check(nav.transitionCoordinator?.animate(alongsideTransition: nil) { _ in notes.append("outer done") } == true, "blocks can be given to it")
    run()
    var seen = take()
    check(seen.filter { !$0.contains("done") } == ["A.willDisappear A>B 1", "B.willAppear A>B 1", "A.along", "B.along", "B.didAppear A>B 1"], "the controllers ask it (system): \(seen)")
    check(Set(seen.filter { $0.contains("done") }) == ["A.done false", "B.done false", "outer done"] && seen.suffix(3).allSatisfy { $0.contains("done") },
          "what is to follow comes last (system): \(seen)")
    check(nav.transitionCoordinator == nil, "and then there is none (system)")
    nav.popViewController(animated: false)
    finishChanges()
    check(take() == ["B.willDisappear none", "A.willAppear none", "A.didAppear none"], "a pop at once has none (system)")

    c.modalPresentationStyle = .fullScreen
    a.present(c, animated: false)
    finishChanges()
    check(nav.presentedViewController === c, "presented")
    seen = take()
    check(seen.first == "A.willDisappear N>C 0" && seen.contains("C.willAppear N>C 0") && seen.contains("C.along") && seen.contains("C.done false"),
          "a presentation at once has one, which is not animated (system): \(seen)")
    c.dismiss(animated: false)
    finishChanges()
    seen = take()
    check(seen.first == "C.willDisappear C>N 0" && seen.contains("A.willAppear C>N 0"), "as its dismissal does (system): \(seen)")

    // Driven by a finger: the animation waits for it.
    let fader = Fader()
    nav.delegate = fader
    fader.drives = true
    nav.pushViewController(b, animated: true)
    window.layoutIfNeeded()
    fader.interaction.update(0.4)
    run(0.5)
    check(fader.ended.isEmpty && nav.transitionCoordinator?.isInteractive == true, "an animation that a finger moves does not end by itself (system)")
    fader.interaction.cancel()
    run()
    check(fader.ended == [false] && nav.topViewController === a, "cancelled it runs back, and the stack is as it was (system)")
    check(take().contains("B.done true"), "the coordinator says so (system)")
    nav.pushViewController(b, animated: true)
    window.layoutIfNeeded()
    fader.interaction.update(0.5)
    fader.interaction.finish()
    run()
    check(fader.ended == [false, true] && nav.topViewController === b, "finished it runs on to its end (system)")
    _ = take()
    nav.delegate = nil
    holdTests(nav, a, window)
    presentationTests(window)
}

/// Animates a mark, and shows or hides a view, in both directions.
private final class Mover: NSObject, UIViewControllerAnimatedTransitioning, UIViewControllerTransitioningDelegate, UINavigationControllerDelegate {
    let mark = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    var interaction: UIPercentDrivenInteractiveTransition?, kind = 0, context: (any UIViewControllerContextTransitioning)?
    func transitionDuration(using context: (any UIViewControllerContextTransitioning)?) -> TimeInterval { 0.3 }
    func animateTransition(using context: any UIViewControllerContextTransitioning) {
        self.context = context
        notes.append("start")
        if let to = context.view(forKey: .to) { context.containerView.addSubview(to) }
        context.containerView.addSubview(mark)
        mark.center = CGPoint(x: 5, y: 5)
        mark.backgroundColor = .systemRed
        let done = { (_: Bool) in
            notes.append("over \(Int(self.mark.center.x))")
            self.mark.removeFromSuperview()
            context.completeTransition(!context.transitionWasCancelled)
        }
        let move = { self.mark.center = CGPoint(x: 105, y: 5); self.mark.backgroundColor = .systemBlue }
        switch kind {
        case 1: UIView.animate(withDuration: 0.1, delay: 0.2, options: .curveLinear, animations: move, completion: done)
        case 2:
            let animator = UIViewPropertyAnimator(duration: 0.3, curve: .linear, animations: move)
            animator.addCompletion { _ in done(true) }
            animator.startAnimation()
        default: UIView.animate(withDuration: 0.3, delay: 0, options: .curveLinear, animations: move, completion: done)
        }
    }
    func animationEnded(_ completed: Bool) { notes.append("ended \(completed)") }
    func animationController(forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? { self }
    func animationController(forDismissed dismissed: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? { self }
    func interactionControllerForPresentation(using animator: any UIViewControllerAnimatedTransitioning) -> (any UIViewControllerInteractiveTransitioning)? { interaction }
    func interactionControllerForDismissal(using animator: any UIViewControllerAnimatedTransitioning) -> (any UIViewControllerInteractiveTransitioning)? { interaction }
    func navigationController(_ nav: UINavigationController, animationControllerFor operation: UINavigationController.Operation,
                              from: UIViewController, to: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? { self }
    func navigationController(_ nav: UINavigationController, interactionControllerForAnimationController animator: any UIViewControllerAnimatedTransitioning) -> (any UIViewControllerInteractiveTransitioning)? { interaction }
}

/// Where a view is seen, while it moves.
@MainActor private func seen(_ view: UIView) -> CGFloat { view.layer.presentation()?.position.x ?? -1 }

@MainActor private func near(_ value: CGFloat, _ wanted: CGFloat) -> Bool { abs(value - wanted) < 0.6 }

/// What a finger holds: the animator's animations, and those of the coordinator in whatever view they are.
@MainActor private func holdTests(_ nav: UINavigationController, _ root: UIViewController, _ window: UIWindow) {
    let mover = Mover(), inBar = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    nav.popToRootViewController(animated: false)
    finishChanges()
    nav.navigationBar.addSubview(inBar)
    nav.delegate = mover
    defer { nav.delegate = nil; inBar.removeFromSuperview() }
    for finishes in [false, true] {
        let drive = UIPercentDrivenInteractiveTransition()
        mover.interaction = drive
        inBar.center = CGPoint(x: 5, y: 5)
        nav.pushViewController(UIViewController(), animated: true)
        _ = nav.transitionCoordinator?.animate(alongsideTransition: { _ in inBar.center = CGPoint(x: 105, y: 5) }, completion: { _ in notes.append("along at \(Int(inBar.center.x))") })
        finishChanges()
        drive.update(0.25)
        run(0.6)
        let (mark, bar) = (seen(mover.mark), seen(inBar))
        check(near(mark, 30), "the animation is where the finger is (system): \(mark)")
        check(near(bar, 17.9), "and so is one in the navigation bar, on its own curve (system): \(bar)")
        check(mover.context?.containerView.layer.speed == 1 && nav.view.layer.speed == 1 && window.layer.speed == 1, "the layers of the views go on (system)")
        drive.update(0.5)
        run(0.1)
        check(near(seen(mover.mark), 55) && near(seen(inBar), 55), "both follow it (system): \(seen(mover.mark)) \(seen(inBar))")
        _ = take()
        if finishes { drive.finish() } else { drive.cancel() }
        run(0.05)
        let after = seen(inBar)
        check(finishes ? after > 55 && after < 105 : after < 55 && after > 5, "and run on or back from there (system): \(after)")
        run(0.5)
        let wanted = finishes ? 105 : 5
        check(take().filter { !$0.hasPrefix("A.") } == ["over \(wanted)", "along at \(wanted)", "ended \(finishes)"], "a cancelled one has the old values back before its completion (system)")
        check(seen(inBar) == CGFloat(wanted) && inBar.layer.animationKeys()?.isEmpty ?? true, "and nothing is left of it")
        check(mover.mark.backgroundColor == (finishes ? .systemBlue : .systemRed), "a color as it was set")
        nav.popToRootViewController(animated: false)
        finishChanges()
    }
    // An animation with a delay goes by the share of its own duration, and a property animator by itself.
    for (kind, quarter) in [(1, 30), (2, 105)] as [(Int, CGFloat)] {
        let drive = UIPercentDrivenInteractiveTransition()
        (mover.interaction, mover.kind) = (drive, kind)
        nav.pushViewController(UIViewController(), animated: true)
        finishChanges()
        drive.update(0.25)
        run(kind == 1 ? 0.5 : 0.25)
        let mark = seen(mover.mark)
        check(kind == 1 ? near(mark, quarter) : mark > 60, "kind \(kind) (system): \(mark)")
        drive.finish()
        run(0.5)
        nav.popToRootViewController(animated: false)
        finishChanges()
    }
    // A change that comes before the finger lifts ends the one it drives.
    let drive = UIPercentDrivenInteractiveTransition()
    (mover.interaction, mover.kind) = (drive, 0)
    inBar.center = CGPoint(x: 5, y: 5)
    nav.pushViewController(UIViewController(), animated: true)
    _ = nav.transitionCoordinator?.animate(alongsideTransition: { _ in inBar.center = CGPoint(x: 105, y: 5) }, completion: nil)
    finishChanges()
    drive.update(0.25)
    nav.popToRootViewController(animated: false)
    run(0.1)
    check(seen(inBar) == 105 && nav.viewControllers.count == 1 && nav.transitionCoordinator == nil, "one cut short leaves nothing held: \(seen(inBar))")
    _ = take()
}

/// A presentation and a dismissal that an animator of the program draws.
@MainActor private func presentationTests(_ window: UIWindow) {
    let a = Asking("A"), mover = Mover(), other = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    window.rootViewController = a
    finishChanges()
    window.addSubview(other)
    defer { other.removeFromSuperview() }
    for style in [UIModalPresentationStyle.fullScreen, .overFullScreen] {
        let covers = style == .fullScreen, name = "style \(style.rawValue)"
        var b = Asking("B")
        func prepare(_ interaction: UIPercentDrivenInteractiveTransition?) {
            b = Asking("B")
            (b.modalPresentationStyle, b.transitioningDelegate, mover.interaction) = (style, mover, interaction)
            _ = take()
        }
        prepare(nil)
        a.present(b, animated: true) { notes.append("completion") }
        check(a.transitionCoordinator != nil && b.isBeingPresented, "\(name): a presentation with an animator has a coordinator after the call (system)")
        check(a.transitionCoordinator?.animate(alongsideTransition: { _ in notes.append("late along") }) { notes.append("late done \($0.isCancelled)") } == true, "\(name): which takes blocks")
        run(0.1)
        check(a.transitionCoordinator != nil && b.isBeingPresented && !notes.contains("completion"), "\(name): while the animator goes on (system)")
        run()
        var heard = take()
        let order = (covers ? ["A.willDisappear A>B 1"] : []) + ["B.willAppear A>B 1", "start", "late along"] + (covers ? ["A.along"] : [])
            + ["B.along", "over 105", "B.didAppear A>B 1", "completion"] + ["late done false"] + (covers ? ["A.done false"] : []) + ["B.done false", "ended true"]
        check(heard == order, "\(name): the rest follows the animator (system): \(heard)")
        check(a.transitionCoordinator == nil && !b.isBeingPresented && a.presentedViewController === b, "\(name): then it is over (system)")

        // A dismissal that a finger drives and gives up.
        let drive = UIPercentDrivenInteractiveTransition()
        mover.interaction = drive
        a.dismiss(animated: true)
        finishChanges()
        drive.update(0.25)
        other.center = CGPoint(x: 5, y: 5)
        UIView.animate(withDuration: 0.2, delay: 0, options: .curveLinear, animations: { other.center = CGPoint(x: 105, y: 5) }, completion: { _ in notes.append("other over") })
        run(0.1)
        let passing = seen(other)
        check(window.layer.speed == 1 && passing > 5 && passing < 105, "\(name): other animations in the window go on (system): \(passing)")
        run(0.3)
        check(window.layer.speed == 1 && near(seen(mover.mark), 30) && take().contains("other over") && seen(other) == 105, "\(name): and end, while the finger holds the change (system): \(seen(mover.mark))")
        drive.cancel()
        check(window.layer.speed == 1, "\(name): nor does a cancel turn the window back (system)")
        run()
        check(a.presentedViewController === b && b.view.window === window && !b.isBeingDismissed && !b.isBeingPresented && window.layer.speed == 1, "\(name): it stays (system)")
        mover.interaction = nil
        a.dismiss(animated: false)
        finishChanges()

        // A presentation that is given up.
        let second = UIPercentDrivenInteractiveTransition()
        prepare(second)
        a.present(b, animated: true) { notes.append("completion") }
        finishChanges()
        second.update(0.25)
        run(0.4)
        check(a.transitionCoordinator?.isInteractive == true && b.isBeingPresented && !notes.contains("completion"), "\(name): a finger drives a presentation (system)")
        _ = take()
        second.cancel()
        run()
        heard = take()
        check(heard.filter { !$0.contains("along") && !$0.contains("done") } == ["over 5", "B.willDisappear A>B 1"]
              + (covers ? ["A.willAppear A>B 1", "A.didAppear A>B 1"] : []) + ["completion", "ended false"] && heard.contains("B.done true") && !heard.contains("B.done false"), "\(name): given up, the one that was to come goes (system): \(heard)")
        check(a.presentedViewController == nil && b.presentingViewController == nil && b.viewIfLoaded?.window == nil && !b.isBeingPresented && !b.isBeingDismissed
              && a.view.window === window && a.transitionCoordinator == nil, "\(name): and all is as before (system)")

        // A dismissal before the animator is done.
        prepare(nil)
        a.present(b, animated: true)
        a.dismiss(animated: false)
        finishChanges()
        check(a.presentedViewController === b && b.isBeingPresented && mover.mark.superview != nil, "\(name): a dismissal waits for the animator (system)")
        run()
        check(a.presentedViewController == nil && a.view.window === window, "\(name): and comes then (system)")
    }
    _ = take()
}
