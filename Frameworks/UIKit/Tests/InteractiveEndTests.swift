import Foundation
import QuartzCore
import UIKit

// How a change that a finger drives ends: on which curve and how fast the animations go on or back once the finger lifts,
// what a cancelled change gives back, and a finger that lifts before the change has started. "(system)" marks what was
// observed on Mac Catalyst 27.0.

private var notes: [String] = []
@MainActor private func take() -> [String] { defer { notes = [] }; return notes }
@MainActor private func run(_ seconds: TimeInterval) { RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds)) }

/// Fades the view that goes, or changes what is in a box, for as long as it is told.
private final class Drive: NSObject, UINavigationControllerDelegate, UIViewControllerAnimatedTransitioning {
    var interaction = UIPercentDrivenInteractiveTransition(), duration = 1.0, options = UIView.AnimationOptions.curveLinear
    var change: ((@escaping (Bool) -> Void) -> Void)?
    weak var leaving: UIView?
    func transitionDuration(using context: (any UIViewControllerContextTransitioning)?) -> TimeInterval { duration }
    func animateTransition(using context: any UIViewControllerContextTransitioning) {
        notes.append("start")
        context.containerView.insertSubview(context.view(forKey: .to)!, at: 0)
        let over = { (_: Bool) in notes.append("over"); context.completeTransition(!context.transitionWasCancelled) }
        guard change == nil else { change!(over); return }
        let view = context.view(forKey: .from)!
        leaving = view
        UIView.animate(withDuration: duration, delay: 0, options: options, animations: { view.alpha = 0 }, completion: over)
    }
    func navigationController(_ nav: UINavigationController, animationControllerFor operation: UINavigationController.Operation,
                              from: UIViewController, to: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? { operation == .pop ? self : nil }
    func navigationController(_ nav: UINavigationController, interactionControllerForAnimationController animator: any UIViewControllerAnimatedTransitioning) -> (any UIViewControllerInteractiveTransitioning)? { interaction }
}

@MainActor func runInteractiveEndTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 400)), nav = UINavigationController(rootViewController: UIViewController()), drive = Drive()
    window.rootViewController = nav
    window.makeKeyAndVisible()
    finishChanges()
    defer { window.isHidden = true }

    /// Starts a pop, and has the finger a quarter of the way.
    func start(_ prepare: (UIView) -> Void = { _ in }) {
        nav.delegate = nil
        let page = UIViewController()
        nav.pushViewController(page, animated: false)
        window.layoutIfNeeded()
        finishChanges()
        prepare(page.view)
        nav.delegate = drive
        drive.interaction = UIPercentDrivenInteractiveTransition()
    }
    func pop() {
        nav.popViewController(animated: true)
        window.layoutIfNeeded()
        drive.interaction.update(0.25)
        run(0.05)
        notes = []
    }
    func finish(_ wait: TimeInterval = 1.2) { run(wait); nav.popToRootViewController(animated: false); window.layoutIfNeeded(); finishChanges() }

    // On no named curve a spring takes it to the end in the time that is left.
    for (speed, finishes, options) in [(1, true, .curveLinear), (1, false, .curveLinear), (2, true, .curveLinear), (0, true, [])] as [(CGFloat, Bool, UIView.AnimationOptions)] {
        start()
        (drive.interaction.completionSpeed, drive.options) = (speed, options)
        pop()
        if finishes { drive.interaction.finish() } else { drive.interaction.cancel() }
        let name = "speed \(speed), \(finishes ? "on" : "back")", left = (finishes ? 0.75 : 0.25) / (speed > 0 ? speed : 1)
        let spring = drive.leaving?.layer.animation(forKey: "opacity") as? CASpringAnimation
        check(spring != nil, "\(name): a spring has the rest (system)")
        guard let spring else { finish(); continue }
        check(abs(spring.duration - left) < 0.001 && spring.mass == 1 && abs(spring.stiffness * left * left - 85.256) < 0.01 && abs(spring.damping * left - 18.467) < 0.001,
              "\(name): one that settles in the time left (system): \(spring.duration) \(spring.stiffness) \(spring.damping)")
        let from = (spring.fromValue as? NSNumber)?.doubleValue ?? -1, to = (spring.toValue as? NSNumber)?.doubleValue
        check(abs(from - (options == .curveLinear ? 0.75 : 0.8708)) < 0.001 && to == (finishes ? nil : 1), "\(name): from what is shown (system): \(from) \(to ?? -1)")
        finish()
    }
    drive.options = .curveLinear

    // A named curve takes over where it has the value shown.
    for (curve, finishes, expected) in [(.easeInOut, true, 0.66), (.easeInOut, false, 0.34), (.easeIn, true, 0.57), (.easeIn, false, 0.43), (.easeOut, true, 0.845), (.linear, false, 0.25)]
        as [(UIView.AnimationCurve, Bool, Double)] {
        start()
        drive.interaction.completionCurve = curve
        pop()
        let began = CACurrentMediaTime()
        if finishes { drive.interaction.finish() } else { drive.interaction.cancel() }
        while notes.isEmpty, CACurrentMediaTime() - began < 1.5 { run(0.005) }
        let took = CACurrentMediaTime() - began
        check(took > expected - 0.01 && took < expected + 0.06, "curve \(curve.rawValue), \(finishes ? "on" : "back"): takes \(expected) (system): \(took)")
        finish(0.2)
    }

    // What a transition's block changes is animated with it, and comes back as far as it can be.
    drive.duration = 0.3
    for kind in [UIView.AnimationOptions.transitionCrossDissolve, .transitionFlipFromLeft, []] {
        let box = UIView(frame: CGRect(x: 0, y: 100, width: 200, height: 200)), label = UILabel(frame: CGRect(x: 0, y: 0, width: 100, height: 20)), other = UIView()
        label.text = "old"
        box.addSubview(label)
        drive.change = { over in
            UIView.transition(with: box, duration: 0.3, options: kind, animations: {
                (label.text, label.isHidden, label.alpha) = ("new", true, 0.5)
                label.frame = CGRect(x: 50, y: 50, width: 20, height: 20)
                box.addSubview(other)
            }, completion: over)
        }
        for finishes in [false, true] {
            (label.text, label.isHidden, label.alpha, label.frame) = ("old", false, 1, CGRect(x: 0, y: 0, width: 100, height: 20))
            other.removeFromSuperview()
            start { $0.addSubview(box) }
            pop()
            drive.interaction.update(0.5)
            run(0.05)
            check((box.layer.animation(forKey: "transition") != nil) == !kind.isEmpty, "transition \(kind.rawValue): there is one where one is named (system)")
            check(abs((label.layer.presentation()?.opacity ?? 0) - 0.75) < 0.01, "transition \(kind.rawValue): a change in the block follows the finger (system): \(label.layer.presentation()?.opacity ?? -1)")
            if finishes { drive.interaction.finish() } else { drive.interaction.cancel() }
            run(0.5)
            check(label.text == "new" && label.isHidden && other.superview === box, "transition \(kind.rawValue): what is not animated stays (system)")
            check(finishes ? label.alpha == 0.5 && label.frame.minX == 50 : label.alpha == 1 && label.frame == CGRect(x: 0, y: 0, width: 100, height: 20),
                  "transition \(kind.rawValue): what is comes back when the change is cancelled (system): \(label.alpha) \(label.frame)")
            finish(0)
        }
    }
    drive.change = nil

    // A finger that lifts before the change has started.
    for finishes in [true, false] {
        start()
        drive.interaction.update(0.5)
        notes = []
        nav.popViewController(animated: true)
        if finishes { drive.interaction.cancel(); drive.interaction.finish() } else { drive.interaction.finish(); drive.interaction.cancel() }
        run(0.6)
        check(take() == ["start", "over"] && nav.viewControllers.count == (finishes ? 1 : 2), "one that lifted before the start \(finishes ? "goes on" : "goes back"), as it was told last (system)")
        finish(0)
    }

    // A change that is given up takes no more.
    start()
    pop()
    let coordinator = nav.transitionCoordinator
    drive.interaction.cancel()
    check(coordinator?.animate(alongsideTransition: { _ in notes.append("late") }, completion: { _ in notes.append("late over") }) == false, "a cancelled change says that it takes no animation (system)")
    run(0.5)
    let late = take()
    check(late == ["over", "late over"], "and runs none, but for what is to follow (system): \(late)")
    finish(0)
}
