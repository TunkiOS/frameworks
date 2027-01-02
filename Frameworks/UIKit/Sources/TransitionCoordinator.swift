import Foundation
import CoreGraphics

/// What tells a program about the change of view controllers that goes on, and runs its animations with it.
///
/// The one that runs the change makes it, begins it before the first appearance callback, has it run what the program gave
/// it once the animation starts, and ends it after the last callback.
///
/// QUIRK: an animated push or pop, and any presentation or dismissal, has one from the call on, which the controllers of
/// the change, those that run it and their children all answer; a change at once of a navigation or tab bar controller
/// has none. Observed on Mac Catalyst 27.0, pinned by runTransitionCoordinatorTests.
final class TransitionCoordinator: NSObject, UIViewControllerTransitionCoordinator {
    typealias Block = (any UIViewControllerTransitionCoordinatorContext) -> Void

    /// Those that go on, in the order they began.
    private static var current: [TransitionCoordinator] = []

    private let from: UIViewController
    var to: UIViewController
    let isAnimated: Bool
    private var duration: TimeInterval
    /// Whether it is that of a presentation or a dismissal.
    var isPresentation = false
    /// The container whose children change, when it is no presentation.
    private weak var host: UIViewController?
    var style = UIModalPresentationStyle.none
    /// The animator's context, when there is an animator, or else the presentation.
    var context: TransitionContext? {
        didSet { context?.interactionChanged = { [weak self] in self?.tellInteraction() } }
    }
    weak var presentation: UIPresentationController?
    private var alongside: [Block] = []
    private var completions: [Block] = []
    private var interactionBlocks: [Block] = []
    private var animating = false

    init(from: UIViewController, to: UIViewController, in host: UIViewController? = nil, animated: Bool, duration: TimeInterval) {
        (self.from, self.to, self.host) = (from, to, host)
        isAnimated = animated
        self.duration = animated && UIView.areAnimationsEnabled ? duration : 0
    }

    /// The one of a change a controller, or the nearest one above it, takes part in.
    static func current(for controller: UIViewController) -> TransitionCoordinator? {
        var each: UIViewController? = controller
        while let one = each {
            if let found = current.last(where: { $0.from === one || $0.to === one || $0.host === one }) { return found }
            each = one.state.parent
        }
        return nil
    }

    /// Whether the stack of a navigation controller that a controller is in, or that is in it, is animated just now, or is
    /// about to be. A change of tabs does not count.
    static func isContainerChanging(in controller: UIViewController) -> Bool {
        current.contains { one in
            guard !one.isPresentation, let host = one.host, !(host is UITabBarController), let window = host.viewIfLoaded?.window else { return false }
            return window === controller.viewIfLoaded?.window
        }
    }

    /// Has an animator's context tell of the change, and the time that takes.
    func take(_ context: TransitionContext, duration: TimeInterval) {
        self.context = context
        self.duration = isAnimated && UIView.areAnimationsEnabled ? duration : 0
    }

    func begin() { Self.current.append(self) }

    /// The number of animations the program gave by now.
    func blocksSoFar() -> Int { alongside.count }

    /// Runs the first of the program's animations; the others follow with `runAlongside`.
    func runFirst(_ count: Int) {
        let blocks = alongside.prefix(count)
        alongside.removeFirst(blocks.count)
        for block in blocks { run(block) }
    }

    /// Runs the program's animations, and those it still gives, with the change's.
    func runAlongside() {
        guard !animating else { return }
        animating = true
        let blocks = alongside
        alongside = []
        for block in blocks { run(block) }
    }

    /// Ends it, as the change is over.
    func end() {
        runAlongside()
        let blocks = completions
        completions = []
        for block in blocks { block(self) }
        Self.current.removeAll { $0 === self }
    }

    private func run(_ block: @escaping Block) {
        guard duration > 0 else { return block(self) }
        let animate = { UIView.animate(withDuration: self.duration, delay: 0, options: .allowUserInteraction, animations: { block(self) }, completion: nil) }
        // While a finger moves the change, they move with it, in whatever view they are.
        if let context, context.isInteractive { context.hold(animate) } else { animate() }
    }

    private func tellInteraction() {
        for block in interactionBlocks { block(self) }
    }

    // MARK: What a program asks

    func animate(alongsideTransition animation: ((any UIViewControllerTransitionCoordinatorContext) -> Void)?,
                 completion: ((any UIViewControllerTransitionCoordinatorContext) -> Void)? = nil) -> Bool {
        if let completion { completions.append(completion) }
        // QUIRK: one that is given up runs no more, and says so, but for what is to follow; observed on Mac Catalyst 27.0,
        // pinned by runInteractiveEndTests.
        guard !isCancelled else { return false }
        guard let animation else { return true }
        if animating { run(animation) } else { alongside.append(animation) }
        return true
    }

    func animateAlongsideTransition(in view: UIView?, animation: ((any UIViewControllerTransitionCoordinatorContext) -> Void)?,
                                    completion: ((any UIViewControllerTransitionCoordinatorContext) -> Void)? = nil) -> Bool {
        animate(alongsideTransition: animation, completion: completion)
    }

    func notifyWhenInteractionEnds(_ handler: @escaping (any UIViewControllerTransitionCoordinatorContext) -> Void) { interactionBlocks.append(handler) }
    func notifyWhenInteractionChanges(_ handler: @escaping (any UIViewControllerTransitionCoordinatorContext) -> Void) { interactionBlocks.append(handler) }

    var presentationStyle: UIModalPresentationStyle { style }
    var initiallyInteractive: Bool { context?.startedInteractively ?? false }
    var isInterruptible: Bool { false }
    var isInteractive: Bool { context?.isInteractive ?? false }
    var isCancelled: Bool { context?.transitionWasCancelled ?? false }
    /// QUIRK: nothing until a presentation's animation runs; observed on Mac Catalyst 27.0, pinned by
    /// runDeferredPresentationTests.
    var transitionDuration: TimeInterval { isPresentation && !animating ? 0 : duration }
    var percentComplete: CGFloat { context?.percentComplete ?? 0 }
    var completionVelocity: CGFloat { 1 }
    var completionCurve: UIView.AnimationCurve { .easeInOut }
    var targetTransform: CGAffineTransform { .identity }
    var containerView: UIView { context?.containerView ?? presentation?.containerView ?? from.viewIfLoaded?.superview ?? from.view }

    func viewController(forKey key: UITransitionContextViewControllerKey) -> UIViewController? {
        key == .from ? from : key == .to ? to : nil
    }

    func view(forKey key: UITransitionContextViewKey) -> UIView? {
        if let context { return context.view(forKey: key) }
        // Only a presentation that covers the presenter moves that one's view.
        guard let controller = key == .from ? from : key == .to ? to : nil else { return nil }
        let presented = from.state.presenting === to ? from : to
        return controller === presented || presented.state.coversPresenter || presentation?.covers == true ? controller.viewIfLoaded : nil
    }
}
