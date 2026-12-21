import Foundation

@objc @implementation
extension NSSaveChangesRequest {
    @nonobjc final private var storedInserted: Set<NSManagedObject>?
    @nonobjc final private var storedUpdated: Set<NSManagedObject>?
    @nonobjc final private var storedDeleted: Set<NSManagedObject>?
    @nonobjc final private var storedLocked: Set<NSManagedObject>?

    /// Makes a save request for the given sets of objects; a nil set stays nil.
    @objc(initWithInsertedObjects:updatedObjects:deletedObjects:lockedObjects:)
    init(inserted insertedObjects: Set<NSManagedObject>?, updated updatedObjects: Set<NSManagedObject>?, deleted deletedObjects: Set<NSManagedObject>?, locked lockedObjects: Set<NSManagedObject>?) {
        storedInserted = insertedObjects
        storedUpdated = updatedObjects
        storedDeleted = deletedObjects
        storedLocked = lockedObjects
        super.init()
    }

    /// The objects the save inserts.
    @objc(insertedObjects)
    var insertedObjects: Set<NSManagedObject>? { storedInserted }

    /// The objects the save updates.
    @objc(updatedObjects)
    var updatedObjects: Set<NSManagedObject>? { storedUpdated }

    /// The objects the save deletes.
    @objc(deletedObjects)
    var deletedObjects: Set<NSManagedObject>? { storedDeleted }

    /// The unchanged objects whose versions the save checks.
    @objc(lockedObjects)
    var lockedObjects: Set<NSManagedObject>? { storedLocked }

    /// A request for the same objects.
    public override func copy(with zone: NSZone? = nil) -> Any {
        NSSaveChangesRequest(inserted: storedInserted, updated: storedUpdated, deleted: storedDeleted, locked: storedLocked)
    }
}
