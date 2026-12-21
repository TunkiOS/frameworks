import Foundation
import CoreData

// Stores a program writes itself, as subclasses of NSAtomicStore and NSIncrementalStore, driven
// the way the system framework was observed to drive them.

nonisolated(unsafe) private var calls: [String] = []
/// The rows the atomic test store saved last, by reference object.
nonisolated(unsafe) private var atomicSaved: [String: [String: Any]] = [:]
/// The rows the incremental test store holds, by reference object.
nonisolated(unsafe) private var incrementalRows: [String: [String: Any]] = [:]

/// An atomic store that loads two items, the second a child of the first, and records saves.
@objc(CDTAtomicStore)
final class AtomicTestStore: NSAtomicStore {
    override func loadMetadata() throws {
        metadata = [NSStoreTypeKey: "CDTAtomic", NSStoreUUIDKey: "ATOMIC-STORE"]
    }

    override func load() throws {
        calls.append("load")
        let item = persistentStoreCoordinator!.managedObjectModel.entitiesByName["Item"]!
        let first = NSAtomicStoreCacheNode(objectID: objectID(for: item, withReferenceObject: "first"))
        first.setValue(5, forKey: "n")
        first.setValue("hello", forKey: "s")
        let second = NSAtomicStoreCacheNode(objectID: objectID(for: item, withReferenceObject: 42))
        second.setValue(6, forKey: "n")
        second.setValue(first, forKey: "parent")
        addCacheNodes([first, second])
    }

    override func save() throws {
        calls.append("save")
        atomicSaved = [:]
        for node in cacheNodes() {
            atomicSaved["\(referenceObject(for: node.objectID))"] = (node.propertyCache as? [String: Any]) ?? [:]
        }
    }

    override func newReferenceObject(for managedObject: NSManagedObject) -> Any {
        calls.append("newReference")
        return "ref-\(managedObject.value(forKey: "n")!)"
    }

    override func newCacheNode(for managedObject: NSManagedObject) -> NSAtomicStoreCacheNode {
        calls.append("newNode")
        let node = NSAtomicStoreCacheNode(objectID: managedObject.objectID)
        updateCacheNode(node, from: managedObject)
        return node
    }

    override func updateCacheNode(_ node: NSAtomicStoreCacheNode, from managedObject: NSManagedObject) {
        calls.append("update \(referenceObject(for: managedObject.objectID))")
        for key in ["n", "s"] { node.setValue(managedObject.value(forKey: key), forKey: key) }
        let parent = managedObject.value(forKey: "parent") as? NSManagedObject
        node.setValue(parent.flatMap { cacheNode(for: $0.objectID) }, forKey: "parent")
    }

    override func willRemoveCacheNodes(_ cacheNodes: Set<NSAtomicStoreCacheNode>) {
        calls.append("willRemove \(cacheNodes.count)")
    }
}

/// An atomic store that names no type in its metadata.
@objc(CDTBareAtomicStore)
final class BareAtomicStore: NSAtomicStore {}

/// An incremental store over the rows above.
@objc(CDTIncrementalStore)
final class IncrementalTestStore: NSIncrementalStore {
    override func loadMetadata() throws {
        metadata = [NSStoreTypeKey: "CDTIncremental", NSStoreUUIDKey: "INCREMENTAL-STORE"]
    }

    override func execute(_ request: NSPersistentStoreRequest, with context: NSManagedObjectContext?) throws -> Any {
        if request.requestType == .fetchRequestType {
            calls.append("fetch")
            let item = persistentStoreCoordinator!.managedObjectModel.entitiesByName["Item"]!
            return incrementalRows.keys.sorted().map { newObjectID(for: item, referenceObject: $0) }
        }
        guard let save = request as? NSSaveChangesRequest else { return [Any]() }
        calls.append("save \(save.insertedObjects?.count ?? -1) \(save.updatedObjects?.count ?? -1) \(save.deletedObjects?.count ?? -1)")
        for object in (save.insertedObjects ?? []).union(save.updatedObjects ?? []) {
            incrementalRows[referenceObject(for: object.objectID) as! String] = ["n": object.value(forKey: "n") as Any]
        }
        for object in save.deletedObjects ?? [] { incrementalRows[referenceObject(for: object.objectID) as! String] = nil }
        return [Any]()
    }

    override func newValuesForObject(with objectID: NSManagedObjectID, with context: NSManagedObjectContext) throws -> NSIncrementalStoreNode {
        let reference = referenceObject(for: objectID) as! String
        calls.append("values \(reference)")
        return NSIncrementalStoreNode(objectID: objectID, withValues: incrementalRows[reference] ?? [:], version: 1)
    }

    override func newValue(forRelationship relationship: NSRelationshipDescription, forObjectWith objectID: NSManagedObjectID,
                           with context: NSManagedObjectContext?) throws -> Any {
        [NSManagedObjectID]()
    }

    override func obtainPermanentIDs(for array: [NSManagedObject]) throws -> [NSManagedObjectID] {
        calls.append("obtain \(array.count)")
        return array.map { newObjectID(for: $0.entity, referenceObject: "new\($0.value(forKey: "n")!)") }
    }
}

/// A model of items with a number, a text and a parent whose children are its kids.
private func treeModel() -> (NSManagedObjectModel, NSEntityDescription) {
    let item = NSEntityDescription()
    item.name = "Item"
    item.managedObjectClassName = "NSManagedObject"
    let parent = NSRelationshipDescription()
    parent.name = "parent"
    parent.destinationEntity = item
    parent.maxCount = 1
    let kids = NSRelationshipDescription()
    kids.name = "kids"
    kids.destinationEntity = item
    kids.maxCount = 0
    parent.inverseRelationship = kids
    kids.inverseRelationship = parent
    item.properties = [attribute("n", .integer64), attribute("s", .string), parent, kids]
    let model = NSManagedObjectModel()
    model.entities = [item]
    return (model, item)
}

/// A main-queue context on a new store of the registered type.
private func customContext(_ model: NSManagedObjectModel, _ type: String) throws -> NSManagedObjectContext {
    let coordinator = NSPersistentStoreCoordinator(managedObjectModel: model)
    _ = try coordinator.addPersistentStore(ofType: type, configurationName: nil, at: URL(fileURLWithPath: "/tmp/\(type)"), options: nil)
    let context = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
    context.persistentStoreCoordinator = coordinator
    return context
}

func testCustomStores() {
    let (model, item) = treeModel()
    NSPersistentStoreCoordinator.registerStoreClass(AtomicTestStore.self, forStoreType: "CDTAtomic")
    NSPersistentStoreCoordinator.registerStoreClass(BareAtomicStore.self, forStoreType: "CDTBare")
    NSPersistentStoreCoordinator.registerStoreClass(IncrementalTestStore.self, forStoreType: "CDTIncremental")

    // Metadata must name the store's type.
    do {
        _ = try customContext(model, "CDTBare")
        preconditionFailure("a store whose metadata names no type")
    } catch let error as NSError {
        precondition(error.code == NSPersistentStoreIncompatibleSchemaError && error.userInfo["reason"] != nil)
    }

    // An atomic store: its nodes are the objects, under IDs made from their references.
    calls = []
    let atomic = try! customContext(model, "CDTAtomic")
    let store = atomic.persistentStoreCoordinator!.persistentStores[0] as! AtomicTestStore
    precondition(calls == ["load"] && store.identifier == "ATOMIC-STORE" && store.type == "CDTAtomic")
    precondition(store.metadata[NSStoreModelVersionHashesKey] != nil && store.cacheNodes().count == 2)
    let firstID = store.objectID(for: item, withReferenceObject: "first")
    precondition(firstID.uriRepresentation().absoluteString == "x-coredata://ATOMIC-STORE/Item/pfirst")
    precondition(store.referenceObject(for: firstID) as? String == "first" && store.objectID(for: item, withReferenceObject: "first") == firstID)
    precondition(store.cacheNode(for: firstID)?.value(forKey: "s") as? String == "hello")
    let request = NSFetchRequest<NSManagedObject>(entityName: "Item")
    request.sortDescriptors = [NSSortDescriptor(key: "n", ascending: true)]
    let items = try! atomic.fetch(request)
    precondition(items.map { $0.value(forKey: "n") as! Int } == [5, 6])
    precondition(items[0].value(forKey: "s") as? String == "hello" && (items[1].value(forKey: "parent") as? NSManagedObject) == items[0])

    // Saving: references and nodes for new objects, the nodes going, then updates and a save.
    calls = []
    let added = NSManagedObject(entity: item, insertInto: atomic)
    added.setValue(7, forKey: "n")
    added.setValue(items[0], forKey: "parent")
    items[1].setValue("changed", forKey: "s")
    try! atomic.save()
    precondition(Array(calls.prefix(4)) == ["newReference", "newNode", "update ref-7", "willRemove 0"] && calls.last == "save")
    precondition(calls.contains("update 42"))
    precondition(store.referenceObject(for: added.objectID) as? String == "ref-7")
    precondition(atomicSaved["42"]?["s"] as? String == "changed" && atomicSaved["ref-7"]?["n"] as? Int == 7)
    calls = []
    atomic.delete(items[1])
    try! atomic.save()
    precondition(calls.first == "willRemove 1" && calls.last == "save" && atomicSaved.count == 2 && atomicSaved["42"] == nil)

    // An incremental store: objects come from its fetches and values; saves become save requests.
    calls = []
    incrementalRows = ["a": ["n": 1], "b": ["n": 2]]
    let incremental = try! customContext(model, "CDTIncremental")
    let other = incremental.persistentStoreCoordinator!.persistentStores[0] as! IncrementalTestStore
    precondition(other.identifier == "INCREMENTAL-STORE" && calls == ["fetch", "values a", "values b"])
    let found = try! incremental.fetch(request)
    precondition(found.map { $0.value(forKey: "n") as! Int } == [1, 2] && other.referenceObject(for: found[1].objectID) as? String == "b")
    calls = []
    let made = NSManagedObject(entity: item, insertInto: incremental)
    made.setValue(9, forKey: "n")
    try! incremental.save()
    precondition(calls == ["obtain 1", "save 1 -1 -1"] && other.referenceObject(for: made.objectID) as? String == "new9")
    precondition(incrementalRows["new9"]?["n"] as? Int == 9)
    incremental.delete(found[1])
    try! incremental.save()
    precondition(incrementalRows["b"] == nil)
    precondition(NSIncrementalStore.identifierForNewStore(at: URL(fileURLWithPath: "/tmp/x")) is String)

    // Nodes keep values by name, and a new version replaces them.
    let node = NSIncrementalStoreNode(objectID: made.objectID, withValues: ["n": 3], version: 1)
    precondition(node.value(for: item.propertiesByName["n"]!) as? Int == 3 && node.version == 1 && node.objectID == made.objectID)
    node.update(withValues: ["s": "x"], version: 2)
    precondition(node.value(for: item.propertiesByName["n"]!) == nil && node.version == 2)
}
