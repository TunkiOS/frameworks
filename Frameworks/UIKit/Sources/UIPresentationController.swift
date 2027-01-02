import Foundation
import CoreGraphics
import ObjectiveC
import UIKitPrivate

@objc @implementation
extension UIPresentationController {
    /// The presented controller: held once it is presented, and until then only known where it has this one itself.
    @nonobjc private var held: UIViewController?
    @nonobjc private weak var known: UIViewController?
    @nonobjc private weak var presenting: UIViewController?
    @nonobjc final var container: UIView?
    @nonobjc private var traitOverride: UITraitCollection?
    /// The effect behind the presented view.
    @nonobjc final var drawnEffect: UIVisualEffect?
    /// The style of a presentation that stands in for another one, its `origin`.
    @nonobjc final var styleInstead: UIModalPresentationStyle?
    @nonobjc final weak var origin: UIPresentationController?
    /// The presentation that stands in for this one, and what it was chosen in.
    @nonobjc final var adapted: UIPresentationController?
    @nonobjc final var adaptedStyle = UIModalPresentationStyle.none
    @nonobjc final var adaptedIn: UITraitCollection?

    /// Raises: a presentation controller presents a controller, which `init` has not got.
    /// QUIRK: NSInvalidArgumentException; observed on Mac Catalyst 27.0, pinned by runMadeRaiseTests.
    @objc override init() {
        super.init()
        raiseForInit("UIPresentationController", .invalidArgumentException, use: "initWithPresentedViewController:presentingViewController:")
    }

    @objc(initWithPresentedViewController:presentingViewController:)
    init(presentedViewController: UIViewController, presenting presentingViewController: UIViewController?) {
        held = presentedViewController
        presenting = presentingViewController
        super.init()
    }

    /// The presenting controller; before a presentation has one, the presented controller stands in.
    @objc var presentingViewController: UIViewController { presenting ?? presentedViewController }
    /// The controller that is, or is to be, presented.
    ///
    /// QUIRK: a presentation controller read from a controller that was never presented does not keep that one, and has none
    /// once it is gone, though this is declared as never nil; observed on Mac Catalyst 27.0, pinned by
    /// runPresentationReleaseTests.
    @objc var presentedViewController: UIViewController { unsafeBitCast(presented, to: UIViewController.self) }

    /// The presented controller's style, with automatic resolved.
    ///
    /// QUIRK: automatic resolves to a form sheet; observed by reading the style of the presentation controller of
    /// a controller never presented on Mac Catalyst 27.0, pinned by testPresentationControllerDefaults.
    @objc var presentationStyle: UIModalPresentationStyle {
        styleInstead ?? presented?.presentedStyle ?? .none
    }

    @objc var containerView: UIView? { container }
    @objc weak var delegate: (any UIAdaptivePresentationControllerDelegate)?

    @objc var adaptivePresentationStyle: UIModalPresentationStyle { .none }

    /// The style the presentation takes in an environment: the one its delegate asks for, if that is one it can have.
    @objc(adaptivePresentationStyleForTraitCollection:)
    func adaptivePresentationStyle(for traitCollection: UITraitCollection) -> UIModalPresentationStyle {
        let answer = delegateStyle(for: traitCollection)
        let style = PresentationAdaptation.style(own: presentationStyle.rawValue, answer: answer?.rawValue,
                                                 compactWidth: traitCollection.horizontalSizeClass == .compact)
        if answer == nil, !(self is UIPopoverPresentationController) { return adaptivePresentationStyle }
        return UIModalPresentationStyle(rawValue: style) ?? .none
    }

    @objc func containerViewWillLayoutSubviews() {}
    @objc func containerViewDidLayoutSubviews() {}

    @objc var presentedView: UIView? { presented?.viewIfLoaded }

    @objc var frameOfPresentedViewInContainerView: CGRect { container?.bounds ?? .zero }

    @objc var shouldPresentInFullscreen: Bool { true }
    @objc var shouldRemovePresentersView: Bool { false }

    @objc func presentationTransitionWillBegin() {}
    @objc(presentationTransitionDidEnd:) func presentationTransitionDidEnd(_ completed: Bool) {}
    @objc func dismissalTransitionWillBegin() {}
    @objc(dismissalTransitionDidEnd:) func dismissalTransitionDidEnd(_ completed: Bool) {}

    @objc var overrideTraitCollection: UITraitCollection? {
        get { traitOverride }
        set { traitOverride = newValue; TraitEnvironments.invalidate(self) }
    }
}

extension UIPresentationController {
    /// The presented controller, if it is still there.
    @nonobjc var presented: UIViewController? { held ?? known }

    /// Keeps the presented controller only as long as others do, as that one keeps this.
    @nonobjc func loosen() { (held, known) = (nil, presented) }

    /// Keeps the presented controller, which is to be shown.
    @nonobjc func hold() { held = presented }

    /// Records the presenting controller once a presentation starts.
    @nonobjc func attach(presenting controller: UIViewController, container view: UIView?) {
        presenting = controller
        container = view
    }

    /// Has the presentation present another controller than it was made for.
    @nonobjc func adopt(_ controller: UIViewController) { held = controller }
}

/// What a controller keeps for its presentation and layout, in an object of its own.
final class ControllerPresentationRecord {
    var transitionStyle = UIModalTransitionStyle.coverVertical
    var definesContext = false
    /// What `definesContext` is unless a program sets it, which an archive leaves out.
    var definesContextByDefault = false
    var providesContextStyle = false
    var modalInPresentation = false
    weak var transitioningDelegate: (any UIViewControllerTransitioningDelegate)?
    var presentationController: UIPresentationController?
    /// Whether that is one of a class of the program's.
    var isCustom: Bool {
        guard let kind = presentationController.map({ type(of: $0) }) else { return false }
        return kind != UIPresentationController.self && kind != UIPopoverPresentationController.self && kind != UISheetPresentationController.self
    }
    var active = false
    /// The context of the animator that shows the controller, while it does.
    var running: TransitionContext?
    /// The controller its presentation's delegate put around this one, for the style it adapted to.
    weak var wrapper: UIViewController?
    var preferredContentSize = CGSize.zero
    var additionalSafeArea = UIEdgeInsets.zero
    var respectsMinimumMargins = true
    /// Whether a container sends the appearance callbacks itself, for the length of a transition it runs.
    var containerSendsAppearance = false
    /// Hears that the controller is about to be dismissed, and then that it was, for a container that presents it as
    /// one of its columns.
    var dismissal: ((_ ended: Bool) -> Void)?
    /// An appearance transition begun by `beginAppearanceTransition:animated:` and not yet ended: appearing or not, and
    /// whether it is animated.
    var transition: (appearing: Bool, animated: Bool)?
}

private nonisolated(unsafe) var presentationRecordKey: UInt8 = 0

extension UIViewController {
    @nonobjc var presentationRecord: ControllerPresentationRecord {
        if let record = objc_getAssociatedObject(self, &presentationRecordKey) as? ControllerPresentationRecord { return record }
        let record = ControllerPresentationRecord()
        objc_setAssociatedObject(self, &presentationRecordKey, record, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return record
    }
}

@objc(UIKitPresentationAndLayout) @implementation
extension UIViewController {
    @objc var modalTransitionStyle: UIModalTransitionStyle {
        get { presentationRecord.transitionStyle }
        set { presentationRecord.transitionStyle = newValue }
    }

    @objc var definesPresentationContext: Bool {
        get { presentationRecord.definesContext }
        set { presentationRecord.definesContext = newValue }
    }

    @objc var providesPresentationContextTransitionStyle: Bool {
        get { presentationRecord.providesContextStyle }
        set { presentationRecord.providesContextStyle = newValue }
    }

    @objc(modalInPresentation) var isModalInPresentation: Bool {
        @objc(isModalInPresentation) get { presentationRecord.modalInPresentation }
        @objc(setModalInPresentation:) set { presentationRecord.modalInPresentation = newValue }
    }

    @objc weak var transitioningDelegate: (any UIViewControllerTransitioningDelegate)? {
        get { presentationRecord.transitioningDelegate }
        set { presentationRecord.transitioningDelegate = newValue }
    }

    /// The controller that presents or will present this one. A controller not yet presented gets one made for
    /// it, kept for its presentation, which the transitioning delegate makes for a custom style.
    ///
    /// QUIRK: the delegate is told that the controller itself asks, and is not asked again as it is presented; with no
    /// delegate a custom style has none, but for an alert, a search controller and a split view controller, which always have
    /// one. Once a presentation is over another one is made. Observed on Mac Catalyst 27.0, pinned by
    /// runPresentationReleaseTests.
    @objc var presentationController: UIPresentationController? {
        let kind = presentationControllerClass
        if let made = presentationRecord.presentationController {
            if presentationRecord.active || presentationRecord.isCustom || type(of: made) == kind { return made }
        }
        let isCustom = modalPresentationStyle == .custom
        let given = isCustom ? transitioningDelegate?.presentationController?(forPresented: self, presenting: nil, source: self) : nil
        let hasOwn = self is UIAlertController || self is UISearchController || self is UISplitViewController
        guard !isCustom || given != nil || hasOwn else { return nil }
        let made = given ?? makePresentationController(presenting: state.presenting)
        made.loosen()
        presentationRecord.presentationController = made
        return made
    }

    /// The one that presents this controller, or the nearest controller above it that is presented: the one standing in
    /// for its own where it has adapted.
    @objc var activePresentationController: UIPresentationController? {
        var current: UIViewController? = self
        while let each = current {
            if let active = each.ownActivePresentation { return active }
            current = each.state.parent
        }
        return nil
    }

    @objc var preferredContentSize: CGSize {
        get { presentationRecord.preferredContentSize }
        set {
            guard presentationRecord.preferredContentSize != newValue else { return }
            presentationRecord.preferredContentSize = newValue
            parent?.preferredContentSizeDidChange(forChildContentContainer: self)
            if let presentation = ownActivePresentation {
                presentation.preferredContentSizeDidChange(forChildContentContainer: self)
                presentation.hostChanged()
            }
        }
    }

    @objc var additionalSafeAreaInsets: UIEdgeInsets {
        get { presentationRecord.additionalSafeArea }
        set {
            guard !insetsEqual(presentationRecord.additionalSafeArea, newValue) else { return }
            presentationRecord.additionalSafeArea = newValue
            if let view = viewIfLoaded {
                view.reportSafeAreaChanges()
                constraintsChanged(near: view)
            }
        }
    }

    /// What the margins of the view are at least: at a side as much as reaches into the view from the edge of the screen's
    /// part the controller is in, and nothing at the top and the bottom or out of a window.
    ///
    /// QUIRK: 16 points up to a width of 402, and for every column of a split view but the secondary one, and 20 above; observed on Mac Catalyst
    /// 27.0, pinned by runControllerMarginTests.
    @objc var systemMinimumLayoutMargins: NSDirectionalEdgeInsets {
        guard let view = viewIfLoaded, view.window != nil else { return NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0) }
        var outer = self, narrow = false
        while let parent = outer.state.parent, parent.viewIfLoaded?.window != nil {
            if let split = parent as? UISplitViewController, split.isSide(outer) { narrow = true; break }
            outer = parent
        }
        let whole = outer.view!, side = ControllerMargins.side(width: whole.bounds.width, narrow: narrow)
        let place = outer === self ? view.bounds : view.convert(view.bounds, to: whole), all = outer === self ? view.bounds : whole.bounds
        let (left, right) = (ControllerMargins.reach(side, gap: place.minX - all.minX), ControllerMargins.reach(side, gap: all.maxX - place.maxX))
        let reversed = view.effectiveUserInterfaceLayoutDirection == .rightToLeft
        return NSDirectionalEdgeInsets(top: 0, leading: reversed ? right : left, bottom: 0, trailing: reversed ? left : right)
    }

    @objc var viewRespectsSystemMinimumLayoutMargins: Bool {
        get { presentationRecord.respectsMinimumMargins }
        set {
            guard presentationRecord.respectsMinimumMargins != newValue else { return }
            presentationRecord.respectsMinimumMargins = newValue
            viewIfLoaded?.marginsMayHaveChanged()
        }
    }

    @objc func viewLayoutMarginsDidChange() {}
    @objc func viewSafeAreaInsetsDidChange() {}

    /// Runs the root view's own constraint update.
    @objc func updateViewConstraints() {
        guard let view = viewIfLoaded else { return }
        view.layoutRecord.needsUpdateConstraints = false
    }

    @objc(beginAppearanceTransition:animated:) func beginAppearanceTransition(_ isAppearing: Bool, animated: Bool) {
        presentationRecord.transition = (isAppearing, animated)
        if isAppearing { beginAppearance(animated) } else { beginDisappearance(animated) }
    }

    @objc func endAppearanceTransition() {
        guard let transition = presentationRecord.transition else { return }
        presentationRecord.transition = nil
        if transition.appearing { endAppearance(transition.animated) } else { endDisappearance(transition.animated) }
    }

    @objc var shouldAutomaticallyForwardAppearanceMethods: Bool { true }
}

@objc(UIKitShowing) @implementation
extension UIViewController {
    @objc(targetViewControllerForAction:sender:)
    func targetViewController(forAction action: Selector, sender: Any?) -> UIViewController? {
        var current: UIViewController? = self
        while let each = current {
            if each.overridesShowing(action) { return each }
            current = each.parent ?? each.presentingViewController
        }
        return nil
    }

    @objc(showViewController:sender:) func show(_ vc: UIViewController, sender: Any?) {
        let action = #selector(UIViewController.show(_:sender:))
        if let target = targetViewController(forAction: action, sender: sender), target !== self {
            target.show(vc, sender: sender)
        } else {
            present(vc, animated: true, completion: nil)
        }
    }

    @objc(showDetailViewController:sender:) func showDetailViewController(_ vc: UIViewController, sender: Any?) {
        let action = #selector(UIViewController.showDetailViewController(_:sender:))
        if let target = targetViewController(forAction: action, sender: sender), target !== self {
            target.showDetailViewController(vc, sender: sender)
        } else {
            present(vc, animated: true, completion: nil)
        }
    }
}

extension UIViewController {
    /// Gives a container its own defaults: it defines a presentation context and wants the full screen.
    ///
    /// QUIRK: a navigation and a tab bar controller do both until told otherwise; observed on Mac Catalyst 27.0, pinned by
    /// runControllerDefaultTests.
    @nonobjc func setUpAsContainer(from coder: NSCoder? = nil) {
        presentationRecord.definesContextByDefault = true
        if coder?.containsValue(forKey: ControllerArchiveKey.definesContext) != true { presentationRecord.definesContext = true }
        setValue(true, forKey: "wantsFullScreenLayout")
    }

    /// Whether this controller's class answers an action with a method of its own, not the base class's.
    @nonobjc func overridesShowing(_ action: Selector) -> Bool {
        guard let own = class_getInstanceMethod(type(of: self), action) else { return false }
        guard let base = class_getInstanceMethod(UIViewController.self, action) else { return true }
        return method_getImplementation(own) != method_getImplementation(base)
    }

    /// The presentation this controller itself is shown by, while it is.
    @nonobjc var ownActivePresentation: UIPresentationController? {
        presentationRecord.active ? presentationRecord.presentationController.map { $0.adapted ?? $0 } : nil
    }

    /// The presentation controller of a presentation that starts: the transitioning delegate's for a custom
    /// style, else this controller's own.
    ///
    /// QUIRK: the delegate is not told who presents it, which Apple's description allows for; observed on Mac Catalyst
    /// 27.0, pinned by runDeferredPresentationTests.
    @nonobjc func choosePresentation(from presenter: UIViewController) -> UIPresentationController {
        var presentation = presentationRecord.presentationController
        if modalPresentationStyle == .custom, !presentationRecord.isCustom,
           let custom = transitioningDelegate?.presentationController?(forPresented: self, presenting: nil, source: presenter) {
            presentation = custom
        }
        let chosen = presentation ?? makePresentationController(presenting: presenter)
        presentationRecord.presentationController = chosen
        return chosen
    }

    /// Runs the animator the transitioning delegate gave for a presentation, if it gave one, alone or as an interaction controller
    /// of the delegate drives it. `started` is called once the animation goes, and `ended` hears whether the view came, once
    /// the animator says so, or else as the change goes on.
    @nonobjc func runPresentationTransition(_ presentation: UIPresentationController, presenting presenter: UIViewController, animated: Bool,
                                            _ animator: (any UIViewControllerAnimatedTransitioning)?,
                                            _ interaction: (any UIViewControllerInteractiveTransitioning)?, _ change: PresentationChange,
                                            started: () -> Void, ended: @escaping (Bool) -> Void) {
        guard let animator, let container = presentation.containerView else {
            started()
            let animates = animated && UIView.areAnimationsEnabled
            if animates { presentation.slideContentIn() }
            return change.end(after: animates ? PresentationChange.duration : 0) { ended(true) }
        }
        let host = container as? PresentationHost
        host?.giveToAnimator()
        let context = TransitionContext(from: presenter, to: self, container: container, animated: animated,
                                        style: presentation.presentationStyle, presenting: true)
        context.animator = animator
        context.movesPresenter = state.coversPresenter
        context.presentedFrame = presentation.frameOfPresentedViewInContainerView
        TransitionCoordinator.current(for: self)?.take(context, duration: animator.transitionDuration(using: context))
        presentationRecord.running = context
        change.run(context)
        context.whenCompleted = { [weak host, weak self] completed in
            self?.presentationRecord.running = nil
            if completed { host?.takeFromAnimator() }
            ended(completed)
            animator.animationEnded?(completed)
        }
        context.run(animator, interaction)
        if !context.completed { started() }
    }

    /// Runs the animator the transitioning delegate gave for a dismissal, if it gave one, alone or as an interaction controller
    /// of the delegate drives it. `started` is called once the animation goes, and `ended` hears whether the view went, once the
    /// animator says so, or else as the change goes on.
    ///
    /// QUIRK: the delegate is asked only when the dismissal is animated; observed on Mac Catalyst 27.0, pinned by
    /// runDismissalAnimatorTests.
    @nonobjc func runDismissalTransition(to presenter: UIViewController, animated: Bool, _ animator: (any UIViewControllerAnimatedTransitioning)?,
                                         _ interaction: (any UIViewControllerInteractiveTransitioning)?, _ change: PresentationChange, started: () -> Void, ended: @escaping (Bool) -> Void) {
        guard let animator, let presentation = ownActivePresentation, let container = presentation.containerView else {
            started()
            let animates = animated && UIView.areAnimationsEnabled
            if animates { ownActivePresentation?.slideContentOut() }
            return change.end(after: animates ? PresentationChange.duration : 0) { ended(true) }
        }
        let context = TransitionContext(from: self, to: presenter, container: container, animated: true, style: presentation.presentationStyle, presenting: false)
        context.animator = animator
        context.movesPresenter = state.coversPresenter
        context.presentedFrame = presentation.frameOfPresentedViewInContainerView
        TransitionCoordinator.current(for: self)?.take(context, duration: animator.transitionDuration(using: context))
        change.run(context)
        let host = container as? PresentationHost, place = state.coversPresenter ? presenter.viewIfLoaded.map(ViewPlace.init) : nil
        host?.giveToAnimator()
        context.whenCompleted = { completed in
            place?.restore()
            if !completed { host?.takeFromAnimator() }
            ended(completed)
            animator.animationEnded?(completed)
        }
        context.run(animator, interaction)
        if !context.completed { started() }
    }

    /// A presentation controller of the class the controller's style calls for.
    @nonobjc func makePresentationController(presenting presenter: UIViewController?) -> UIPresentationController {
        switch presentedStyle {
        case .popover: return UIPopoverPresentationController(presentedViewController: self, presenting: presenter)
        case .formSheet, .pageSheet, .automatic: return UISheetPresentationController(presentedViewController: self, presenting: presenter)
        default: return UIPresentationController(presentedViewController: self, presenting: presenter)
        }
    }

    /// The style the controller is presented in: a form sheet for the automatic one, whatever that reads as.
    @nonobjc var presentedStyle: UIModalPresentationStyle {
        let style = modalPresentationStyle
        return style == .automatic || (state.style == .automatic && style == state.automaticStyle) ? .formSheet : style
    }

    /// The class of presentation controller the controller's style calls for.
    @nonobjc var presentationControllerClass: UIPresentationController.Type {
        switch presentedStyle {
        case .popover: return UIPopoverPresentationController.self
        case .formSheet, .pageSheet, .automatic: return UISheetPresentationController.self
        default: return UIPresentationController.self
        }
    }

    /// Ends a presentation that does not come after all.
    @nonobjc func endPresentation(cancelled: Bool) {
        guard let presentation = ownActivePresentation else { return }
        leavePresentation()
        if cancelled { presentation.presentationTransitionDidEnd(false) }
    }

    /// Lets go of the presentation that showed this controller, with its container. Another presentation has a controller of
    /// its own.
    @nonobjc func leavePresentation() {
        guard let presentation = ownActivePresentation else { return }
        let first = presentation.origin ?? presentation, own = first.presented
        presentationRecord.active = false
        first.adapted = nil
        presentation.leaveContainer()
        presentationRecord.presentationController = nil
        if let own, own !== self, own.presentationRecord.presentationController === first { own.presentationRecord.presentationController = nil }
    }
}

/// A child controller whose view joins or leaves a window after its parent was told that it will appear gets its appearance
/// callbacks then.
@MainActor
func childAppearanceFollowsWindow(_ view: UIView) {
    guard let controller = view._compatOwningResponder() as? UIViewController else { return }
    controller.askOrientations()
    guard let parent = controller.parent else { return looseAppearanceFollowsWindow(view, controller) }
    guard parent.shouldAutomaticallyForwardAppearanceMethods, parent.isShown,
          !controller.presentationRecord.containerSendsAppearance else { return }
    if view.window != nil { controller.appearLater() } else { controller.disappearLater() }
}

extension UIViewController {
    /// Asks a controller that is shown at once for its orientations, as its view comes into a window.
    ///
    /// QUIRK: one that comes with an animation, or comes back as what covered it goes, is not asked then; observed on Mac
    /// Catalyst 27.0, pinned by runDeferredChangeTests. Nothing turns for the answer here.
    @nonobjc fileprivate func askOrientations() {
        guard viewIfLoaded?.window != nil, state.begun, !state.animatesChange else { return }
        guard !comesBack else { return }
        _ = supportedInterfaceOrientations
    }
}

/// A controller with no parent, whose view a program puts in another view or in the window, appears and disappears with the view.
///
/// QUIRK: observed on Mac Catalyst 27.0, pinned by runControllerCallbackTests.
@MainActor
private func looseAppearanceFollowsWindow(_ view: UIView, _ controller: UIViewController) {
    guard controller.state.presenting == nil, !controller.presentationRecord.containerSendsAppearance else { return }
    guard let window = view.window else { return controller.disappearLater() }
    // A window sees to its root controller itself.
    if window.rootViewController !== controller, !window.isHidden { controller.appearLater() }
}

/// The context an animator of a presentation is given.
final class TransitionContext: NSObject, UIViewControllerContextTransitioning {
    let fromController: UIViewController
    let toController: UIViewController
    let containerView: UIView
    let isAnimated: Bool
    let presentationStyle: UIModalPresentationStyle
    let presenting: Bool
    /// Whether the presenter's view comes or goes too, and is not only under the presented one.
    var movesPresenter = true
    /// Where the presented view goes, or is, when that is not all of the container.
    var presentedFrame: CGRect?
    private(set) var transitionWasCancelled = false
    private(set) var completed = false
    /// Hears that the animator completed the transition, once, for a container that waits for it.
    var whenCompleted: ((Bool) -> Void)?
    /// The animator whose animations run in this context, for an interaction controller to drive.
    var animator: (any UIViewControllerAnimatedTransitioning)?
    /// Whether an interaction controller drives the transition.
    private(set) var drivenInteractively = false
    /// Whether one did from the start.
    private(set) var startedInteractively = false
    /// How far an interactive transition has gone.
    private(set) var percentComplete: CGFloat = 0
    /// The animations the finger moves while it drives the transition, and how fast they run once it lifts.
    private var held: HeldTransition?
    var restSpeed: CGFloat = 1
    /// The curve they do that on, if it is a named one.
    var restCurve: TimingCurve?
    /// Hears that the user let go of an interactive transition, for the blocks a program gave the coordinator.
    var interactionChanged: (() -> Void)?

    init(from: UIViewController, to: UIViewController, container: UIView, animated: Bool, style: UIModalPresentationStyle, presenting: Bool) {
        (fromController, toController, containerView, isAnimated, presentationStyle, self.presenting) = (from, to, container, animated, style, presenting)
    }

    /// Takes note of an interaction controller that will drive the transition.
    func expect(_ interaction: (any UIViewControllerInteractiveTransitioning)?) {
        guard let interaction, interaction.wantsInteractiveStart ?? true else { return }
        (drivenInteractively, startedInteractively) = (true, true)
    }

    /// Starts the animator, or the interaction controller that drives it.
    func run(_ animator: any UIViewControllerAnimatedTransitioning, _ interaction: (any UIViewControllerInteractiveTransitioning)?) {
        expect(interaction)
        guard let interaction, drivenInteractively else { return animator.animateTransition(using: self) }
        interaction.startInteractiveTransition(self)
    }

    /// Runs what makes animations that the finger is to move.
    func hold(_ animations: () -> Void) {
        let held = held ?? HeldTransition()
        self.held = held
        held.move(to: percentComplete)
        held.make(animations)
    }

    private func letGo(finishing: Bool) {
        held?.letGo(finishing: finishing, speed: restSpeed, curve: restCurve)
        interactionChanged?()
    }

    var isInteractive: Bool { drivenInteractively }
    var targetTransform: CGAffineTransform { .identity }
    func updateInteractiveTransition(_ percentComplete: CGFloat) {
        self.percentComplete = percentComplete
        held?.move(to: percentComplete)
    }
    func finishInteractiveTransition() {
        (drivenInteractively, percentComplete) = (false, 1)
        letGo(finishing: true)
    }
    func cancelInteractiveTransition() {
        (drivenInteractively, transitionWasCancelled) = (false, true)
        letGo(finishing: false)
    }
    func pauseInteractiveTransition() { drivenInteractively = true }
    func completeTransition(_ didComplete: Bool) {
        guard !completed else { return }
        completed = true
        held?.settle(completed: didComplete)
        let hears = whenCompleted
        whenCompleted = nil
        hears?(didComplete)
    }

    func viewController(forKey key: UITransitionContextViewControllerKey) -> UIViewController? {
        key == .from ? fromController : key == .to ? toController : nil
    }

    func view(forKey key: UITransitionContextViewKey) -> UIView? {
        switch key {
        case .from: !presenting || movesPresenter ? fromController.viewIfLoaded : nil
        case .to: presenting || movesPresenter ? toController.viewIfLoaded : nil
        default: nil
        }
    }

    func initialFrame(for vc: UIViewController) -> CGRect {
        vc === fromController ? (presenting ? nil : presentedFrame) ?? containerView.bounds : .zero
    }
    func finalFrame(for vc: UIViewController) -> CGRect {
        vc === toController ? (presenting ? presentedFrame : nil) ?? containerView.bounds : .zero
    }
}

/// Where a view is, to put it back after an animator has had it.
@MainActor
struct ViewPlace {
    let view: UIView
    private weak var holder: UIView?
    private let index: Int
    private let frame: CGRect

    init(_ view: UIView) {
        (self.view, holder, frame) = (view, view.superview, view.frame)
        index = view.superview?.subviews.firstIndex { $0 === view } ?? 0
    }

    /// Puts the view back in the same view, at its place among the others, if it went elsewhere.
    func restore() {
        guard let holder, view.superview !== holder || holder.subviews.firstIndex(where: { $0 === view }) != index else { return }
        holder.insertSubview(view, at: min(index, holder.subviews.count))
        view.frame = frame
    }
}
