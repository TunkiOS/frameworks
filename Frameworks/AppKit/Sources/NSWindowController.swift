#if os(macOS)
import Foundation
import ObjectiveC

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

    /// Makes a controller for the window.
    @objc(initWithWindow:) init(window: NSWindow?) {
        super.init()
        owner = self
        if let window { adopt(window) }
    }

    /// Makes a controller from an archive: its frame autosave name.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        owner = self
        autosaveName = coder.decodeObject(of: NSString.self, forKey: "NSWindowFrameAutosaveName") as String? ?? ""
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
    /// Loads the window from the nib. Nib loading is done by the nib loader; here the attempt is recorded.
    @objc func loadWindow() { nibLoaded = true }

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
}

// MARK: - A window's controllers

private nonisolated(unsafe) var contentViewControllerKey: UInt8 = 0

@objc(NSWindowControllers) @implementation
extension NSWindow {
    /// The controller whose view is the content view. Setting it makes its view the content view, sizes the window to
    /// that view, and puts the controller between the view and the window in the responder chain.
    @objc var contentViewController: NSViewController? {
        get { objc_getAssociatedObject(self, &contentViewControllerKey) as? NSViewController }
        set {
            let old = contentViewController
            guard newValue !== old else { return }
            if let old, old.nextResponder === self { old.nextResponder = nil }
            objc_setAssociatedObject(self, &contentViewControllerKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            guard let newValue else { return }
            let view = newValue.view
            let size = view.frame.size
            if size.width > 0, size.height > 0 { setContentSize(size) }
            contentView = view
            view.nextResponder = newValue
            newValue.nextResponder = self
            if let title = newValue.title { self.title = title }
        }
    }

}
#endif
