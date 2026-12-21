import Foundation

@objc @implementation
extension NSBatchDeleteRequest {
    @nonobjc final private var storedFetchRequest: NSFetchRequest<any NSFetchRequestResult>?
    /// The IDs a request made from object IDs deletes.
    @nonobjc final var deletedObjectIDs: [NSManagedObjectID]?
    @nonobjc final private var storedResultType: NSBatchDeleteRequestResultType = NSBatchDeleteRequestResultType(rawValue: 0)!

    /// Makes a request deleting the objects the fetch request matches; the request keeps a copy of it.
    // QUIRK: the request keeps a copy of the fetch request, not the one passed in. Observed on
    // macOS 27 by comparing fetchRequest with the argument of initWithFetchRequest:; pinned by the
    // "requests" block of Tests/main.swift.
    @objc(initWithFetchRequest:)
    init(fetchRequest fetch: NSFetchRequest<any NSFetchRequestResult>) {
        storedFetchRequest = unsafeBitCast(fetch.copy() as AnyObject, to: NSFetchRequest<any NSFetchRequestResult>.self)
        super.init()
    }

    /// Makes a request deleting the objects with the given IDs.
    @objc(initWithObjectIDs:)
    convenience init(objectIDs objects: [NSManagedObjectID]) {
        let entityName = objects.first?.entity.name ?? ""
        let fetch = NSFetchRequest<any NSFetchRequestResult>(entityName: entityName)
        fetch.predicate = NSPredicate(format: "self IN %@", objects)
        self.init(fetchRequest: fetch)
        deletedObjectIDs = objects
    }

    /// What the request reports back; only a status by default.
    @objc(resultType)
    var resultType: NSBatchDeleteRequestResultType {
        get { storedResultType }
        set { storedResultType = newValue }
    }

    /// The fetch request choosing the objects to delete.
    @objc(fetchRequest)
    var fetchRequest: NSFetchRequest<any NSFetchRequestResult> {
        guard let request = storedFetchRequest else { fatalError("not implemented") }
        return request
    }
}
