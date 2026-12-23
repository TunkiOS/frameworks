#if os(macOS)
import Foundation
import ObjectiveC
import AppKitPrivate

/// The size a view controller's view should keep at least.
/// QUIRK: a controller reports a preferred minimum size of 20 by 20 points and an unbounded preferred maximum size,
/// whatever its view. Observed with NSViewController().preferredMinimumSize and preferredMaximumSize on macOS 27.0.1;
/// pinned by ControllerTests.
private let preferredMinimum = NSSize(width: 20, height: 20)

/// The size of the view a controller with no nib makes.
private let defaultViewSize = NSSize(width: 480, height: 270)

/// What shows a presented controller: the window it is the content of, the popover, or the animator.
private enum PresentationHost {
    case sheet(NSWindow, on: NSWindow)
    case window(NSWindow)
    case popover(NSPopover)
    case animator(any NSViewControllerPresentationAnimator)
}

/// Holds a controller's presentations, so that the controller's stored layout stays fixed.
private final class Presentations {
    var list = PresentationList<NSViewController>()
}

@objc @implementation
extension NSViewController {
    private var controllerView: NSView?
    private var controllerNibName: NSNib.Name?
    private var controllerNibBundle: Bundle?
    private var controllerTitle: String?
    private var controllerRepresentedObject: Any?
    private var controllerPreferredContentSize = NSSize.zero
    private var childControllers: [NSViewController] = []
    private weak var parentController: NSViewController?
    private var loadingView = false
    /// The storyboard the controller came from, given by its scene's nib.
    private var controllerStoryboard: NSStoryboard?
    /// The directory of the storyboard's nibs, for a controller from a storyboard.
    private var controllerNibDirectory: String?
    /// The objects the view's nib refers to by name, for a controller from a storyboard.
    private var controllerExternals: [String: AnyObject] = [:]
    /// The segues that start at this controller.
    private var controllerSegues: [StoryboardSegueTemplate] = []
    /// The controllers this one presented, and how.
    @nonobjc private final let presentations = Presentations()
    /// What shows this controller while it is presented.
    private final var host: PresentationHost?
    private var controllerSourceItemView: NSView?
    private var screenOrigin = NSPoint.zero
    private var controllerIdentifier: NSUserInterfaceItemIdentifier?

    /// Makes a controller whose view comes from the nib of that name in the bundle.
    @objc(initWithNibName:bundle:) init(nibName nibNameOrNil: NSNib.Name?, bundle nibBundleOrNil: Bundle?) {
        super.init()
        controllerNibName = nibNameOrNil
        controllerNibBundle = nibBundleOrNil
    }

    /// Makes a controller with no nib name and no bundle.
    @objc public override convenience init() { self.init(nibName: nil, bundle: nil) }

    /// Makes a controller from an archive: its nib name and title, and for a
    /// storyboard's scene the objects its view's nib refers to
    /// ("NSExternalObjectsTableForViewLoading"), its segue templates and its view.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        controllerNibName = coder.decodeObject(forKey: "NSNibName") as? String
        controllerTitle = coder.decodeObject(forKey: "NSTitle") as? String
        controllerIdentifier = (coder.decodeObject(forKey: "NSReuseIdentifierKey") as? String).map { NSUserInterfaceItemIdentifier($0) }
        if let decoder = coder as? NibDecoder {
            controllerNibDirectory = decoder.directory
            controllerNibBundle = decoder.bundle
        }
        if let table = coder.decodeObject(forKey: "NSExternalObjectsTableForViewLoading") as? [String: Any] {
            controllerExternals = table.mapValues { $0 as AnyObject }
        }
        controllerSegues = (coder.decodeObject(forKey: "NSStoryboardSegueTemplates") as? [Any] ?? []).compactMap { $0 as? StoryboardSegueTemplate }
        if let view = coder.decodeObject(forKey: "NSView") as? NSView { self.view = view }
    }

    // MARK: Values

    /// The nib the view is loaded from.
    @objc var nibName: NSNib.Name? { controllerNibName }
    /// The bundle the nib is looked for in.
    @objc var nibBundle: Bundle? { controllerNibBundle }
    /// No app extension runs the controller here, so it has no extension context.
    @objc var extensionContext: NSExtensionContext? { nil }

    /// The view the content was presented from.
    @objc var sourceItemView: NSView? {
        get { controllerSourceItemView }
        set { controllerSourceItemView = newValue }
    }

    /// The object the view shows.
    @objc var representedObject: Any? {
        get { controllerRepresentedObject }
        set { controllerRepresentedObject = newValue }
    }

    /// The title; a window's content view controller gives the window its title.
    @objc var title: String? {
        get { controllerTitle }
        set {
            controllerTitle = newValue
            if let newValue, let window = controllerView?.window, window.contentViewController === self { window.title = newValue }
        }
    }

    /// The size a container gives the view.
    @objc var preferredContentSize: NSSize {
        get { controllerPreferredContentSize }
        set { controllerPreferredContentSize = newValue }
    }
    /// The smallest size the view should have.
    @objc var preferredMinimumSize: NSSize { preferredMinimum }
    /// The largest size the view should have: no limit.
    @objc var preferredMaximumSize: NSSize { NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude) }

    // MARK: The view

    /// The view, loaded through loadView when first asked for; viewDidLoad follows a load.
    @objc var view: NSView {
        get {
            if controllerView == nil, !loadingView {
                loadingView = true
                loadView()
                loadingView = false
                if controllerView != nil { viewDidLoad() }
            }
            if controllerView == nil, controllerNibName != nil {
                NSException(name: .internalInconsistencyException,
                            reason: "-[NSViewController loadView] loaded the \"\(controllerNibName ?? "(null)")\" nib but no view was set.").raise()
            }
            return controllerView ?? NSView(frame: .zero)
        }
        set {
            controllerView = newValue
            // The controller goes between the view and what followed it.
            if let previous = newValue.nextResponder, previous !== self { nextResponder = previous }
            newValue.nextResponder = self
        }
    }

    /// The view if it has been loaded.
    @objc var viewIfLoaded: NSView? { controllerView }
    /// Whether the view has been loaded.
    @objc(viewLoaded) var isViewLoaded: Bool { @objc(isViewLoaded) get { controllerView != nil } }

    /// Makes the view: loads the controller's nib with the controller as File's
    /// Owner, whose "view" outlet gives the view. The nib is the one the
    /// storyboard names, else the one of that name in the bundle, else the one
    /// named for the controller's class. With no nib name and no nib named for
    /// the class, the view is an empty one.
    @objc func loadView() {
        var external = controllerExternals
        if let controllerStoryboard { external["NSStoryboardPlaceholder"] = controllerStoryboard }
        let name = controllerNibName ?? NibFiles.unqualifiedClassName(NSStringFromClass(type(of: self)))
        if let directory = controllerNibDirectory, let archive = NibFiles.load(named: name, in: directory) {
            _ = NibLoader.instantiate(archive, owner: self, external: external, bundle: controllerNibBundle, directory: directory)
        } else if let found = NibLoader.find(name, bundle: controllerNibBundle) {
            _ = NibLoader.instantiate(found.archive, owner: self, external: external, bundle: controllerNibBundle, directory: found.directory)
        } else if controllerNibName != nil {
            NSException(name: .internalInconsistencyException,
                        reason: "-[NSViewController loadView] could not load the \"\(name)\" nib.").raise()
        } else if controllerView == nil {
            view = NSView(frame: NSRect(origin: .zero, size: defaultViewSize))
        }
    }

    /// Loads the view unless it has been.
    @objc func loadViewIfNeeded() { _ = view }

    /// Called after the view is loaded.
    @objc func viewDidLoad() {}
    /// Called before the view goes on screen.
    @objc func viewWillAppear() {}
    /// Called after the view went on screen.
    @objc func viewDidAppear() {}
    /// Called before the view leaves the screen.
    @objc func viewWillDisappear() {}
    /// Called after the view left the screen.
    @objc func viewDidDisappear() {}
    /// Called when constraints are updated.
    @objc func updateViewConstraints() {}
    /// Called before the view lays out.
    @objc func viewWillLayout() {}
    /// Called after the view laid out.
    @objc func viewDidLayout() {}
    /// Called before the container resizes the view.
    @objc(viewWillTransitionToSize:) func viewWillTransition(to newSize: NSSize) {}
    /// Called when a child's preferred size changed.
    @objc(preferredContentSizeDidChangeForViewController:) func preferredContentSizeDidChange(for viewController: NSViewController) {}
    /// Ends editing; nothing is pending.
    @objc func commitEditing() -> Bool { true }
    /// Drops editing in progress; there is none.
    @objc func discardEditing() {}

    /// Ends editing and sends the delegate `editor:didCommit:contextInfo:`, or the selector given, with the outcome.
    @objc(commitEditingWithDelegate:didCommitSelector:contextInfo:)
    func commitEditing(withDelegate delegate: Any?, didCommit didCommitSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) {
        sendDocumentCallback(delegate, didCommitSelector, self, commitEditing(), contextInfo)
    }

    /// Ends editing; there is nothing pending, so no error.
    @objc(commitEditingAndReturnError:) func commitEditingWithoutPresentingError() throws {
        guard commitEditing() else { throw NSError(domain: NSCocoaErrorDomain, code: NSValidationErrorMinimum) }
    }

    @objc var preferredScreenOrigin: NSPoint {
        get { screenOrigin }
        set { screenOrigin = newValue }
    }

    @objc var identifier: NSUserInterfaceItemIdentifier? {
        get { controllerIdentifier }
        set { controllerIdentifier = newValue.map { NSUserInterfaceItemIdentifier(String($0.rawValue)) } }
    }

    /// Puts the second child's view where the first's is, in the same superview, then runs the completion;
    /// the change is made at once, whatever animation the options ask for.
    /// Raises NSInvalidArgumentException unless both are this controller's children and the first's view has a superview.
    @objc(transitionFromViewController:toViewController:options:completionHandler:)
    func transition(from fromViewController: NSViewController, to toViewController: NSViewController,
                    options: NSViewController.TransitionOptions = [], completionHandler completion: (() -> Void)? = nil) {
        guard fromViewController.parent === self, toViewController.parent === self, let superview = fromViewController.view.superview else {
            NSException(name: .invalidArgumentException, reason: "Children to transition between must have this parent, and the first a view in a superview").raise()
            return
        }
        let old = fromViewController.view
        let new = toViewController.view
        new.frame = old.frame
        superview.addSubview(new, positioned: .above, relativeTo: old)
        old.removeFromSuperview()
        completion?()
    }

    // MARK: Children

    /// The parent.
    @objc(parentViewController) var parent: NSViewController? { parentController }

    /// The children; setting them replaces the old ones.
    @objc(childViewControllers) var children: [NSViewController] {
        get { childControllers }
        set {
            for child in childControllers { child.parentController = nil }
            childControllers = []
            for child in newValue { addChild(child) }
        }
    }

    /// Puts a child last.
    @objc(addChildViewController:) func addChild(_ childViewController: NSViewController) {
        insertChild(childViewController, at: childControllers.count)
    }

    /// Puts a child at the index; it leaves its previous parent first.
    @objc(insertChildViewController:atIndex:) func insertChild(_ childViewController: NSViewController, at index: Int) {
        childViewController.removeFromParent()
        childControllers.insert(childViewController, at: clampedInsertionIndex(index, count: childControllers.count))
        childViewController.parentController = self
    }

    /// Takes out the child at the index.
    @objc(removeChildViewControllerAtIndex:) func removeChild(at index: Int) {
        guard childControllers.indices.contains(index) else { return }
        childControllers.remove(at: index).parentController = nil
    }

    /// Leaves the parent.
    @objc(removeFromParentViewController) func removeFromParent() {
        guard let parent = parentController, let index = parent.childControllers.firstIndex(where: { $0 === self }) else { return }
        parent.removeChild(at: index)
    }

    // MARK: Presentation

    /// The controllers presented and still shown.
    @objc var presentedViewControllers: [NSViewController]? { presentations.list.controllers }
    /// The controller that presented this one. Not retained.
    @objc private(set) unowned(unsafe) var presentingViewController: NSViewController?

    /// Records the controller that presented this one, in the unretained variable behind the read-only property.
    @nonobjc private final func setPresenter(_ presenter: NSViewController?) {
        guard let variable = class_getInstanceVariable(NSViewController.self, "presentingViewController") else { return }
        object_setIvar(self, variable, presenter)
    }

    /// Records the presentation; false when the controller is shown already.
    private final func record(_ viewController: NSViewController, as kind: PresentationKind) -> Bool {
        guard presentations.list.present(viewController, as: kind) else { return false }
        viewController.setPresenter(self)
        return true
    }

    /// Presents the controller through the animator.
    @objc(presentViewController:animator:) func present(_ viewController: NSViewController, animator: any NSViewControllerPresentationAnimator) {
        guard record(viewController, as: .animator) else { return }
        viewController.host = .animator(animator)
        animator.animatePresentation(of: viewController, from: self)
    }

    /// A titled, closable window holding the controller's view.
    private final func presentationWindow(for viewController: NSViewController) -> NSWindow {
        let window = NSWindow(contentViewController: viewController)
        window.styleMask = [.titled, .closable]
        window.isReleasedWhenClosed = false
        return window
    }

    /// Presents the controller in a sheet on this controller's window, or in a window of its own when there is none.
    @objc(presentViewControllerAsSheet:) func presentAsSheet(_ viewController: NSViewController) {
        guard let parentWindow = controllerView?.window else { return presentAsModalWindow(viewController) }
        guard record(viewController, as: .sheet) else { return }
        let sheet = presentationWindow(for: viewController)
        viewController.host = .sheet(sheet, on: parentWindow)
        parentWindow.beginSheet(sheet, completionHandler: nil)
    }

    /// Presents the controller in a window of its own, centered and key.
    @objc(presentViewControllerAsModalWindow:) func presentAsModalWindow(_ viewController: NSViewController) {
        guard record(viewController, as: .modalWindow) else { return }
        let window = presentationWindow(for: viewController)
        viewController.host = .window(window)
        window.center()
        window.makeKeyAndOrderFront(nil)
    }

    /// Presents the controller in a popover against the rectangle of the view.
    @objc(presentViewController:asPopoverRelativeToRect:ofView:preferredEdge:behavior:)
    func present(_ viewController: NSViewController, asPopoverRelativeTo positioningRect: NSRect, of positioningView: NSView,
                 preferredEdge: NSRectEdge, behavior: NSPopover.Behavior) {
        guard record(viewController, as: .popover(edge: Int(preferredEdge.rawValue), behavior: behavior.rawValue)) else { return }
        let popover = NSPopover()
        popover.behavior = behavior
        popover.contentViewController = viewController
        viewController.host = .popover(popover)
        popover.show(relativeTo: positioningRect, of: positioningView, preferredEdge: preferredEdge)
    }

    /// Presents the controller in a popover, its content reaching under the arrow when asked.
    @objc(presentViewController:asPopoverRelativeToRect:ofView:preferredEdge:behavior:hasFullSizeContent:)
    func present(_ viewController: NSViewController, asPopoverRelativeTo positioningRect: NSRect, of positioningView: NSView,
                 preferredEdge: NSRectEdge, behavior: NSPopover.Behavior, hasFullSizeContent: Bool) {
        present(viewController, asPopoverRelativeTo: positioningRect, of: positioningView, preferredEdge: preferredEdge, behavior: behavior)
        if case .popover(let popover)? = viewController.host { popover.hasFullSizeContent = hasFullSizeContent }
    }

    /// Takes away a controller this one presented, the way it was shown.
    @objc(dismissViewController:) func dismiss(_ viewController: NSViewController) {
        guard presentations.list.dismiss(viewController) != nil else { return }
        let host = viewController.host
        viewController.host = nil
        viewController.setPresenter(nil)
        switch host {
        case .animator(let animator): animator.animateDismissal(of: viewController, from: self)
        case .sheet(let sheet, let parentWindow):
            parentWindow.endSheet(sheet)
            sheet.contentViewController = nil
        case .window(let window):
            window.close()
            window.contentViewController = nil
        case .popover(let popover): popover.close()
        case nil: break
        }
    }

    /// Takes this controller away from the one that presented it; one that was not presented closes its window.
    @objc(dismissController:) func dismiss(_ sender: Any?) {
        if let presenter = presentingViewController { presenter.dismiss(self) } else { controllerView?.window?.close() }
    }

    // MARK: Storyboards

    /// The storyboard the controller came from.
    @objc var storyboard: NSStoryboard? { controllerStoryboard }

    /// Performs the segue of the identifier, as its trigger would.
    @objc(performSegueWithIdentifier:sender:) func performSegue(withIdentifier identifier: NSStoryboardSegue.Identifier, sender: Any?) {
        guard let template = controllerSegues.first(where: { $0.segueIdentifier == identifier }) else {
            NSException(name: .invalidArgumentException, reason: "\(self) has no segue with identifier '\(identifier)'").raise()
            return
        }
        template.perform(sender)
    }
    /// Told before a segue from this controller is performed.
    @objc(prepareForSegue:sender:) func prepare(for segue: NSStoryboardSegue, sender: Any?) {}
    /// Whether the segue should be performed: yes.
    @objc(shouldPerformSegueWithIdentifier:sender:)
    func shouldPerformSegue(withIdentifier identifier: NSStoryboardSegue.Identifier, sender: Any?) -> Bool { true }

    /// Takes the storyboard outlet a scene's nib connects, which the
    /// read-only property cannot be given through key-value coding.
    final func receiveOutlet(_ label: String, _ value: AnyObject?) -> Bool {
        guard label == "storyboard" else { return false }
        controllerStoryboard = value as? NSStoryboard
        return true
    }
}

extension NSViewController: NibOutletReceiving {}

@objc(NSExtensionAdditions) @implementation
extension NSViewController {
    /// Nothing runs the controller as an extension here, so the request is not kept.
    @objc(beginRequestWithExtensionContext:) func beginRequest(with context: NSExtensionContext) {}
}
#endif
