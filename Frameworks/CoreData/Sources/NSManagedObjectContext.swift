import Foundation

@objc @implementation
extension NSManagedObjectContext {
    @objc(new)
    class func new() -> Self {
        fatalError("not implemented")
    }

    @objc(initWithConcurrencyType:)
    init(concurrencyType ct: NSManagedObjectContextConcurrencyType) {
        fatalError("not implemented")
    }

    @objc(performBlock:)
    func perform(_ block: @escaping @Sendable () -> Void) {
        fatalError("not implemented")
    }

    @objc(performBlockAndWait:)
    func performAndWait(_ block: @Sendable () -> Void) {
        fatalError("not implemented")
    }

    @objc(persistentStoreCoordinator)
    var persistentStoreCoordinator: NSPersistentStoreCoordinator? {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(parentContext)
    var parent: NSManagedObjectContext? {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(name)
    var name: String? {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(undoManager)
    var undoManager: UndoManager? {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(hasChanges)
    var hasChanges: Bool { fatalError("not implemented") }

    @objc(userInfo)
    var userInfo: NSMutableDictionary { fatalError("not implemented") }

    @objc(concurrencyType)
    var concurrencyType: NSManagedObjectContextConcurrencyType { fatalError("not implemented") }

    @objc(objectRegisteredForID:)
    func registeredObject(for objectID: NSManagedObjectID) -> NSManagedObject? {
        fatalError("not implemented")
    }

    @objc(objectWithID:)
    func object(with objectID: NSManagedObjectID) -> NSManagedObject {
        fatalError("not implemented")
    }

    @objc(existingObjectWithID:error:)
    func existingObject(with objectID: NSManagedObjectID) throws -> NSManagedObject {
        fatalError("not implemented")
    }

    @objc(executeFetchRequest:error:)
    func __execute(_ request: NSFetchRequest<any NSFetchRequestResult>) throws -> [Any] {
        fatalError("not implemented")
    }


    @objc(executeRequest:error:)
    func execute(_ request: NSPersistentStoreRequest) throws -> NSPersistentStoreResult {
        fatalError("not implemented")
    }

    @objc(insertObject:)
    func insert(_ object: NSManagedObject) {
        fatalError("not implemented")
    }

    @objc(deleteObject:)
    func delete(_ object: NSManagedObject) {
        fatalError("not implemented")
    }

    @objc(refreshObject:mergeChanges:)
    func refresh(_ object: NSManagedObject, mergeChanges flag: Bool) {
        fatalError("not implemented")
    }

    @objc(detectConflictsForObject:)
    func detectConflicts(for object: NSManagedObject) {
        fatalError("not implemented")
    }

    @objc(processPendingChanges)
    func processPendingChanges() {
        fatalError("not implemented")
    }

    @objc(assignObject:toPersistentStore:)
    func assign(_ object: Any, to store: NSPersistentStore) {
        fatalError("not implemented")
    }

    @objc(insertedObjects)
    var insertedObjects: Set<NSManagedObject> { fatalError("not implemented") }

    @objc(updatedObjects)
    var updatedObjects: Set<NSManagedObject> { fatalError("not implemented") }

    @objc(deletedObjects)
    var deletedObjects: Set<NSManagedObject> { fatalError("not implemented") }

    @objc(registeredObjects)
    var registeredObjects: Set<NSManagedObject> { fatalError("not implemented") }

    @objc(undo)
    func undo() {
        fatalError("not implemented")
    }

    @objc(redo)
    func redo() {
        fatalError("not implemented")
    }

    @objc(reset)
    func reset() {
        fatalError("not implemented")
    }

    @objc(rollback)
    func rollback() {
        fatalError("not implemented")
    }

    @objc(save:)
    func save() throws {
        fatalError("not implemented")
    }

    @objc(refreshAllObjects)
    func refreshAllObjects() {
        fatalError("not implemented")
    }

    @objc(lock)
    func lock() {
        fatalError("not implemented")
    }

    @objc(unlock)
    func unlock() {
        fatalError("not implemented")
    }

    @objc(tryLock)
    func tryLock() -> Bool {
        fatalError("not implemented")
    }

    @objc(propagatesDeletesAtEndOfEvent)
    var propagatesDeletesAtEndOfEvent: Bool {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(retainsRegisteredObjects)
    var retainsRegisteredObjects: Bool {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(shouldDeleteInaccessibleFaults)
    var shouldDeleteInaccessibleFaults: Bool {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(shouldHandleInaccessibleFault:forObjectID:triggeredByProperty:)
    func shouldHandleInaccessibleFault(_ fault: NSManagedObject, for oid: NSManagedObjectID, triggeredByProperty property: NSPropertyDescription?) -> Bool {
        fatalError("not implemented")
    }

    @objc(stalenessInterval)
    var stalenessInterval: TimeInterval {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(mergePolicy)
    var mergePolicy: Any {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(obtainPermanentIDsForObjects:error:)
    func obtainPermanentIDs(for objects: [NSManagedObject]) throws {
        fatalError("not implemented")
    }

    @objc(mergeChangesFromContextDidSaveNotification:)
    func mergeChanges(fromContextDidSave notification: Notification) {
        fatalError("not implemented")
    }

    @objc(mergeChangesFromRemoteContextSave:intoContexts:)
    class func mergeChanges(fromRemoteContextSave changeNotificationData: [AnyHashable : Any], into contexts: [NSManagedObjectContext]) {
        fatalError("not implemented")
    }

    @objc(queryGenerationToken)
    var queryGenerationToken: NSQueryGenerationToken? { fatalError("not implemented") }

    @objc(setQueryGenerationFromToken:error:)
    func setQueryGenerationFrom(_ generation: NSQueryGenerationToken?) throws {
        fatalError("not implemented")
    }

    @objc(automaticallyMergesChangesFromParent)
    var automaticallyMergesChangesFromParent: Bool {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(transactionAuthor)
    var transactionAuthor: String? {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        fatalError("not implemented")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        fatalError("not implemented")
    }
}
