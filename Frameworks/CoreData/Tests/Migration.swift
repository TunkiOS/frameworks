import Foundation
import CoreData

// Mapping models, migration managers and policies, and the migration a coordinator runs when a
// store was made for another model, as the system framework was observed to behave.

/// A policy that makes destination books as the base class does, then upper-cases their titles.
@objc(CDTShoutingPolicy)
final class ShoutingPolicy: NSEntityMigrationPolicy {
    nonisolated(unsafe) static var begun = 0

    override func begin(_ mapping: NSEntityMapping, with manager: NSMigrationManager) throws {
        ShoutingPolicy.begun += 1
        try super.begin(mapping, with: manager)
    }

    override func createDestinationInstances(forSource sInstance: NSManagedObject, in mapping: NSEntityMapping, manager: NSMigrationManager) throws {
        try super.createDestinationInstances(forSource: sInstance, in: mapping, manager: manager)
        for made in manager.destinationInstances(forEntityMappingName: mapping.name, sourceInstances: [sInstance]) {
            made.setValue((sInstance.value(forKey: "title") as? String)?.uppercased(), forKey: "title")
        }
    }
}

/// The library model with books changed: a rating renamed to a score, and a required subtitle.
private func revisedLibraryModel() -> NSManagedObjectModel {
    let model = libraryModel()
    let book = model.entitiesByName["Book"]!
    book.managedObjectClassName = "NSManagedObject"
    model.entitiesByName["Author"]!.managedObjectClassName = "NSManagedObject"
    let score = attribute("score", .double)
    score.renamingIdentifier = "rating"
    let subtitle = attribute("subtitle", .string, optional: false)
    subtitle.defaultValue = "none"
    book.properties = book.properties.filter { $0.name != "rating" } + [score, subtitle]
    return model
}

/// A coordinator with an SQLite store at the URL, and a main-queue context on it.
private func open(_ model: NSManagedObjectModel, _ url: URL, options: [AnyHashable: Any]? = nil) throws -> NSManagedObjectContext {
    let coordinator = NSPersistentStoreCoordinator(managedObjectModel: model)
    try coordinator.addPersistentStore(ofType: NSSQLiteStoreType, configurationName: nil, at: url, options: options)
    let context = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
    context.persistentStoreCoordinator = coordinator
    return context
}

/// Fills a store with one author and two books.
private func fillLibrary(_ url: URL) {
    let context = try! open(libraryModel(), url)
    let author = Author.made(in: context)
    author.name = "Ada"
    for (title, rating) in [("first", 1.5), ("second", 4.0)] {
        let book = Book.made(in: context)
        book.title = title
        book.rating = rating
        book.author = author
    }
    try! context.save()
    for store in context.persistentStoreCoordinator!.persistentStores { try! context.persistentStoreCoordinator!.remove(store) }
}

private func books(_ context: NSManagedObjectContext) -> [NSManagedObject] {
    let request = ownFetchRequest("Book", NSManagedObject.self)
    request.sortDescriptors = [NSSortDescriptor(key: "title", ascending: true)]
    return try! context.fetch(request)
}

/// A model of one entity, Shelf.
private func other() -> NSManagedObjectModel {
    let model = NSManagedObjectModel()
    let shelf = NSEntityDescription()
    shelf.name = "Shelf"
    model.entities = [shelf]
    return model
}

func testMigration() {
    // Mappings start out empty; a mapping with no name is named after its entities.
    let blank = NSEntityMapping()
    precondition(blank.name == "(null)->(null)" && blank.mappingType == .undefinedEntityMappingType && blank.attributeMappings?.isEmpty == true)
    blank.sourceEntityName = "A"
    precondition(blank.name == "A->(null)")
    precondition(NSMappingModel().entityMappings.isEmpty && NSMappingModel(contentsOf: nil) == nil)
    precondition(NSMappingModel(contentsOf: URL(fileURLWithPath: "/nonexistent.cdm")) == nil)
    precondition(NSMappingModel(from: nil, forSourceModel: libraryModel(), destinationModel: revisedLibraryModel()) == nil)

    // The class factory methods the headers declare are sent to the classes.
    precondition(NSManagedObjectModel(byMerging: [libraryModel(), other()])?.entities.count == 3)
    precondition(NSManagedObjectModel(byMerging: nil) == nil)
    let libraryMetadata = [NSStoreModelVersionHashesKey: libraryModel().entityVersionHashesByName]
    precondition(NSManagedObjectModel(byMerging: [libraryModel()], forStoreMetadata: libraryMetadata) != nil)
    precondition(NSManagedObjectModel(byMerging: [revisedLibraryModel()], forStoreMetadata: libraryMetadata) == nil)

    // Inferred mappings copy unchanged entities, transform changed ones, add new ones and remove old ones.
    let inferred = try! NSMappingModel.inferredMappingModel(forSourceModel: libraryModel(), destinationModel: revisedLibraryModel())
    precondition(inferred.entityMappings.map(\.name) == ["IEM_Copy_Author", "IEM_Transform_Book"])
    precondition(inferred.entityMappings.map(\.mappingType) == [.copyEntityMappingType, .transformEntityMappingType])
    precondition(inferred.entityMappingsByName["IEM_Transform_Book"]?.sourceExpression?.description
        .hasPrefix("FETCH(FUNCTION($manager, \"fetchRequestForSourceEntityNamed:predicateString:\" , \"Book\", \"TRUEPREDICATE\")") == true)
    let swapped = try! NSMappingModel.inferredMappingModel(forSourceModel: libraryModel(), destinationModel: other())
    precondition(swapped.entityMappings.map(\.name) == ["IEM_Add_Shelf", "IEM_Remove_Author", "IEM_Remove_Book"])
    precondition(swapped.entityMappings.map(\.mappingType) == [.addEntityMappingType, .removeEntityMappingType, .removeEntityMappingType])

    // A store made for another model opens only when migration is asked for.
    let directory = scratchDirectory()
    let url = directory.appendingPathComponent("Library.sqlite")
    fillLibrary(url)
    let identifier = try! NSPersistentStoreCoordinator.metadataForPersistentStore(ofType: NSSQLiteStoreType, at: url)[NSStoreUUIDKey] as! String
    let recorded = try! NSPersistentStoreCoordinator.metadataForPersistentStore(ofType: NSSQLiteStoreType, at: url)
    precondition(recorded[NSStoreModelVersionHashesKey] as? [String: Data] == libraryModel().entityVersionHashesByName)
    do {
        _ = try open(revisedLibraryModel(), url)
        preconditionFailure("an incompatible store opened")
    } catch let error as NSError {
        precondition(error.domain == NSCocoaErrorDomain && error.code == NSPersistentStoreIncompatibleVersionHashError)
        precondition(error.userInfo["metadata"] != nil && error.userInfo["reason"] != nil)
    }
    do {
        _ = try open(revisedLibraryModel(), url, options: [NSMigratePersistentStoresAutomaticallyOption: true])
        preconditionFailure("a store migrated with no mapping model")
    } catch let error as NSError {
        precondition(error.code == NSMigrationMissingMappingModelError && error.userInfo["sourceModel"] != nil && error.userInfo["destinationModel"] != nil)
    }
    let migrated = try! open(revisedLibraryModel(), url, options: [NSMigratePersistentStoresAutomaticallyOption: true,
                                                                    NSInferMappingModelAutomaticallyOption: true])
    let found = books(migrated)
    precondition(found.map { $0.value(forKey: "title") as? String } == ["first", "second"])
    precondition(found.map { $0.value(forKey: "score") as? Double } == [1.5, 4.0])
    precondition(found.allSatisfy { $0.value(forKey: "subtitle") as? String == "none" })
    precondition(found.allSatisfy { ($0.value(forKey: "author") as? NSManagedObject)?.value(forKey: "name") as? String == "Ada" })
    precondition(migrated.persistentStoreCoordinator!.persistentStores[0].identifier == identifier)
    if #available(macOS 26.4, *) {
        let cached = try! NSPersistentStoreCoordinator.cachedModelForPersistentStore(at: url)
        precondition(cached.entityVersionHashesByName == revisedLibraryModel().entityVersionHashesByName)
    }

    // A manager runs a mapping model's policies, and keeps the instances it associated.
    let source = directory.appendingPathComponent("Source.sqlite")
    let destination = directory.appendingPathComponent("Destination.sqlite")
    fillLibrary(source)
    let mapping = try! NSMappingModel.inferredMappingModel(forSourceModel: libraryModel(), destinationModel: revisedLibraryModel())
    mapping.entityMappingsByName["IEM_Transform_Book"]!.entityMigrationPolicyClassName = "CDTShoutingPolicy"
    let manager = NSMigrationManager(sourceModel: libraryModel(), destinationModel: revisedLibraryModel())
    precondition(manager.usesStoreSpecificMigrationManager && manager.migrationProgress == 0)
    try! manager.migrateStore(from: source, sourceType: NSSQLiteStoreType, options: nil, with: mapping,
                              toDestinationURL: destination, destinationType: NSSQLiteStoreType, destinationOptions: nil)
    precondition(ShoutingPolicy.begun == 1 && manager.migrationProgress == 1)
    precondition(manager.destinationInstances(forEntityMappingName: "IEM_Transform_Book", sourceInstances: nil).count == 2)
    precondition(manager.sourceInstances(forEntityMappingName: "IEM_Copy_Author", destinationInstances: nil).count == 1)
    let shouted = books(try! open(revisedLibraryModel(), destination))
    precondition(shouted.map { $0.value(forKey: "title") as? String } == ["FIRST", "SECOND"])

    // Mapping models archive, and are found in a bundle by their entities' hashes.
    let bundleDirectory = directory.appendingPathComponent("Mappings.bundle")
    try! FileManager.default.createDirectory(at: bundleDirectory, withIntermediateDirectories: true)
    let archived = try! NSKeyedArchiver.archivedData(withRootObject: mapping, requiringSecureCoding: false)
    try! archived.write(to: bundleDirectory.appendingPathComponent("Library.cdm"))
    let read = NSMappingModel(contentsOf: bundleDirectory.appendingPathComponent("Library.cdm"))!
    precondition(read.entityMappings.map(\.name) == mapping.entityMappings.map(\.name))
    precondition(read.entityMappingsByName["IEM_Transform_Book"]?.entityMigrationPolicyClassName == "CDTShoutingPolicy")
    precondition(read.entityMappingsByName["IEM_Transform_Book"]?.attributeMappings?.count == 6)
    let bundle = Bundle(path: bundleDirectory.path)!
    precondition(NSMappingModel(from: [bundle], forSourceModel: libraryModel(), destinationModel: revisedLibraryModel()) != nil)
    precondition(NSMappingModel(from: [bundle], forSourceModel: revisedLibraryModel(), destinationModel: libraryModel()) == nil)

    // Metadata of every property list type is kept in the store.
    let kept = directory.appendingPathComponent("Kept.sqlite")
    let keeper = try! open(libraryModel(), kept)
    let store = keeper.persistentStoreCoordinator!.persistentStores[0]
    var metadata = store.metadata!
    metadata["count"] = 3
    metadata["blob"] = Data([1, 2])
    store.metadata = metadata
    let reread = try! NSPersistentStoreCoordinator.metadataForPersistentStore(ofType: NSSQLiteStoreType, at: kept)
    precondition(reread["count"] as? Int == 3 && reread["blob"] as? Data == Data([1, 2]))

    // A coordinator moves a store to another location, keeping its objects.
    let coordinator = keeper.persistentStoreCoordinator!
    _ = Author.made(in: keeper)
    try! keeper.save()
    let movedURL = directory.appendingPathComponent("Moved.sqlite")
    let moved = try! coordinator.migratePersistentStore(store, to: movedURL, options: nil, withType: NSSQLiteStoreType)
    precondition(coordinator.persistentStores.count == 1 && coordinator.persistentStores[0] === moved && moved.url == movedURL)
    precondition(try! keeper.count(for: ownFetchRequest("Author", NSManagedObject.self)) == 1)
    precondition(moved.metadata["count"] as? Int == 3)
}
