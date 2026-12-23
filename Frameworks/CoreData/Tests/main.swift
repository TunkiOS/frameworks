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
    case "wrong-kind-value":
        let coordinator = NSPersistentStoreCoordinator(managedObjectModel: libraryModel())
        _ = try! coordinator.addPersistentStore(ofType: NSInMemoryStoreType, configurationName: nil, at: nil)
        let context = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
        context.persistentStoreCoordinator = coordinator
        context.performAndWait { Book.made(in: context).setValue(Date(), forKey: "title") }
    case "undefined-key":
        let coordinator = NSPersistentStoreCoordinator(managedObjectModel: libraryModel())
        _ = try! coordinator.addPersistentStore(ofType: NSInMemoryStoreType, configurationName: nil, at: nil)
        let context = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
        context.persistentStoreCoordinator = coordinator
        context.performAndWait { _ = Book.made(in: context).value(forKey: "missing") }
    case "named-update-entity":
        _ = NSBatchUpdateRequest(entityName: "Item").entity
    case "empty-batch-delete":
        _ = NSBatchDeleteRequest(objectIDs: [])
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

    // QUIRK: no header declares this one, and an entity isn't added twice (macOS 27.0).
    let base = NSEntityDescription(), derived = NSEntityDescription()
    let addSubentity = NSSelectorFromString("_addSubentity:")
    base.perform(addSubentity, with: derived)
    base.perform(addSubentity, with: derived)
    precondition(base.subentities == [derived] && derived.superentity === base)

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

// MARK: - stores

do {
    let coordinator = NSPersistentStoreCoordinator(managedObjectModel: libraryModel())
    let added = NotificationLog(.NSPersistentStoreCoordinatorStoresDidChange, from: coordinator)
    let memory = try! coordinator.addPersistentStore(ofType: NSInMemoryStoreType, configurationName: nil, at: nil)
    precondition(memory.type == NSInMemoryStoreType)
    precondition(memory.configurationName == "PF_DEFAULT_CONFIGURATION_NAME")
    precondition(memory.url?.scheme == "memory")
    precondition(added.notifications.count == 1)
    precondition((added.notifications[0].userInfo?[NSAddedPersistentStoresKey] as? [NSPersistentStore])?.first === memory)
    precondition(coordinator.persistentStores.count == 1)
    try! coordinator.remove(memory)
    precondition(coordinator.persistentStores.isEmpty)

    // An SQLite store at /dev/null keeps its rows in memory and leaves the file alone.
    let null = try! coordinator.addPersistentStore(ofType: NSSQLiteStoreType, configurationName: nil, at: URL(fileURLWithPath: "/dev/null"))
    precondition(null.type == NSSQLiteStoreType)
    precondition(null.configurationName == "PF_DEFAULT_CONFIGURATION_NAME")
    let context = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
    context.persistentStoreCoordinator = coordinator
    context.performAndWait {
        let book = Book.made(in: context)
        book.title = "Kept"
        try! context.save()
        precondition(try! context.count(for: ownFetchRequest("Book", Book.self)) == 1)
    }
    precondition(((try? FileManager.default.attributesOfItem(atPath: "/dev/null"))?[.size] as? Int ?? 0) == 0)

    let directory = scratchDirectory()
    let file = directory.appendingPathComponent("Library.sqlite")
    let sqlite = try! coordinator.addPersistentStore(type: .sqlite, at: file)
    precondition(sqlite.url == file && FileManager.default.fileExists(atPath: file.path))
    sqlite.metadata = sqlite.metadata.merging(["Note": "kept"]) { $1 }
    precondition(sqlite.metadata["Note"] as? String == "kept")
    precondition(sqlite.metadata[NSStoreTypeKey] as? String == NSSQLiteStoreType)
    precondition(sqlite.metadata[NSStoreUUIDKey] as? String == sqlite.identifier)
    try! coordinator.remove(sqlite)
    let metadata = try! NSPersistentStoreCoordinator.metadataForPersistentStore(type: .sqlite, at: file)
    precondition(metadata[NSStoreUUIDKey] as? String == sqlite.identifier)
    try! coordinator.destroyPersistentStore(at: file, type: .sqlite)
    precondition(!FileManager.default.fileExists(atPath: file.path))
}

// MARK: - objects

do {
    let coordinator = NSPersistentStoreCoordinator(managedObjectModel: libraryModel())
    _ = try! coordinator.addPersistentStore(ofType: NSInMemoryStoreType, configurationName: nil, at: nil)
    let context = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
    context.persistentStoreCoordinator = coordinator
    context.performAndWait {
        let author = NSEntityDescription.insertNewObject(forEntityName: "Author", into: context) as! Author
        precondition(author.awokenFromInsert && author.name == "Anonymous")
        precondition(author.isInserted && author.objectID.isTemporaryID && context.hasChanges)
        precondition(author.objectID.uriRepresentation().absoluteString.hasPrefix("x-coredata:///Author/t"))
        precondition(NSEntityDescription.entity(forEntityName: "Book", in: context)?.name == "Book")
        precondition(Author.entity().name == "Author")
        precondition(Book.fetchRequest().entityName == "Book")

        // Dynamic accessors of every declared type, and key-value coding.
        author.name = "Ann"
        author.age = 42
        precondition(author.value(forKey: "age") as? Int64 == 42)
        author.setValue(43, forKey: "age")
        precondition(author.age == 43 && author["name"] as? String == "Ann")
        let book = Book.made(in: context)
        book.title = "First"
        book.pages = 120
        book.rating = 4.5
        book.isFavorite = true
        book.published = Date(timeIntervalSince1970: 1_000)
        precondition(book.pages == 120 && book.rating == 4.5 && book.isFavorite)
        precondition(book.published == Date(timeIntervalSince1970: 1_000))
        precondition(book.primitiveValue(forKey: "title") as? String == "First")

        // Relationships keep their inverses.
        book.author = author
        precondition(author.books?.count == 1 && (author.books?.anyObject() as? Book) === book)
        let second = Book.made(in: context)
        second.title = "Second"
        author.addToBooks(second)
        precondition(second.author === author && author.books?.count == 2)
        author.mutableSetValue(forKey: "books").remove(second)
        precondition(second.author == nil && author.books?.count == 1)
        context.delete(second)

        precondition(book.changedValues()["title"] as? String == "First")

        // A value of the wrong kind, and a key the entity does not have, raise.
        precondition(raises("wrong-kind-value", "NSInvalidArgumentException"))
        precondition(raises("undefined-key", "NSUnknownKeyException"))

        try! context.save()
        precondition(!author.objectID.isTemporaryID && !context.hasChanges)
        precondition(author.objectID.uriRepresentation().absoluteString.hasPrefix("x-coredata://"))
        precondition(book.savedCount == 1 && book.changedValues().isEmpty)
        precondition(context.object(with: book.objectID) === book)
        precondition(try! context.existingObject(with: author.objectID) === author)
        precondition(coordinator.managedObjectID(forURIRepresentation: author.objectID.uriRepresentation()) == author.objectID)
        precondition(author.objectID.persistentStore === coordinator.persistentStores.first)
        precondition(author.objectID.entity.name == "Author")

        // Committed values stay until the next save; a rollback returns to them.
        book.title = "Changed"
        precondition(book.isUpdated && book.committedValues(forKeys: ["title"])["title"] as? String == "First")
        precondition(book.changedValues()["title"] as? String == "Changed")
        precondition(book.hasPersistentChangedValues)
        context.rollback()
        precondition(book.title == "First" && !book.isUpdated)

        // An object describes itself with its class, entity, ID and values.
        let description = book.description
        precondition(description.hasPrefix("<CDTBook: 0x"))
        precondition(description.contains("(entity: Book; id: 0x"))
        precondition(description.contains("data: {") && description.contains("title = First;"))
        precondition(book.objectID.description.contains("<x-coredata://"))

        // A plain object of an entity without a class, read and written by key.
        let plain = NSManagedObject(entity: coordinator.managedObjectModel.entitiesByName["Author"]!, insertInto: nil)
        plain.setValue("Detached", forKey: "name")
        precondition(plain.managedObjectContext == nil && plain.value(forKey: "name") as? String == "Detached")
        context.insert(plain)
        precondition(plain.managedObjectContext === context && plain.value(forKey: "name") as? String == "Detached")
        context.reset()
        precondition(context.registeredObjects.isEmpty && !context.hasChanges)
    }
}

// MARK: - notifications

do {
    let coordinator = NSPersistentStoreCoordinator(managedObjectModel: libraryModel())
    _ = try! coordinator.addPersistentStore(ofType: NSInMemoryStoreType, configurationName: nil, at: nil)
    let context = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
    context.persistentStoreCoordinator = coordinator
    let changes = NotificationLog(.NSManagedObjectContextObjectsDidChange, from: context)
    let willSave = NotificationLog(.NSManagedObjectContextWillSave, from: context)
    let didSave = NotificationLog(.NSManagedObjectContextDidSave, from: context)
    let didSaveIDs = NotificationLog(.NSManagedObjectContextDidSaveObjectIDs, from: context)
    context.performAndWait {
        let book = Book.made(in: context)
        book.title = "Noted"
        // Nothing is announced before changes are processed.
        precondition(changes.notifications.isEmpty)
        context.processPendingChanges()
        precondition(changes.notifications.count == 1)
        let info = changes.notifications[0].userInfo ?? [:]
        precondition((info[NSInsertedObjectsKey] as? NSSet) == NSSet(object: book))
        precondition(info["managedObjectContext"] as? NSManagedObjectContext === context)
        try! context.save()
        precondition(willSave.notifications.count == 1 && didSave.notifications.count == 1)
        precondition((didSave.notifications[0].userInfo?[NSInsertedObjectsKey] as? NSSet) == NSSet(object: book))
        precondition((didSaveIDs.notifications[0].userInfo?[NSInsertedObjectIDsKey] as? NSSet) == NSSet(object: book.objectID))
        book.title = "Renamed"
    }
    // The change made in the block is announced when the block ends.
    let updated = changes.notifications.last?.userInfo?[NSUpdatedObjectsKey] as? NSSet
    precondition(updated?.count == 1)

    // A second context merges the save into its registered objects.
    let other = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
    other.persistentStoreCoordinator = coordinator
    var seen: NSManagedObject?
    other.performAndWait {
        seen = try! other.fetch(ownFetchRequest("Book", NSManagedObject.self)).first
        precondition(seen?.value(forKey: "title") as? String == "Noted")
    }
    let otherSaves = NotificationLog(.NSManagedObjectContextDidSave, from: context)
    context.performAndWait { try! context.save() }
    other.performAndWait {
        other.mergeChanges(fromContextDidSave: otherSaves.notifications[0])
        precondition(seen?.value(forKey: "title") as? String == "Renamed")
    }
}

// MARK: - fetching

do {
    let coordinator = NSPersistentStoreCoordinator(managedObjectModel: libraryModel())
    _ = try! coordinator.addPersistentStore(ofType: NSSQLiteStoreType, configurationName: nil,
                                            at: scratchDirectory().appendingPathComponent("Fetch.sqlite"))
    let context = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
    context.persistentStoreCoordinator = coordinator
    context.performAndWait {
        let ann = Author.made(in: context)
        ann.name = "Ann"
        let bob = Author.made(in: context)
        bob.name = "Bob"
        for (index, title) in ["delta", "Alpha", "charlie", "Bravo", "echo"].enumerated() {
            let book = Book.made(in: context)
            book.title = title
            book.pages = Int32(100 * (index + 1))
            book.rating = Double(index)
            book.author = index % 2 == 0 ? ann : bob
        }
        try! context.save()

        func titles(_ format: String, _ arguments: [Any] = [], sort: [NSSortDescriptor] = [NSSortDescriptor(key: "title", ascending: true)],
                    limit: Int = 0, offset: Int = 0) -> [String] {
            let request = ownFetchRequest("Book", Book.self)
            request.predicate = format.isEmpty ? nil : NSPredicate(format: format, argumentArray: arguments)
            request.sortDescriptors = sort
            request.fetchLimit = UInt(limit)
            request.fetchOffset = UInt(offset)
            return try! context.fetch(request).map { $0.title ?? "" }
        }
        precondition(titles("") == ["Alpha", "Bravo", "charlie", "delta", "echo"])
        precondition(titles("pages > 250") == ["Bravo", "charlie", "echo"])
        precondition(titles("title BEGINSWITH[c] %@", ["b"]) == ["Bravo"])
        precondition(titles("title CONTAINS 'a'") == ["Alpha", "Bravo", "charlie", "delta"])
        precondition(titles("pages IN %@", [[100, 300]]) == ["charlie", "delta"])
        precondition(titles("pages BETWEEN {200, 400}") == ["Alpha", "Bravo", "charlie"])
        precondition(titles("pages < 300 OR title == 'echo'") == ["Alpha", "delta", "echo"])
        precondition(titles("NOT (pages < 300)") == ["Bravo", "charlie", "echo"])
        // Conditions the store cannot evaluate run over the objects.
        precondition(titles("author.name == 'Bob'") == ["Alpha", "Bravo"])
        precondition(titles("title MATCHES '[a-d].*'") == ["charlie", "delta"])
        precondition(titles("title ==[cd] 'ÁLPHA'") == ["Alpha"])
        precondition(titles("", sort: [NSSortDescriptor(key: "pages", ascending: false)]) == ["echo", "Bravo", "charlie", "Alpha", "delta"])
        precondition(titles("", sort: [NSSortDescriptor(key: "title", ascending: true, selector: #selector(NSString.caseInsensitiveCompare(_:)))])
                     == ["Alpha", "Bravo", "charlie", "delta", "echo"])
        precondition(titles("", sort: [NSSortDescriptor(key: "author.name", ascending: true), NSSortDescriptor(key: "pages", ascending: true)])
                     == ["delta", "charlie", "echo", "Alpha", "Bravo"])
        precondition(titles("", limit: 2, offset: 1) == ["Bravo", "charlie"])
        precondition(titles("author.name == 'Ann'", limit: 1) == ["charlie"])

        let request = ownFetchRequest("Book", Book.self)
        request.predicate = NSPredicate(format: "rating >= 2")
        precondition(try! context.count(for: request) == 3)

        let ids = ownFetchRequest("Book", NSManagedObjectID.self)
        ids.resultType = .managedObjectIDResultType
        precondition(try! context.fetch(ids).allSatisfy { !$0.isTemporaryID && $0.entity.name == "Book" })

        let rows = ownFetchRequest("Book", NSDictionary.self)
        rows.resultType = .dictionaryResultType
        rows.propertiesToFetch = ["title", "pages"]
        rows.predicate = NSPredicate(format: "title == 'echo'")
        let row = try! context.fetch(rows)
        precondition(row.count == 1 && row[0]["title"] as? String == "echo" && (row[0]["pages"] as? NSNumber)?.intValue == 500)

        // Unsaved changes are part of a fetch.
        let pending = Book.made(in: context)
        pending.title = "zulu"
        precondition(titles("title == 'zulu'") == ["zulu"])
        context.delete(pending)

        // A fetch request runs in the context whose block is running.
        precondition(try! request.execute().count == 3)
        let result = try! context.execute(unsafeBitCast(request, to: NSFetchRequest<any NSFetchRequestResult>.self)) as! NSAsynchronousFetchResult<any NSFetchRequestResult>
        precondition(result.finalResult?.count == 3)
    }
}

// MARK: - delete rules, parents and persistence

do {
    let file = scratchDirectory().appendingPathComponent("Library.sqlite")
    let model = libraryModel()
    let coordinator = NSPersistentStoreCoordinator(managedObjectModel: model)
    _ = try! coordinator.addPersistentStore(ofType: NSSQLiteStoreType, configurationName: nil, at: file)
    let context = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
    context.persistentStoreCoordinator = coordinator
    var authorURI: URL?
    context.performAndWait {
        let author = Author.made(in: context)
        author.name = "Cora"
        for title in ["one", "two"] {
            let book = Book.made(in: context)
            book.title = title
            book.author = author
        }
        let orphan = Book.made(in: context)
        orphan.title = "orphan"
        try! context.save()
        authorURI = author.objectID.uriRepresentation()

        // A child context saves into its parent, which then saves to the store.
        let child = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
        child.parent = context
        child.performAndWait {
            let book = child.object(with: orphan.objectID) as! Book
            book.title = "adopted"
            let fresh = Book.made(in: child)
            fresh.title = "fresh"
            try! child.save()
        }
        precondition(orphan.title == "adopted" && context.hasChanges)
        try! context.save()
    }

    // A second coordinator reads what the first saved.
    let reader = NSPersistentStoreCoordinator(managedObjectModel: model)
    _ = try! reader.addPersistentStore(ofType: NSSQLiteStoreType, configurationName: nil, at: file)
    let readContext = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
    readContext.persistentStoreCoordinator = reader
    readContext.performAndWait {
        let request = ownFetchRequest("Book", Book.self)
        request.sortDescriptors = [NSSortDescriptor(key: "title", ascending: true)]
        precondition(try! readContext.fetch(request).map { $0.title ?? "" } == ["adopted", "fresh", "one", "two"])
        let id = reader.managedObjectID(forURIRepresentation: authorURI!)!
        let author = try! readContext.existingObject(with: id) as! Author
        precondition(author.name == "Cora" && author.books?.count == 2)

        // Deleting the author deletes its books (cascade); a deleted book leaves its author (nullify).
        readContext.delete(author)
        try! readContext.save()
        precondition(try! readContext.count(for: ownFetchRequest("Book", Book.self)) == 2)
        precondition(try! readContext.count(for: ownFetchRequest("Author", Author.self)) == 0)

        // Batch requests change the store directly.
        let update = NSBatchUpdateRequest(entityName: "Book")
        update.propertiesToUpdate = ["pages": 7]
        update.resultType = .updatedObjectsCountResultType
        let updated = try! readContext.execute(update) as! NSBatchUpdateResult
        precondition((updated.result as? NSNumber)?.intValue == 2)
        let delete = NSBatchDeleteRequest(fetchRequest: ownFetchRequest("Book", NSFetchRequestResult.self))
        delete.resultType = .resultTypeObjectIDs
        let deleted = try! readContext.execute(delete) as! NSBatchDeleteResult
        precondition((deleted.result as? NSArray)?.count == 2)
        let insert = NSBatchInsertRequest(entityName: "Book", objects: [["title": "batched", "pages": 3]])
        insert.resultType = .count
        let inserted = try! readContext.execute(insert) as! NSBatchInsertResult
        precondition((inserted.result as? NSNumber)?.intValue == 1)
        precondition(try! readContext.count(for: ownFetchRequest("Book", Book.self)) == 1)
    }
}

// MARK: - fetched results controller

do {
    let coordinator = NSPersistentStoreCoordinator(managedObjectModel: libraryModel())
    _ = try! coordinator.addPersistentStore(ofType: NSInMemoryStoreType, configurationName: nil, at: nil)
    let context = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
    context.persistentStoreCoordinator = coordinator
    let log = ResultsLog()
    context.performAndWait {
        for (title, rating) in [("a", 1.0), ("b", 1.0), ("c", 2.0)] {
            let book = Book.made(in: context)
            book.title = title
            book.rating = rating
        }
        try! context.save()
        let request = ownFetchRequest("Book", Book.self)
        request.sortDescriptors = [NSSortDescriptor(key: "rating", ascending: true), NSSortDescriptor(key: "title", ascending: true)]
        let controller = ownResultsController(request, context, sectionNameKeyPath: "rating")
        controller.delegate = log
        try! controller.performFetch()
        precondition(controller.fetchedObjects?.map { $0.title ?? "" } == ["a", "b", "c"])
        precondition(controller.sections?.map(\.name) == ["1", "2"])
        precondition(controller.sections?[0].numberOfObjects == 2)
        let c = controller.object(at: IndexPath(indexes: [1, 0]))
        precondition(c.title == "c" && controller.indexPath(forObject: c) == IndexPath(indexes: [1, 0]))

        let d = Book.made(in: context)
        d.title = "d"
        d.rating = 3
        context.processPendingChanges()
        precondition(log.events == ["will", "section 1:2", "1:->2.0", "did"])
        log.events = []
        context.delete(c)
        context.processPendingChanges()
        precondition(log.events == ["will", "section 2:1", "2:1.0>-", "did"])
        precondition(controller.sections?.count == 2)
    }
}

// MARK: - compiled model and container

do {
    let source = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("Library.xcdatamodel")
    let compiled = scratchDirectory().appendingPathComponent("Library.mom")
    let momc = Process()
    momc.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
    momc.arguments = ["momc", source.path, compiled.path]
    try! momc.run()
    momc.waitUntilExit()
    precondition(momc.terminationStatus == 0)

    let model = NSManagedObjectModel(contentsOf: compiled)!
    precondition(model.entitiesByName.keys.sorted() == ["Shelf", "Volume"])
    let volume = model.entitiesByName["Volume"]!
    precondition(volume.attributesByName["weight"]?.attributeType == .doubleAttributeType)
    precondition(volume.attributesByName["name"]?.defaultValue as? String == "Untitled")
    precondition(volume.relationshipsByName["shelf"]?.inverseRelationship?.name == "volumes")
    precondition(model.entitiesByName["Shelf"]!.relationshipsByName["volumes"]?.deleteRule == .cascadeDeleteRule)
    precondition(NSManagedObjectModel(contentsOf: URL(fileURLWithPath: "/nonexistent.mom")) == nil)
    precondition(model.entityVersionHashesByName.count == 2 && !model.versionChecksum.isEmpty)

    let container = NSPersistentContainer(name: "Library", managedObjectModel: model)
    let description = NSPersistentStoreDescription()
    description.type = NSInMemoryStoreType
    container.persistentStoreDescriptions = [description]
    var loaded = 0
    container.loadPersistentStores { _, error in
        precondition(error == nil)
        loaded += 1
    }
    precondition(loaded == 1 && container.persistentStoreCoordinator.persistentStores.count == 1)

    let view = container.viewContext
    precondition(view.concurrencyType == .mainQueueConcurrencyType && view === container.viewContext)
    view.automaticallyMergesChangesFromParent = true
    let shelf = NSEntityDescription.insertNewObject(forEntityName: "Shelf", into: view)
    shelf.setValue("Top", forKey: "label")
    let first = NSEntityDescription.insertNewObject(forEntityName: "Volume", into: view)
    precondition(first.value(forKey: "name") as? String == "Untitled")
    first.setValue(shelf, forKey: "shelf")
    try! view.save()

    // A background context's save reaches the view context.
    let background = container.newBackgroundContext()
    background.performAndWait {
        let shelfInBackground = background.object(with: shelf.objectID)
        shelfInBackground.setValue("Bottom", forKey: "label")
        let second = NSEntityDescription.insertNewObject(forEntityName: "Volume", into: background)
        second.setValue(shelfInBackground, forKey: "shelf")
        second.setValue(UUID(), forKey: "identifier")
        try! background.save()
    }
    spinMainQueue()
    precondition(shelf.value(forKey: "label") as? String == "Bottom")
    precondition((shelf.value(forKey: "volumes") as? NSSet)?.count == 2)

    var counted = -1
    let done = DispatchSemaphore(value: 0)
    container.performBackgroundTask { context in
        counted = (try? context.count(for: ownFetchRequest("Volume", NSManagedObject.self))) ?? -1
        done.signal()
    }
    done.wait()
    precondition(counted == 2)
}

// MARK: - areas tested in their own files

testMessages()
testArchiving()
testReferences()
testMigration()
testHistory()
testCustomStores()
testRemaining()

print("CoreData tests passed")
