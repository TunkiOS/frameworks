import Foundation

@objc @implementation
extension NSPersistentHistoryChange {
    @objc(entityDescriptionWithContext:)
    class func entityDescription(with context: NSManagedObjectContext) -> NSEntityDescription? {
        fatalError("not implemented")
    }

    @objc(entityDescription)
    class var entityDescription: NSEntityDescription? { fatalError("not implemented") }

    @objc(fetchRequest)
    class var fetchRequest: NSFetchRequest<any NSFetchRequestResult>? { fatalError("not implemented") }

    @objc(changeID)
    var changeID: Int64 { fatalError("not implemented") }

    @objc(changedObjectID)
    var changedObjectID: NSManagedObjectID { fatalError("not implemented") }

    @objc(changeType)
    var changeType: NSPersistentHistoryChangeType { fatalError("not implemented") }

    @objc(tombstone)
    var tombstone: [AnyHashable : Any]? { fatalError("not implemented") }

    @objc(transaction)
    var transaction: NSPersistentHistoryTransaction? { fatalError("not implemented") }

    @objc(updatedProperties)
    var updatedProperties: Set<NSPropertyDescription>? { fatalError("not implemented") }

    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        fatalError("not implemented")
    }
}
