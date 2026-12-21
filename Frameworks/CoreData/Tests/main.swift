import Foundation
import CoreData

// Cases that end in an uncaught Objective-C exception run in a child copy of this program; the
// parent checks that the child stopped with the expected exception.
if CommandLine.arguments.count > 1 {
    switch CommandLine.arguments[1] {
    case "abstract-request-type":
        _ = NSPersistentStoreRequest().requestType
    case "unnamed-index-element":
        _ = NSFetchIndexElementDescription(property: NSAttributeDescription(), collationType: .binary)
    default:
        break
    }
    exit(0)
}

func raises(_ name: String, _ exception: String) -> Bool {
    let child = Process()
    child.executableURL = URL(fileURLWithPath: CommandLine.arguments[0])
    child.arguments = [name]
    let errors = Pipe()
    child.standardError = errors
    try! child.run()
    let output = String(decoding: errors.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
    child.waitUntilExit()
    return child.terminationReason == .uncaughtSignal && output.contains(exception)
}

// MARK: - constants

do {
    precondition(NSCoreDataVersionNumber == 1629.1)
    precondition(NSSQLiteStoreType == "SQLite")
    precondition(NSInMemoryStoreType == "InMemory")
    precondition(NSBinaryStoreType == "Binary")
    precondition(NSXMLStoreType == "XML")
    precondition(NSNotification.Name.NSManagedObjectContextDidSave.rawValue == "NSManagingContextDidSaveChangesNotification")
    precondition(NSNotification.Name.NSManagedObjectContextWillSave.rawValue == "NSManagingContextWillSaveChangesNotification")
    precondition(NSNotification.Name.NSManagedObjectContextObjectsDidChange.rawValue == "NSObjectsChangedInManagingContextNotification")
    precondition(NSInsertedObjectsKey == "inserted")
    precondition(NSInsertedObjectIDsKey == "inserted_objectIDs")
    precondition(NSPersistentStoreSaveConflictsErrorKey == "conflictList")
    precondition(NSPersistentStoreRemoteChangeNotificationPostOptionKey == "NSPersistentStoreRemoteChangeNotificationOptionKey")
    precondition(NSSQLiteErrorDomain == "NSSQLiteErrorDomain")

    precondition(CocoaError.managedObjectValidation.rawValue == NSManagedObjectValidationError)
    precondition(CocoaError.persistentStoreSaveConflicts.rawValue == NSPersistentStoreSaveConflictsError)
    precondition(CocoaError.sqlite.rawValue == NSSQLiteError)

    precondition(NSPersistentStore.StoreType.sqlite.rawValue == "SQLite")
    precondition(NSPersistentStore.StoreType.inMemory == NSPersistentStore.StoreType(rawValue: NSInMemoryStoreType))
    precondition(NSAttributeDescription.AttributeType.uuid.rawValue == .UUIDAttributeType)
    precondition(NSManagedObjectContext.ConcurrencyType.mainQueue.rawValue == .mainQueueConcurrencyType)
    precondition(NSManagedObjectContext.NotificationKey.insertedObjects.rawValue == "inserted")
    precondition(NSManagedObjectContext.NotificationKey(rawValue: "newQueryGeneration") == .queryGeneration)
    precondition(NSManagedObjectContext.NotificationKey(rawValue: "unknown") == nil)
    precondition(NSManagedObjectContext.didSaveObjectsNotification == .NSManagedObjectContextDidSave)
    precondition(NSManagedObjectContext.ScheduledTaskType.immediate != .enqueued)

    // The shared merge policies exist once the class is set up, and the class properties return them.
    precondition(NSMergePolicy.error === (NSErrorMergePolicy as AnyObject))
    precondition(NSMergePolicy.rollback.mergeType == .rollbackMergePolicyType)
    precondition(NSMergePolicy(merge: .overwriteMergePolicyType).mergeType == .overwriteMergePolicyType)
}

// MARK: - descriptions

do {
    let attribute = NSAttributeDescription()
    precondition(attribute.attributeType == .undefinedAttributeType)
    precondition(attribute.isOptional && !attribute.isTransient)
    precondition(attribute.attributeValueClassName == nil)
    attribute.name = "title"
    attribute.type = .string
    precondition(attribute.attributeType == .stringAttributeType)
    precondition(attribute.attributeValueClassName == "NSString")

    let relationship = NSRelationshipDescription()
    precondition(relationship.minCount == 0 && relationship.maxCount == 0)
    precondition(relationship.isToMany)
    precondition(relationship.deleteRule == .nullifyDeleteRule)
    relationship.maxCount = 1
    precondition(!relationship.isToMany)
    relationship.name = "owner"

    let entity = NSEntityDescription()
    precondition(entity.managedObjectClassName == "NSManagedObject")
    precondition(!entity.isAbstract)
    entity.name = "Note"
    entity.managedObjectClassName = "Note"
    entity.managedObjectClassName = nil
    precondition(entity.managedObjectClassName == "NSManagedObject")
    entity.properties = [attribute, relationship]
    precondition(attribute.entity === entity)
    precondition(entity.attributesByName.keys.sorted() == ["title"])
    precondition(entity.relationshipsByName["owner"] === relationship)

    let model = NSManagedObjectModel()
    model.entities = [entity]
    precondition(model.entitiesByName["Note"] === entity)
    precondition(model.configurations.isEmpty)

    let element = NSFetchIndexElementDescription(property: attribute, collationType: .binary)
    precondition(element.isAscending)
    precondition(element.property === attribute)
    precondition(raises("unnamed-index-element", "NSInvalidArgumentException"))

    let expression = NSExpressionDescription()
    expression.resultType = .date
    precondition(expression.expressionResultType == .dateAttributeType)
}

// MARK: - requests

do {
    let fetch = NSFetchRequest<NSManagedObject>(entityName: "Note")
    precondition(fetch.entityName == "Note")
    precondition(fetch.fetchLimit == 0 && fetch.fetchOffset == 0 && fetch.fetchBatchSize == 0)
    precondition(fetch.includesSubentities && fetch.includesPendingChanges)
    precondition(fetch.includesPropertyValues && fetch.returnsObjectsAsFaults)
    precondition(!fetch.returnsDistinctResults)
    precondition(fetch.requestType == .fetchRequestType)
    fetch.fetchLimit = 10
    let copy = fetch.copy() as! NSFetchRequest<NSManagedObject>
    precondition(copy.fetchLimit == 10 && copy.entityName == "Note")

    let asynchronous = NSAsynchronousFetchRequest(fetchRequest: fetch) { _ in }
    precondition(asynchronous.requestType == .fetchRequestType)

    let update = NSBatchUpdateRequest(entityName: "Note")
    precondition(update.requestType == .batchUpdateRequestType)
    precondition(update.resultType == .statusOnlyResultType)
    precondition(update.includesSubentities)

    let delete = NSBatchDeleteRequest(fetchRequest: NSFetchRequest(entityName: "Note"))
    precondition(delete.requestType == .batchDeleteRequestType)
    precondition(delete.fetchRequest.entityName == "Note")
    let deleteFetch = NSFetchRequest<any NSFetchRequestResult>(entityName: "Note")
    precondition(NSBatchDeleteRequest(fetchRequest: deleteFetch).fetchRequest !== deleteFetch)

    let insert = NSBatchInsertRequest(entityName: "Note", objects: [["title": "a"]])
    precondition(insert.requestType == .batchInsertRequestType)
    precondition(insert.objectsToInsert?.count == 1)

    let save = NSSaveChangesRequest(inserted: nil, updated: nil, deleted: nil, locked: nil)
    precondition(save.requestType == .saveRequestType)
    precondition(save.insertedObjects == nil)

    let history = NSPersistentHistoryChangeRequest.fetchHistory(after: Date(timeIntervalSince1970: 0))
    precondition(history.requestType.rawValue == 8)
    precondition(history.resultType.rawValue == 5)

    let events = NSPersistentCloudKitContainerEventRequest.fetchEvents(after: Date(timeIntervalSince1970: 0))
    precondition(events.requestType.rawValue == 11)

    precondition(raises("abstract-request-type", "NSInvalidArgumentException"))
}

// MARK: - container

do {
    let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
    let directory = NSPersistentContainer.defaultDirectoryURL()
    precondition(directory.deletingLastPathComponent().standardizedFileURL == support.standardizedFileURL)
    precondition(directory.lastPathComponent == ProcessInfo.processInfo.processName)

    let container = NSPersistentContainer(name: "Notes", managedObjectModel: NSManagedObjectModel())
    precondition(container.name == "Notes")
    precondition(container.persistentStoreDescriptions.count == 1)
    let store = container.persistentStoreDescriptions[0]
    precondition(store.url == directory.appendingPathComponent("Notes.sqlite"))

    let description = NSPersistentStoreDescription(url: URL(fileURLWithPath: "/tmp/notes.sqlite"))
    precondition(description.type == NSSQLiteStoreType)
    precondition(description.timeout == 240)
    precondition(!description.isReadOnly && !description.shouldAddStoreAsynchronously)
    precondition(description.shouldMigrateStoreAutomatically && description.shouldInferMappingModelAutomatically)
    precondition(Set(description.options.keys) == [NSMigratePersistentStoresAutomaticallyOption, NSInferMappingModelAutomaticallyOption])
    description.shouldInferMappingModelAutomatically = false
    precondition((description.options[NSInferMappingModelAutomaticallyOption] as? NSNumber)?.boolValue == false)
    let described = description.copy() as! NSPersistentStoreDescription
    precondition(described.url == description.url && !described.shouldInferMappingModelAutomatically)
    precondition(NSPersistentStoreDescription().url == URL(fileURLWithPath: "/dev/null"))

    let options = NSPersistentCloudKitContainerOptions(containerIdentifier: "iCloud.example")
    precondition(options.containerIdentifier == "iCloud.example")
    description.cloudKitContainerOptions = options
    precondition(description.cloudKitContainerOptions === options)

    let stage = NSLightweightMigrationStage(["a", "b"])
    precondition(stage.versionChecksums == ["a", "b"])
    precondition(stage.label == "")
    let manager = NSStagedMigrationManager([stage])
    precondition(manager.stages.count == 1)
}

print("CoreData tests passed")
