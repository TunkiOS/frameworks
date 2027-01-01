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

    /// The controller this one presented.
    @objc var presentedViewController: UIViewController? { state.presented }
    /// The controller that presented this one, not retained.
    @objc var presentingViewController: UIViewController? { state.presenting }

    /// Puts a controller's view over the window and appears it. A full-screen presentation makes this
    /// controller disappear, and its return makes it appear again. A controller that presents already, or
    /// one already presented, is refused. The completion runs when the appearance is over.
    @objc(presentViewController:animated:completion:)
    func present(_ viewControllerToPresent: UIViewController, animated flag: Bool, completion: (() -> Void)?) {
        guard viewControllerToPresent !== self, state.presented == nil, viewControllerToPresent.state.presenting == nil else { return }
        // Where the style adapts, the delegate may have another controller shown, around this one.
        let window = state.view?.window
        let plan = window.map { viewControllerToPresent.choosePresentation(from: self).adapt(for: $0) }
        let incoming = plan?.controller ?? viewControllerToPresent
        state.presented = incoming
        incoming.state.presenting = self
        incoming.state.beingPresented = true
        if let window, let presentation = plan?.presentation {
            presentation.begin(showing: incoming, from: self, in: window)
            let covers = presentation.covers && state.appeared
            incoming.state.coversPresenter = covers
            incoming.beginAppearance(flag)
            if covers { beginDisappearance(flag) }
            incoming.runPresentationTransition(presentation, presenting: self, animated: flag)
            incoming.endAppearance(flag)
            if covers { endDisappearance(flag) }
            presentation.presentationTransitionDidEnd(true)
        }
        incoming.state.beingPresented = false
        completion?()
    }

    /// Dismisses what this controller presented, with whatever that presented in turn; a controller that
    /// presented nothing and was presented, itself or in a container that was, is dismissed itself.
    @objc(dismissViewControllerAnimated:completion:)
    func dismiss(animated flag: Bool, completion: (() -> Void)?) {
        if state.presented != nil {
            dismissPresented(flag, completion)
        } else {
            var top = self
            while top.state.presenting == nil, let parent = top.state.parent { top = parent }
            if let presenter = top.state.presenting { presenter.dismissPresented(flag, completion) } else { completion?() }
        }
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

    @nonobjc func beginAppearance(_ animated: Bool) {
        loadViewIfNeeded()
        state.appearsByMove = state.changesParent
        state.movingToParent = state.appearsByMove
        viewWillAppear(animated)
        state.movingToParent = false
        updateUnavailableContentIfNeeded()
        for child in _compatAppearingChildren() where !child.state.appeared { child.beginAppearance(animated) }
    }

    @nonobjc func endAppearance(_ animated: Bool) {
        state.appeared = true
        state.movingToParent = state.appearsByMove
        viewDidAppear(animated)
        state.movingToParent = false
        for child in _compatAppearingChildren() where !child.state.appeared { child.endAppearance(animated) }
        FocusMovement.appeared(self)
    }

    @nonobjc func beginDisappearance(_ animated: Bool) {
        state.appeared = false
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
        // What is over it goes with it, and only the one dismissed is seen to go.
        leaving.dismissPresented(false, nil)
        leaving.presentationRecord.dismissal?(false)
        leaving.state.beingDismissed = true
        let wasShown = leaving.state.appeared, returns = leaving.state.coversPresenter
        if wasShown { leaving.beginDisappearance(animated) }
        if returns { beginAppearance(animated) }
        let presentation = leaving.ownActivePresentation
        presentation?.dismissalTransitionWillBegin()
        leaving.runDismissalTransition(to: self, animated: animated) { [self] completed in
            guard completed else {
                if returns {
                    beginDisappearance(animated)
                    endDisappearance(animated)
                }
                leaving.state.beingDismissed = false
                if wasShown {
                    leaving.beginAppearance(animated)
                    leaving.endAppearance(animated)
                }
                presentation?.dismissalTransitionDidEnd(false)
                completion?()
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
