import Foundation
import CoreGraphics

@objc @implementation
extension UIViewController {
    @nonobjc final let state = ControllerRecord()

    /// Makes a controller with no nib, through `initWithNibName:bundle:`, so that a subclass which sets itself up
    /// there is set up however it is made.
    @objc override convenience init() { self.init(nibName: nil, bundle: nil) }

    /// Makes a controller; the nib's name and bundle are kept, and nothing is read from them.
    @objc(initWithNibName:bundle:) init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init()
        state.nibName = nibNameOrNil
        state.nibBundle = nibBundleOrNil
    }

    /// A controller read from an archive or a storyboard, under the system's keys (see
    /// UIViewController+Archiving.swift); what is missing keeps its default.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        decodeController(from: coder)
    }

    /// The nib's name, as given.
    @objc var nibName: String? { state.nibName }
    /// The nib's bundle: the one given, else the program's own.
    ///
    /// QUIRK: a controller made with no bundle, whatever its class and its nib's name, has the main bundle; observed on
    /// Mac Catalyst 27.0, pinned by runControllerDefaultTests.
    @objc var nibBundle: Bundle? { state.nibBundle ?? .main }
    /// The title, free for the app to use.
    @objc var title: String? {
        get { state.title }
        set { state.title = newValue; titleDidChange(newValue) }
    }

    // MARK: The view

    /// The view, made first if there is none. Setting a view makes this controller its owning responder
    /// and lets go of the old one's; setting nil unloads the view.
    @objc var view: UIView! {
        get {
            loadViewIfNeeded()
            return state.view
        }
        set {
            if state.view !== newValue { state.view?._compatSetOwning(nil) }
            state.view = newValue
            newValue?._compatSetOwning(self)
        }
    }

    /// Whether the view has been made.
    @objc(viewLoaded) var isViewLoaded: Bool { @objc(isViewLoaded) get { state.view != nil } }
    /// The view if it has been made.
    @objc var viewIfLoaded: UIView? { state.view }

    /// Makes the view if there is none: `loadView`, a default view if that set none, then `viewDidLoad`.
    @objc func loadViewIfNeeded() {
        guard state.view == nil, !state.loading else { return }
        state.loading = true
        loadView()
        if state.view == nil { view = UIView(frame: UIScreen.main.bounds) }
        state.loading = false
        viewDidLoad()
    }

    /// Loads the view from the controller's nib, if it has one, else makes a plain view the size of the screen.
    /// A nib that does not connect the view raises NSInternalInconsistencyException.
    @objc func loadView() {
        if loadViewFromNib() { return }
        view = UIView(frame: UIScreen.main.bounds)
    }
    /// Nothing to do: a subclass overrides it.
    @objc func viewDidLoad() {}

    // MARK: Appearance

    /// Appearance and layout hooks: nothing to do here.
    @objc(viewWillAppear:) func viewWillAppear(_ animated: Bool) {}
    @objc(viewDidAppear:) func viewDidAppear(_ animated: Bool) {}
    @objc(viewWillDisappear:) func viewWillDisappear(_ animated: Bool) {}
    @objc(viewDidDisappear:) func viewDidDisappear(_ animated: Bool) {}
    @objc func viewWillLayoutSubviews() {}
    @objc func viewDidLayoutSubviews() {}

    /// Whether the view has appeared and not yet begun to disappear.
    @objc(viewAppeared) var isViewAppeared: Bool { @objc(isViewAppeared) get { state.appeared } }

    /// Appears with its children: every will-appear first (this controller, then each child), then every did-appear.
    @objc(_compatAppearAnimated:) func _compatAppear(animated: Bool) {
        guard !state.appeared else { return }
        beginAppearance(animated)
        announceAppearance(animated)
        endAppearance(animated)
    }

    /// Disappears with its children: every will-disappear first, then every did-disappear.
    @objc(_compatDisappearAnimated:) func _compatDisappear(animated: Bool) {
        guard state.appeared else { return }
        beginDisappearance(animated)
        endDisappearance(animated)
    }

    /// Every child takes part, unless the controller says it sends its children these callbacks itself.
    @objc(_compatAppearingChildren) func _compatAppearingChildren() -> [UIViewController] {
        shouldAutomaticallyForwardAppearanceMethods ? state.children : []
    }

    // MARK: Containment

    /// The parent controller, held weakly; read through parentViewController
    /// (UnretainedReferences.m).
    @objc(_compatParentViewController) private var compatParent: UIViewController? { state.parent }
    /// A copy of the children, in the order they were added.
    @objc(childViewControllers) var children: [UIViewController] { state.children }

    /// Makes a controller a child of this one; it leaves its old parent first and is told it will move here.
    @objc(addChildViewController:) func addChild(_ childController: UIViewController) {
        guard childController !== self, childController.state.parent !== self, !isChild(of: childController) else { return }
        childController.removeFromParent()
        childController.willMove(toParent: self)
        childController.state.changesParent = true
        childController.state.parent = self
        state.children.append(childController)
    }

    /// Takes the controller out of its parent, and tells it it did move to no parent.
    @objc(removeFromParentViewController) func removeFromParent() {
        guard let parent = state.parent else { return }
        parent.state.children.removeAll { $0 === self }
        state.parent = nil
        didMove(toParent: nil)
        state.changesParent = false
    }

    /// A controller about to change parents: until it has, its appearance callbacks say that it moves.
    @objc(willMoveToParentViewController:) func willMove(toParent parent: UIViewController?) { state.changesParent = true }
    /// The change of parents is over.
    @objc(didMoveToParentViewController:) func didMove(toParent parent: UIViewController?) { state.changesParent = false }

    // MARK: Presentation

    /// How this controller covers the screen when presented. The automatic style, the default, reads as the style it
    /// stands for, as the header describes.
    ///
    /// QUIRK: that is a form sheet, but for a classic split view controller, which reads as custom; observed on Mac
    /// Catalyst 27.0, pinned by runControllerDefaultTests.
    @objc var modalPresentationStyle: UIModalPresentationStyle {
        get { state.style == .automatic ? state.automaticStyle : state.style }
        set { state.style = newValue }
    }

    /// The controller this one, or the nearest one above it that has, presented.
    @objc var presentedViewController: UIViewController? { nearest(\.state.presented) }
    /// The controller that presented this one, or the nearest one above it that was presented.
    @objc var presentingViewController: UIViewController? { nearest(\.state.presenting) }

    /// Puts a controller's view over the window and appears it. The outermost controller above this one presents, or for the
    /// two styles of a context the nearest that defines one, this one included, over its own view alone. A presentation that
    /// covers the presenter makes it disappear, and its return makes it appear again. A controller that presents already,
    /// or one already presented, is refused. The completion runs when the appearance is over.
    ///
    /// QUIRK: no controller, or the controller itself, raises NSInvalidArgumentException, and the one that disappears
    /// hears it before the other hears that it will appear; observed on Mac Catalyst 27.0, pinned by
    /// runControllerCallbackTests.
    @objc(presentViewController:animated:completion:)
    func present(_ viewControllerToPresent: UIViewController, animated flag: Bool, completion: (() -> Void)?) {
        // A program in Objective-C may pass nil.
        let given = unsafeBitCast(viewControllerToPresent, to: UnsafeRawPointer?.self)
        guard given != nil, viewControllerToPresent !== self else {
            NSException(name: .invalidArgumentException,
                        reason: given == nil ? "\(self) was given no view controller to present" : "\(self) cannot present itself", userInfo: nil).raise()
            return
        }
        presenter(of: viewControllerToPresent).presentOwn(viewControllerToPresent, flag, completion)
    }

    /// Dismisses what this controller presented, with whatever that presented in turn; or what the nearest one above it did,
    /// or else that one itself if it was presented.
    @objc(dismissViewControllerAnimated:completion:)
    func dismiss(animated flag: Bool, completion: (() -> Void)?) {
        var current: UIViewController? = self
        while let each = current {
            if each.state.presented != nil { return each.dismissPresented(flag, completion) }
            if let presenter = each.state.presenting { return presenter.dismissPresented(flag, completion) }
            current = each.state.parent
        }
        completion?()
    }

    /// Whether the controller is being presented.
    @objc(beingPresented) var isBeingPresented: Bool { @objc(isBeingPresented) get { state.beingPresented } }
    /// Whether the controller is being dismissed.
    @objc(beingDismissed) var isBeingDismissed: Bool { @objc(isBeingDismissed) get { state.beingDismissed } }
    /// Whether the controller appears because it is being added to a parent.
    ///
    /// QUIRK: this and `isMovingFromParent` are true only within the controller's own appearance callbacks, those that come
    /// around a change of parents that `didMove(toParent:)` has not ended when the view begins to come or go; not before
    /// or between them, nor for the controller's children. Observed on Mac Catalyst 27.0, pinned by runParentMoveTests.
    @objc(movingToParentViewController) var isMovingToParentViewController: Bool { @objc(isMovingToParentViewController) get { state.movingToParent } }
    /// Whether the controller disappears because it is being taken out of its parent.
    @objc(movingFromParentViewController) var isMovingFromParentViewController: Bool { @objc(isMovingFromParentViewController) get { state.movingFromParent } }

    // MARK: Responder

    /// The superview of the view if it has one (the window, for a root controller), else the controller
    /// that presented this one, else the parent.
    @objc(nextResponder) public override var next: UIResponder? {
        state.view?.superview ?? state.presenting ?? state.parent
    }
}

extension UIViewController {
    @nonobjc fileprivate func isChild(of other: UIViewController) -> Bool {
        var current = state.parent
        while let controller = current {
            if controller === other { return true }
            current = controller.state.parent
        }
        return false
    }

    /// A value of this controller, or of the nearest one above it that has it.
    @nonobjc private func nearest(_ value: KeyPath<UIViewController, UIViewController?>) -> UIViewController? {
        var current: UIViewController? = self
        while let each = current {
            if let found = each[keyPath: value] { return found }
            current = each.state.parent
        }
        return nil
    }

    /// The controller that presents another when this one is asked to.
    @nonobjc private func presenter(of controller: UIViewController) -> UIViewController {
        let inContext = [.currentContext, .overCurrentContext].contains(controller.modalPresentationStyle)
        var current = self
        while !(inContext && current.definesPresentationContext), let parent = current.state.parent { current = parent }
        return current
    }

    @nonobjc private func presentOwn(_ controller: UIViewController, _ animated: Bool, _ completion: (() -> Void)?) {
        guard controller !== self, state.presented == nil, controller.state.presenting == nil else { return }
        // Where the style adapts, the delegate may have another controller shown, around this one.
        let window = state.view?.window
        if window != nil { controller.loadViewIfNeeded() }
        let coordinator = window == nil ? nil : TransitionCoordinator(from: self, to: controller, animated: animated, duration: UIView.slideDuration)
        coordinator?.begin()
        let plan = window.map { controller.choosePresentation(from: self).adapt(for: $0, coordinator) }
        let incoming = plan?.controller ?? controller
        state.presented = incoming
        incoming.state.presenting = self
        incoming.state.beingPresented = true
        if let window, let presentation = plan?.presentation {
            coordinator?.to = incoming
            coordinator?.style = presentation.presentationStyle
            coordinator?.presentation = presentation
            presentation.begin(showing: incoming, from: self, in: window)
            let covers = presentation.covers && state.appeared
            incoming.state.coversPresenter = covers
            if covers { beginDisappearance(animated) }
            incoming.beginAppearance(animated)
            return incoming.runPresentationTransition(presentation, presenting: self, animated: animated) {
                coordinator?.runAlongside()
                incoming.announceAppearance(animated)
            } ended: { [self] completed in
                if completed {
                    incoming.endAppearance(animated)
                    if covers { endDisappearance(animated) }
                    presentation.presentationTransitionDidEnd(true)
                } else {
                    takeBack(incoming, covers, animated)
                }
                incoming.state.beingPresented = false
                completion?()
                coordinator?.end()
            }
        }
        incoming.state.beingPresented = false
        completion?()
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
        state.presented = nil
        incoming.state.presenting = nil
        incoming.state.coversPresenter = false
        incoming.state.beingDismissed = false
    }

    @nonobjc func beginAppearance(_ animated: Bool) {
        loadViewIfNeeded()
        (state.begun, state.announced) = (true, false)
        state.appearsByMove = state.changesParent
        state.movingToParent = state.appearsByMove
        viewWillAppear(animated)
        state.movingToParent = false
        updateUnavailableContentIfNeeded()
        for child in _compatAppearingChildren() where !child.state.appeared && !child.state.begun { child.beginAppearance(animated) }
    }

    /// Tells the controller, and then its children, that the view is in place and about to be seen.
    ///
    /// QUIRK: it comes once for each appearance, after both controllers of a change have heard that it begins, and before
    /// either hears that it is over; observed on Mac Catalyst 27.0, pinned by runControllerCallbackTests.
    @nonobjc func announceAppearance(_ animated: Bool) {
        guard !state.announced, !state.appeared else { return }
        state.announced = true
        state.movingToParent = state.appearsByMove
        viewIsAppearing(animated)
        state.movingToParent = false
        for child in _compatAppearingChildren() { child.announceAppearance(animated) }
    }

    @nonobjc func endAppearance(_ animated: Bool) {
        announceAppearance(animated)
        state.appeared = true
        state.begun = false
        state.movingToParent = state.appearsByMove
        viewDidAppear(animated)
        state.movingToParent = false
        for child in _compatAppearingChildren() where !child.state.appeared { child.endAppearance(animated) }
        (self as? UINavigationController)?.settleOwedMove()
        FocusMovement.appeared(self)
    }

    @nonobjc func beginDisappearance(_ animated: Bool) {
        (state.appeared, state.begun, state.announced) = (false, false, false)
        state.disappearsByMove = state.changesParent
        state.movingFromParent = state.disappearsByMove
        viewWillDisappear(animated)
        state.movingFromParent = false
        for child in _compatAppearingChildren() { child.beginDisappearance(animated) }
    }

    @nonobjc func endDisappearance(_ animated: Bool) {
        state.movingFromParent = state.disappearsByMove
        viewDidDisappear(animated)
        state.movingFromParent = false
        for child in _compatAppearingChildren() { child.endDisappearance(animated) }
    }

    /// Dismisses the controller this one presented, after what that presented in turn. An animator of the program may take
    /// its time, or give up, and then all is as before.
    ///
    /// QUIRK: the presenter has appeared before the other has disappeared, and a cancelled dismissal has the one that was
    /// to return disappear and the other one appear; observed on Mac Catalyst 27.0, pinned by runDismissalAnimatorTests.
    @nonobjc fileprivate func dismissPresented(_ animated: Bool, _ completion: (() -> Void)?) {
        guard let leaving = state.presented, !leaving.state.beingDismissed else {
            completion?()
            return
        }
        // One that is still coming is there first.
        leaving.presentationRecord.running?.completeTransition(true)
        // What hears of that may have dismissed it.
        guard state.presented === leaving, !leaving.state.beingDismissed else {
            completion?()
            return
        }
        // What is over it goes with it, and only the one dismissed is seen to go.
        if leaving.state.presented != nil { leaving.dismissPresented(false, nil) }
        leaving.presentationRecord.dismissal?(false)
        leaving.state.beingDismissed = true
        let wasShown = leaving.state.appeared, returns = leaving.state.coversPresenter
        let coordinator = leaving.state.view?.window == nil ? nil
            : TransitionCoordinator(from: leaving, to: self, animated: animated, duration: UIView.slideDuration)
        coordinator?.style = leaving.ownActivePresentation?.presentationStyle ?? .none
        coordinator?.presentation = leaving.ownActivePresentation
        coordinator?.begin()
        if wasShown { leaving.beginDisappearance(animated) }
        if returns { beginAppearance(animated) }
        let presentation = leaving.ownActivePresentation
        presentation?.dismissalTransitionWillBegin()
        leaving.runDismissalTransition(to: self, animated: animated) {
            if returns { announceAppearance(animated) }
            coordinator?.runAlongside()
        } ended: { [self] completed in
            guard completed else {
                if returns {
                    beginDisappearance(animated)
                    endDisappearance(animated)
                }
                // It says that it is presented again as well.
                leaving.state.beingPresented = true
                if wasShown {
                    leaving.beginAppearance(animated)
                    leaving.endAppearance(animated)
                }
                (leaving.state.beingPresented, leaving.state.beingDismissed) = (false, false)
                presentation?.dismissalTransitionDidEnd(false)
                completion?()
                coordinator?.end()
                return
            }
            if returns { endAppearance(animated) }
            if wasShown { leaving.endDisappearance(animated) }
            if animated { (presentation?.container as? PresentationHost)?.leave() }
            leaving.state.view?.removeFromSuperview()
            leaving.endPresentation()
            state.presented = nil
            leaving.state.presenting = nil
            leaving.state.coversPresenter = false
            leaving.state.beingDismissed = false
            leaving.presentationRecord.dismissal?(true)
            completion?()
            coordinator?.end()
        }
    }
}

/// A view controller's mutable values, in an object of their own.
final class ControllerRecord {
    var nibName: String?
    var nibBundle: Bundle?
    var title: String?
    var view: UIView?
    var loading = false
    var appeared = false
    /// Whether the controller was told that it will appear and not yet that it did, and whether it is told that it is.
    var begun = false
    var announced = false
    weak var parent: UIViewController?
    var children: [UIViewController] = []
    var style: UIModalPresentationStyle = .automatic
    /// What the automatic style reads as.
    var automaticStyle: UIModalPresentationStyle = .formSheet
    var presented: UIViewController?
    weak var presenting: UIViewController?
    var coversPresenter = false
    var beingPresented = false
    var beingDismissed = false
    /// Whether the controller is between being told that it will change parents and that it did.
    var changesParent = false
    /// Whether the appearance, or the disappearance, that goes on came with such a change.
    var appearsByMove = false
    var disappearsByMove = false
    /// What `isMovingToParent` and `isMovingFromParent` answer, for the length of a callback.
    var movingToParent = false
    var movingFromParent = false
}
