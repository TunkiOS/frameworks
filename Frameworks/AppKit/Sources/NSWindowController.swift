#if os(macOS)
import AppKitPrivate
import Foundation
import ObjectiveC

/// What loading a nib sends to an object instead of key-value coding, for
/// outlets that are read-only properties.
protocol NibOutletReceiving: AnyObject {
    /// Takes the outlet; false if it is not one the object takes itself.
    func receiveOutlet(_ label: String, _ value: AnyObject?) -> Bool
}

@objc @implementation
extension NSWindowController {
    private var controllerWindow: NSWindow?
    private var controllerNibName: NSNib.Name?
    private var controllerNibPath: String?
    private var autosaveName = ""
    private var cascades = true
    private var closesDocument = false
    /// The content view controller given before there was a window.
    private var pendingContentViewController: NSViewController?
    /// Whether loading the window from the nib was tried.
    private var nibLoaded = false
    /// The storyboard the controller came from, given by its scene's nib.
    private var controllerStoryboard: NSStoryboard?
    private var previewItems: [any NSPreviewRepresentableActivityItem]?

    /// The items set, copied; the document's are not consulted.
    @objc var previewRepresentableActivityItems: [any NSPreviewRepresentableActivityItem]? {
        get { previewItems }
        set { previewItems = newValue.map { Array($0) } }
    }

    /// Makes a controller for the window.
    @objc(initWithWindow:) init(window: NSWindow?) {
        super.init()
        owner = self
        if let window { adopt(window) }
    }

    /// Makes a controller with no window.
    @objc public override convenience init() { self.init(window: nil) }

    /// Makes a controller from an archive: its frame autosave name, and for a
    /// storyboard's scene the content controller
    /// ("IBWindowTemplateContentViewController") and the window
    /// ("IBWindowTemplate").
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        owner = self
        autosaveName = coder.decodeObject(forKey: "NSWindowFrameAutosaveName") as? String ?? ""
        pendingContentViewController = coder.decodeObject(forKey: "IBWindowTemplateContentViewController") as? NSViewController
        if let window = coder.decodeObject(forKey: "IBWindowTemplate") as? NSWindow { adopt(window) }
    }

    /// Makes a controller whose window is in the named nib, owned by the controller.
    @objc(initWithWindowNibName:) convenience init(windowNibName: NSNib.Name) {
        self.init(window: nil)
        controllerNibName = windowNibName
    }

    /// Makes a controller whose window is in the named nib, owned by the owner.
    @objc(initWithWindowNibName:owner:) convenience init(windowNibName: NSNib.Name, owner: Any) {
        self.init(window: nil)
        controllerNibName = windowNibName
        self.owner = owner as AnyObject
    }

    /// Makes a controller whose window is in the nib at the path, owned by the owner; the nib's name is the file's.
    @objc(initWithWindowNibPath:owner:) convenience init(windowNibPath: String, owner: Any) {
        self.init(window: nil)
        controllerNibPath = windowNibPath
        controllerNibName = ((windowNibPath as NSString).lastPathComponent as NSString).deletingPathExtension
        self.owner = owner as AnyObject
    }

    // MARK: The nib

    /// The name of the nib the window is in.
    @objc var windowNibName: NSNib.Name? { controllerNibName }
    /// The path of the nib, when one was given.
    @objc var windowNibPath: String? { controllerNibPath }
    /// The nib's owner: the controller unless another was given.
    @objc private(set) weak var owner: AnyObject?

    /// Whether the window is loaded.
    /// QUIRK: a controller with no window and no nib counts as loaded. Observed with
    /// NSWindowController(window: nil).isWindowLoaded on macOS 27.0.1; pinned by ControllerTests.
    @objc(windowLoaded) var isWindowLoaded: Bool {
        @objc(isWindowLoaded) get { controllerWindow != nil || nibLoaded || (controllerNibName == nil && controllerNibPath == nil) }
    }

    /// Called before the window is loaded.
    @objc func windowWillLoad() {}
    /// Called after the window is loaded.
    @objc func windowDidLoad() {}
    /// Loads the nib with the owner as File's Owner; the owner's "window"
    /// outlet gives the window, or else the nib's first window does. The nib
    /// is the one at the path given, else the one of the name in the owner's
    /// bundle or the main bundle.
    @objc func loadWindow() {
        nibLoaded = true
        guard let name = controllerNibName else { return }
        let owner = owner ?? self
        let bundle = Bundle(for: type(of: owner))
        let found: (archive: NibArchive, directory: String)?
        if let path = controllerNibPath {
            let directory = (path as NSString).deletingLastPathComponent
            found = NibFiles.load(named: name, in: directory).map { ($0, directory) }
        } else {
            found = NibLoader.find(name, bundle: bundle) ?? NibLoader.find(name, bundle: .main)
        }
        guard let found, let objects = NibLoader.instantiate(found.archive, owner: owner, bundle: bundle, directory: found.directory) else { return }
        NibLoader.kept += objects
        if controllerWindow == nil, let window = objects.lazy.compactMap({ $0 as? NSWindow }).first { self.window = window }
    }

    // MARK: The window

    /// The window, loaded from the nib when first asked for.
    @objc var window: NSWindow? {
        get {
            if controllerWindow == nil, !nibLoaded, controllerNibName != nil || controllerNibPath != nil {
                windowWillLoad()
                loadWindow()
                nibLoaded = true
                if controllerWindow != nil { windowDidLoad() }
            }
            return controllerWindow
        }
        set {
            guard newValue !== controllerWindow else { return }
            if let old = controllerWindow, old.windowController === self {
                old.windowController = nil
                if old.nextResponder === self { old.nextResponder = nil }
            }
            controllerWindow = nil
            if let newValue { adopt(newValue) }
        }
    }

    /// Takes the window: the controller follows it in the responder chain, and gives it the autosave name and title.
    private func adopt(_ window: NSWindow) {
        controllerWindow = window
        window.windowController = self
        window.nextResponder = self
        if !autosaveName.isEmpty { _ = window.setFrameAutosaveName(autosaveName) }
        if let pending = pendingContentViewController {
            pendingContentViewController = nil
            window.contentViewController = pending
        }
        synchronizeWindowTitleWithDocumentName()
    }

    /// The name the window saves its frame under.
    @objc var windowFrameAutosaveName: NSWindow.FrameAutosaveName {
        get { autosaveName }
        set {
            autosaveName = newValue
            if let controllerWindow, !newValue.isEmpty { _ = controllerWindow.setFrameAutosaveName(newValue) }
        }
    }

    /// Whether the windows of new documents cascade.
    @objc var shouldCascadeWindows: Bool {
        get { cascades }
        set { cascades = newValue }
    }

    /// The window's content view controller, or the one waiting for the window.
    @objc var contentViewController: NSViewController? {
        get { controllerWindow?.contentViewController ?? pendingContentViewController }
        set {
            if let window { window.contentViewController = newValue } else { pendingContentViewController = newValue }
        }
    }

    /// Shows the window and makes it key.
    @objc(showWindow:) func showWindow(_ sender: Any?) {
        guard let window else { return }
        window.makeKeyAndOrderFront(sender)
    }

    /// Closes the window.
    @objc func close() { controllerWindow?.close() }
    /// Closes the window.
    @objc(dismissController:) func dismiss(_ sender: Any?) { close() }

    // MARK: The document

    /// The document the window shows.
    /// Not retained.
    @objc unowned(unsafe) var document: AnyObject? {
        didSet {
            if document == nil { controllerWindow?.representedURL = nil } else { synchronizeWindowTitleWithDocumentName() }
        }
    }

    /// Marks the window edited, or not.
    @objc(setDocumentEdited:) func setDocumentEdited(_ dirtyFlag: Bool) { controllerWindow?.isDocumentEdited = dirtyFlag }

    /// Whether closing the window closes the document.
    @objc var shouldCloseDocument: Bool {
        get { closesDocument }
        set { closesDocument = newValue }
    }

    /// Titles the window after the document's display name, and points it at the document's file.
    @objc func synchronizeWindowTitleWithDocumentName() {
        guard let controllerWindow, let document = document as? NSObject else { return }
        guard document.responds(to: Selector(("displayName"))),
              let name = document.perform(Selector(("displayName")))?.takeUnretainedValue() as? String else { return }
        controllerWindow.title = windowTitle(forDocumentDisplayName: name)
        if document.responds(to: Selector(("fileURL"))) {
            controllerWindow.representedURL = document.perform(Selector(("fileURL")))?.takeUnretainedValue() as? URL
        }
    }

    /// The window title for the document's display name: the name itself.
    @objc(windowTitleForDocumentDisplayName:) func windowTitle(forDocumentDisplayName displayName: String) -> String { displayName }

    // MARK: Storyboards

    /// The storyboard the controller came from.
    @objc var storyboard: NSStoryboard? { controllerStoryboard }

    /// Performs the segue of the identifier; a window controller from this storyboard keeps none.
    @objc(performSegueWithIdentifier:sender:) func performSegue(withIdentifier identifier: NSStoryboardSegue.Identifier, sender: Any?) {
        NSException(name: .invalidArgumentException, reason: "\(self) has no segue with identifier '\(identifier)'").raise()
    }
    /// Told before a segue from this controller is performed.
    @objc(prepareForSegue:sender:) func prepare(for segue: NSStoryboardSegue, sender: Any?) {}
    /// Whether the segue should be performed: yes.
    @objc(shouldPerformSegueWithIdentifier:sender:)
    func shouldPerformSegue(withIdentifier identifier: NSStoryboardSegue.Identifier, sender: Any?) -> Bool { true }

    /// Takes the storyboard outlet a scene's nib connects.
    final func receiveOutlet(_ label: String, _ value: AnyObject?) -> Bool {
        guard label == "storyboard" else { return false }
        controllerStoryboard = value as? NSStoryboard
        return true
    }

    /// Finishes a controller made from a storyboard scene: its window is loaded.
    final func storyboardDidLoadWindow() {
        nibLoaded = true
        controllerWindow?.windowController = self
        windowDidLoad()
    }
}

extension NSWindowController: NibOutletReceiving {}
#endif
