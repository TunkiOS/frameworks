import Foundation
import ObjectiveC
import UIKitPrivate

// Storyboards: a compiled storyboard is a directory of nibs, one per view
// controller and one per controller's view, with an Info.plist naming the
// initial controller and each controller's nib. Instantiating a controller
// loads its nib with the storyboard as a placeholder; the nib connects the
// controller's storyboard and its segue templates. A template names a
// destination, and is made into a UIStoryboardSegue that the source
// prepares for and then performs.

/// A storyboard's directory and Info.plist.
final class StoryboardRecord {
    var directory = ""
    var bundle: Bundle?
    var info = StoryboardInfo([:])
}

@objc @implementation
extension UIStoryboard {
    @nonobjc final let record = StoryboardRecord()

    /// A missing storyboard raises NSInvalidArgumentException naming it
    /// and the bundle.
    @objc(storyboardWithName:bundle:) class func storyboard(name: String, bundle storyboardBundleOrNil: Bundle?) -> UIStoryboard {
        let bundle = storyboardBundleOrNil ?? .main
        let resources = bundle.resourcePath ?? bundle.bundlePath
        for directory in NibFiles.directories(resources: resources) {
            let path = "\(directory)/\(name).storyboardc"
            guard let info = StoryboardInfo(directory: path) else { continue }
            let storyboard = UIStoryboard()
            (storyboard.record.directory, storyboard.record.bundle, storyboard.record.info) = (path, bundle, info)
            return storyboard
        }
        NSException(name: .invalidArgumentException,
                    reason: NibMessages.missingStoryboard(name: name, bundle: bundle.description), userInfo: nil).raise()
        return UIStoryboard()
    }

    @objc func instantiateInitialViewController() -> UIViewController? {
        instantiateInitialViewController(creator: nil)
    }

    @objc(instantiateInitialViewControllerWithCreator:)
    func instantiateInitialViewController(creator block: UIStoryboardViewControllerCreator?) -> UIViewController? {
        guard let identifier = record.info.entryPoint else { return nil }
        return instantiateViewController(withIdentifier: identifier, creator: block)
    }

    @objc(instantiateViewControllerWithIdentifier:)
    func instantiateViewController(withIdentifier identifier: String) -> UIViewController {
        instantiateViewController(withIdentifier: identifier, creator: nil)
    }

    /// QUIRK: a creator that returns nil leaves the storyboard to make
    /// the controller; observed on Mac Catalyst 27.0, pinned by the
    /// storyboard checks in Tests/NibTests.swift. An identifier the
    /// storyboard does not have raises NSInvalidArgumentException, and a
    /// creator that returns a controller it did not decode raises
    /// NSInternalInconsistencyException.
    @objc(instantiateViewControllerWithIdentifier:creator:)
    func instantiateViewController(withIdentifier identifier: String, creator block: UIStoryboardViewControllerCreator?) -> UIViewController {
        guard let nibName = record.info.nibName(for: identifier),
              let archive = NibFiles.load(named: nibName, in: record.directory) else {
            NSException(name: .invalidArgumentException,
                        reason: NibMessages.missingController(storyboard: "\(self)", identifier: identifier), userInfo: nil).raise()
            return UIViewController()
        }
        let owner = StoryboardSceneOwner()
        let objects = NibLoader.instantiate(archive, owner: owner, external: [NibPlaceholder.storyboard: self],
                                            bundle: record.bundle, directory: record.directory) { instantiation in
            guard let block else { return }
            instantiation.creatorTarget = StoryboardScene.controllerIndex(in: archive)
            instantiation.creator = { coder in block(coder) }
        } ?? []
        guard let controller = owner.sceneViewController else {
            NSException(name: .invalidArgumentException,
                        reason: NibMessages.missingController(storyboard: "\(self)", identifier: identifier), userInfo: nil).raise()
            return UIViewController()
        }
        let links = StoryboardLinks.of(controller)
        links.storyboard = self
        // The scene's other objects live as long as the controller.
        links.keptObjects = objects.filter { $0 !== controller }
        return controller
    }
}

extension UIStoryboard {
    /// The Swift initializer for `+storyboardWithName:bundle:`.
    public convenience init(name: String, bundle storyboardBundleOrNil: Bundle?) {
        self.init()
        let found = UIStoryboard.storyboard(name: name, bundle: storyboardBundleOrNil)
        (record.directory, record.bundle, record.info) = (found.record.directory, found.record.bundle, found.record.info)
    }
}

/// File's Owner of a storyboard scene's nib, which the nib tells which
/// object is the scene's controller.
final class StoryboardSceneOwner: NSObject {
    @objc var sceneViewController: UIViewController?
}

enum StoryboardScene {
    /// The index of the controller a scene's nib connects to its owner.
    static func controllerIndex(in archive: NibArchive) -> Int? {
        guard let root = NibRoot(archive), let list = root.connections else { return nil }
        for index in archive.objects[list].elements {
            if case .outlet(_, let destination, "sceneViewController")? = NibConnection(archive, at: index) { return destination }
        }
        return nil
    }
}

/// What a controller from a storyboard keeps: its storyboard, the segues
/// that start from it, and the scene's other objects.
final class StoryboardLinks: NSObject {
    var storyboard: UIStoryboard?
    var templates: [StoryboardSegueTemplate] = []
    var keptObjects: [AnyObject] = []
    /// What the nib of the controller's view names but does not hold, as the segue of a container view.
    var viewObjects: [String: AnyObject] = [:]

    nonisolated(unsafe) private static var key: UInt8 = 0

    /// The links of a controller, made the first time they are asked for.
    static func of(_ controller: UIViewController) -> StoryboardLinks {
        if let links = objc_getAssociatedObject(controller, &key) as? StoryboardLinks { return links }
        let links = StoryboardLinks()
        objc_setAssociatedObject(controller, &key, links, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return links
    }

    /// The links of a controller, if it has any.
    static func existing(_ controller: UIViewController) -> StoryboardLinks? {
        objc_getAssociatedObject(controller, &key) as? StoryboardLinks
    }
}

// MARK: - Segues

/// A segue's values.
final class SegueRecord {
    var identifier: String?
    var source: UIViewController?
    var destination: UIViewController?
    var handler: (() -> Void)?
}

@objc @implementation
extension UIStoryboardSegue {
    @nonobjc final let record = SegueRecord()

    /// QUIRK: a segue goes from one controller to another, so making one with
    /// nothing raises NSInvalidArgumentException; observed on Mac Catalyst
    /// 27.0, pinned by runClassCreationTests.
    @objc override init() {
        super.init()
        NSException(name: .invalidArgumentException,
                    reason: "A \(NSStringFromClass(type(of: self))) needs two view controllers: make it with init(identifier:source:destination:).").raise()
    }

    @objc(segueWithIdentifier:source:destination:performHandler:)
    class func segue(identifier: String?, source: UIViewController, destination: UIViewController,
                     performHandler: @escaping () -> Void) -> Self {
        let made = ObjCMessage.allocate(self).flatMap {
            ObjCMessage.initialize($0, segue: identifier, source: source, destination: destination)
        }
        let segue = made as! Self
        segue.record.handler = performHandler
        return segue
    }

    @objc(initWithIdentifier:source:destination:)
    init(identifier: String?, source: UIViewController, destination: UIViewController) {
        super.init()
        (record.identifier, record.source, record.destination) = (identifier, source, destination)
    }

    @objc var identifier: String? { record.identifier }

    @objc(sourceViewController) var source: UIViewController { record.source ?? UIViewController() }

    @objc(destinationViewController) var destination: UIViewController { record.destination ?? UIViewController() }

    /// A segue with no handler and no -perform of its own raises
    /// NSInternalInconsistencyException.
    @objc func perform() {
        guard let handler = record.handler else {
            NSException(name: .internalInconsistencyException,
                        reason: NibMessages.unperformableSegue(identifier: record.identifier), userInfo: nil).raise()
            return
        }
        handler()
    }
}

extension UIStoryboardSegue {
    /// The Swift initializer for `+segueWithIdentifier:source:destination:performHandler:`.
    public convenience init(identifier: String?, source: UIViewController, destination: UIViewController,
                            performHandler: @escaping () -> Void) {
        self.init(identifier: identifier, source: source, destination: destination)
        record.handler = performHandler
    }
}

/// Where an unwind segue started.
final class UnwindSourceRecord {
    var source: UIViewController?
    var action: Selector?
    var sender: Any?
}

@objc @implementation
extension UIStoryboardUnwindSegueSource {
    @nonobjc final let record = UnwindSourceRecord()

    @objc var sourceViewController: UIViewController { record.source ?? UIViewController() }

    @objc var unwindAction: Selector { record.action ?? Selector(("")) }

    @objc var sender: Any? { record.sender }
}

/// A segue as a storyboard describes it, made into a UIStoryboardSegue
/// when performed. Its kind comes from the class the storyboard archived
/// it as: show, show detail, push, presentation, modal, popover, embed or
/// a custom one.
final class StoryboardSegueTemplate: NSObject {
    var identifier: String?
    var destinationIdentifier: String?
    var segueClassName: String?
    var actionName: String?
    var performOnViewLoad = false
    var presentationStyle: UIModalPresentationStyle?
    var kind = ""
    @objc var containerView: UIView?

    /// The controller the segue starts from; the nib connects it.
    @objc weak var viewController: UIViewController? {
        didSet {
            guard let viewController else { return }
            let links = StoryboardLinks.of(viewController)
            if !links.templates.contains(where: { $0 === self }) { links.templates.append(self) }
        }
    }

    @objc(initWithCoder:) init?(coder: NSCoder) {
        super.init()
        func string(_ key: String) -> String? { coder.decodeObject(forKey: key) as? String }
        identifier = string("UIIdentifier")
        destinationIdentifier = string("UIDestinationViewControllerIdentifier")
        segueClassName = string("UISegueClassName")
        actionName = string("UIActionName") ?? string("UIAction")
        performOnViewLoad = coder.decodeBool(forKey: "UIPerformOnViewLoad")
        if coder.containsValue(forKey: "UIModalPresentationStyle") {
            presentationStyle = UIModalPresentationStyle(rawValue: coder.decodeInteger(forKey: "UIModalPresentationStyle"))
        }
        kind = (coder as? NibDecoder)?.instantiation.current?.className ?? ""
    }

    /// Performed from a control or bar item: a segue with an identifier
    /// goes through the controller, once it agrees; one without is
    /// prepared for and performed as it is.
    @objc(perform:) func perform(_ sender: Any?) {
        guard let controller = viewController else { return }
        if let identifier {
            guard controller.shouldPerformSegue(withIdentifier: identifier, sender: sender) else { return }
            controller.performSegue(withIdentifier: identifier, sender: sender)
            return
        }
        start(from: controller, sender: sender)
    }

    /// Makes the segue, has the controller prepare for it, and performs it.
    func start(from controller: UIViewController, sender: Any?) {
        guard kind != "UIStoryboardUnwindSegueTemplate" else { return unwind(from: controller, sender: sender) }
        let segue = self.segue(from: controller, sender: sender)
        controller.prepare(for: segue, sender: sender)
        segue.perform()
    }

    /// The segue to a new instance of the destination, from the
    /// controller's storyboard.
    func segue(from source: UIViewController, sender: Any?) -> UIStoryboardSegue {
        guard let storyboard = StoryboardLinks.existing(source)?.storyboard, let destinationIdentifier else {
            NSException(name: .internalInconsistencyException,
                        reason: "The segue '\(identifier ?? "(null)")' has no storyboard to find its destination in", userInfo: nil).raise()
            return UIStoryboardSegue(identifier: identifier, source: source, destination: source)
        }
        let destination = storyboard.instantiateViewController(withIdentifier: destinationIdentifier)
        if let presentationStyle { destination.modalPresentationStyle = presentationStyle }
        let kind = self.kind, actionName = self.actionName, container = containerView
        return made(from: source, to: destination) { [weak source, weak destination] _ in
            guard let source, let destination else { return }
            StoryboardSegueTemplate.show(destination, from: source, kind: kind, actionName: actionName, container: container, sender: sender)
        }
    }

    /// A segue of the class the storyboard names, or a plain one that is performed with a block.
    func made(from source: UIViewController, to destination: UIViewController, _ show: @escaping (UIStoryboardSegue) -> Void) -> UIStoryboardSegue {
        if let segueClassName, let cls = NibClasses.named(segueClassName),
           let allocated = ObjCMessage.allocate(cls),
           let custom = ObjCMessage.initialize(allocated, segue: identifier, source: source, destination: destination) as? UIStoryboardSegue {
            return custom
        }
        let segue = UIStoryboardSegue(identifier: identifier, source: source, destination: destination)
        segue.record.handler = { [weak segue] in segue.map(show) }
        return segue
    }

    /// Shows the destination as the segue's kind says.
    static func show(_ destination: UIViewController, from source: UIViewController, kind: String, actionName: String?,
                     container: UIView?, sender: Any?) {
        switch kind {
        case "UIStoryboardPresentationSegueTemplate", "UIStoryboardModalSegueTemplate", "UIStoryboardPopoverSegueTemplate":
            source.present(destination, animated: true, completion: nil)
        case "UIStoryboardEmbedSegueTemplate":
            // A container view's controller: a child whose view fills the container.
            let host: UIView = container ?? source.view
            let view: UIView = destination.view
            source.addChild(destination)
            view.frame = host.bounds
            view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            host.addSubview(view)
            destination.didMove(toParent: source)
        default:
            let action = NSSelectorFromString(actionName ?? "showViewController:sender:")
            if source.responds(to: action) { ObjCMessage.send(source, action, destination, sender as AnyObject?) }
        }
    }
}

extension UIViewController {
    /// The setter the storyboard's nib connects a controller's storyboard through.
    @objc(setStoryboard:) func setStoryboardFromNib(_ storyboard: UIStoryboard?) {
        StoryboardLinks.of(self).storyboard = storyboard
    }
}

@objc(UIStoryboardSegues) @implementation
extension UIViewController {
    @objc var storyboard: UIStoryboard? { StoryboardLinks.existing(self)?.storyboard }

    /// QUIRK: -shouldPerformSegueWithIdentifier:sender: is not asked;
    /// observed on Mac Catalyst 27.0, pinned by the storyboard checks in
    /// Tests/NibTests.swift. A controller with no segue of the identifier
    /// raises NSInvalidArgumentException.
    @objc(performSegueWithIdentifier:sender:)
    func performSegue(withIdentifier identifier: String, sender: Any?) {
        guard let template = StoryboardLinks.existing(self)?.templates.first(where: { $0.identifier == identifier }) else {
            NSException(name: .invalidArgumentException,
                        reason: NibMessages.missingSegue(receiver: "\(self)", identifier: identifier), userInfo: nil).raise()
            return
        }
        template.start(from: self, sender: sender)
    }

    @objc(shouldPerformSegueWithIdentifier:sender:)
    func shouldPerformSegue(withIdentifier identifier: String, sender: Any?) -> Bool { true }

    @objc(prepareForSegue:sender:)
    func prepare(for segue: UIStoryboardSegue, sender: Any?) {}
}
