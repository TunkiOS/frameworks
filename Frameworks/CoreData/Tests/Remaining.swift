import Foundation
import CoreData
import CloudKit
import CoreSpotlight

// Requests, deprecated coordinator methods, CloudKit containers without CloudKit stores, and Core
// Spotlight delegates, as the system framework was observed to behave.

func testRemaining() {
    let (model, item) = itemsModel()
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent("remaining-\(UUID().uuidString)")
    try! FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: directory) }

    // Requests.
    let update = NSBatchUpdateRequest(entityName: "Item")
    precondition(update.entityName == "Item")
    precondition(raises("named-update-entity", "NSObjectInaccessibleException"))
    let base = NSPersistentStoreRequest()
    base.affectedStores = []
    let copied = base.copy() as! NSPersistentStoreRequest
    precondition(copied !== base && copied.affectedStores == nil && String(describing: Swift.type(of: copied)) == "NSPersistentStoreRequest")
    let save = NSSaveChangesRequest(inserted: nil, updated: nil, deleted: nil, locked: nil)
    precondition((save.copy() as AnyObject).isKind(of: NSSaveChangesRequest.self))
    let events = NSPersistentCloudKitContainerEventRequest.fetchForEvents()
    precondition(events.entityName == "NSPersistentCloudKitContainerEvent")
    precondition(raises("empty-batch-delete", "NSInvalidArgumentException"))

    // A coordinator's deprecated methods.
    let coordinator = NSPersistentStoreCoordinator(managedObjectModel: model)
    let url = directory.appendingPathComponent("s.sqlite")
    let store = try! coordinator.addPersistentStore(ofType: NSSQLiteStoreType, configurationName: nil, at: url,
                                                    options: [NSPersistentHistoryTrackingKey: true])
    precondition(store.coreSpotlightExporter == nil)
    #if os(macOS)
    precondition(NSPersistentStoreCoordinator.elementsDerived(fromExternalRecordAt: directory.appendingPathComponent("none")).isEmpty)
    do {
        _ = try coordinator.importStore(withIdentifier: "x", fromExternalRecordsDirectoryAt: directory,
                                        to: directory.appendingPathComponent("t.sqlite"), ofType: NSSQLiteStoreType)
        preconditionFailure("import from external records")
    } catch let error as NSError {
        precondition(error.code == NSFeatureUnsupportedError)
    }
    #endif
    do {
        try NSPersistentStoreCoordinator.removeUbiquitousContentAndPersistentStore(at: url)
        preconditionFailure("removing ubiquitous content")
    } catch let error as NSError {
        precondition(error.code == NSCoreDataError && FileManager.default.fileExists(atPath: url.path))
    }

    // A batch delete of object IDs fetches them by ID.
    let context = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
    context.persistentStoreCoordinator = coordinator
    let object = NSManagedObject(entity: item, insertInto: context)
    try! context.save()
    let delete = NSBatchDeleteRequest(objectIDs: [object.objectID])
    precondition(delete.fetchRequest.entityName == "Item" && delete.fetchRequest.resultType == .managedObjectIDResultType)
    precondition(!delete.fetchRequest.includesPropertyValues && !delete.fetchRequest.includesPendingChanges)
    precondition(delete.fetchRequest.predicate?.predicateFormat.hasPrefix("SELF IN") == true)

    // Core Spotlight delegates: the store's exporter once made, indexing off until started.
    let description = NSPersistentStoreDescription(url: url)
    let spotlight = NSCoreDataCoreSpotlightDelegate(forStoreWith: description, coordinator: coordinator)
    precondition(store.coreSpotlightExporter === spotlight && !spotlight.isIndexingEnabled && spotlight.indexName() == nil)
    precondition(spotlight.attributeSet(for: object) == nil)
    let failed = DispatchSemaphore(value: 0)
    nonisolated(unsafe) var deletionError: NSError?
    spotlight.deleteSpotlightIndex { error in
        deletionError = error as NSError?
        failed.signal()
    }
    failed.wait()
    precondition(deletionError?.code == NSCoreDataError)
    spotlight.startSpotlightIndexing()
    precondition(spotlight.isIndexingEnabled)
    spotlight.stopSpotlightIndexing()
    precondition(!spotlight.isIndexingEnabled)

    // A CloudKit container whose store does not use CloudKit.
    let container = NSPersistentCloudKitContainer(name: "Remaining", managedObjectModel: model)
    container.persistentStoreDescriptions = [NSPersistentStoreDescription(url: directory.appendingPathComponent("ck.sqlite"))]
    container.loadPersistentStores { _, error in precondition(error == nil) }
    let shared = NSManagedObject(entity: item, insertInto: container.viewContext)
    try! container.viewContext.save()
    let ckStore = container.persistentStoreCoordinator.persistentStores[0]
    precondition(container.canUpdateRecord(forManagedObjectWith: shared.objectID) && container.canDeleteRecord(forManagedObjectWith: shared.objectID))
    precondition(container.canModifyManagedObjects(in: ckStore))
    do {
        try container.initializeCloudKitSchema()
        preconditionFailure("a CloudKit schema without CloudKit stores")
    } catch let error as NSError {
        precondition(error.code == NSCoreDataError)
    }
    // The sharing methods take CloudKit types this module's Swift interface leaves out, so they
    // are sent through the runtime.
    let matching = container.perform(NSSelectorFromString("fetchSharesMatchingObjectIDs:error:"), with: [shared.objectID], with: nil)
    precondition((matching?.takeUnretainedValue() as? NSDictionary)?.count == 0)
    let inStore = container.perform(NSSelectorFromString("fetchSharesInPersistentStore:error:"), with: ckStore, with: nil)
    precondition((inStore?.takeUnretainedValue() as? NSArray)?.count == 0)
    precondition(container.perform(NSSelectorFromString("recordForManagedObjectID:"), with: shared.objectID) == nil)
    typealias Share = @convention(c) (AnyObject, Selector, NSArray, AnyObject?, @escaping @convention(block) (NSSet?, AnyObject?, AnyObject?, NSError?) -> Void) -> Void
    let shareSelector = NSSelectorFromString("shareManagedObjects:toShare:completion:")
    nonisolated(unsafe) var sharingError: NSError?
    unsafeBitCast(container.method(for: shareSelector), to: Share.self)(container, shareSelector, [shared] as NSArray, nil) { _, _, _, error in
        sharingError = error
    }
    precondition(sharingError?.code == NSCoreDataError)
    let eventResult = try! container.viewContext.execute(NSPersistentCloudKitContainerEventRequest.fetchEvents(after: .distantPast))
        as! NSPersistentCloudKitContainerEventResult
    precondition(eventResult.resultType == .events && (eventResult.result as? [Any])?.isEmpty == true)
    let counting = NSPersistentCloudKitContainerEventRequest.fetchEvents(after: .distantPast)
    counting.resultType = .countEvents
    let counted = try! container.viewContext.execute(counting) as! NSPersistentCloudKitContainerEventResult
    precondition(counted.resultType == .countEvents && (counted.result as? [Any])?.isEmpty == true)
}

/// A model of one entity, Item, with a number.
private func itemsModel() -> (NSManagedObjectModel, NSEntityDescription) {
    let item = NSEntityDescription()
    item.name = "Item"
    item.managedObjectClassName = "NSManagedObject"
    item.properties = [attribute("n", .integer64)]
    let model = NSManagedObjectModel()
    model.entities = [item]
    return (model, item)
}
