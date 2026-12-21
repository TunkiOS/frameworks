#if os(macOS)
import AppKitPrivate
import Foundation

// A view controller. Its view is loaded the first time it is asked for:
// -loadView loads the controller's nib with the controller as File's Owner,
// whose "view" outlet gives the view. A controller from a storyboard knows
// the nib its view is in, the storyboard's directory, and the objects that
// nib's placeholders stand for (itself and its segue templates).

@objc @implementation
extension NSViewController {
    private var controllerView: NSView?
    private var controllerNibName: NSNib.Name?
    private var controllerNibBundle: Bundle?
    private var controllerTitle: String?
    private var controllerRepresentedObject: Any?
    private var controllerStoryboard: NSStoryboard?
    private var controllerNibDirectory: String?
    private var controllerExternals: [String: AnyObject] = [:]
    private var controllerSegues: [StoryboardSegueTemplate] = []
    private var controllerChildren: [NSViewController] = []
    private weak var controllerParent: NSViewController?
    private var controllerPreferredSize = NSSize.zero
    private var controllerLoading = false

    /// Makes a controller whose view is in the nib of that name in the bundle.
    @objc(initWithNibName:bundle:) init(nibName nibNameOrNil: NSNib.Name?, bundle nibBundleOrNil: Bundle?) {
        controllerNibName = nibNameOrNil
        controllerNibBundle = nibBundleOrNil
        super.init()
    }

    /// Makes a controller from a storyboard's archive: the nib of its view
    /// ("NSNibName"), its title, the objects its view's nib refers to
    /// ("NSExternalObjectsTableForViewLoading") and its segue templates.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        controllerNibName = coder.decodeObject(forKey: "NSNibName") as? String
        controllerTitle = coder.decodeObject(forKey: "NSTitle") as? String
        super.init(coder: coder)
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

    /// The name of the nib the view is in.
    @objc var nibName: NSNib.Name? { controllerNibName }
    /// The bundle the nib is looked for in.
    @objc var nibBundle: Bundle? { controllerNibBundle }
    /// The object the view shows.
    @objc var representedObject: Any? {
        get { controllerRepresentedObject }
        set { controllerRepresentedObject = newValue }
    }
    /// The title.
    @objc var title: String? {
        get { controllerTitle }
        set { controllerTitle = newValue }
    }
    /// The storyboard the controller came from.
    @objc var storyboard: NSStoryboard? { controllerStoryboard }
    /// The size the controller would like its view to have.
    @objc var preferredContentSize: NSSize {
        get { controllerPreferredSize }
        set { controllerPreferredSize = newValue }
    }

    // MARK: The view

    /// The view, loaded through -loadView and then announced with -viewDidLoad the first time it is asked for.
    @objc var view: NSView {
        get {
            loadViewIfNeeded()
            guard let controllerView else {
                NSException(name: .internalInconsistencyException,
                            reason: "-[NSViewController loadView] loaded the \"\(controllerNibName ?? "(null)")\" nib but no view was set.").raise()
                fatalError()
            }
            return controllerView
        }
        set {
            controllerView = newValue
            // The controller comes between its view and what followed the view.
            if newValue.nextResponder !== self {
                nextResponder = newValue.nextResponder
                newValue.nextResponder = self
            }
        }
    }

    /// The view if it has been loaded.
    @objc var viewIfLoaded: NSView? { controllerView }
    /// Whether the view has been loaded.
    @objc(viewLoaded) var isViewLoaded: Bool { @objc(isViewLoaded) get { controllerView != nil } }

    /// Loads the view if it is not loaded, then sends -viewDidLoad.
    @objc func loadViewIfNeeded() {
        guard controllerView == nil, !controllerLoading else { return }
        controllerLoading = true
        loadView()
        controllerLoading = false
        if controllerView != nil { viewDidLoad() }
    }

    /// Loads the nib with the controller as File's Owner: the nib the
    /// storyboard names, else the one of that name in the bundle, else the
    /// one named for the controller's class.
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
        }
    }

    /// Told after the view is loaded.
    @objc func viewDidLoad() {}
    /// Told before the view appears.
    @objc func viewWillAppear() {}
    /// Told after the view appears.
    @objc func viewDidAppear() {}
    /// Told before the view disappears.
    @objc func viewWillDisappear() {}
    /// Told after the view disappears.
    @objc func viewDidDisappear() {}
    /// Told to update the view's constraints.
    @objc func updateViewConstraints() {}
    /// Told before the view lays out.
    @objc func viewWillLayout() {}
    /// Told after the view lays out.
    @objc func viewDidLayout() {}
    /// Nothing is being edited here: yes.
    @objc func commitEditing() -> Bool { true }
    /// Nothing is being edited here.
    @objc func discardEditing() {}

    // MARK: Children

    /// The child controllers.
    @objc(childViewControllers) var children: [NSViewController] {
        get { controllerChildren }
        set {
            for child in controllerChildren { child.controllerParent = nil }
            controllerChildren = newValue
            for child in newValue { child.controllerParent = self }
        }
    }
    /// The controller this one is a child of.
    @objc(parentViewController) var parent: NSViewController? { controllerParent }
    /// Adds a child controller at the end.
    @objc(addChildViewController:) func addChild(_ childViewController: NSViewController) {
        insertChild(childViewController, at: controllerChildren.count)
    }
    /// Takes the controller out of its parent.
    @objc(removeFromParentViewController) func removeFromParent() {
        guard let parent = controllerParent else { return }
        parent.controllerChildren.removeAll { $0 === self }
        controllerParent = nil
    }
    /// Adds a child controller at the index, taking it from its parent first.
    @objc(insertChildViewController:atIndex:) func insertChild(_ childViewController: NSViewController, at index: Int) {
        childViewController.removeFromParent()
        controllerChildren.insert(childViewController, at: max(0, min(index, controllerChildren.count)))
        childViewController.controllerParent = self
    }
    /// Takes out the child controller at the index.
    @objc(removeChildViewControllerAtIndex:) func removeChild(at index: Int) {
        guard controllerChildren.indices.contains(index) else { return }
        controllerChildren.remove(at: index).controllerParent = nil
    }

    // MARK: Segues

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
#endif
