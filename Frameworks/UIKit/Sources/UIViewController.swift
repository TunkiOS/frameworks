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
        // QUIRK: the controller's traits are the current ones meanwhile; observed on Mac Catalyst 27.0, pinned by runTraitReadTests.
        TraitEnvironments.asCurrent(for: self) {
            state.loading = true
            loadView()
            if state.view == nil { view = UIView(frame: UIScreen.main.bounds) }
            state.loading = false
            // The controllers of a storyboard's container views come first.
            for template in StoryboardLinks.existing(self)?.templates ?? [] where template.performOnViewLoad { template.perform(nil as Any?) }
            viewDidLoad()
        }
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

    /// Appears with its children at once: every will-appear first (this controller, then each child), then every did-appear.
    @objc(_compatAppearAnimated:) func _compatAppear(animated: Bool) {
        guard !isShown else { return }
        beginAppearance(animated)
        announceAppearance(animated)
        endAppearance(animated)
    }

    /// Disappears with its children at once: every will-disappear first, then every did-disappear.
    @objc(_compatDisappearAnimated:) func _compatDisappear(animated: Bool) {
        guard isShown else { return }
        beginDisappearance(animated)
        endDisappearance(animated)
    }

    /// Every child whose view is in this one's takes part, unless the controller says it sends its children these callbacks
    /// itself.
    ///
    /// QUIRK: a child whose view is nowhere hears nothing; observed on Mac Catalyst 27.0, pinned by runDeferredChangeTests.
    @objc(_compatAppearingChildren) func _compatAppearingChildren() -> [UIViewController] {
        guard shouldAutomaticallyForwardAppearanceMethods, let view = viewIfLoaded else { return [] }
        return state.children.filter { $0.viewIfLoaded?.isDescendant(of: view) == true }
    }

    /// Whether the controller has appeared or is about to, and was not told that it goes.
    @objc(_compatIsShown) func _compatIsShown() -> Bool { isShown }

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
    ///
    /// QUIRK: one that is told so while it still appears or disappears with the change is told again once it has; observed on
    /// Mac Catalyst 27.0, pinned by runDeferredChangeTests.
    @objc(didMoveToParentViewController:) func didMove(toParent parent: UIViewController?) {
        state.movesAgain = state.begun && state.appearsByMove || state.leaving && state.disappearsByMove
        state.changesParent = false
    }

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
    /// covers the presenter makes it disappear, and its return makes it appear again. The completion runs when the appearance
    /// is over.
    ///
    /// QUIRK: the two know each other at once, and the view comes in the run loop (PresentationChange.swift). One asked for
    /// while another comes or goes waits for that. A controller that presents already, or whose view is in no window,
    /// presents nothing, and the completion is not called. No controller, or the controller itself, raises
    /// NSInvalidArgumentException. Observed on Mac Catalyst 27.0, pinned by runDeferredPresentationTests and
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
        PresentationChange.whenFree { [self] in
            presenter(of: viewControllerToPresent).startPresenting(viewControllerToPresent, from: self, flag, completion)
        }
    }

    /// Dismisses what this controller presented, with whatever that presented in turn; or what the nearest one above it did,
    /// or else that one itself if it was presented. With nothing to dismiss the completion is called at once.
    ///
    /// QUIRK: those that go say so at once, and go in the run loop; observed on Mac Catalyst 27.0, pinned by
    /// runDeferredPresentationTests.
    @objc(dismissViewControllerAnimated:completion:)
    func dismiss(animated flag: Bool, completion: (() -> Void)?) {
        PresentationChange.whenFree { [self] in
            guard let presenter = dismissalPresenter else { completion?(); return }
            presenter.startDismissing(flag, completion)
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
        state.presenting ?? state.view?.superview ?? state.parent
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
    @nonobjc func presenter(of controller: UIViewController) -> UIViewController {
        let inContext = [.currentContext, .overCurrentContext].contains(controller.modalPresentationStyle)
        var current = self
        while !(inContext && current.definesPresentationContext), let parent = current.state.parent { current = parent }
        return current
    }

    /// The controller whose presentation is dismissed when this one is asked to.
    @nonobjc var dismissalPresenter: UIViewController? {
        var current: UIViewController? = self
        while let each = current {
            if each.state.presented != nil { return each }
            if let presenter = each.state.presenting { return presenter }
            current = each.state.parent
        }
        return nil
    }

    /// Whether the controller appeared, or was told that it will, and was not told that it goes.
    @nonobjc var isShown: Bool { state.appeared || state.begun }

    /// Whether the controller, or one around it, comes back as what covered it goes.
    @nonobjc var comesBack: Bool {
        var each: UIViewController? = self
        while let one = each {
            if one.state.returns { return true }
            each = one.state.parent
        }
        return false
    }

    /// The children this controller's own appearance is passed on to here; a navigation and a tab bar controller pass it on
    /// in their own callbacks.
    @nonobjc private var followingChildren: [UIViewController] {
        self is UINavigationController || self is UITabBarController ? [] : _compatAppearingChildren()
    }

    /// - Parameter parent: the parent whose appearance this one's is part of.
    ///
    /// QUIRK: a controller that appears with its parent hears in viewIsAppearing that it is not animated even where the
    /// parent's appearance is, but for a page controller's page; observed on Mac Catalyst 27.0, pinned by
    /// runContainerProgramTests.
    @nonobjc func beginAppearance(_ animated: Bool, with parent: UIViewController? = nil) {
        loadViewIfNeeded()
        state.comesWithParent = parent.map { !($0 is UIPageViewController) } ?? false
        (state.begun, state.announced, state.leaving, state.animatesChange) = (true, false, false, animated)
        state.appearsByMove = state.changesParent
        state.tellsMove = tellsMoves
        state.movingToParent = state.appearsByMove && state.tellsMove
        TraitEnvironments.asCurrent(for: self) { viewWillAppear(animated) }
        state.movingToParent = false
        state.placedSize = state.view.flatMap { $0.record.needsLayout && !state.awaitsLayout ? nil : $0.bounds.size }
        updateUnavailableContentIfNeeded()
        for child in followingChildren where !child.isShown { child.beginAppearance(animated, with: self) }
    }

    /// Tells the controller, and then its children, that the view is in place and about to be seen.
    ///
    /// QUIRK: it comes once for each appearance, after both controllers of a change have heard that it begins, and before
    /// either hears that it is over; observed on Mac Catalyst 27.0, pinned by runControllerCallbackTests.
    @nonobjc func announceAppearance(_ animated: Bool) {
        guard state.begun, !state.announced else { return }
        state.announced = true
        state.movingToParent = state.appearsByMove && state.tellsMove
        TraitEnvironments.asCurrent(for: self) { viewIsAppearing(animated && !state.comesWithParent) }
        state.movingToParent = false
        for child in followingChildren { child.announceWhenPlaced() }
    }

    /// Announces the appearance of a controller whose view is put back in its window, after that of those in it.
    ///
    /// QUIRK: the system tells the innermost first there; observed on Mac Catalyst 27.0, pinned by runContainerProgramTests.
    @nonobjc func announceReturn(_ animated: Bool) {
        for child in shownChildren { child.announceReturn(animated) }
        announceAppearance(animated)
    }

    /// Announces the appearance of a window's new root controller, or of the tab selected, if its view has its place already,
    /// after that of those in it that have theirs.
    @nonobjc func announceAsRoot() {
        for child in shownChildren { child.announceAsRoot() }
        announceWhenPlaced()
    }

    /// The children that show, those at the back first.
    @nonobjc private var shownChildren: [UIViewController] {
        if let nav = self as? UINavigationController { return nav.topViewController.map { [$0] } ?? [] }
        if let tabs = self as? UITabBarController { return tabs.selectedViewController.map { [$0] } ?? [] }
        let shown = followingChildren
        guard shown.count > 1, let views = viewIfLoaded?.subviews else { return shown }
        func depth(_ child: UIViewController) -> Int { views.firstIndex { $0 === child.viewIfLoaded } ?? .max }
        return shown.enumerated().sorted { (depth($0.element), $0.offset) < (depth($1.element), $1.offset) }.map(\.element)
    }

    /// Whether what it hears of an appearance says that it moves as well.
    ///
    /// QUIRK: on the stack of a navigation controller that is on screen it does not while a presentation or a dismissal goes
    /// on, nor as it comes back when what covered it goes; observed on Mac Catalyst 27.0, pinned by runDeferredPresentationTests,
    /// runContainerProgramTests and runInterruptedChangeTests.
    @nonobjc private var tellsMoves: Bool {
        !PresentationChange.isGoingOn || !(state.parent is UINavigationController) || state.parent?.state.appeared == false && !comesBack
    }

    /// Announces the appearance when the view has its place already; else its layout does, just before.
    ///
    /// QUIRK: a view that needed no layout before it was put in, as one that was in the window already, is announced then;
    /// observed on Mac Catalyst 27.0, pinned by runDeferredChangeTests.
    @nonobjc func announceWhenPlaced() {
        guard state.begun, let view = state.view, view.window != nil, !view.record.needsLayout || state.placedSize == view.bounds.size else { return }
        state.awaitsLayout = view.record.needsLayout
        announceAppearance(state.animatesChange)
    }

    @nonobjc func endAppearance(_ animated: Bool) {
        guard state.begun else { return }
        (self as? UINavigationController)?.followStack()
        announceAppearance(animated)
        state.appeared = true
        state.begun = false
        state.movingToParent = state.appearsByMove && state.tellsMove
        viewDidAppear(animated)
        state.movingToParent = false
        moveAgain()
        for child in followingChildren { child.endAppearance(animated) }
        FocusMovement.appeared(self)
    }

    /// QUIRK: one that was to appear and goes before its view had its place hears that it is appearing first; observed on Mac
    /// Catalyst 27.0, pinned by runInterruptedChangeTests.
    @nonobjc func beginDisappearance(_ animated: Bool) {
        announceAppearance(animated)
        (state.appeared, state.begun, state.announced, state.leaving, state.animatesChange) = (false, false, false, true, animated)
        state.disappearsByMove = state.changesParent
        state.movingFromParent = state.disappearsByMove && !PresentationChange.isGoingOn
        viewWillDisappear(animated)
        state.movingFromParent = false
        for child in followingChildren where child.isShown { child.beginDisappearance(animated) }
    }

    @nonobjc func endDisappearance(_ animated: Bool) {
        guard state.leaving else { return }
        state.leaving = false
        state.movingFromParent = state.disappearsByMove && !PresentationChange.isGoingOn
        viewDidDisappear(animated)
        state.movingFromParent = false
        moveAgain()
        for child in followingChildren { child.endDisappearance(animated) }
    }

    /// Tells the controller again that it did move, when it heard so in the middle of its appearance.
    @nonobjc private func moveAgain() {
        guard state.movesAgain else { return }
        state.movesAgain = false
        didMove(toParent: state.parent)
    }

    /// Ends the appearance or the disappearance that goes on, whichever was begun last, if one does.
    @nonobjc func settleAppearance(_ animated: Bool? = nil) {
        if state.begun { endAppearance(animated ?? state.animatesChange) } else { endDisappearance(animated ?? state.animatesChange) }
    }

    /// Ends it for a controller that came or went by itself, and not with the one around it.
    @nonobjc func settleAsOrigin() {
        state.isOrigin = true
        settleAppearance()
        state.isOrigin = false
    }

    /// Appears as its view is put in a window, and has appeared once the window is laid out.
    @nonobjc func appearLater(_ animated: Bool = false) {
        guard !isShown else { return }
        beginAppearance(animated)
        announceWhenPlaced()
        ChangeTurn.settle([self])
    }

    /// Disappears as its view leaves a window, and has disappeared in the run loop.
    @nonobjc func disappearLater(_ animated: Bool = false) {
        guard isShown, !state.stays else { return }
        beginDisappearance(animated)
        ChangeTurn.settle([self])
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
    /// Whether the controller was told that it will disappear and not yet that it did.
    var leaving = false
    /// Whether the appearance or disappearance that goes on is animated.
    var animatesChange = false
    /// The size of the view as the appearance began, when it was laid out.
    var placedSize: CGSize?
    /// Whether the view, which was laid out, was put in the window again and not laid out there yet.
    var awaitsLayout = false
    /// Whether the controller stays in sight while it goes from one container to another.
    var stays = false
    /// Whether what ends came to this controller and not with the one around it.
    var isOrigin = false
    /// Whether the controller comes back as what it presented goes.
    var returns = false
    /// Whether it was told that it did move while it appeared or disappeared with the move.
    var movesAgain = false
    /// Where the view goes back to when what covers it goes.
    var coveredPlace: ViewPlace?
    weak var parent: UIViewController?
    var children: [UIViewController] = []
    var style: UIModalPresentationStyle = .automatic
    /// What the automatic style reads as.
    var automaticStyle: UIModalPresentationStyle = .formSheet
    var presented: UIViewController?
    weak var presenting: UIViewController?
    /// The controller that was asked for the presentation.
    weak var presentedFrom: UIViewController?
    var coversPresenter = false
    var beingPresented = false
    var beingDismissed = false
    /// Whether the controller is between being told that it will change parents and that it did.
    var changesParent = false
    /// Whether the appearance, or the disappearance, that goes on came with such a change.
    var appearsByMove = false
    var tellsMove = true
    /// Whether the appearance is part of the parent's.
    var comesWithParent = false
    var disappearsByMove = false
    /// What `isMovingToParent` and `isMovingFromParent` answer, for the length of a callback.
    var movingToParent = false
    var movingFromParent = false
}
