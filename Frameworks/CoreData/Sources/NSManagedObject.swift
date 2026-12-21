import Foundation
import CoreDataPrivate
import CoreModel
import Combine

@objc @implementation
extension NSManagedObject {
    /// The engine's object, once the object is in a context.
    @nonobjc final var engineObject: ManagedObject?
    @nonobjc final var describedEntity: NSEntityDescription?
    @nonobjc final weak var owningContext: NSManagedObjectContext?
    /// Values given to an object that is in no context yet.
    @nonobjc final var detachedValues: [String: Any] = [:]
    @nonobjc final var detachedID: NSManagedObjectID?
    @nonobjc final var cachedObjectID: NSManagedObjectID?
    @nonobjc final var observationStorage: UnsafeMutableRawPointer?
    /// The publisher of `objectWillChange`, made when first asked for.
    @nonobjc final var willChangePublisher: AnyObject?

    /// Whether a change to a property the model does not describe leaves the object unchanged; it does.
    @objc(contextShouldIgnoreUnmodeledPropertyChanges)
    class var contextShouldIgnoreUnmodeledPropertyChanges: Bool { true }

    /// The entity whose class is this class, in a model a coordinator uses.
    @objc(entity)
    class func entity() -> NSEntityDescription {
        guard let entity = EntityClasses.entity(for: self) else {
            raiseException(.internalInconsistencyException, "No entity of a model in use names the class \(NSStringFromClass(self)).")
        }
        return entity
    }

    /// Makes an object of an entity, inserting it into the context if one is given.
    @objc(initWithEntity:insertIntoManagedObjectContext:)
    init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        super.init()
        describedEntity = entity
        context?.insert(self)
    }

    /// Makes an object of the class's entity in the context's model and inserts it.
    @objc(initWithContext:)
    convenience init(context moc: NSManagedObjectContext) {
        guard let entity = moc.entity(forClass: Self.self) else {
            raiseException(.internalInconsistencyException, "No entity of the context's model names the class \(NSStringFromClass(Self.self)).")
        }
        self.init(entity: entity, insertInto: moc)
    }

    /// The context the object is registered in; nil once it is deleted and saved, or before it is inserted.
    @objc(managedObjectContext)
    unowned(unsafe) var managedObjectContext: NSManagedObjectContext? {
        engineObject?.context == nil ? nil : owningContext
    }

    /// The object's entity.
    @objc(entity)
    var entity: NSEntityDescription { describedEntity ?? type(of: self).entity() }

    /// The object's ID: temporary until it is saved.
    @objc(objectID)
    var objectID: NSManagedObjectID {
        guard let core = engineObject else {
            if let detachedID { return detachedID }
            let id = ManagedObjectID(entityName: entity.name ?? "", storeIdentifier: nil, rowKey: .init(rawValue: UUID().uuidString),
                                     temporaryToken: UUID().uuidString)
            let made = NSManagedObjectID.make(id, entity: entity, store: nil)
            detachedID = made
            return made
        }
        if let cachedObjectID, cachedObjectID.engineID == core.objectID { return cachedObjectID }
        let made = owningContext?.persistentStoreCoordinator?.objectID(for: core.objectID)
            ?? NSManagedObjectID.make(core.objectID, entity: entity, store: nil)
        cachedObjectID = made
        return made
    }

    /// Whether the object was inserted since the last save.
    @objc(inserted)
    var isInserted: Bool { @objc(isInserted) get { engineObject?.isInserted ?? false } }

    /// Whether the object was changed since the last save.
    @objc(updated)
    var isUpdated: Bool { @objc(isUpdated) get { engineObject?.isUpdated ?? false } }

    /// Whether the object is to be deleted at the next save.
    @objc(deleted)
    var isDeleted: Bool { @objc(isDeleted) get { engineObject?.isDeleted ?? false } }

    /// Whether the object was inserted, changed or deleted since the last save.
    @objc(hasChanges)
    var hasChanges: Bool { engineObject?.hasChanges ?? false }

    /// Whether a stored (not transient) property changed since the last save.
    @objc(hasPersistentChangedValues)
    var hasPersistentChangedValues: Bool {
        guard let core = engineObject, let changes = try? core.changedValues() else { return false }
        return changes.keys.contains { key in entity.property(named: key).map { !$0.isTransient } ?? false }
    }

    /// Whether the object's values have not been read yet.
    @objc(fault)
    var isFault: Bool { @objc(isFault) get { engineObject?.isFault ?? false } }

    /// Whether a relationship's objects have not been read yet; they are read with the object.
    @objc(hasFaultForRelationshipNamed:)
    func hasFault(forRelationshipNamed key: String) -> Bool {
        isFault
    }

    /// The IDs of a relationship's objects.
    @objc(objectIDsForRelationshipNamed:)
    func objectIDs(forRelationshipNamed key: String) -> [NSManagedObjectID] {
        guard let core = engineObject, let context = owningContext,
              let value = raisingErrors({ try core.value(forKey: key) }) else { return [] }
        return value.relatedObjects.map { context.objectID(for: $0.objectID) }
    }

    /// How the object is faulted; 0, as values are read whole.
    @objc(faultingState)
    var faultingState: UInt { 0 }

    /// Reads the object's values if it is a fault, before a property is read.
    @objc(willAccessValueForKey:)
    func willAccessValue(forKey key: String?) {
        guard let core = engineObject, core.isFault, let name = core.entity.properties.first?.name else { return }
        _ = try? core.value(forKey: name)
    }

    /// Marks the end of a property read.
    @objc(didAccessValueForKey:)
    func didAccessValue(forKey key: String?) {
    }

    /// Called when the object's values are read from its store; subclasses set up derived state here.
    @objc(awakeFromFetch)
    func awakeFromFetch() {
    }

    /// Called once, when the object is first inserted; subclasses set initial values here.
    @objc(awakeFromInsert)
    func awakeFromInsert() {
    }

    /// Called when undo or a refresh changes the object's values.
    @objc(awakeFromSnapshotEvents:)
    func awake(fromSnapshotEvents flags: NSSnapshotEventType) {
    }

    /// Called before the object is deleted, while its relationships still hold.
    @objc(prepareForDeletion)
    func prepareForDeletion() {
    }

    /// Called before the object is saved.
    @objc(willSave)
    func willSave() {
    }

    /// Called after the object is saved.
    @objc(didSave)
    func didSave() {
    }

    /// Called before the object's values are dropped.
    @objc(willTurnIntoFault)
    func willTurnIntoFault() {
    }

    /// Called after the object's values are dropped.
    @objc(didTurnIntoFault)
    func didTurnIntoFault() {
    }

    /// A property's value, read without access or change notifications.
    @objc(primitiveValueForKey:)
    func primitiveValue(forKey key: String) -> Any? {
        guard entity.property(named: key) != nil else { return nil }
        return modeledValue(forKey: key)
    }

    /// Sets a property's value without change notifications.
    @objc(setPrimitiveValue:forKey:)
    func setPrimitiveValue(_ value: Any?, forKey key: String) {
        guard entity.property(named: key) != nil else { return }
        setModeledValue(value, forKey: key)
    }

    /// The values the object had when last read or saved, for the keys given (all when nil).
    @objc(committedValuesForKeys:)
    func committedValues(forKeys keys: [String]?) -> [String : Any] {
        guard let core = engineObject, let model = core.context?.model else { return [:] }
        var result: [String: Any] = [:]
        for (key, value) in core.committedValues() where keys?.contains(key) ?? true {
            let attribute = model.property(named: key, in: core.entityName)?.attribute
            result[key] = AttributeObjects.object(value, attribute: attribute) ?? NSNull()
        }
        return result
    }

    /// The properties changed since the last save, with their new values.
    @objc(changedValues)
    func changedValues() -> [String : Any] {
        guard let core = engineObject, let changes = try? core.changedValues() else { return [:] }
        var result: [String: Any] = [:]
        for (key, value) in changes { result[key] = object(for: value, key: key) ?? NSNull() }
        return result
    }

    /// The properties changed since changes were last processed; here, since the last save.
    @objc(changedValuesForCurrentEvent)
    func changedValuesForCurrentEvent() -> [String : Any] {
        changedValues()
    }

    /// Checks that the object can be deleted; the delete rules are checked when it is saved.
    @objc(validateForDelete:)
    func validateForDelete() throws {
    }

    /// Checks that the object can be inserted; values are checked when it is saved.
    @objc(validateForInsert:)
    func validateForInsert() throws {
    }

    /// Checks that the object's changes can be saved; values are checked when it is saved.
    @objc(validateForUpdate:)
    func validateForUpdate() throws {
    }

#if os(macOS) || targetEnvironment(macCatalyst)
    /// Keeps the key-value observing state of the object.
    @objc(setObservationInfo:)
    func setObservationInfo(_ inObservationInfo: UnsafeMutableRawPointer?) {
        observationStorage = inObservationInfo
    }

    /// The key-value observing state of the object.
    @objc(observationInfo)
    func observationInfo() -> UnsafeMutableRawPointer? {
        observationStorage
    }
#endif

    /// A property's value: modeled properties are read from the object, others through key-value coding.
    public override func value(forKey key: String) -> Any? {
        guard entity.property(named: key) != nil else { return super.value(forKey: key) }
        return accessValue(forKey: key)
    }

    /// Sets a property's value: modeled properties with change notifications, others through key-value coding.
    public override func setValue(_ value: Any?, forKey key: String) {
        guard entity.property(named: key) != nil else { return super.setValue(value, forKey: key) }
        changeValue(value, forKey: key)
    }

    // QUIRK: an object describes itself with its class, entity, ID and either its values or
    // "<fault>". Observed on macOS 27 by printing a saved object and a fault; pinned by the
    // "objects" block of Tests/main.swift.
    /// The object's class, entity, ID and values.
    public override var description: String {
        let address = String(UInt(bitPattern: Unmanaged.passUnretained(self).toOpaque()), radix: 16)
        var text = "<\(NSStringFromClass(type(of: self))): 0x\(address)> (entity: \(entity.name ?? ""); id: \(objectID); data: "
        if isFault {
            text += "<fault>)"
        } else {
            let lines = entity.allProperties.map(\.name).sorted().map { key -> String in
                let value = modeledValue(forKey: key)
                return "    \(key) = \(DescribedValues.text(value));"
            }
            text += "{\n" + lines.joined(separator: "\n") + "\n})"
        }
        return text
    }

    /// Whether key-value observing notifies of a change by itself; not for modeled properties,
    /// whose accessors notify.
    public override class func automaticallyNotifiesObservers(forKey key: String) -> Bool {
        if let entity = EntityClasses.entity(for: self), entity.property(named: key) != nil { return false }
        return super.automaticallyNotifiesObservers(forKey: key)
    }

    /// Adds the accessors of a subclass's dynamic properties when they are first called.
    public override class func resolveInstanceMethod(_ sel: Selector!) -> Bool {
        if DynamicAccessors.resolve(sel, in: self) { return true }
        return super.resolveInstanceMethod(sel)
    }
}

extension NSManagedObject {
    /// Ties the object to its engine object and context.
    @nonobjc final func attach(_ object: ManagedObject, to context: NSManagedObjectContext) {
        engineObject = object
        owningContext = context
        object.owner = self
        if describedEntity == nil || describedEntity?.name != object.entityName {
            describedEntity = context.persistentStoreCoordinator?.entityDescription(named: object.entityName) ?? describedEntity
        }
    }

    /// Gives the engine object the values set before the object was inserted.
    @nonobjc final func applyDetachedValues() {
        let values = detachedValues
        detachedValues = [:]
        detachedID = nil
        for (key, value) in values { setModeledValue(value, forKey: key) }
    }

    /// Reads a modeled property with access notifications.
    @nonobjc final func accessValue(forKey key: String) -> Any? {
        willAccessValue(forKey: key)
        let value = modeledValue(forKey: key)
        didAccessValue(forKey: key)
        return value
    }

    /// Sets a modeled property with change notifications, and tells the context.
    @nonobjc final func changeValue(_ value: Any?, forKey key: String) {
        (willChangePublisher as? ObservableObjectPublisher)?.send()
        willChangeValue(forKey: key)
        setModeledValue(value, forKey: key)
        didChangeValue(forKey: key)
        owningContext?.noteChange(self)
    }

    /// Adds objects to or removes them from a to-many relationship, with set-mutation notifications.
    @nonobjc final func changeRelated(_ key: String, adding: [NSManagedObject] = [], removing: [NSManagedObject] = []) {
        guard let core = engineObject else {
            var current = Set((detachedValues[key] as? NSSet)?.allObjects.compactMap { $0 as? NSManagedObject } ?? [])
            current.formUnion(adding)
            current.subtract(removing)
            detachedValues[key] = NSSet(array: Array(current))
            return
        }
        if !adding.isEmpty {
            let objects = NSSet(array: adding) as Set<NSObject>
            willChangeValue(forKey: key, withSetMutation: .union, using: objects)
            _ = raisingErrors { try core.addRelated(adding.compactMap(relatable), forKey: key) }
            didChangeValue(forKey: key, withSetMutation: .union, using: objects)
        }
        if !removing.isEmpty {
            let objects = NSSet(array: removing) as Set<NSObject>
            willChangeValue(forKey: key, withSetMutation: .minus, using: objects)
            _ = raisingErrors { try core.removeRelated(removing.compactMap(\.engineObject), forKey: key) }
            didChangeValue(forKey: key, withSetMutation: .minus, using: objects)
        }
        owningContext?.noteChange(self)
    }

    /// A modeled property's value as a program sees it.
    @nonobjc final func modeledValue(forKey key: String) -> Any? {
        guard let core = engineObject else {
            if let value = detachedValues[key] { return value }
            if let attribute = entity.property(named: key) as? NSAttributeDescription { return attribute.defaultValue }
            if let relationship = entity.property(named: key) as? NSRelationshipDescription, relationship.isToMany {
                return relationship.isOrdered ? NSOrderedSet() : NSSet()
            }
            return nil
        }
        guard let value = raisingErrors({ try core.value(forKey: key) }) else { return nil }
        return object(for: value, key: key)
    }

    /// Sets a modeled property's value from an object a program gives.
    @nonobjc final func setModeledValue(_ value: Any?, forKey key: String) {
        let value = value is NSNull ? nil : value
        guard let core = engineObject else {
            detachedValues[key] = value
            return
        }
        let property = core.context?.model.property(named: key, in: core.entityName)
        let stored: PropertyValue
        switch property {
        case .attribute(let attribute)?:
            if attribute.kind == .undefined {
                stored = .opaque(value)
            } else {
                guard let converted = AttributeObjects.value(value, attribute: attribute) else {
                    raiseException(.invalidArgumentException,
                                   "The attribute '\(key)' cannot hold a value of type \(value.map { String(describing: type(of: $0)) } ?? "nil").")
                }
                stored = .attribute(converted)
            }
        case .relationship(let relationship)?:
            if relationship.isToMany {
                stored = .objects(DescribedValues.objects(in: value).compactMap(relatable))
            } else if let object = value {
                guard let object = object as? NSManagedObject else {
                    raiseException(.invalidArgumentException, "The to-one relationship '\(key)' holds a managed object.")
                }
                stored = .object(relatable(object))
            } else {
                stored = .object(nil)
            }
        case nil:
            raiseException(.undefinedKeyException, "The entity \(core.entityName) has no property named '\(key)'.")
        }
        _ = raisingErrors { try core.setValue(stored, forKey: key) }
    }

    /// The engine object for an object to be related to this one, inserting it into this
    /// object's context if it is in none.
    @nonobjc final func relatable(_ object: NSManagedObject) -> ManagedObject? {
        if let core = object.engineObject, core.context != nil {
            guard core.context === engineObject?.context else {
                raiseException(.invalidArgumentException,
                               "Objects of different contexts cannot be related.")
            }
            return core
        }
        owningContext?.insert(object)
        return object.engineObject
    }

    /// The object a program sees for an engine value of a property.
    @nonobjc final func object(for value: PropertyValue, key: String) -> Any? {
        switch value {
        case .attribute(let stored):
            let attribute = engineObject?.context?.model.property(named: key, in: engineObject?.entityName ?? "")?.attribute
            return AttributeObjects.object(stored, attribute: attribute)
        case .object(let related):
            guard let related, let context = owningContext else { return nil }
            return context.owner(for: related)
        case .objects(let related):
            guard let context = owningContext else { return NSSet() }
            let owners = related.map(context.owner(for:))
            if let relationship = entity.property(named: key) as? NSRelationshipDescription, relationship.isOrdered {
                return NSOrderedSet(array: owners)
            }
            return NSSet(array: owners)
        case .opaque(let any):
            return any
        }
    }
}

/// Helpers for objects of any kind given as property values.
enum DescribedValues {
    /// The managed objects in a collection a program gives a to-many relationship.
    static func objects(in value: Any?) -> [NSManagedObject] {
        switch value {
        case let set as NSSet: return set.allObjects.compactMap { $0 as? NSManagedObject }
        case let ordered as NSOrderedSet: return ordered.array.compactMap { $0 as? NSManagedObject }
        case let array as NSArray: return array.compactMap { $0 as? NSManagedObject }
        case nil: return []
        default:
            raiseException(.invalidArgumentException, "A to-many relationship holds a set, an ordered set or an array of managed objects, not \(type(of: value!)).")
        }
    }

    /// A property value as an object description lists it: related objects by ID.
    static func text(_ value: Any?) -> String {
        switch value {
        case nil: return "nil"
        case let object as NSManagedObject: return object.objectID.description
        case let set as NSSet:
            return "(\n" + set.allObjects.map { "        " + text($0) }.joined(separator: ",\n") + "\n    )"
        case let ordered as NSOrderedSet:
            return "(\n" + ordered.array.map { "        " + text($0) }.joined(separator: ",\n") + "\n    )"
        case let string as String:
            return string.contains(where: { !$0.isLetter && !$0.isNumber && $0 != "_" }) || string.isEmpty
                ? "\"" + string + "\"" : string
        default: return String(describing: value!)
        }
    }
}
