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

    /// The getter of `viewLoaded`, under the name the header gives it.
    @objc(isViewLoaded) final func viewLoadedGetter() -> Bool { state.view != nil }
    /// Whether the view has been made.
    @objc(viewLoaded) var isViewLoaded: Bool { state.view != nil }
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

    /// The getter of `viewAppeared`, under the name the header gives it.
    @objc(isViewAppeared) final func viewAppearedGetter() -> Bool { state.appeared }
    /// Whether the view has appeared and not yet begun to disappear.
    @objc(viewAppeared) var isViewAppeared: Bool { state.appeared }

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
        childController.state.parent = self
        childController.state.movingToParent = true
        state.children.append(childController)
    }

    /// Takes the controller out of its parent, and tells it it did move to no parent.
    @objc(removeFromParentViewController) func removeFromParent() {
        guard let parent = state.parent else { return }
        state.movingFromParent = true
        parent.state.children.removeAll { $0 === self }
        state.parent = nil
        didMove(toParent: nil)
        state.movingFromParent = false
        state.movingToParent = false
    }

    /// Hooks for a controller changing parents: nothing to do here.
    @objc(willMoveToParentViewController:) func willMove(toParent parent: UIViewController?) {}
    @objc(didMoveToParentViewController:) func didMove(toParent parent: UIViewController?) {}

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
        let incoming = viewControllerToPresent
        guard incoming !== self, state.presented == nil, incoming.state.presenting == nil else { return }
        state.presented = incoming
        incoming.state.presenting = self
        incoming.state.beingPresented = true
        if let window = state.view?.window {
            let presentation = incoming.beginPresentation(from: self, in: window)
            let content = presentation.presentedView ?? incoming.view!
            presentation.showContent(content)
            let covers = (incoming.state.style == .fullScreen || presentation.shouldRemovePresentersView) && state.appeared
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
            dismissPresented(of: self, flag)
        } else {
            var top = self
            while top.state.presenting == nil, let parent = top.state.parent { top = parent }
            if let presenter = top.state.presenting { presenter.dismissPresented(of: presenter, flag) }
        }
        completion?()
    }

    /// The getter of `beingPresented`, under the name the header gives it.
    @objc(isBeingPresented) final func beingPresentedGetter() -> Bool { state.beingPresented }
    /// Whether the controller is being presented.
    @objc(beingPresented) var isBeingPresented: Bool { state.beingPresented }
    /// The getter of `beingDismissed`, under the name the header gives it.
    @objc(isBeingDismissed) final func beingDismissedGetter() -> Bool { state.beingDismissed }
    /// Whether the controller is being dismissed.
    @objc(beingDismissed) var isBeingDismissed: Bool { state.beingDismissed }
    /// The getter of `movingToParentViewController`, under the name the header gives it.
    @objc(isMovingToParentViewController) final func movingToGetter() -> Bool { state.movingToParent }
    /// Whether the controller was just added to a parent and has not finished appearing there.
    @objc(movingToParentViewController) var isMovingToParentViewController: Bool { state.movingToParent }
    /// The getter of `movingFromParentViewController`, under the name the header gives it.
    @objc(isMovingFromParentViewController) final func movingFromGetter() -> Bool { state.movingFromParent }
    /// Whether the controller is being taken out of its parent.
    @objc(movingFromParentViewController) var isMovingFromParentViewController: Bool { state.movingFromParent }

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
        viewWillAppear(animated)
        updateUnavailableContentIfNeeded()
        for child in _compatAppearingChildren() where !child.state.appeared { child.beginAppearance(animated) }
    }

    @nonobjc func endAppearance(_ animated: Bool) {
        state.appeared = true
        viewDidAppear(animated)
        for child in _compatAppearingChildren() where !child.state.appeared { child.endAppearance(animated) }
        state.movingToParent = false
        FocusMovement.appeared(self)
    }

    @nonobjc func beginDisappearance(_ animated: Bool) {
        state.appeared = false
        viewWillDisappear(animated)
        for child in _compatAppearingChildren() { child.beginDisappearance(animated) }
    }

    @nonobjc func endDisappearance(_ animated: Bool) {
        viewDidDisappear(animated)
        for child in _compatAppearingChildren() { child.endDisappearance(animated) }
    }

    /// Dismisses the controller presented by a presenter, deepest first.
    @nonobjc fileprivate func dismissPresented(of presenter: UIViewController, _ animated: Bool) {
        guard let leaving = presenter.state.presented else { return }
        leaving.dismissPresented(of: leaving, animated)
        leaving.presentationRecord.dismissal?(false)
        leaving.state.beingDismissed = true
        let wasShown = leaving.state.appeared
        let returns = leaving.state.coversPresenter
        if wasShown { leaving.beginDisappearance(animated) }
        if returns { presenter.beginAppearance(animated) }
        let presentation = leaving.activePresentationController
        presentation?.dismissalTransitionWillBegin()
        if wasShown { leaving.endDisappearance(animated) }
        if returns { presenter.endAppearance(animated) }
        if animated { (presentation?.container as? PresentationHost)?.leave() }
        leaving.state.view?.removeFromSuperview()
        leaving.endPresentation()
        presenter.state.presented = nil
        leaving.state.presenting = nil
        leaving.state.coversPresenter = false
        leaving.state.beingDismissed = false
        leaving.presentationRecord.dismissal?(true)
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
    var movingToParent = false
    var movingFromParent = false
}
