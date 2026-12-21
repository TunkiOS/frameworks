import Foundation

@objc @implementation
extension NSPersistentHistoryTransaction {
    @objc(entityDescriptionWithContext:)
    class func entityDescription(with context: NSManagedObjectContext) -> NSEntityDescription? {
        fatalError("not implemented")
    }

    @objc(entityDescription)
    class var entityDescription: NSEntityDescription? { fatalError("not implemented") }

    @objc(fetchRequest)
    class var fetchRequest: NSFetchRequest<any NSFetchRequestResult>? { fatalError("not implemented") }

    @objc(timestamp)
    var timestamp: Date { fatalError("not implemented") }

    @objc(changes)
    var changes: [NSPersistentHistoryChange]? { fatalError("not implemented") }

    @objc(transactionNumber)
    var transactionNumber: Int64 { fatalError("not implemented") }

    @objc(storeID)
    var storeID: String { fatalError("not implemented") }

    @objc(bundleID)
    var bundleID: String { fatalError("not implemented") }

    @objc(processID)
    var processID: String { fatalError("not implemented") }

    @objc(contextName)
    var contextName: String? { fatalError("not implemented") }

    @objc(author)
    var author: String? { fatalError("not implemented") }

    @objc(token)
    var token: NSPersistentHistoryToken { fatalError("not implemented") }

    @objc(objectIDNotification)
    func objectIDNotification() -> Notification {
        fatalError("not implemented")
    }

    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        fatalError("not implemented")
    }
}
