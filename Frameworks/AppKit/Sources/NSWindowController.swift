#if os(macOS)
import AppKitPrivate
import Foundation

// A window controller. Its window is given, made from a storyboard's scene,
// or loaded from a nib the first time it is asked for: -loadWindow loads the
// nib with the owner as File's Owner, whose "window" outlet gives the window.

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
    private var controllerContent: NSViewController?
    private var controllerStoryboard: NSStoryboard?
    private var controllerWindowLoaded = false
    private var controllerLoading = false
    private var controllerCascades = true

    /// Makes a controller of the window.
    @objc(initWithWindow:) init(window: NSWindow?) {
        super.init()
        self.window = window
    }

    /// Makes a controller from a storyboard's archive: the window
    /// ("IBWindowTemplate") and the content controller
    /// ("IBWindowTemplateContentViewController").
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        if let window = coder.decodeObject(forKey: "IBWindowTemplate") as? NSWindow { self.window = window }
        controllerContent = coder.decodeObject(forKey: "IBWindowTemplateContentViewController") as? NSViewController
    }

    /// Makes a controller whose window is in the nib, with the controller as File's Owner.
    @objc(initWithWindowNibName:) convenience init(windowNibName: NSNib.Name) {
        self.init(window: nil)
        controllerNibName = windowNibName
        owner = self
    }

    /// Makes a controller whose window is in the nib, with the owner as File's Owner.
    @objc(initWithWindowNibName:owner:) convenience init(windowNibName: NSNib.Name, owner: Any) {
        self.init(window: nil)
        controllerNibName = windowNibName
        self.owner = owner as AnyObject
    }

    /// The nib the window is in.
    @objc var windowNibName: NSNib.Name? { controllerNibName }
    /// File's Owner of the nib.
    @objc weak var owner: AnyObject?
    /// The storyboard the controller came from.
    @objc var storyboard: NSStoryboard? { controllerStoryboard }
    /// Whether windows are cascaded; kept as a value here.
    @objc var shouldCascadeWindows: Bool {
        get { controllerCascades }
        set { controllerCascades = newValue }
    }

    /// The window, loaded from the nib the first time it is asked for.
    @objc var window: NSWindow? {
        get {
            if controllerWindow == nil, controllerNibName != nil, !controllerWindowLoaded, !controllerLoading {
                controllerLoading = true
                windowWillLoad()
                loadWindow()
                controllerLoading = false
                controllerWindowLoaded = true
                controllerWindow?.windowController = self
                windowDidLoad()
            }
            return controllerWindow
        }
        set {
            controllerWindow?.windowController = nil
            controllerWindow = newValue
            newValue?.windowController = self
            if let controllerContent, let newValue, newValue.contentViewController !== controllerContent {
                newValue.contentViewController = controllerContent
            }
        }
    }

    /// Whether the window has been loaded or given.
    @objc(windowLoaded) var isWindowLoaded: Bool { @objc(isWindowLoaded) get { controllerWindow != nil } }

    /// The window's content controller.
    @objc var contentViewController: NSViewController? {
        get { controllerWindow?.contentViewController ?? controllerContent }
        set {
            controllerContent = newValue
            controllerWindow?.contentViewController = newValue
        }
    }

    /// Told before the window is loaded.
    @objc func windowWillLoad() {}
    /// Told after the window is loaded.
    @objc func windowDidLoad() {}

    /// Loads the nib with the owner as File's Owner; its "window" outlet gives the window.
    @objc func loadWindow() {
        guard let name = controllerNibName else { return }
        let owner = owner ?? self
        let bundle = Bundle(for: type(of: owner))
        guard let found = NibLoader.find(name, bundle: bundle) ?? NibLoader.find(name, bundle: .main),
              let objects = NibLoader.instantiate(found.archive, owner: owner, bundle: bundle, directory: found.directory) else { return }
        NibLoader.kept += objects
        if controllerWindow == nil, let window = objects.lazy.compactMap({ $0 as? NSWindow }).first { self.window = window }
    }

    /// Closes the window.
    @objc func close() { controllerWindow?.close() }

    /// Brings the window to the front and makes it key.
    @objc(showWindow:) func showWindow(_ sender: Any?) { window?.makeKeyAndOrderFront(sender) }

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
        controllerWindowLoaded = true
        controllerWindow?.windowController = self
        windowDidLoad()
    }
}

extension NSWindowController: NibOutletReceiving {}
#endif
