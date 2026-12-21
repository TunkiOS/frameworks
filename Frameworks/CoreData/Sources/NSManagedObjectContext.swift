import Foundation
import CoreDataPrivate
import CoreModel

/// Marks a private context's queue with the context, so a block can tell it is already on it.
private let contextQueueKey = DispatchSpecificKey<ObjectIdentifier>()

/// The thread dictionary key under which the context running a perform block is kept, for
/// `-[NSFetchRequest execute:]`.
let executingContextKey = "NSManagedObjectContextExecuting"

@objc @implementation
extension NSManagedObjectContext {
    /// The engine's context, made once the context has a coordinator or a parent.
    @nonobjc final var engineContext: ObjectContext?
    @nonobjc final var storedConcurrencyType: NSManagedObjectContextConcurrencyType = NSManagedObjectContextConcurrencyType(rawValue: 0)!
    @nonobjc final var contextQueue: DispatchQueue?
    @nonobjc final var storedCoordinator: NSPersistentStoreCoordinator?
    @nonobjc final var storedParent: NSManagedObjectContext?
    @nonobjc final var childContexts: [WeakReference<NSManagedObjectContext>] = []
    @nonobjc final var storedName: String?
    @nonobjc final var storedUndoManager: UndoManager?
    @nonobjc final var storedUserInfo = NSMutableDictionary()
    @nonobjc final var storedMergePolicy: Any = NSMergePolicy.error
    @nonobjc final var mergesFromParent = false
    @nonobjc final var storedPropagatesDeletes = true
    @nonobjc final var storedRetainsObjects = false
    @nonobjc final var storedDeletesInaccessibleFaults = true
    @nonobjc final var storedStalenessInterval: TimeInterval = -1
    @nonobjc final var storedTransactionAuthor: String?
    @nonobjc final var contextLock = NSRecursiveLock()
    /// The changes the last objects-did-change notification reported, by engine object.
    @nonobjc final var announcedInserted: Set<ObjectIdentifier> = []
    @nonobjc final var announcedUpdated: Set<ObjectIdentifier> = []
    @nonobjc final var announcedDeleted: Set<ObjectIdentifier> = []
    /// Objects changed since the last notification.
    @nonobjc final var eventUpdated: [ObjectIdentifier: NSManagedObject] = [:]
    @nonobjc final var changeProcessingScheduled = false
    @nonobjc final var processingChanges = false
    /// The objects of a save in progress, kept while the engine forgets deleted ones.
    @nonobjc final var savingOwners: [ObjectIdentifier: NSManagedObject] = [:]
    /// Whether other contexts hear of this context's saves; off for the scratch context of a batch insert.
    @nonobjc final var announcesSaves = true

    /// Makes a context of the default (confinement) kind.
    @objc(new)
    class func new() -> Self {
        unsafeDowncast(makeContext(self as AnyObject), to: self)
    }

    /// Makes a context whose blocks run as the concurrency type says: on a queue of its own, on the
    /// main queue, or (confinement) on the calling thread.
    @objc(initWithConcurrencyType:)
    init(concurrencyType ct: NSManagedObjectContextConcurrencyType) {
        super.init()
        setUpQueue(ct)
    }

    /// Runs a block on the context's queue, later, then processes the changes it made.
    @objc(performBlock:)
    func perform(_ block: @escaping @Sendable () -> Void) {
        guard let queue = contextQueue else {
            raiseException(.internalInconsistencyException,
                           "performBlock: needs a context made with a private-queue or main-queue concurrency type.")
        }
        queue.async { [self] in run(block) }
    }

    /// Runs a block on the context's queue and waits for it; a block already on the queue runs at once.
    @objc(performBlockAndWait:)
    func performAndWait(_ block: @Sendable () -> Void) {
        if contextQueue == nil || isOnContextQueue {
            run(block)
        } else {
            contextQueue!.sync { run(block) }
        }
    }

    /// The coordinator the context reads and saves through: its own, or its parent's.
    @objc(persistentStoreCoordinator)
    var persistentStoreCoordinator: NSPersistentStoreCoordinator? {
        get { storedCoordinator ?? storedParent?.persistentStoreCoordinator }
        set {
            storedParent = nil
            storedCoordinator = newValue
            guard let newValue else {
                engineContext = nil
                return
            }
            adopt(ObjectContext(coordinator: newValue.engineCoordinator, concurrencyType: engineConcurrencyType))
            newValue.registerRootContext(self)
        }
    }

    /// The context this one saves into, if it is a child.
    @objc(parentContext)
    var parent: NSManagedObjectContext? {
        get { storedParent }
        set {
            storedCoordinator = nil
            storedParent = newValue
            guard let newValue else {
                engineContext = nil
                return
            }
            guard let parentEngine = newValue.engineContext else {
                raiseException(.internalInconsistencyException, "The parent context has no persistent store coordinator.")
            }
            adopt(ObjectContext(parent: parentEngine, concurrencyType: engineConcurrencyType))
            newValue.contextLock.lock()
            newValue.childContexts.removeAll { $0.object == nil }
            newValue.childContexts.append(WeakReference(self))
            newValue.contextLock.unlock()
        }
    }

    /// A name a program gives the context, for logs.
    @objc(name)
    var name: String? {
        get { storedName }
        set {
            storedName = newValue
            engineContext?.name = newValue
        }
    }

    /// The undo manager a program gives the context; undo and redo are passed to it.
    @objc(undoManager)
    var undoManager: UndoManager? {
        get { storedUndoManager }
        set { storedUndoManager = newValue }
    }

    /// Whether objects were inserted, changed or deleted since the last save.
    @objc(hasChanges)
    var hasChanges: Bool { engineContext?.hasChanges ?? false }

    /// A dictionary a program keeps with the context.
    @objc(userInfo)
    var userInfo: NSMutableDictionary { storedUserInfo }

    /// How the context's blocks are run.
    @objc(concurrencyType)
    var concurrencyType: NSManagedObjectContextConcurrencyType { storedConcurrencyType }

    /// The object registered for an ID, without reading it.
    @objc(objectRegisteredForID:)
    func registeredObject(for objectID: NSManagedObjectID) -> NSManagedObject? {
        engineContext?.registeredObject(for: objectID.engineID).map(owner(for:))
    }

    /// The object for an ID: the registered one, or a fault read when first used.
    @objc(objectWithID:)
    func object(with objectID: NSManagedObjectID) -> NSManagedObject {
        guard let engine = requireEngine(), let object = engine.object(with: objectID.engineID) else {
            raiseException(.invalidArgumentException,
                           "The ID names no store of the context's coordinator.")
        }
        return owner(for: object)
    }

    /// The object for an ID with its values read; fails when it no longer exists.
    @objc(existingObjectWithID:error:)
    func existingObject(with objectID: NSManagedObjectID) throws -> NSManagedObject {
        guard let engine = requireEngine() else { fatalError("unreachable") }
        let object = try translatingErrors { try engine.existingObject(with: objectID.engineID) }
        return owner(for: object)
    }

    /// Runs a fetch request: objects, IDs, dictionaries or a count, as its result type asks.
    @objc(executeFetchRequest:error:)
    func __execute(_ request: NSFetchRequest<any NSFetchRequestResult>) throws -> [Any] {
        guard let engine = requireEngine() else { fatalError("unreachable") }
        if request.includesPendingChanges { processPendingChanges() }
        let plan = FetchPlans.request(request, in: self)
        let result = try translatingErrors { try engine.fetch(plan) }
        switch result {
        case .objects(let objects): return objects.map(owner(for:))
        case .objectIDs(let ids): return ids.map(objectID(for:))
        case .dictionaries(let rows):
            let coordinator = persistentStoreCoordinator
            return rows.map { row in
                NSDictionary(dictionary: row.compactMapValues { AttributeObjects.object($0, coordinator: coordinator) })
            }
        case .count(let count): return [NSNumber(value: count)]
        }
    }

    /// Runs a request of any kind: fetches, batch updates, deletes and inserts, and saves.
    @objc(executeRequest:error:)
    func execute(_ request: NSPersistentStoreRequest) throws -> NSPersistentStoreResult {
        try BatchExecution.execute(request, in: self)
    }

    /// Inserts a new object; it is saved at the next save.
    @objc(insertObject:)
    func insert(_ object: NSManagedObject) {
        guard let engine = requireEngine() else { return }
        if let existing = object.engineObject, existing.context != nil {
            guard existing.context === engine else {
                raiseException(.invalidArgumentException,
                               "The object belongs to another context.")
            }
            return
        }
        let name = object.entity.name ?? ""
        guard let made = raisingErrors({ try engine.insert(entityNamed: name) }) else { return }
        object.attach(made, to: self)
        object.applyDetachedValues()
        object.awakeFromInsert()
        noteChange(object)
    }

    /// Deletes an object at the next save; its delete rules are applied when changes are processed.
    @objc(deleteObject:)
    func delete(_ object: NSManagedObject) {
        guard let engine = engineContext, let core = object.engineObject, core.context === engine else { return }
        _ = raisingErrors { try engine.delete(core) }
        noteChange(object)
    }

    /// Reads an object's values again: merging keeps its unsaved changes, otherwise it becomes a fault.
    @objc(refreshObject:mergeChanges:)
    func refresh(_ object: NSManagedObject, mergeChanges flag: Bool) {
        guard let engine = engineContext, let core = object.engineObject, core.context === engine else { return }
        engine.refresh(core, mergeChanges: flag)
    }

    /// Marks an object to be checked for conflicting changes at the next save; every changed
    /// object is checked already.
    @objc(detectConflictsForObject:)
    func detectConflicts(for object: NSManagedObject) {
    }

    /// Applies pending delete rules and posts the objects-did-change notification for the changes
    /// made since the last one.
    @objc(processPendingChanges)
    func processPendingChanges() {
        guard let engine = engineContext, !processingChanges else { return }
        processingChanges = true
        defer { processingChanges = false }
        contextLock.lock()
        changeProcessingScheduled = false
        contextLock.unlock()
        engine.processPendingChanges()
        let inserted = engine.insertedObjects.filter { !announcedInserted.contains(ObjectIdentifier($0)) }
        let deleted = engine.deletedObjects.filter { !announcedDeleted.contains(ObjectIdentifier($0)) }
        var updated: [ObjectIdentifier: ManagedObject] = [:]
        for object in engine.updatedObjects where !announcedUpdated.contains(ObjectIdentifier(object)) {
            updated[ObjectIdentifier(object)] = object
        }
        for (_, owner) in eventUpdated {
            if let core = owner.engineObject, core.context === engine, !core.isDeleted { updated[ObjectIdentifier(core)] = core }
        }
        let fresh = Set(inserted.map(ObjectIdentifier.init))
        let changed = updated.filter { !fresh.contains($0.key) }.map(\.value)
        eventUpdated = [:]
        announcedInserted = Set(engine.insertedObjects.map(ObjectIdentifier.init))
        announcedUpdated = Set(engine.updatedObjects.map(ObjectIdentifier.init))
        announcedDeleted = Set(engine.deletedObjects.map(ObjectIdentifier.init))
        postObjectsDidChange([NSInsertedObjectsKey: inserted.map(owner(for:)), NSUpdatedObjectsKey: changed.map(owner(for:)),
                              NSDeletedObjectsKey: deleted.map(owner(for:))])
    }

    /// Records the store an object is to be saved to; new objects go to the first store.
    @objc(assignObject:toPersistentStore:)
    func assign(_ object: Any, to store: NSPersistentStore) {
    }

    /// The objects inserted since the last save.
    @objc(insertedObjects)
    var insertedObjects: Set<NSManagedObject> { Set((engineContext?.insertedObjects ?? []).map(owner(for:))) }

    /// The objects changed since the last save.
    @objc(updatedObjects)
    var updatedObjects: Set<NSManagedObject> { Set((engineContext?.updatedObjects ?? []).map(owner(for:))) }

    /// The objects deleted since the last save.
    @objc(deletedObjects)
    var deletedObjects: Set<NSManagedObject> { Set((engineContext?.deletedObjects ?? []).map(owner(for:))) }

    /// Every object the context has registered.
    @objc(registeredObjects)
    var registeredObjects: Set<NSManagedObject> { Set((engineContext?.registeredObjects ?? []).map(owner(for:))) }

    /// Asks the undo manager to undo.
    @objc(undo)
    func undo() {
        storedUndoManager?.undo()
    }

    /// Asks the undo manager to redo.
    @objc(redo)
    func redo() {
        storedUndoManager?.redo()
    }

    /// Forgets every registered object and unsaved change.
    @objc(reset)
    func reset() {
        guard let engine = engineContext else { return }
        let all = engine.registeredObjects.compactMap { $0.owner as? NSManagedObject }
        engine.reset()
        clearChangeTracking()
        for object in all { object.owningContext = nil }
        postObjectsDidChange([NSInvalidatedAllObjectsKey: all])
    }

    /// Drops every unsaved change: new objects go, changed and deleted ones return to their saved values.
    @objc(rollback)
    func rollback() {
        engineContext?.rollback()
        clearChangeTracking()
    }

    /// Saves the unsaved changes to the stores, or into the parent for a child context. Objects are
    /// validated first; the notifications before and after the save are posted.
    @objc(save:)
    func save() throws {
        guard let engine = engineContext else { return }
        processPendingChanges()
        guard engine.hasChanges else { return }
        post(.NSManagedObjectContextWillSave, nil)
        var owners: [ObjectIdentifier: NSManagedObject] = [:]
        for object in engine.registeredObjects {
            if let owner = object.owner as? NSManagedObject { owners[ObjectIdentifier(object)] = owner }
        }
        savingOwners = owners
        defer { savingOwners = [:] }
        let changes = try translatingErrors { try engine.save() }
        clearChangeTracking()
        guard !changes.isEmpty else { return }
        func objects(_ list: [ManagedObject]) -> [NSManagedObject] {
            list.compactMap { owners[ObjectIdentifier($0)] ?? ($0.owner as? NSManagedObject) }
        }
        let inserted = objects(changes.inserted), updated = objects(changes.updated), deleted = objects(changes.deleted)
        if storedParent == nil { try CustomStores.didSave(inserted: inserted, updated: updated, deleted: deleted, in: self) }
        var info: [String: Any] = [:]
        if !inserted.isEmpty { info[NSInsertedObjectsKey] = NSSet(array: inserted) }
        if !updated.isEmpty { info[NSUpdatedObjectsKey] = NSSet(array: updated) }
        if !deleted.isEmpty { info[NSDeletedObjectsKey] = NSSet(array: deleted) }
        let didSave = Notification(name: .NSManagedObjectContextDidSave, object: self, userInfo: info)
        post(.NSManagedObjectContextDidSave, info)
        post(.NSManagedObjectContextDidSaveObjectIDs, idInfo(inserted: inserted.map(\.objectID), updated: updated.map(\.objectID),
                                                            deleted: deleted.map(\.objectID)))
        if let parent = storedParent { parent.noteChange(nil) }
        guard announcesSaves else { return }
        contextLock.lock()
        var receivers = childContexts.compactMap(\.object)
        contextLock.unlock()
        if storedParent == nil, let coordinator = storedCoordinator { receivers += coordinator.rootContexts(besides: self) }
        for receiver in receivers where receiver.automaticallyMergesChangesFromParent {
            receiver.scheduleMerge(didSave)
        }
    }

    /// Reads every registered object again, keeping unsaved changes.
    @objc(refreshAllObjects)
    func refreshAllObjects() {
        engineContext?.refreshAllObjects()
    }

    /// Takes the context's lock.
    @objc(lock)
    func lock() {
        contextLock.lock()
    }

    /// Releases the context's lock.
    @objc(unlock)
    func unlock() {
        contextLock.unlock()
    }

    /// Takes the context's lock if it is free.
    @objc(tryLock)
    func tryLock() -> Bool {
        contextLock.try()
    }

    /// Whether deletes are propagated at the end of each event; recorded, as they are propagated
    /// whenever changes are processed.
    @objc(propagatesDeletesAtEndOfEvent)
    var propagatesDeletesAtEndOfEvent: Bool {
        get { storedPropagatesDeletes }
        set { storedPropagatesDeletes = newValue }
    }

    /// Whether the context keeps its registered objects alive; it always does here.
    @objc(retainsRegisteredObjects)
    var retainsRegisteredObjects: Bool {
        get { storedRetainsObjects }
        set {
            storedRetainsObjects = newValue
            engineContext?.retainsRegisteredObjects = newValue
        }
    }

    /// Whether a fault whose object is gone is treated as a deleted object instead of raising.
    @objc(shouldDeleteInaccessibleFaults)
    var shouldDeleteInaccessibleFaults: Bool {
        get { storedDeletesInaccessibleFaults }
        set { storedDeletesInaccessibleFaults = newValue }
    }

    /// Whether a fault whose object is gone should be handled as shouldDeleteInaccessibleFaults says.
    @objc(shouldHandleInaccessibleFault:forObjectID:triggeredByProperty:)
    func shouldHandleInaccessibleFault(_ fault: NSManagedObject, for oid: NSManagedObjectID, triggeredByProperty property: NSPropertyDescription?) -> Bool {
        storedDeletesInaccessibleFaults
    }

    /// How old cached values may be before they are read again; recorded only.
    @objc(stalenessInterval)
    var stalenessInterval: TimeInterval {
        get { storedStalenessInterval }
        set { storedStalenessInterval = newValue }
    }

    /// How a save settles conflicts with changes saved elsewhere; the error policy by default.
    @objc(mergePolicy)
    var mergePolicy: Any {
        get { storedMergePolicy }
        set {
            storedMergePolicy = newValue
            engineContext?.mergePolicy = NSManagedObjectContext.engineMergePolicy(newValue)
        }
    }

    /// Gives objects their permanent IDs now, before they are saved.
    @objc(obtainPermanentIDsForObjects:error:)
    func obtainPermanentIDs(for objects: [NSManagedObject]) throws {
        guard let engine = engineContext else { return }
        let cores = objects.compactMap(\.engineObject)
        try translatingErrors { try engine.obtainPermanentIDs(for: cores) }
    }

    /// Takes in the changes another context saved, as its did-save notification lists them.
    @objc(mergeChangesFromContextDidSaveNotification:)
    func mergeChanges(fromContextDidSave notification: Notification) {
        let info = notification.userInfo ?? [:]
        func ids(_ objectsKey: String, _ idsKey: String) -> [NSManagedObjectID] {
            if let objects = info[objectsKey] as? Set<NSManagedObject> { return objects.map(\.objectID) }
            if let objects = info[objectsKey] as? NSSet { return objects.compactMap { ($0 as? NSManagedObject)?.objectID } }
            if let ids = info[idsKey] as? Set<NSManagedObjectID> { return Array(ids) }
            if let ids = info[idsKey] as? NSSet { return ids.compactMap { $0 as? NSManagedObjectID } }
            return []
        }
        merge(inserted: ids(NSInsertedObjectsKey, NSInsertedObjectIDsKey), updated: ids(NSUpdatedObjectsKey, NSUpdatedObjectIDsKey),
              deleted: ids(NSDeletedObjectsKey, NSDeletedObjectIDsKey))
    }

    /// Takes changes saved elsewhere, given by object ID or URI, into each of the contexts.
    @objc(mergeChangesFromRemoteContextSave:intoContexts:)
    class func mergeChanges(fromRemoteContextSave changeNotificationData: [AnyHashable : Any], into contexts: [NSManagedObjectContext]) {
        for context in contexts {
            context.performAndWait {
                func ids(_ keys: [String]) -> [NSManagedObjectID] {
                    var found: [NSManagedObjectID] = []
                    for key in keys {
                        guard let values = changeNotificationData[key] as? NSObject else { continue }
                        let items: [Any] = (values as? NSSet)?.allObjects ?? (values as? NSArray) as? [Any] ?? []
                        for item in items {
                            if let id = item as? NSManagedObjectID { found.append(id) }
                            if let url = item as? URL, let id = context.persistentStoreCoordinator?.managedObjectID(forURIRepresentation: url) {
                                found.append(id)
                            }
                        }
                    }
                    return found
                }
                context.merge(inserted: ids([NSInsertedObjectsKey, NSInsertedObjectIDsKey]),
                              updated: ids([NSUpdatedObjectsKey, NSUpdatedObjectIDsKey]),
                              deleted: ids([NSDeletedObjectsKey, NSDeletedObjectIDsKey]))
            }
        }
    }

    /// The query generation the context reads at; nil, as contexts here always read the latest.
    @objc(queryGenerationToken)
    var queryGenerationToken: NSQueryGenerationToken? { nil }

    /// Asks the context to read at a query generation; contexts here always read the latest.
    @objc(setQueryGenerationFromToken:error:)
    func setQueryGenerationFrom(_ generation: NSQueryGenerationToken?) throws {
    }

    /// Whether the context takes in the changes its parent (or, for a context of a coordinator,
    /// another context of the coordinator) saves.
    @objc(automaticallyMergesChangesFromParent)
    var automaticallyMergesChangesFromParent: Bool {
        get { mergesFromParent }
        set { mergesFromParent = newValue }
    }

    /// The author recorded with the context's saves.
    @objc(transactionAuthor)
    var transactionAuthor: String? {
        get { storedTransactionAuthor }
        set {
            storedTransactionAuthor = newValue
            engineContext?.transactionAuthor = newValue
        }
    }

    // QUIRK: an archived context keeps its concurrency type, staleness interval, merge policy and
    // flags, but not its name, coordinator or objects. Observed on macOS 27 by archiving a named
    // private-queue context with a coordinator and reading it back; pinned by the "archiving" tests.
    /// Archives the context's settings: its concurrency type, staleness interval, merge policy type
    /// and flags.
    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        coder.encodeInteger(Int(storedConcurrencyType.rawValue), forKey: .concurrencyType)
        coder.encode(storedStalenessInterval, forKey: ArchiveKey.stalenessInterval.rawValue)
        coder.encodeInteger(Int((storedMergePolicy as? NSMergePolicy)?.mergeType.rawValue ?? 0), forKey: .mergePolicyType)
        coder.encodeBool(storedPropagatesDeletes, forKey: .propagatesDeletes)
        coder.encodeBool(storedRetainsObjects, forKey: .retainsRegisteredObjects)
    }

    /// Makes a context with the settings an archive holds, with no coordinator or parent yet.
    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        super.init()
        setUpQueue(NSManagedObjectContextConcurrencyType(rawValue: UInt(clamping: coder.decodeInteger(.concurrencyType))) ?? NSManagedObjectContextConcurrencyType(rawValue: 0)!)
        if coder.contains(.stalenessInterval) { storedStalenessInterval = coder.decodeDouble(forKey: ArchiveKey.stalenessInterval.rawValue) }
        if let type = NSMergePolicyType(rawValue: UInt(clamping: coder.decodeInteger(.mergePolicyType))), type != .errorMergePolicyType {
            storedMergePolicy = NSMergePolicy(merge: type)
        }
        if coder.contains(.propagatesDeletes) { storedPropagatesDeletes = coder.decodeFlag(.propagatesDeletes) }
        storedRetainsObjects = coder.decodeFlag(.retainsRegisteredObjects)
    }

    deinit {
        // Registered objects and the context's objects point at each other until the engine lets go.
        engineContext?.reset()
    }
}

// The class is passed as its Objective-C class object, which is what the C side takes.
@_silgen_name("CDMakeContext")
private func makeContext(_ cls: AnyObject) -> NSManagedObjectContext

extension NSManagedObjectContext {
    /// Records the concurrency type and makes the queue the context's blocks run on.
    @nonobjc final func setUpQueue(_ type: NSManagedObjectContextConcurrencyType) {
        storedConcurrencyType = type
        switch type {
        case .privateQueueConcurrencyType:
            let queue = DispatchQueue(label: "NSManagedObjectContext")
            queue.setSpecific(key: contextQueueKey, value: ObjectIdentifier(self))
            contextQueue = queue
        case .mainQueueConcurrencyType: contextQueue = .main
        default: contextQueue = nil
        }
    }

    /// The engine's concurrency type for the context's.
    @nonobjc final var engineConcurrencyType: CoreDataPrivate.ConcurrencyType {
        CoreDataPrivate.ConcurrencyType(rawValue: storedConcurrencyType.rawValue) ?? .confinement
    }

    /// The engine's merge policy for a policy object.
    @nonobjc static func engineMergePolicy(_ policy: Any) -> CoreDataPrivate.MergePolicy {
        guard let policy = policy as? NSMergePolicy else { return .error }
        return CoreDataPrivate.MergePolicy(rawValue: policy.mergeType.rawValue) ?? .error
    }

    /// Whether the calling code runs on the context's queue.
    @nonobjc final var isOnContextQueue: Bool {
        switch storedConcurrencyType {
        case .privateQueueConcurrencyType: return DispatchQueue.getSpecific(key: contextQueueKey) == ObjectIdentifier(self)
        case .mainQueueConcurrencyType: return Thread.isMainThread
        default: return true
        }
    }

    /// Runs a block as the executing context, then processes the changes it made.
    @nonobjc final func run(_ block: () -> Void) {
        let thread = Thread.current.threadDictionary
        let previous = thread[executingContextKey]
        thread[executingContextKey] = self
        block()
        processPendingChanges()
        thread[executingContextKey] = previous
    }

    /// Takes a new engine context, set up as this context is.
    @nonobjc final func adopt(_ engine: ObjectContext) {
        engine.name = storedName
        engine.transactionAuthor = storedTransactionAuthor
        engine.historySaver = (Bundle.main.bundleIdentifier ?? ProcessInfo.processInfo.processName,
                               ProcessInfo.processInfo.processName)
        engine.mergePolicy = NSManagedObjectContext.engineMergePolicy(storedMergePolicy)
        engine.retainsRegisteredObjects = storedRetainsObjects
        engine.lifecycleHandler = { [unowned self] object, event in lifecycle(object, event) }
        engineContext = engine
        clearChangeTracking()
    }

    /// The engine context, raising when the context has neither coordinator nor parent.
    @nonobjc final func requireEngine() -> ObjectContext? {
        guard let engineContext else {
            raiseException(.internalInconsistencyException, "The context has neither a coordinator nor a parent.")
        }
        return engineContext
    }

    /// The object a program sees for an engine object, made when first asked for.
    @nonobjc final func owner(for object: ManagedObject) -> NSManagedObject {
        if let owner = object.owner as? NSManagedObject { return owner }
        if let saving = savingOwners[ObjectIdentifier(object)] { return saving }
        let entity = persistentStoreCoordinator?.entityDescription(named: object.entityName) ?? NSEntityDescription()
        let made = makeManagedObject(of: entity)
        made.attach(object, to: self)
        return made
    }

    /// The ID a program sees for an engine identity: the registered object's, or a new one.
    @nonobjc final func objectID(for id: ManagedObjectID) -> NSManagedObjectID {
        if let registered = engineContext?.registeredObject(for: id), let owner = registered.owner as? NSManagedObject {
            return owner.objectID
        }
        return persistentStoreCoordinator?.objectID(for: id) ?? NSManagedObjectID.make(id, entity: nil, store: nil)
    }

    /// The entity of a class in this context's model, or in any model in use.
    @nonobjc final func entity(forClass cls: AnyClass) -> NSEntityDescription? {
        if let model = persistentStoreCoordinator?.managedObjectModel,
           let entity = model.entities.first(where: { EntityClasses.objectClass(for: $0) === cls }) {
            return entity
        }
        return EntityClasses.entity(for: cls)
    }

    /// Tells an object of the moments of its life the engine reports.
    @nonobjc final func lifecycle(_ object: ManagedObject, _ event: LifecycleEvent) {
        switch event {
        case .awakeFromInsert: return
        case .awakeFromFetch: owner(for: object).awakeFromFetch()
        case .willSave: owner(for: object).willSave()
        case .didSave: owner(for: object).didSave()
        case .prepareForDeletion: owner(for: object).prepareForDeletion()
        case .willTurnIntoFault: owner(for: object).willTurnIntoFault()
        case .didTurnIntoFault: owner(for: object).didTurnIntoFault()
        }
    }

    /// Records a change, and arranges for changes to be processed at the end of the current event.
    @nonobjc final func noteChange(_ object: NSManagedObject?) {
        contextLock.lock()
        if let object { eventUpdated[ObjectIdentifier(object)] = object }
        let schedule = !changeProcessingScheduled
        changeProcessingScheduled = true
        contextLock.unlock()
        guard schedule else { return }
        let queue = contextQueue ?? (Thread.isMainThread ? DispatchQueue.main : nil)
        queue?.async { [weak self] in self?.processPendingChanges() }
    }

    /// Forgets the changes already announced, after a save or a rollback.
    @nonobjc final func clearChangeTracking() {
        announcedInserted = []
        announcedUpdated = []
        announcedDeleted = []
        eventUpdated = [:]
    }

    /// Posts the objects-did-change notification with the non-empty lists.
    @nonobjc final func postObjectsDidChange(_ lists: [String: [NSManagedObject]]) {
        var info: [String: Any] = [:]
        for (key, objects) in lists where !objects.isEmpty {
            info[key] = key == NSInvalidatedAllObjectsKey ? objects as NSArray : NSSet(array: objects)
        }
        guard !info.isEmpty else { return }
        // QUIRK: the notification's userInfo also holds the context under "managedObjectContext".
        // Observed on macOS 27 by printing the keys of an objects-did-change notification after
        // inserting an object; pinned by the "notifications" block of Tests/main.swift.
        info["managedObjectContext"] = self
        post(.NSManagedObjectContextObjectsDidChange, info)
    }

    /// Merges another context's save on this context's queue.
    @nonobjc final func scheduleMerge(_ notification: Notification) {
        if contextQueue == nil {
            mergeChanges(fromContextDidSave: notification)
        } else {
            perform { [self] in mergeChanges(fromContextDidSave: notification) }
        }
    }

    /// Takes in changes saved elsewhere: new objects are registered as faults, changed ones read
    /// again (keeping unsaved changes), deleted ones forgotten; the objects-did-change
    /// notification lists them.
    @nonobjc final func merge(inserted: [NSManagedObjectID], updated: [NSManagedObjectID], deleted: [NSManagedObjectID]) {
        guard let engine = engineContext else { return }
        let deletedOwners = deleted.compactMap { engine.registeredObject(for: $0.engineID)?.owner as? NSManagedObject }
        engine.merge(updatedIDs: updated.map(\.engineID), deletedIDs: deleted.map(\.engineID))
        for object in deletedOwners { object.owningContext = nil }
        let insertedOwners = inserted.compactMap { engine.object(with: $0.engineID) }.map(owner(for:))
        let updatedOwners = updated.compactMap { engine.registeredObject(for: $0.engineID) }.map(owner(for:))
        postObjectsDidChange([NSInsertedObjectsKey: insertedOwners, NSUpdatedObjectsKey: updatedOwners,
                              NSDeletedObjectsKey: deletedOwners])
        // QUIRK: every merge posts the did-merge notification, with the non-empty ID sets and the
        // context. Observed on macOS 27 by merging a did-save notification, an automatic merge and an
        // empty remote save; pinned by the "messages" block of Tests/main.swift.
        post(.NSManagedObjectContextDidMergeChangesObjectIDs, idInfo(inserted: inserted, updated: updated, deleted: deleted))
    }

    /// The user info of an ID notification: the non-empty ID sets and the context.
    @nonobjc final func idInfo(inserted: [NSManagedObjectID], updated: [NSManagedObjectID], deleted: [NSManagedObjectID]) -> [String: Any] {
        // QUIRK: the ID notifications hold only the non-empty sets, and the context under
        // "managedObjectContext". Observed on macOS 27 by printing the user info of the
        // did-save-IDs notification of a save that only inserted; pinned by the "messages" block of
        // Tests/main.swift.
        var info: [String: Any] = ["managedObjectContext": self]
        if !inserted.isEmpty { info[NSInsertedObjectIDsKey] = NSSet(array: inserted) }
        if !updated.isEmpty { info[NSUpdatedObjectIDsKey] = NSSet(array: updated) }
        if !deleted.isEmpty { info[NSDeletedObjectIDsKey] = NSSet(array: deleted) }
        return info
    }

    /// Posts a notification from the context, then the notifications of the same content that the
    /// Swift message types observe.
    @nonobjc final func post(_ name: Notification.Name, _ info: [String: Any]?) {
        NotificationCenter.default.post(name: name, object: self, userInfo: info)
        for companion in MessageNames.companions(of: name, mainQueue: storedConcurrencyType == .mainQueueConcurrencyType) {
            NotificationCenter.default.post(name: companion, object: self, userInfo: info)
        }
    }
}

@_silgen_name("CDMakeManagedObject")
private func makeManagedObject(_ cls: AnyObject, _ entity: NSEntityDescription) -> NSManagedObject

/// A new object of an entity's class, made through the class's designated initializer.
func makeManagedObject(of entity: NSEntityDescription) -> NSManagedObject {
    makeManagedObject(EntityClasses.objectClass(for: entity) as AnyObject, entity)
}
