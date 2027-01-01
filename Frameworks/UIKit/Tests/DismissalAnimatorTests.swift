import Foundation
import UIKit

// A dismissal drawn by the animator of the transitioning delegate, for a sheet, a popover and a controller over the whole
// window. What the context holds and the order of the calls are those of Mac Catalyst 27.0, "(system)".

private var events: [String] = []
private func take() -> [String] { defer { events = [] }; return events }

private final class Loud: UIViewController {
    init(_ title: String) { super.init(nibName: nil, bundle: nil); self.title = title }
    required init?(coder: NSCoder) { nil }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); events.append("\(title!) will+") }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); events.append("\(title!) did+") }
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); events.append("\(title!) will-") }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); events.append("\(title!) did-") }
}

/// An animator for both ways, which is done when the test says so.
private final class Leaver: NSObject, UIViewControllerTransitioningDelegate, UIViewControllerAnimatedTransitioning {
    var context: (any UIViewControllerContextTransitioning)?
    var interaction: UIPercentDrivenInteractiveTransition?
    func animationController(forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? {
        events.append("asked in")
        return nil
    }
    func animationController(forDismissed dismissed: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? {
        events.append("asked out \(dismissed.title!)")
        return self
    }
    func interactionControllerForDismissal(using animator: any UIViewControllerAnimatedTransitioning) -> (any UIViewControllerInteractiveTransitioning)? {
        events.append("interaction")
        return interaction
    }
    func transitionDuration(using transitionContext: (any UIViewControllerContextTransitioning)?) -> TimeInterval { 0 }
    func animateTransition(using transitionContext: any UIViewControllerContextTransitioning) {
        context = transitionContext
        events.append("animate")
        if let view = transitionContext.view(forKey: .to) { transitionContext.containerView.insertSubview(view, at: 0) }
    }
    func animationEnded(_ transitionCompleted: Bool) { events.append("ended \(transitionCompleted)") }
}

@MainActor func runDismissalAnimatorTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 1000, height: 800)), root = Loud("root"), leaver = Leaver()
    window.rootViewController = root
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    defer { window.isHidden = true }
    func show(_ style: UIModalPresentationStyle) -> Loud {
        let shown = Loud("c")
        shown.modalPresentationStyle = style
        shown.preferredContentSize = CGSize(width: 300, height: 200)
        shown.transitioningDelegate = leaver
        shown.popoverPresentationController?.sourceView = root.view
        shown.popoverPresentationController?.sourceRect = CGRect(x: 500, y: 300, width: 10, height: 10)
        root.present(shown, animated: false)
        window.layoutIfNeeded()
        check(!events.contains("asked in"), "no animator is asked for when nothing is to be animated (system)")
        events = []
        return shown
    }

    for (style, covers) in [(UIModalPresentationStyle.formSheet, false), (.popover, false), (.overFullScreen, false), (.fullScreen, true)] {
        var shown = show(style)
        let name = "style \(style.rawValue)", frame = shown.presentationController!.frameOfPresentedViewInContainerView, place = shown.view.convert(shown.view.bounds, to: nil)
        root.dismiss(animated: false) { events.append("completion") }
        var heard = take()
        check(!heard.contains("asked out c") && heard.last == "completion" && root.presentedViewController == nil, "\(name): nor for a dismissal (system): \(heard)")

        // One that runs to its end.
        shown = show(style)
        root.dismiss(animated: true) { events.append("completion") }
        heard = take()
        check(Set(heard) == Set((covers ? ["root will+"] : []) + ["c will-", "asked out c", "interaction", "animate"]) && heard.last == "animate",
              "\(name): the animator has the dismissal (system): \(heard)")
        guard let context = leaver.context else { check(false, "\(name): a context"); continue }
        check(context.viewController(forKey: .from) === shown && context.viewController(forKey: .to) === root, "\(name): from the one that goes to its presenter (system)")
        check(context.view(forKey: .from) === shown.view && (context.view(forKey: .to) === root.view) == covers, "\(name): with the presenter's view if it was covered (system)")
        check(context.initialFrame(for: shown) == frame, "\(name): from where it is (system): \(context.initialFrame(for: shown)) \(frame)")
        check(context.finalFrame(for: root) == context.containerView.bounds && context.finalFrame(for: shown) == .zero, "\(name): to the whole container (system)")
        check(context.isAnimated && !context.isInteractive && context.presentationStyle == style, "\(name): animated, in its style (system)")
        check(shown.isBeingDismissed && root.presentedViewController === shown && shown.view.window === window, "\(name): meanwhile it is still presented (system)")
        root.dismiss(animated: true)
        check(take() == [], "\(name): dismissing again does nothing")
        context.completeTransition(true)
        heard = take()
        check(heard == (covers ? ["root did+", "c did-", "completion", "ended true"] : ["c did-", "completion", "ended true"]), "\(name): then it is gone (system): \(heard)")
        check(!shown.isBeingDismissed && root.presentedViewController == nil && shown.view.window == nil && root.view.window === window
            && root.view.superview === window, "\(name): and the presenter's view is where it was")

        // One that gives up.
        shown = show(style)
        root.dismiss(animated: true) { events.append("completion") }
        events = []
        leaver.context?.completeTransition(false)
        heard = take()
        check(heard == (covers ? ["root will-", "root did-", "c will+", "c did+", "completion", "ended false"] : ["c will+", "c did+", "completion", "ended false"]),
              "\(name): a cancelled one brings it back (system): \(heard)")
        check(root.presentedViewController === shown && shown.view.window === window && !shown.isBeingDismissed, "\(name): still presented (system)")
        window.layoutIfNeeded()
        check(shown.view.convert(shown.view.bounds, to: nil) == place, "\(name): in its place: \(shown.view.convert(shown.view.bounds, to: nil)) \(place)")
        root.dismiss(animated: false)
        check(root.presentedViewController == nil && root.view.window === window, "\(name): and can go at last")
        events = []
    }

    // Driven by an interaction controller.
    let shown = show(.formSheet)
    leaver.interaction = UIPercentDrivenInteractiveTransition()
    root.dismiss(animated: true)
    check(leaver.context?.isInteractive == true && shown.isBeingDismissed, "an interaction controller drives it")
    leaver.context?.cancelInteractiveTransition()
    leaver.context?.completeTransition(false)
    check(root.presentedViewController === shown, "and may cancel it")
    leaver.interaction = nil
    root.dismiss(animated: false)

    // What is over the one dismissed goes with it, unanimated.
    let under = show(.formSheet), over = Loud("over")
    over.transitioningDelegate = leaver
    under.present(over, animated: false)
    events = []
    root.dismiss(animated: true)
    check(events.filter { $0.hasPrefix("asked") } == ["asked out c"], "only the one dismissed is animated: \(events)")
    leaver.context?.completeTransition(true)
    check(root.presentedViewController == nil && under.presentedViewController == nil, "and both go")
    events = []
}
