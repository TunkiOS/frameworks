import Foundation
import CoreDataPrivate
import CoreModel

@objc @implementation
extension NSIncrementalStore {
    @nonobjc final let references = ReferenceTable()

    /// Runs a fetch or save request; subclasses override it. The base class runs none.
    @objc(executeRequest:withContext:error:)
    func execute(_ request: NSPersistentStoreRequest, with context: NSManagedObjectContext?) throws -> Any {
        throw NSError(domain: NSCocoaErrorDomain, code: NSPersistentStoreUnsupportedRequestTypeError,
                      userInfo: [NSLocalizedDescriptionKey: "\(Swift.type(of: self)) does not run requests."])
    }

    /// The values of an object; subclasses override it. The base class has none.
    @objc(newValuesForObjectWithID:withContext:error:)
    func newValuesForObject(with objectID: NSManagedObjectID, with context: NSManagedObjectContext) throws -> NSIncrementalStoreNode {
        throw NSError(domain: NSCocoaErrorDomain, code: NSPersistentStoreOperationError,
                      userInfo: [NSLocalizedDescriptionKey: "\(Swift.type(of: self)) gives no values for \(objectID)."])
    }

    /// The objects a relationship of an object links to; subclasses override it. The base class
    /// has none.
    @objc(newValueForRelationship:forObjectWithID:withContext:error:)
    func newValue(forRelationship relationship: NSRelationshipDescription, forObjectWith objectID: NSManagedObjectID, with context: NSManagedObjectContext?) throws -> Any {
        throw NSError(domain: NSCocoaErrorDomain, code: NSPersistentStoreOperationError,
                      userInfo: [NSLocalizedDescriptionKey: "\(Swift.type(of: self)) gives no value for \(relationship.name)."])
    }

    // QUIRK: the identifier for a new store is a new UUID string. Observed on macOS 27 by calling
    // +identifierForNewStoreAtURL: on the base class; pinned by Tests/CustomStores.swift.
    /// A new identifier for a store being made at the URL.
    @objc(identifierForNewStoreAtURL:)
    class func identifierForNewStore(at storeURL: URL) -> Any {
        UUID().uuidString
    }

    /// Permanent IDs for new objects, each from a new UUID string as its reference object;
    /// subclasses override it to choose their own.
    @objc(obtainPermanentIDsForObjects:error:)
    func obtainPermanentIDs(for array: [NSManagedObject]) throws -> [NSManagedObjectID] {
        array.map { newObjectID(for: $0.entity, referenceObject: UUID().uuidString) }
    }

    /// Told when a context starts using objects of the store; subclasses override it.
    @objc(managedObjectContextDidRegisterObjectsWithIDs:)
    func managedObjectContextDidRegisterObjects(with objectIDs: [NSManagedObjectID]) {
    }

    /// Told when a context stops using objects of the store; subclasses override it.
    @objc(managedObjectContextDidUnregisterObjectsWithIDs:)
    func managedObjectContextDidUnregisterObjects(with objectIDs: [NSManagedObjectID]) {
    }

    /// The ID of the entity's object with the reference object, which the store chose.
    @objc(newObjectIDForEntity:referenceObject:)
    func newObjectID(for entity: NSEntityDescription, referenceObject data: Any) -> NSManagedObjectID {
        references.objectID(for: entity, reference: data, in: self)
    }

    /// The reference object an ID of the store was made from.
    @objc(referenceObjectForObjectID:)
    func referenceObject(for objectID: NSManagedObjectID) -> Any {
        references.reference(for: objectID.engineID.rowKey) as Any
    }
}

extension NSIncrementalStore {
    // QUIRK: a save asks the store for permanent IDs of the new objects, then runs a save request
    // holding the inserted, updated and deleted objects, with nil for kinds it has none of. Observed
    // on macOS 27 by logging the overridden methods of a subclass across saves; pinned by
    // Tests/CustomStores.swift.
    /// Gives new objects their reference objects, then runs a save request for the changes.
    @nonobjc final func commit(inserted: [NSManagedObject], updated: [NSManagedObject], deleted: [NSManagedObject],
                               in context: NSManagedObjectContext) throws {
        if !inserted.isEmpty {
            let ids = try obtainPermanentIDs(for: inserted)
            for (object, id) in zip(inserted, ids) {
                guard let reference = references.reference(for: id.engineID.rowKey) else { continue }
                let own = object.objectID.engineID
                references.bind(own.rowKey, entity: own.entityName, to: reference)
            }
        }
        func set(_ objects: [NSManagedObject]) -> Set<NSManagedObject>? {
            objects.isEmpty ? nil : Set(objects)
        }
        let request = NSSaveChangesRequest(inserted: set(inserted), updated: set(updated), deleted: set(deleted), locked: nil)
        _ = try execute(request, with: context)
    }
}
