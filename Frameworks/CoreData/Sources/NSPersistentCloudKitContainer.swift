import Foundation

// QUIRK: in a container none of whose stores syncs with CloudKit, every object can be updated and
// deleted, every store modified, and initializing the CloudKit schema fails with error 134060.
// Observed on macOS 27 with a container whose store description has no CloudKit options; pinned by
// Tests/Remaining.swift. Stores here never sync with CloudKit, so the container always acts so.
@objc @implementation
extension NSPersistentCloudKitContainer {
    /// Fails: no store of the container syncs with CloudKit, so there is no schema to make.
    @objc(initializeCloudKitSchemaWithOptions:error:)
    func initializeCloudKitSchema(options: NSPersistentCloudKitContainerSchemaInitializationOptions = []) throws {
        throw NSError(domain: NSCocoaErrorDomain, code: NSCoreDataError, userInfo: [
            NSLocalizedFailureReasonErrorKey: "The CloudKit schema cannot be initialized: no store of the coordinator uses CloudKit."])
    }

    /// Whether the object's record may be changed: always, as no record is shared.
    @objc(canUpdateRecordForManagedObjectWithID:)
    func canUpdateRecord(forManagedObjectWith objectID: NSManagedObjectID) -> Bool {
        true
    }

    /// Whether the object's record may be deleted: always, as no record is shared.
    @objc(canDeleteRecordForManagedObjectWithID:)
    func canDeleteRecord(forManagedObjectWith objectID: NSManagedObjectID) -> Bool {
        true
    }

    /// Whether objects in the store may be changed: always, as no store holds shared records.
    @objc(canModifyManagedObjectsInStore:)
    func canModifyManagedObjects(in store: NSPersistentStore) -> Bool {
        true
    }
}
