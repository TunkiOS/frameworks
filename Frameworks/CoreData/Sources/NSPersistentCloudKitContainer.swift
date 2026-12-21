import Foundation

@objc @implementation
extension NSPersistentCloudKitContainer {
    @objc(initializeCloudKitSchemaWithOptions:error:)
    func initializeCloudKitSchema(options: NSPersistentCloudKitContainerSchemaInitializationOptions = []) throws {
        fatalError("not implemented")
    }

    @objc(canUpdateRecordForManagedObjectWithID:)
    func canUpdateRecord(forManagedObjectWith objectID: NSManagedObjectID) -> Bool {
        fatalError("not implemented")
    }

    @objc(canDeleteRecordForManagedObjectWithID:)
    func canDeleteRecord(forManagedObjectWith objectID: NSManagedObjectID) -> Bool {
        fatalError("not implemented")
    }

    @objc(canModifyManagedObjectsInStore:)
    func canModifyManagedObjects(in store: NSPersistentStore) -> Bool {
        fatalError("not implemented")
    }
}
