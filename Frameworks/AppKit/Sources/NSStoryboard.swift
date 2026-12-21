#if os(macOS)
import AppKitPrivate
import Foundation

// Storyboards. A compiled storyboard is a directory of nibs and an
// Info.plist naming its initial controller and the nib of each controller
// identifier. Making a controller loads its scene's nib with the storyboard
// passed in for the placeholder that stands for it; File's Owner of a
// scene's nib receives the scene's controller through its
// "sceneController" outlet. A view controller's view is in a nib of its
// own, loaded with the controller as File's Owner when the view is first
// asked for. Segues are kept in the nibs as templates, which make the
// segue and its destination when they are triggered.

/// File's Owner of a scene's nib, which is handed the scene's controller.
final class StoryboardScene: NSObject {
    @objc var sceneController: AnyObject?
}

@objc @implementation
extension NSStoryboard {
    private var storyboardName = ""
    private var storyboardDirectory = ""
    private var storyboardBundle: Bundle?
    private final var storyboardBox: NibBox<StoryboardInfo>?
    private final var storyboardInfo: StoryboardInfo? { storyboardBox?.value }

    /// The storyboard NSApplicationMain loaded from the Info.plist, or nil.
    @objc(mainStoryboard) class var main: NSStoryboard? { StoryboardSegueTemplate.mainStoryboard }

    /// The storyboard of that name in the bundle's resources or their Base
    /// and English localizations. A storyboard that is not there raises
    /// NSInvalidArgumentException.
    @objc(storyboardWithName:bundle:) class func storyboard(name: NSStoryboard.Name, bundle: Bundle?) -> Self {
        let bundle = bundle ?? .main
        let resources = bundle.resourcePath ?? bundle.bundlePath
        for directory in NibFiles.directories(resources: resources) {
            let path = directory + "/" + name + ".storyboardc"
            guard let info = StoryboardInfo(directory: path) else { continue }
            let storyboard = ObjCMessage.allocate(self).flatMap { ObjCMessage.initialize($0, NSSelectorFromString("init")) } as! Self
            storyboard.storyboardName = name
            storyboard.storyboardDirectory = path
            storyboard.storyboardBundle = bundle
            storyboard.storyboardBox = NibBox(info)
            return storyboard
        }
        NSException(name: .invalidArgumentException, reason: "Storyboard (\(name)) not found in bundle \(bundle)").raise()
        fatalError()
    }

    /// Makes the initial controller; nil if the storyboard names none.
    @objc func instantiateInitialController() -> Any? { instantiateInitialController(creator: nil) }

    /// Makes the initial controller, letting the block make it from its archive.
    @objc(instantiateInitialControllerWithCreator:)
    func instantiateInitialController(creator block: ((NSCoder) -> Any?)?) -> Any? {
        guard let identifier = storyboardInfo?.entryPoint else { return nil }
        return instantiateController(withIdentifier: identifier, creator: block)
    }

    /// Makes the controller of the identifier.
    @objc(instantiateControllerWithIdentifier:)
    func instantiateController(withIdentifier identifier: NSStoryboard.SceneIdentifier) -> Any {
        instantiateController(withIdentifier: identifier, creator: nil)
    }

    /// Makes the controller of the identifier, letting the block make it from
    /// its archive. An identifier the storyboard does not have raises
    /// NSInvalidArgumentException.
    @objc(instantiateControllerWithIdentifier:creator:)
    func instantiateController(withIdentifier identifier: NSStoryboard.SceneIdentifier, creator block: ((NSCoder) -> Any?)?) -> Any {
        guard let nibName = storyboardInfo?.nibName(for: identifier), let controller = instantiateScene(nibName, creator: block) else {
            NSException(name: .invalidArgumentException,
                        reason: "Storyboard \(storyboardName) doesn't contain a controller with identifier '\(identifier)'").raise()
            fatalError()
        }
        return controller
    }

    /// The scene's controller from its nib.
    final func instantiateScene(_ nibName: String, creator block: NSStoryboard.ControllerCreator?) -> AnyObject? {
        guard let archive = NibFiles.load(named: nibName, in: storyboardDirectory) else { return nil }
        let scene = StoryboardScene()
        let objects = NibLoader.instantiate(archive, owner: scene, external: ["NSStoryboardPlaceholder": self],
                                            bundle: storyboardBundle, directory: storyboardDirectory) { instantiation in
            guard let block, let data = NibObjectData(archive) else { return }
            // The scene's controller is the destination of File's Owner's "sceneController" outlet.
            for index in data.connections {
                if case .outlet(data.root, let destination?, "sceneController")? = NibConnection(archive, at: index) {
                    instantiation.creatorTarget = destination
                    instantiation.creator = { block($0) }
                }
            }
        }
        guard let controller = scene.sceneController ?? objects?.first else { return nil }
        if let windowController = controller as? NSWindowController { windowController.storyboardDidLoadWindow() }
        return controller
    }

    /// The controller of an identifier, or nil if the storyboard has none.
    final func controller(forIdentifier identifier: String) -> AnyObject? {
        guard let nibName = storyboardInfo?.nibName(for: identifier) else { return nil }
        return instantiateScene(nibName, creator: nil)
    }

    /// Loads the storyboard's main menu, if it names one, with the owner as File's Owner; its objects are kept.
    final func loadMainMenu(owner: AnyObject) {
        guard let name = storyboardInfo?.mainMenu, let archive = NibFiles.load(named: name, in: storyboardDirectory) else { return }
        NibLoader.kept += NibLoader.instantiate(archive, owner: owner, external: ["NSStoryboardPlaceholder": self],
                                                bundle: storyboardBundle, directory: storyboardDirectory) ?? []
    }

    /// The initial controller, or nil if the storyboard names none.
    final var initialController: AnyObject? { storyboardInfo?.entryPoint.flatMap { controller(forIdentifier: $0) } }

    /// The directory of the compiled storyboard.
    final var directory: String { storyboardDirectory }
    /// The bundle the storyboard is in.
    final var bundle: Bundle? { storyboardBundle }
}

@objc @implementation
extension NSStoryboardSegue {
    private var segueIdentifier: NSStoryboardSegue.Identifier?
    private var segueSource: Any = NSNull()
    private var segueDestination: Any = NSNull()
    private var segueHandler: (() -> Void)?

    /// Makes a segue that runs the handler when it is performed.
    @objc(segueWithIdentifier:source:destination:performHandler:)
    class func segue(identifier: NSStoryboardSegue.Identifier, source sourceController: Any,
                       destination destinationController: Any, performHandler: @escaping () -> Void) -> Self {
        let segue = StoryboardSegueTemplate.make(self, identifier: identifier, source: sourceController, destination: destinationController) as! Self
        segue.segueHandler = performHandler
        return segue
    }

    /// Makes a segue between the two controllers.
    @objc(initWithIdentifier:source:destination:)
    init(identifier: NSStoryboardSegue.Identifier, source sourceController: Any, destination destinationController: Any) {
        segueIdentifier = identifier
        segueSource = sourceController
        segueDestination = destinationController
        super.init()
    }

    /// The identifier.
    @objc var identifier: NSStoryboardSegue.Identifier? { segueIdentifier }
    /// The controller the segue starts from.
    @objc var sourceController: Any { segueSource }
    /// The controller the segue leads to.
    @objc var destinationController: Any { segueDestination }

    /// Runs the handler; without one, shows the destination: a window
    /// controller's window, or a view controller's view in a window of its own.
    @objc func perform() {
        if let segueHandler { return segueHandler() }
        switch segueDestination {
        case let controller as NSWindowController: controller.showWindow(segueSource)
        case let controller as NSViewController: StoryboardSegueTemplate.present(controller)
        default: break
        }
    }
}

/// A segue kept in a nib (NSStoryboardShowSegueTemplate,
/// NSStoryboardSheetSegueTemplate and the others): its identifier, the
/// identifier of its destination and how it is triggered. The nib connects
/// it to its source controller and storyboard, and to the control whose
/// action triggers it.
final class StoryboardSegueTemplate: NSObject {
    /// Windows shown by segues, kept while they are open.
    nonisolated(unsafe) static var presented: [NSWindow] = []
    /// The application's main storyboard, set by NSApplicationMain.
    nonisolated(unsafe) static var mainStoryboard: NSStoryboard?

    /// Shows the view controller's view in a window of its own, kept while it is open.
    static func present(_ controller: NSViewController) {
        let view = controller.view
        let window = NSWindow(contentRect: NSRect(origin: .zero, size: view.frame.size), styleMask: [.titled, .closable],
                              backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentViewController = controller
        if let title = controller.title { window.title = title }
        window.makeKeyAndOrderFront(nil)
        presented.append(window)
    }

    private var identifier: String?
    private var destinationIdentifier: String?
    private var segueClassName: String?
    /// The source controller.
    @objc weak var controller: AnyObject?
    /// The storyboard the destination is in.
    @objc var storyboard: NSStoryboard?

    @objc(initWithCoder:) init?(coder: NSCoder) {
        identifier = coder.decodeObject(forKey: "NSIdentifier") as? String
        destinationIdentifier = coder.decodeObject(forKey: "NSDestinationControllerIdentifier") as? String
        segueClassName = coder.decodeObject(forKey: "NSSegueClassName") as? String
        super.init()
    }

    /// A segue of the class, made with -initWithIdentifier:source:destination:.
    static func make(_ cls: NSStoryboardSegue.Type, identifier: String, source: Any, destination: Any) -> NSStoryboardSegue {
        ObjCMessage.allocate(cls).flatMap { ObjCMessage.initialize($0, segue: identifier, source: source, destination: destination) }
            as? NSStoryboardSegue ?? NSStoryboardSegue(identifier: identifier, source: source, destination: destination)
    }

    /// The identifier the template's segue has.
    var segueIdentifier: String? { identifier }

    /// The action of a control that triggers the segue.
    @objc(perform:) func perform(_ sender: Any?) {
        guard let source = controller else { return }
        let name = identifier ?? ""
        if let performer = source as? NSViewController, !performer.shouldPerformSegue(withIdentifier: name, sender: sender) { return }
        if let performer = source as? NSWindowController, !performer.shouldPerformSegue(withIdentifier: name, sender: sender) { return }
        guard let storyboard, let destinationIdentifier, let destination = storyboard.controller(forIdentifier: destinationIdentifier)
        else { return }
        let segueClass = segueClassName.flatMap { NibClasses.named($0) as? NSStoryboardSegue.Type } ?? NSStoryboardSegue.self
        let segue = StoryboardSegueTemplate.make(segueClass, identifier: name, source: source, destination: destination)
        (source as? NSViewController)?.prepare(for: segue, sender: sender)
        (source as? NSWindowController)?.prepare(for: segue, sender: sender)
        segue.perform()
    }
}
#endif
