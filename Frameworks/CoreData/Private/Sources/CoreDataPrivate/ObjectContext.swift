import CoreModel

// The object context: the objects it has registered, one per row key, and
// their unsaved changes. A context reads through its source: the
// coordinator's primary store for a root context, or its parent context,
// whose own unsaved changes it then sees. Saving writes to that source.

/// How a context's work is to be scheduled; the raw values are those of
/// `NSManagedObjectContextConcurrencyType`. The Objective-C layer runs the
/// context's blocks accordingly; the context itself only records it.
public enum ConcurrencyType: UInt, Sendable {
    /// Used from whichever thread made it.
    case confinement = 0
    /// Used on a queue of its own.
    case privateQueue = 1
    /// Used on the main queue.
    case mainQueue = 2
}

/// The objects a save wrote, by what happened to them.
public struct SavedChanges {
    /// The objects inserted.
    public var inserted: [ManagedObject]
    /// The objects updated.
    public var updated: [ManagedObject]
    /// The objects deleted.
    public var deleted: [ManagedObject]

    /// Collects the objects of a save.
    public init(inserted: [ManagedObject] = [], updated: [ManagedObject] = [], deleted: [ManagedObject] = []) {
        self.inserted = inserted
        self.updated = updated
        self.deleted = deleted
    }

    /// Whether the save wrote nothing.
    public var isEmpty: Bool { inserted.isEmpty && updated.isEmpty && deleted.isEmpty }
}

/// A scratch space of managed objects: inserts, changes and deletes made
/// here stay here until saved.
public final class ObjectContext {
    /// The coordinator whose stores the context, or its root ancestor, saves to.
    public let coordinator: StoreCoordinator
    /// The context this one saves into, if it is a child.
    public let parent: ObjectContext?
    /// How the context's work is scheduled.
    public let concurrencyType: ConcurrencyType
    /// A name a program gives the context.
    public var name: String?
    /// The author a save records in the history of stores that track it.
    public var transactionAuthor: String?
    /// The bundle and process a save records in history.
    public var historySaver: (bundleID: String, processID: String) = ("", "")
    /// How a save resolves changes another context saved to the same rows first.
    public var mergePolicy: MergePolicy = .error
    /// Whether the context takes in the changes its parent (or, for a root
    /// context, any other root context of its coordinator) saves.
    public var automaticallyMergesChangesFromParent = false
    /// Whether the context should keep registered objects alive; objects are
    /// always kept here, so this is only recorded.
    public var retainsRegisteredObjects = false
    /// Called at the moments of an object's life Core Data tells objects about.
    public var lifecycleHandler: ((ManagedObject, LifecycleEvent) -> Void)?
    /// Called after each save that wrote something, with what it wrote.
    public var didSave: ((SavedChanges) -> Void)?

    /// The model of the coordinator.
    public var model: ManagedModel { coordinator.model }

    var registered: [ObjectID: ManagedObject] = [:]
    var inserted: [ManagedObject] = []
    var updated: [ManagedObject] = []
    var deleted: [ManagedObject] = []
    var pendingDeletions: [ManagedObject] = []
    var children: [WeakContext] = []

    /// Makes a context that saves to a coordinator's stores.
    public init(coordinator: StoreCoordinator, concurrencyType: ConcurrencyType = .privateQueue) {
        self.coordinator = coordinator
        self.parent = nil
        self.concurrencyType = concurrencyType
        coordinator.register(self)
    }

    /// Makes a context that saves into another context.
    public init(parent: ObjectContext, concurrencyType: ConcurrencyType = .privateQueue) {
        self.coordinator = parent.coordinator
        self.parent = parent
        self.concurrencyType = concurrencyType
        parent.children.removeAll { $0.context == nil }
        parent.children.append(WeakContext(context: self))
    }

    // MARK: State

    /// Whether any object was inserted, updated or deleted since the last save.
    public var hasChanges: Bool { !inserted.isEmpty || !updated.isEmpty || !deleted.isEmpty }
    /// The objects inserted since the last save.
    public var insertedObjects: [ManagedObject] { inserted }
    /// The objects changed since the last save.
    public var updatedObjects: [ManagedObject] { updated }
    /// The objects deleted since the last save.
    public var deletedObjects: [ManagedObject] { deleted }
    /// Every object the context has registered.
    public var registeredObjects: [ManagedObject] { Array(registered.values) }

    // MARK: Objects

    /// Inserts a new object of the named entity, its attributes set to their defaults.
    @discardableResult
    public func insert(entityNamed name: String) throws -> ManagedObject {
        guard let entity = model.entity(named: name) else {
            throw CoreDataError(code: CoreDataError.unknownEntity, message: "The model has no entity named '\(name)'.")
        }
        guard !entity.isAbstract else {
            throw CoreDataError(code: CoreDataError.abstractEntity, message: "The entity '\(name)' is abstract.")
        }
        let (key, store) = try coordinator.newRowKey(for: name)
        let object = ManagedObject(entity: entity, objectID: .temporary(entityName: name, rowKey: key), context: self, store: store)
        for property in model.properties(of: name) {
            switch property {
            case .attribute(let attribute) where attribute.kind != .undefined:
                object.attributes[attribute.name] = attribute.kind.coerce(attribute.defaultValue)
            case .relationship(let relationship):
                object.relationships[relationship.name] = relationship.isToMany ? .toMany([]) : .null
            default:
                break
            }
        }
        object.isInserted = true
        registered[key] = object
        inserted.append(object)
        lifecycleHandler?(object, .awakeFromInsert)
        return object
    }

    /// The object for an ID: the registered one, or a fault whose values are
    /// read when first used. Nil when the model has no such entity.
    public func object(with id: ManagedObjectID) -> ManagedObject? {
        if let object = registered[id.rowKey] { return object }
        guard let entity = model.entity(named: id.entityName) else { return nil }
        let object = ManagedObject(entity: entity, objectID: id, context: self,
                                   store: id.storeIdentifier.flatMap(coordinator.store(identifier:)))
        object.isFault = true
        registered[id.rowKey] = object
        return object
    }

    /// The object for an ID with its values read, or an error when it does
    /// not exist or was deleted.
    public func existingObject(with id: ManagedObjectID) throws -> ManagedObject {
        let missing = CoreDataError(code: CoreDataError.referentialIntegrity, message: "No object exists for \(id.uri).")
        guard let object = object(with: id), !object.isDeleted else { throw missing }
        do {
            try fireFault(object)
        } catch {
            forget(object)
            throw missing
        }
        return object
    }

    /// The object registered for an ID, without making one.
    public func registeredObject(for id: ManagedObjectID) -> ManagedObject? {
        registered[id.rowKey]
    }

    /// Gives objects permanent IDs now, before they are saved.
    public func obtainPermanentIDs(for objects: [ManagedObject]) throws {
        for object in objects where object.objectID.isTemporary {
            let store = object.store ?? coordinator.primaryStore
            guard let store else {
                throw CoreDataError(code: CoreDataError.general, message: "The coordinator has no persistent stores.")
            }
            object.store = store
            object.objectID = ManagedObjectID(entityName: object.entityName, storeIdentifier: store.identifier, rowKey: object.rowKey)
        }
    }

    /// Deletes an object. Its delete rules are applied when pending changes
    /// are processed, which fetching and saving do first; an object inserted
    /// since the last save goes at once.
    public func delete(_ object: ManagedObject) throws {
        guard object.context === self else {
            throw CoreDataError(code: CoreDataError.wrongContext, message: "The object belongs to another context.", object: object)
        }
        guard !object.isDeleted else { return }
        try? fireFault(object)
        lifecycleHandler?(object, .prepareForDeletion)
        let wasInserted = object.isInserted
        removeChange(object)
        object.isInserted = false
        object.isUpdated = false
        object.isDeleted = true
        if wasInserted {
            applyDeleteRules(object)
            forget(object)
        } else {
            deleted.append(object)
            pendingDeletions.append(object)
        }
    }

    /// Applies the delete rules of the objects deleted since the last call:
    /// nullify removes the object from the other side, cascade deletes the
    /// related objects, deny and no action leave them.
    public func processPendingChanges() {
        while !pendingDeletions.isEmpty {
            applyDeleteRules(pendingDeletions.removeFirst())
        }
    }

    private func applyDeleteRules(_ object: ManagedObject) {
        for relationship in model.relationships(of: object.entityName) {
            let targets = objects(forKeys: RelationshipLinks.keys(object.relationships[relationship.name] ?? .null))
            switch relationship.deleteRule {
            case .cascade:
                for target in targets {
                    unlink(object, relationship, target)
                    try? delete(target)
                }
            case .nullify:
                for target in targets { unlink(object, relationship, target) }
            case .deny, .noAction:
                break
            }
        }
    }

    // MARK: Registration

    /// The objects for row keys: registered ones, or faults.
    func objects(forKeys keys: [ObjectID]) -> [ManagedObject] {
        keys.compactMap(object(forRowKey:))
    }

    func object(forRowKey key: ObjectID) -> ManagedObject? {
        if let object = registered[key] { return object }
        guard let entity = model.entity(named: RowKey.entity(key)) else { return nil }
        let (id, store) = identity(forRowKey: key)
        let object = ManagedObject(entity: entity, objectID: id, context: self, store: store)
        object.isFault = true
        registered[key] = object
        return object
    }

    /// The ID an object read through this context's source has: the one its
    /// parent registered it under, else a permanent ID in the primary store.
    func identity(forRowKey key: ObjectID) -> (ManagedObjectID, PersistentStore?) {
        if let parent {
            if let object = parent.registered[key] { return (object.objectID, object.store) }
            return parent.identity(forRowKey: key)
        }
        let store = coordinator.primaryStore
        return (ManagedObjectID(entityName: RowKey.entity(key), storeIdentifier: store?.identifier, rowKey: key), store)
    }

    /// The registered object for a row read through the source, its values
    /// taken from the row unless it has changes of its own.
    func materialize(_ row: ModelData) -> ManagedObject? {
        if let object = registered[row.id] {
            if object.isFault {
                object.load(row, model: model)
                lifecycleHandler?(object, .awakeFromFetch)
            } else if !object.hasChanges {
                object.load(row, model: model)
            }
            return object
        }
        guard let entity = model.entity(named: row.entity.rawValue) else { return nil }
        let (id, store) = identity(forRowKey: row.id)
        let object = ManagedObject(entity: entity, objectID: id, context: self, store: store)
        object.load(row, model: model)
        registered[row.id] = object
        lifecycleHandler?(object, .awakeFromFetch)
        return object
    }

    /// Reads a fault's values from the source.
    func fireFault(_ object: ManagedObject) throws {
        guard object.isFault else { return }
        guard let row = try sourceRow(forKey: object.rowKey) else {
            throw CoreDataError(code: CoreDataError.referentialIntegrity,
                                message: "The object \(object.objectID.uri) no longer exists.", object: object)
        }
        object.load(row, model: model)
        lifecycleHandler?(object, .awakeFromFetch)
    }

    /// Forgets an object: it leaves the registry and every change list.
    func forget(_ object: ManagedObject) {
        removeChange(object)
        registered[object.rowKey] = nil
        object.context = nil
        object.owner = nil
    }

    func removeChange(_ object: ManagedObject) {
        inserted.removeAll { $0 === object }
        updated.removeAll { $0 === object }
        deleted.removeAll { $0 === object }
        pendingDeletions.removeAll { $0 === object }
    }

    /// Marks a saved object changed.
    func markUpdated(_ object: ManagedObject) {
        guard !object.isInserted, !object.isDeleted, !object.isUpdated, object.context === self else { return }
        object.isUpdated = true
        updated.append(object)
    }

    // MARK: Values

    func setValue(_ value: PropertyValue, forKey key: String, of object: ManagedObject) throws {
        guard object.context === self else {
            throw CoreDataError(code: CoreDataError.wrongContext, message: "The object belongs to another context.", object: object)
        }
        try fireFault(object)
        guard let property = model.property(named: key, in: object.entityName) else {
            throw CoreDataError(code: CoreDataError.undefinedKey,
                                message: "The entity \(object.entityName) has no property named \"\(key)\".", key: key, object: object)
        }
        switch property {
        case .attribute(let attribute):
            if attribute.kind == .undefined {
                switch value {
                case .opaque(let item): object.opaque[key] = item
                case .attribute(let item): object.opaque[key] = item
                default: throw wrongKind(key, object)
                }
                return
            }
            let newValue: AttributeValue
            switch value {
            case .attribute(let item): newValue = attribute.kind.coerce(item)
            case .opaque(nil), .object(nil): newValue = .null
            default: throw wrongKind(key, object)
            }
            if object.attributes[key] != newValue {
                object.attributes[key] = newValue
                markUpdated(object)
            }
        case .relationship(let relationship):
            let wanted: [ManagedObject]
            switch value {
            case .object(let target): wanted = target.map { [$0] } ?? []
            case .objects(let targets): wanted = targets
            case .opaque(nil), .attribute(.null): wanted = []
            default: throw wrongKind(key, object)
            }
            if !relationship.isToMany, wanted.count > 1 { throw wrongKind(key, object) }
            for target in wanted where target.context !== self {
                throw CoreDataError(code: CoreDataError.wrongContext,
                                    message: "A related object belongs to another context.", key: key, object: target)
            }
            let current = objects(forKeys: RelationshipLinks.keys(object.relationships[key] ?? .null))
            for old in current where !wanted.contains(where: { $0 === old }) { unlink(object, relationship, old) }
            for new in wanted where !current.contains(where: { $0 === new }) { link(object, relationship, new) }
        }
    }

    func link(_ object: ManagedObject, key: String, _ targets: [ManagedObject], adding: Bool) throws {
        try fireFault(object)
        guard let relationship = model.property(named: key, in: object.entityName)?.relationship else {
            throw CoreDataError(code: CoreDataError.undefinedKey,
                                message: "The entity \(object.entityName) has no relationship named \"\(key)\".", key: key, object: object)
        }
        for target in targets {
            guard target.context === self else {
                throw CoreDataError(code: CoreDataError.wrongContext, message: "A related object belongs to another context.", object: target)
            }
            if adding { link(object, relationship, target) } else { unlink(object, relationship, target) }
        }
    }

    private func wrongKind(_ key: String, _ object: ManagedObject) -> CoreDataError {
        CoreDataError(code: CoreDataError.wrongValueKind, message: "The value given for \"\(key)\" is not of a kind it can hold.",
                      key: key, object: object)
    }

    /// Connects two objects through a relationship and its inverse; a to-one
    /// side first lets go of the object it held.
    func link(_ object: ManagedObject, _ relationship: ModelRelationship, _ target: ManagedObject) {
        try? fireFault(target)
        if !relationship.isToMany {
            for old in objects(forKeys: RelationshipLinks.keys(object.relationships[relationship.name] ?? .null)) where old !== target {
                unlink(object, relationship, old)
            }
        }
        add(target.rowKey, to: object, relationship.name, toMany: relationship.isToMany)
        guard let inverse = inverse(of: relationship, on: target) else { return }
        if !inverse.isToMany {
            for previous in objects(forKeys: RelationshipLinks.keys(target.relationships[inverse.name] ?? .null)) where previous !== object {
                unlink(target, inverse, previous)
            }
        }
        add(object.rowKey, to: target, inverse.name, toMany: inverse.isToMany)
    }

    /// Disconnects two objects through a relationship and its inverse.
    func unlink(_ object: ManagedObject, _ relationship: ModelRelationship, _ target: ManagedObject) {
        remove(target.rowKey, from: object, relationship.name)
        if let inverse = inverse(of: relationship, on: target) {
            try? fireFault(target)
            remove(object.rowKey, from: target, inverse.name)
        }
    }

    private func inverse(of relationship: ModelRelationship, on target: ManagedObject) -> ModelRelationship? {
        relationship.inverseName.flatMap { model.property(named: $0, in: target.entityName)?.relationship }
    }

    private func add(_ key: ObjectID, to object: ManagedObject, _ name: String, toMany: Bool) {
        if toMany {
            var keys = RelationshipLinks.keys(object.relationships[name] ?? .null)
            guard !keys.contains(key) else { return }
            keys.append(key)
            object.relationships[name] = .toMany(keys)
        } else {
            guard object.relationships[name] != .toOne(key) else { return }
            object.relationships[name] = .toOne(key)
        }
        markUpdated(object)
    }

    private func remove(_ key: ObjectID, from object: ManagedObject, _ name: String) {
        switch object.relationships[name] {
        case .toOne(let current)? where current == key:
            object.relationships[name] = .null
        case .toMany(let keys)? where keys.contains(key):
            object.relationships[name] = .toMany(keys.filter { $0 != key })
        default:
            return
        }
        markUpdated(object)
    }
}
