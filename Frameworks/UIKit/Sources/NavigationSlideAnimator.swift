import Foundation
import CoreGraphics
import UIKitPrivate

/// Slides the views of a push or a pop, for a navigation controller whose delegate gives no animation of its own. A
/// finger can take a pop along: it starts with the finger, and goes on by itself, or back, when that lifts.
///
/// QUIRK: the slide has its own time and curve where the change is laid out inside an animation block of the program, which
/// animates no more of it than the size the new view takes. An animator of the delegate has the block's. Observed on Mac
/// Catalyst 27.0, pinned by runSlideInBlockTests.
final class NavigationSlideAnimator: NSObject, UIViewControllerAnimatedTransitioning, UIViewControllerInteractiveTransitioning {
    private let slide: NavigationSlide
    /// Where the content is once it is shown.
    private let place: () -> CGRect
    private var context: (any UIViewControllerContextTransitioning)?
    private var fraction = 0.0

    init(isPop: Bool, in view: UIView, place: @escaping () -> CGRect) {
        slide = NavigationSlide(width: view.bounds.width, isPop: isPop, rightToLeft: view.effectiveUserInterfaceLayoutDirection == .rightToLeft)
        self.place = place
    }

    func transitionDuration(using transitionContext: (any UIViewControllerContextTransitioning)?) -> TimeInterval { NavigationSlide.duration }

    func animateTransition(using transitionContext: any UIViewControllerContextTransitioning) {
        start(transitionContext)
        goOn(to: 1, seconds: NavigationSlide.duration, options: [])
    }

    /// A change that came before the slide was over has ended it.
    func animationEnded(_ transitionCompleted: Bool) { context = nil }

    // MARK: Following a finger

    func startInteractiveTransition(_ transitionContext: any UIViewControllerContextTransitioning) { start(transitionContext) }

    func update(moved distance: CGFloat) {
        fraction = slide.fraction(moved: distance)
        context?.updateInteractiveTransition(fraction)
        put(at: fraction)
    }

    func end(moved distance: CGFloat, velocity: CGFloat, cancelled: Bool) {
        let finishes = !cancelled && slide.finishes(moved: distance, velocity: velocity)
        // What goes along is there when the slide is.
        let seconds = NavigationSlide.duration(from: fraction, finishing: finishes)
        (context as? TransitionContext)?.restSpeed = (finishes ? 1 - fraction : fraction) * NavigationSlide.duration / seconds
        if finishes { context?.finishInteractiveTransition() } else { context?.cancelInteractiveTransition() }
        goOn(to: finishes ? 1 : 0, seconds: seconds, options: .curveEaseOut)
    }

    // MARK: The views

    /// Puts the new view beside or under the old one.
    private func start(_ transition: any UIViewControllerContextTransitioning) {
        context = transition
        guard let from = transition.view(forKey: .from), let to = transition.view(forKey: .to) else { return }
        let container = transition.containerView
        if slide.isPop { container.insertSubview(to, belowSubview: from) } else { container.addSubview(to) }
        let frame = place()
        // It may still be where another slide left it.
        ViewAnimation.apart { to.frame.origin = frame.origin }
        to.frame = frame
        to.layoutIfNeeded()
        ViewAnimation.apart { put(at: 0) }
    }

    private func put(at fraction: Double) {
        guard let context, let from = context.view(forKey: .from), let to = context.view(forKey: .to) else { return }
        let offsets = slide.offsets(at: fraction)
        let (upper, lower) = slide.isPop ? (from, to) : (to, from)
        upper.frame.origin.x = offsets.upper
        lower.frame.origin.x = offsets.lower
    }

    private func goOn(to fraction: Double, seconds: TimeInterval, options: UIView.AnimationOptions) {
        ViewAnimation.apart {
            UIView.animate(withDuration: seconds, delay: 0, options: [options, .allowUserInteraction]) {
                self.put(at: fraction)
            } completion: { [self] _ in
                guard let context else { return }
                self.context = nil
                context.completeTransition(!context.transitionWasCancelled)
            }
        }
    }
}
