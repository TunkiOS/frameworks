import Foundation
import CoreGraphics

/// A change between two children of a container controller that the container's delegate animates.
///
/// The two views move into a view of their own while it lasts, under the container's bars, which is what the animator
/// is given. The container sends the controllers' appearance callbacks from its closures: the ones that say a view
/// will change before the animator starts, the ones that say it did once the animator completes the transition.
@MainActor
final class ContainerTransition {
    let from: UIViewController
    let to: UIViewController
    private let context: TransitionContext
    private let coordinator: TransitionCoordinator
    private let animator: any UIViewControllerAnimatedTransitioning
    private let container: UIView
    private var ended: ((Bool) -> Void)?

    /// A transition between two controllers whose views fill `host`.
    init(from: UIViewController, to: UIViewController, in host: UIView, animator: any UIViewControllerAnimatedTransitioning) {
        (self.from, self.to, self.animator) = (from, to, animator)
        container = UIView(frame: host.bounds)
        container.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        host.insertSubview(container, at: 0)
        // Of no presentation, which the system says with the style that names none.
        context = TransitionContext(from: from, to: to, container: container, animated: true, style: .none, presenting: false)
        context.animator = animator
        coordinator = TransitionCoordinator(from: from, to: to, in: from.parent ?? to.parent, animated: true,
                                            duration: animator.transitionDuration(using: context))
        coordinator.context = context
        coordinator.begin()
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
        to.announceAppearance(true)
        coordinator.runAlongside()
    }

    /// Ends the transition at once as if the animator had completed it, for a change that comes before it did.
    func settle() { context.completeTransition(true) }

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
