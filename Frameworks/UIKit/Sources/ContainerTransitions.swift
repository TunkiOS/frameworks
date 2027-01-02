import Foundation
import CoreGraphics

/// A change between two children of a container controller that the container's delegate animates.
///
/// It and its coordinator are there from the program's call on. As it starts, the two views move into a view of their own,
/// under the container's bars, which is what the animator is given. The container sends the controllers' appearance callbacks
/// from its closures: the ones that say a view will change before the animator starts, the ones that say it did once the
/// animator completes the transition.
@MainActor
final class ContainerTransition {
    let from: UIViewController
    let to: UIViewController
    private let context: TransitionContext
    private let coordinator: TransitionCoordinator
    private let animator: any UIViewControllerAnimatedTransitioning
    private let container: UIView
    private var ended: ((Bool) -> Void)?
    /// Starts the change, where it waits for the run loop to go on.
    var start: (() -> Void)?

    /// A transition between two controllers of a container.
    init(from: UIViewController, to: UIViewController, of host: UIViewController, animator: any UIViewControllerAnimatedTransitioning,
         interaction: (any UIViewControllerInteractiveTransitioning)?) {
        (self.from, self.to, self.animator) = (from, to, animator)
        container = UIView(frame: host.view.bounds)
        container.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        // Of no presentation, which the system says with the style that names none.
        context = TransitionContext(from: from, to: to, container: container, animated: true, style: .none, presenting: false)
        context.animator = animator
        context.expect(interaction)
        UIPercentDrivenInteractiveTransition.awaitStart(interaction)
        coordinator = TransitionCoordinator(from: from, to: to, in: host, animated: true,
                                            duration: animator.transitionDuration(using: context))
        coordinator.context = context
        coordinator.begin()
    }

    /// Puts the container in the view that the two fill, with the one that is there.
    func enter(_ host: UIView) {
        container.frame = host.bounds
        host.insertSubview(container, at: 0)
        from.presentationRecord.containerSendsAppearance = true
        to.presentationRecord.containerSendsAppearance = true
        container.addSubview(from.view)
    }

    /// Runs the animator, on its own or as an interaction controller drives it. `ended` hears whether the change
    /// happened, or was cancelled, before the animator is told.
    func run(_ interaction: (any UIViewControllerInteractiveTransitioning)?, ended: @escaping (Bool) -> Void) {
        self.ended = ended
        context.whenCompleted = { [weak self] in self?.end($0) }
        context.run(animator, interaction)
        guard self.ended != nil else { return }
        coordinator.runAlongside()
        to.announceAppearance(true)
    }

    /// Ends the transition at once as if the animator had completed it, for a change that comes before it did.
    func settle() {
        startIfWaiting()
        context.completeTransition(true)
    }

    /// Starts the change if it still waits.
    func startIfWaiting() {
        let start = start
        self.start = nil
        start?()
    }

    /// Lets go of a change that is not to be animated after all: its animator does not run, and what the program gave the
    /// coordinator does.
    func drop() {
        start = nil
        coordinator.end()
    }

    private func end(_ completed: Bool) {
        guard let ended else { return }
        self.ended = nil
        ended(completed)
        coordinator.end()
        // The one that stays is in the host by now.
        for view in [from.viewIfLoaded, to.viewIfLoaded] where view?.superview === container { view?.removeFromSuperview() }
        container.removeFromSuperview()
        from.presentationRecord.containerSendsAppearance = false
        to.presentationRecord.containerSendsAppearance = false
        animator.animationEnded?(completed)
    }
}
