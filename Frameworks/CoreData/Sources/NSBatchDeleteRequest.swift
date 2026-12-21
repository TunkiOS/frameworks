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

    // QUIRK: a request made from object IDs needs at least one, or raises
    // NSInvalidArgumentException; its fetch request is for the first ID's entity, matches SELF IN
    // the IDs and returns IDs without property values or pending changes. Observed on macOS 27 by
    // making requests from no IDs and from one; pinned by Tests/Remaining.swift.
    /// Makes a request deleting the objects with the given IDs.
    @objc(initWithObjectIDs:)
    convenience init(objectIDs objects: [NSManagedObjectID]) {
        guard let first = objects.first else {
            raiseException(.invalidArgumentException, "A batch delete request needs at least one object ID.")
        }
        let fetch = makeFetchRequest((first.entity.name ?? "") as NSString)
        fetch.predicate = NSPredicate(format: "SELF IN %@", objects)
        fetch.resultType = .managedObjectIDResultType
        fetch.includesPropertyValues = false
        fetch.includesPendingChanges = false
        self.init(fetchRequest: fetch)
        deletedObjectIDs = objects
    }

    /// What the request reports back; only a status by default.
    @objc(resultType)
    var resultType: NSBatchDeleteRequestResultType {
        get { storedResultType }
        set { storedResultType = newValue }
    }

    /// A request deleting the same objects, with the same result type.
    public override func copy(with zone: NSZone? = nil) -> Any {
        guard let storedFetchRequest else { return self }
        let copy = NSBatchDeleteRequest(fetchRequest: storedFetchRequest)
        copy.deletedObjectIDs = deletedObjectIDs
        copy.storedResultType = storedResultType
        return copy
    }

    /// The fetch request choosing the objects to delete.
    @objc(fetchRequest)
    var fetchRequest: NSFetchRequest<any NSFetchRequestResult> {
        guard let request = storedFetchRequest else {
            raiseException(.internalInconsistencyException, "The batch delete request was made without a fetch request.")
        }
        return request
    }
}
