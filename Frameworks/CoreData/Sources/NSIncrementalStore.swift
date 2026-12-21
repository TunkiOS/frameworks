import Foundation

@objc @implementation
extension NSIncrementalStore {
    @objc(executeRequest:withContext:error:)
    func execute(_ request: NSPersistentStoreRequest, with context: NSManagedObjectContext?) throws -> Any {
        fatalError("not implemented")
    }

    @objc(newValuesForObjectWithID:withContext:error:)
    func newValuesForObject(with objectID: NSManagedObjectID, with context: NSManagedObjectContext) throws -> NSIncrementalStoreNode {
        fatalError("not implemented")
    }

    @objc(newValueForRelationship:forObjectWithID:withContext:error:)
    func newValue(forRelationship relationship: NSRelationshipDescription, forObjectWith objectID: NSManagedObjectID, with context: NSManagedObjectContext?) throws -> Any {
        fatalError("not implemented")
    }

    @objc(identifierForNewStoreAtURL:)
    class func identifierForNewStore(at storeURL: URL) -> Any {
        fatalError("not implemented")
    }

    @objc(obtainPermanentIDsForObjects:error:)
    func obtainPermanentIDs(for array: [NSManagedObject]) throws -> [NSManagedObjectID] {
        fatalError("not implemented")
    }

    @objc(managedObjectContextDidRegisterObjectsWithIDs:)
    func managedObjectContextDidRegisterObjects(with objectIDs: [NSManagedObjectID]) {
        fatalError("not implemented")
    }

    @objc(managedObjectContextDidUnregisterObjectsWithIDs:)
    func managedObjectContextDidUnregisterObjects(with objectIDs: [NSManagedObjectID]) {
        fatalError("not implemented")
    }

    @objc(newObjectIDForEntity:referenceObject:)
    func newObjectID(for entity: NSEntityDescription, referenceObject data: Any) -> NSManagedObjectID {
        fatalError("not implemented")
    }

    @objc(referenceObjectForObjectID:)
    func referenceObject(for objectID: NSManagedObjectID) -> Any {
        fatalError("not implemented")
    }
}
