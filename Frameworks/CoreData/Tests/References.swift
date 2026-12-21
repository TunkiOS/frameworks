import Foundation
import CoreData

// Fetch request expressions and model references, as the system framework was observed to
// evaluate and resolve them.

func testReferences() {
    // A fetch expression runs its request in its context, giving the matches or their count.
    let container = NSPersistentContainer(name: "Library", managedObjectModel: libraryModel())
    let description = NSPersistentStoreDescription()
    description.type = NSInMemoryStoreType
    container.persistentStoreDescriptions = [description]
    container.loadPersistentStores { _, error in precondition(error == nil) }
    let context = container.viewContext
    for title in ["A", "B", "C"] {
        Book.made(in: context).title = title
    }
    try! context.save()
    let request = ownFetchRequest("Book", NSManagedObject.self) as! NSFetchRequest<any NSFetchRequestResult>
    request.predicate = NSPredicate(format: "title != 'A'")
    let fetch = NSFetchRequestExpression.expression(forFetch: NSExpression(forConstantValue: request),
                                                    context: NSExpression(forConstantValue: context), countOnly: false)
    let count = NSFetchRequestExpression.expression(forFetch: NSExpression(forVariable: "request"),
                                                    context: NSExpression(forKeyPath: "managedObjectContext"), countOnly: true) as! NSFetchRequestExpression
    precondition(fetch.expressionType.rawValue == 50 && count.isCountOnlyRequest && count.requestExpression.variable == "request")
    precondition((fetch.expressionValue(with: nil, context: nil) as? NSArray)?.count == 2)
    let bindings = NSMutableDictionary(dictionary: ["request": request])
    precondition(count.expressionValue(with: ["managedObjectContext": context] as NSDictionary, context: bindings) as? Int == 2)
    precondition(count.description == "FETCH($request, managedObjectContext, YES)")
    precondition((count.copy() as! NSExpression).isEqual(count) && !count.isEqual(fetch))
    let archived = try! NSKeyedArchiver.archivedData(withRootObject: count, requiringSecureCoding: false)
    let unarchiver = try! NSKeyedUnarchiver(forReadingFrom: archived)
    unarchiver.requiresSecureCoding = false
    unarchiver.setClass(ownClass("NSFetchRequestExpression"), forClassName: "NSFetchRequestExpression")
    let decoded = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as! NSFetchRequestExpression
    precondition(decoded.isCountOnlyRequest && decoded.description == count.description)

    // References resolve to their model when it is first asked for; a missing one to an empty model.
    let model = libraryModel()
    precondition(NSManagedObjectModelReference(model: model, versionChecksum: "sum").resolvedModel === model)
    precondition(NSManagedObjectModelReference(model: model, versionChecksum: "sum").versionChecksum == "sum")
    let missing = NSManagedObjectModelReference(name: "Missing", in: nil, versionChecksum: "x")
    precondition(missing.resolvedModel.entities.isEmpty && missing.resolvedModel === missing.resolvedModel)
    precondition(NSManagedObjectModelReference(fileURL: URL(fileURLWithPath: "/nonexistent.mom"), versionChecksum: "x").resolvedModel.entities.isEmpty)

    let directory = scratchDirectory()
    let compiled = directory.appendingPathComponent("Library.mom")
    let momc = Process()
    momc.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
    momc.arguments = ["momc", URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("Library.xcdatamodel").path, compiled.path]
    try! momc.run()
    momc.waitUntilExit()
    let fromFile = NSManagedObjectModelReference(fileURL: compiled, versionChecksum: "x").resolvedModel
    precondition(fromFile.entitiesByName.keys.sorted() == ["Shelf", "Volume"])
    let bundle = Bundle(path: directory.path)!
    precondition(NSManagedObjectModelReference(name: "Library", in: bundle, versionChecksum: "x").resolvedModel.entities.count == 2)
    let byHashes = NSManagedObjectModelReference(entityVersionHashes: fromFile.entityVersionHashesByName, in: bundle, versionChecksum: "x")
    precondition(byHashes.resolvedModel.entityVersionHashesByName == fromFile.entityVersionHashesByName)
}
