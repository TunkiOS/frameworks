import Foundation
import CoreGraphics

/// A presentation or a dismissal that goes on.
///
/// QUIRK: there is one at a time in the program. Its controllers know of it at once; its callbacks, its container and its
/// views come as the run loop goes on, and what hears that it is over after that. Another one asked for meanwhile waits, and
/// is looked at only then. Observed on Mac Catalyst 27.0, pinned by runDeferredPresentationTests.
@MainActor
final class PresentationChange {
    private static var current: PresentationChange?
    private static var waiting: [() -> Void] = []

    /// How long a presentation or dismissal without an animator takes.
    static let duration: TimeInterval = 0.4

    /// What the change does next, unless something does it earlier, and the number of steps there were.
    private var step: (() -> Void)?
    private var steps = 0
    /// The animator's context, while one has the change.
    weak var running: TransitionContext?

    /// Runs work now, or once no presentation or dismissal goes on.
    static func whenFree(_ work: @escaping () -> Void) {
        if current == nil { work() } else { waiting.append(work) }
    }

    /// Whether one goes on.
    static var isGoingOn: Bool { current != nil }

    static func start() -> PresentationChange {
        let made = PresentationChange()
        current = made
        return made
    }

    /// Has the change go on with a step: at once, as the next pass of the run loop starts, or after some time.
    func begin(now: Bool, _ work: @escaping () -> Void) {
        plan(work)
        guard !now else { return go() }
        let number = steps
        ChangeTurn.begin { if self.steps == number { self.go() } }
    }
    func end(after seconds: TimeInterval, _ work: @escaping () -> Void) {
        plan(work)
        let number = steps
        guard seconds > 0 else { return ChangeTurn.end { if self.steps == number { self.go() } } }
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds) { if self.steps == number { self.go() } }
    }

    /// Ends the change, and starts what waited for that.
    func finish() {
        guard Self.current === self else { return }
        Self.current = nil
        while Self.current == nil, !Self.waiting.isEmpty { Self.waiting.removeFirst()() }
    }

    /// Takes every step that is left at once.
    static func hurry() {
        while let change = current {
            if change.step != nil { change.go() } else if let running = change.running { running.completeTransition(true) } else { return }
        }
    }

    private func plan(_ work: @escaping () -> Void) {
        step = work
        steps += 1
    }

    private func go() {
        let work = step
        step = nil
        steps += 1
        work?()
    }
}

extension UIViewController {
    /// Starts to present a controller, for the one that was asked to.
    @nonobjc func startPresenting(_ controller: UIViewController, from source: UIViewController, _ animated: Bool, _ completion: (() -> Void)?) {
        guard controller !== self, controller.state.presenting == nil else { return }
        // QUIRK: a presenter in no window presents nothing, though its view is loaded, and that of one in a style that fills
        // the window; observed on Mac Catalyst 27.0, pinned by runDeferredPresentationTests.
        guard state.presented == nil, let window = state.view?.window else {
            if [.fullScreen, .overFullScreen].contains(controller.presentedStyle) { controller.loadViewIfNeeded() }
            loadViewIfNeeded()
            return
        }
        // Where the style adapts, the delegate may have another controller shown, around this one.
        let chosen = controller.choosePresentation(from: self)
        func animator(for shown: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? {
            animated ? shown.transitioningDelegate?.animationController?(forPresented: shown, presenting: self, source: source) : nil
        }
        var given = animator(for: controller)
        func interaction(for shown: UIViewController) -> (any UIViewControllerInteractiveTransitioning)? {
            let asked = given.flatMap { shown.transitioningDelegate?.interactionControllerForPresentation?(using: $0) }
            UIPercentDrivenInteractiveTransition.awaitStart(asked)
            return asked
        }
        var drives = interaction(for: controller)
        controller.loadViewIfNeeded()
        let coordinator = TransitionCoordinator(from: self, to: controller, animated: animated, duration: PresentationChange.duration)
        coordinator.isPresentation = true
        coordinator.begin()
        let (presentation, incoming) = chosen.adapt(for: window, coordinator)
        if incoming !== controller {
            given = animator(for: incoming)
            drives = interaction(for: incoming)
        }
        state.presented = incoming
        incoming.state.presenting = self
        incoming.state.beingPresented = true
        presentation.activate(showing: incoming, from: self)
        (coordinator.to, coordinator.style, coordinator.presentation) = (incoming, presentation.presentationStyle, presentation)
        let change = PresentationChange.start()
        let now = TransitionCoordinator.isContainerChanging(in: self)
        change.begin(now: now) { [self] in
            (presentation as? UIPopoverPresentationController)?.aboutToShow()
            // QUIRK: without an animation, what is given to the coordinator from now on runs after the view is announced, and
            // what it was given before first; observed on Mac Catalyst 27.0, pinned by runContainerProgramTests.
            let early = animated ? nil : coordinator.blocksSoFar()
            presentation.begin(showing: incoming, from: self, in: state.view?.window ?? window)
            let covers = presentation.covers && isShown
            incoming.state.coversPresenter = covers
            if covers { beginDisappearance(animated) }
            incoming.beginAppearance(animated)
            incoming.runPresentationTransition(presentation, presenting: self, animated: animated, given, drives, change) {
                defer { coordinator.runAlongside() }
                if let early { coordinator.runFirst(early) } else { coordinator.runAlongside() }
                if now { return incoming.announceWhenPlaced() }
                presentation.container?.layoutIfNeeded()
                incoming.announceAppearance(animated)
            } ended: { [self] completed in
                if completed {
                    presentation.presentationTransitionDidEnd(true)
                    incoming.endAppearance(animated)
                    if covers {
                        endDisappearance(animated)
                        if presentation.container?.isDescendant(of: view) != true { leaveWindow() }
                    }
                } else {
                    takeBack(incoming, covers, animated)
                }
                incoming.state.beingPresented = false
                completion?()
                coordinator.end()
                change.finish()
            }
        }
    }

    /// Undoes a presentation whose animator gave up.
    ///
    /// QUIRK: the one that was to come disappears, being presented and dismissed at once, before the presenter appears again,
    /// and the completion is called all the same; observed on Mac Catalyst 27.0, pinned by runTransitionCoordinatorTests.
    @nonobjc private func takeBack(_ incoming: UIViewController, _ covers: Bool, _ animated: Bool) {
        incoming.state.beingDismissed = true
        incoming.beginDisappearance(animated)
        incoming.endDisappearance(animated)
        if covers {
            beginAppearance(animated)
            endAppearance(animated)
        }
        incoming.state.view?.removeFromSuperview()
        incoming.endPresentation(cancelled: true)
        forget(incoming)
    }

    /// Takes the view, which is covered, out of the window until what covers it goes.
    ///
    /// QUIRK: observed on Mac Catalyst 27.0, pinned by runDeferredPresentationTests.
    @nonobjc func leaveWindow() {
        guard let view = state.view, view.superview != nil else { return }
        state.coveredPlace = ViewPlace(view)
        view.removeFromSuperview()
    }

    /// Puts the view back in the window, at the size that has now.
    @nonobjc func returnToWindow() {
        guard let place = state.coveredPlace else { return }
        state.coveredPlace = nil
        place.restore()
        if let window = place.view.superview as? UIWindow { place.view.frame = window.bounds }
    }

    /// Ends what this controller and one it presented know of each other.
    @nonobjc private func forget(_ gone: UIViewController) {
        if state.presented === gone { state.presented = nil }
        gone.state.presenting = nil
        gone.state.coversPresenter = false
        gone.state.beingDismissed = false
    }

    /// Dismisses what this controller presented, and all that is over it, at once: as another controller takes its window,
    /// say.
    @nonobjc func dismissNow() {
        guard state.presented != nil else { return }
        PresentationChange.hurry()
        guard state.presented != nil else { return }
        startDismissing(false, nil)
        PresentationChange.hurry()
    }

    /// Starts to dismiss the controller this one presented, with all that is over it. An animator of the program may take
    /// its time, or give up, and then all is as before.
    ///
    /// QUIRK: all that go begin to, the topmost first, before any is gone, in the one transition of the topmost. The presenter
    /// has appeared before the other has disappeared, and a cancelled dismissal has the one that was to return disappear and
    /// the other one appear. Observed on Mac Catalyst 27.0, pinned by runDeferredPresentationTests and
    /// runDismissalAnimatorTests.
    @nonobjc func startDismissing(_ animated: Bool, _ completion: (() -> Void)?) {
        guard let first = state.presented, !first.state.beingDismissed else { completion?(); return }
        var chain = [first]
        while let next = chain.last?.state.presented { chain.append(next) }
        /// Each that goes, the topmost first, with the one that presented it.
        let pairs = Array(zip(chain, [self] + chain).reversed()), top = pairs[0].0
        for (leaving, _) in pairs {
            leaving.presentationRecord.dismissal?(false)
            leaving.state.beingDismissed = true
        }
        // Each is asked for, and the topmost one's goes.
        let animators = pairs.map { animated ? $0.0.transitioningDelegate?.animationController?(forDismissed: $0.0) : nil }
        let drives = animators[0].flatMap { top.transitioningDelegate?.interactionControllerForDismissal?(using: $0) }
        UIPercentDrivenInteractiveTransition.awaitStart(drives)
        let coordinator = TransitionCoordinator(from: first, to: self, animated: animated, duration: PresentationChange.duration)
        coordinator.isPresentation = true
        coordinator.style = first.ownActivePresentation?.presentationStyle ?? .none
        coordinator.presentation = first.ownActivePresentation
        coordinator.begin()
        let change = PresentationChange.start()
        change.begin(now: TransitionCoordinator.isContainerChanging(in: self)) { [self] in
            var returned: UIViewController?
            for (leaving, presenter) in pairs {
                leaving.ownActivePresentation?.dismissalTransitionWillBegin()
                if let one = returned { one.viewIfLoaded?.layoutIfNeeded(); one.announceReturn(animated); one.state.beingPresented = false }
                returned = nil
                if leaving.isShown { leaving.beginDisappearance(animated) }
                guard leaving.state.coversPresenter else { continue }
                // QUIRK: one that goes as well says meanwhile that it is being presented; observed on Mac Catalyst 27.0,
                // pinned by runDeferredPresentationTests.
                presenter.state.beingPresented = presenter !== self
                presenter.state.returns = true
                presenter.beginAppearance(animated)
                presenter.state.returns = false
                presenter.returnToWindow()
                returned = presenter
            }
            top.runDismissalTransition(to: self, animated: animated, animators[0], drives, change) {
                if let returned {
                    returned.viewIfLoaded?.layoutIfNeeded()
                    returned.announceReturn(animated)
                }
                coordinator.runAlongside()
            } ended: { completed in
                if completed {
                    for (leaving, presenter) in pairs {
                        let presentation = leaving.ownActivePresentation
                        presentation?.dismissalTransitionDidEnd(true)
                        if leaving.state.coversPresenter { presenter.settleAppearance(animated) }
                        leaving.settleAppearance(animated && leaving === top)
                        leaving.state.view?.removeFromSuperview()
                        leaving.leavePresentation()
                        presenter.forget(leaving)
                        leaving.presentationRecord.dismissal?(true)
                    }
                } else {
                    for (leaving, presenter) in pairs { presenter.keep(leaving, animated) }
                }
                completion?()
                coordinator.end()
                change.finish()
            }
        }
    }

    /// Has a controller stay whose dismissal was given up.
    @nonobjc private func keep(_ staying: UIViewController, _ animated: Bool) {
        staying.ownActivePresentation?.dismissalTransitionDidEnd(false)
        if staying.state.coversPresenter {
            beginDisappearance(animated)
            endDisappearance(animated)
            leaveWindow()
        }
        // It says that it is presented again as well.
        staying.state.beingPresented = true
        if staying.state.leaving {
            staying.beginAppearance(animated)
            staying.endAppearance(animated)
        }
        (staying.state.beingPresented, staying.state.beingDismissed) = (false, false)
    }
}
