#if os(macOS)
import Foundation

/// What a key of a controller's selection reads when there is no single
/// value: no object selected, or several with different values.
final class SelectionMarker: NSObject {
    let isMultiple: Bool

    private init(multiple: Bool) {
        isMultiple = multiple
        super.init()
    }

    static let noSelection = SelectionMarker(multiple: false)
    static let multipleValues = SelectionMarker(multiple: true)
}

/// A controller's selection when it is not one object: a key reads the
/// selected objects' value if they agree, else a marker, and setting a key
/// sets it in every selected object.
final class SelectionProxy: NSObject {
    weak var controller: NSObjectController?

    init(controller: NSObjectController) {
        self.controller = controller
        super.init()
    }

    override func value(forKey key: String) -> Any? { value(forKeyPath: key) }

    override func value(forKeyPath keyPath: String) -> Any? {
        guard let controller else { return SelectionMarker.noSelection }
        return Self.value(forKeyPath: keyPath, of: controller.selectedObjects,
                          alwaysMultiple: (controller as? NSArrayController)?.alwaysUsesMultipleValuesMarker ?? false)
    }

    override func setValue(_ value: Any?, forKey key: String) { setValue(value, forKeyPath: key) }

    override func setValue(_ value: Any?, forKeyPath keyPath: String) {
        // Observers of the proxy hear of the change; the objects tell their own.
        let key = String(keyPath.prefix { $0 != "." })
        willChangeValue(forKey: key)
        for object in controller?.selectedObjects ?? [] { (object as AnyObject).setValue(value, forKeyPath: keyPath) }
        didChangeValue(forKey: key)
    }

    /// The selected objects' common value of the key path, or a marker.
    static func value(forKeyPath keyPath: String, of objects: [Any], alwaysMultiple: Bool) -> Any? {
        guard let first = objects.first else { return SelectionMarker.noSelection }
        let value = (first as AnyObject).value(forKeyPath: keyPath)
        guard objects.count > 1 else { return value }
        if alwaysMultiple { return SelectionMarker.multipleValues }
        for other in objects.dropFirst() {
            let next = (other as AnyObject).value(forKeyPath: keyPath)
            switch (value, next) {
            case (nil, nil): continue
            case let (one?, two?) where (one as AnyObject).isEqual(two): continue
            default: return SelectionMarker.multipleValues
            }
        }
        return value
    }
}

/// The keys of a controller whose values follow its content.
private let contentDependentKeys: Set<String> = ["selection", "selectedObjects", "canRemove"]

@objc @implementation
extension NSObjectController {
    private var objectContent: Any?
    private var objectClassStorage: AnyClass = NSMutableDictionary.self
    private var objectEditable = true
    private var objectPreparesContent = false
    private lazy var objectSelectionProxy = SelectionProxy(controller: self)

    /// Makes a controller with no content.
    @objc public override init() { super.init() }

    /// Makes a controller of the object.
    @objc(initWithContent:) init(content: Any?) {
        super.init()
        self.content = content
    }

    /// Makes a controller from an archive: its object class, whether it is
    /// editable and whether it prepares its content.
    @objc public required init?(coder: NSCoder) {
        super.init(coder: coder)
        if let name = coder.decodeObject(forKey: "NSObjectClassName") as? String, let cls = NSClassFromString(name) {
            objectClassStorage = cls
        }
        // A setting the archive leaves out is off.
        objectEditable = coder.decodeBool(forKey: "NSEditable")
        objectPreparesContent = coder.decodeBool(forKey: "NSAutomaticallyPreparesContent")
        if let proxy = coder.decodeObject(forKey: "_NSManagedProxy") as? NSObject { ManagedProxy.apply(proxy, to: self) }
        if coder.decodeBool(forKey: "_NSUsesLazyFetching") { setValue(true, forKey: "usesLazyFetching") }
    }

    /// Archives the object class, whether it is editable and whether it prepares its content.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        if objectClassStorage !== NSMutableDictionary.self { coder.encode(NSStringFromClass(objectClassStorage), forKey: "NSObjectClassName") }
        if objectEditable { coder.encode(true, forKey: "NSEditable") }
        if objectPreparesContent { coder.encode(true, forKey: "NSAutomaticallyPreparesContent") }
        coder.encodePresent(ManagedProxy.make(for: self), forKey: "_NSManagedProxy")
        if value(forKey: "usesLazyFetching") as? Bool == true { coder.encode(true, forKey: "_NSUsesLazyFetching") }
    }

    /// The selection and what follows it change with the content.
    @objc public override class func keyPathsForValuesAffectingValue(forKey key: String) -> Set<String> {
        let inherited = super.keyPathsForValuesAffectingValue(forKey: key)
        return contentDependentKeys.contains(key) ? inherited.union(["content"]) : inherited
    }

    /// The content.
    @objc var content: Any? {
        get { objectContent }
        set { objectContent = newValue }
    }

    /// The content when there is one, else an object reading as no selection.
    @objc var selection: Any {
        let selected = selectedObjects
        return selected.count == 1 ? selected[0] : objectSelectionProxy
    }

    /// The content, alone, or nothing.
    @objc var selectedObjects: [Any] { objectContent.map { [$0] } ?? [] }

    /// Whether content is made when loaded from a nib.
    @objc var automaticallyPreparesContent: Bool {
        get { objectPreparesContent }
        set { objectPreparesContent = newValue }
    }

    /// Makes a new object the content.
    /// QUIRK: the new object is made whether or not the controller prepares content automatically; observed on macOS 27.0.1 with -prepareContent on NSObjectController and NSArrayController, pinned by BindingTests.
    @objc func prepareContent() { content = newObject() }

    /// The class of new objects; setting nil brings back NSMutableDictionary.
    @objc var objectClass: AnyClass! {
        get { objectClassStorage }
        set { objectClassStorage = newValue ?? NSMutableDictionary.self }
    }

    /// A new object of the object class.
    @objc func newObject() -> Any {
        (objectClassStorage as? NSObject.Type)?.init() ?? NSMutableDictionary()
    }

    /// Makes the object the content.
    @objc(addObject:) func addObject(_ object: Any) { content = object }

    /// Removes the content if it is the object.
    @objc(removeObject:) func removeObject(_ object: Any) {
        guard let current = objectContent, (current as AnyObject) === (object as AnyObject) else { return }
        content = nil
    }

    /// Whether objects can be added and removed.
    @objc(editable) var isEditable: Bool {
        @objc(isEditable) get { objectEditable }
        set {
            willChangeValue(forKey: "canAdd")
            willChangeValue(forKey: "canRemove")
            objectEditable = newValue
            didChangeValue(forKey: "canRemove")
            didChangeValue(forKey: "canAdd")
        }
    }

    /// Adds a new object once the current event is handled.
    /// QUIRK: the object is added on the next pass of the run loop, not before -add: returns; observed on macOS 27.0.1 with NSObjectController and NSArrayController, pinned by BindingTests.
    @objc(add:) func add(_ sender: Any?) {
        RunLoop.current.perform(inModes: [.common]) { [weak self] in
            guard let self else { return }
            self.addObject(self.newObject())
        }
    }

    /// Whether objects can be added: when the controller is editable.
    @objc var canAdd: Bool { objectEditable }

    /// Removes the selected objects at once.
    @objc(remove:) func remove(_ sender: Any?) {
        for object in selectedObjects { removeObject(object) }
    }

    /// Whether there is something editable to remove.
    @objc var canRemove: Bool { objectEditable && !selectedObjects.isEmpty }

    /// Whether the controller can perform the item's action now.
    @objc(validateUserInterfaceItem:) func validateUserInterfaceItem(_ item: any NSValidatedUserInterfaceItem) -> Bool {
        guard let action = item.action else { return false }
        switch NSStringFromSelector(action) {
        case "add:": return canAdd
        case "remove:": return canRemove
        case "insert:", "insertChild:", "addChild:":
            return value(forKey: NSStringFromSelector(action) == "insert:" ? "canInsert" : "canAddChild") as? Bool ?? canAdd
        case "selectNext:": return (self as? NSArrayController)?.canSelectNext ?? false
        case "selectPrevious:": return (self as? NSArrayController)?.canSelectPrevious ?? false
        default: return responds(to: action)
        }
    }
}
#endif
