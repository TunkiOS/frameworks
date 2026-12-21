import Foundation
import CoreDataPrivate

@objc @implementation
extension NSPersistentHistoryTransaction {
    @nonobjc final var record = HistoryTransaction(number: 0, timestamp: 0, author: nil, contextName: nil, bundleID: "", processID: "",
                                                   storeIdentifier: "", changes: [])
    @nonobjc final var storedChanges: [NSPersistentHistoryChange]?

    // QUIRK: the history entities are described only for a context: the class methods without one
    // give nil. Observed on macOS 27 by reading +entityDescription and +fetchRequest; pinned by
    // Tests/History.swift.
    /// The description of the history's transactions, for fetch requests that narrow a history
    /// request; its properties are the transaction's.
    @objc(entityDescriptionWithContext:)
    class func entityDescription(with context: NSManagedObjectContext) -> NSEntityDescription? {
        HistoryEntities.transaction
    }

    /// Nil: the description needs a context.
    @objc(entityDescription)
    class var entityDescription: NSEntityDescription? { nil }

    /// Nil: a fetch request needs the description, which needs a context.
    @objc(fetchRequest)
    class var fetchRequest: NSFetchRequest<any NSFetchRequestResult>? { nil }

    /// When the save happened.
    @objc(timestamp)
    var timestamp: Date { Date(timeIntervalSinceReferenceDate: record.timestamp) }

    /// The changes of the save; nil when the request asked for transactions only.
    @objc(changes)
    var changes: [NSPersistentHistoryChange]? { storedChanges }

    /// The transaction's number, increasing in its store.
    @objc(transactionNumber)
    var transactionNumber: Int64 { record.number }

    /// The identifier of the store saved to.
    @objc(storeID)
    var storeID: String { record.storeIdentifier }

    /// The bundle identifier of the program that saved.
    @objc(bundleID)
    var bundleID: String { record.bundleID }

    /// The process identifier of the program that saved.
    @objc(processID)
    var processID: String { record.processID }

    /// The name of the context that saved.
    @objc(contextName)
    var contextName: String? { record.contextName }

    /// The author the saving context gave.
    @objc(author)
    var author: String? { record.author }

    /// The token marking this transaction in its store.
    @objc(token)
    var token: NSPersistentHistoryToken { NSPersistentHistoryToken.make([record.storeIdentifier: record.number]) }

    // QUIRK: the notification is a did-save-object-IDs notification with no object, holding sets of
    // the inserted, updated and deleted IDs under the keys that have any. Observed on macOS 27 by
    // reading objectIDNotification of fetched transactions; pinned by Tests/History.swift.
    /// A notification of the transaction's changes, for mergeChangesFromContextDidSaveNotification:.
    @objc(objectIDNotification)
    func objectIDNotification() -> Notification {
        var sets: [String: NSMutableSet] = [:]
        for change in storedChanges ?? [] {
            let key: String
            switch change.changeType {
            case .insert: key = NSInsertedObjectIDsKey
            case .update: key = NSUpdatedObjectIDsKey
            default: key = NSDeletedObjectIDsKey
            }
            let set = sets[key] ?? NSMutableSet()
            set.add(change.changedObjectID)
            sets[key] = set
        }
        return Notification(name: .NSManagedObjectContextDidSaveObjectIDs, object: nil, userInfo: sets)
    }

    /// Transactions do not change, so a copy is the transaction itself.
    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        self
    }
}

extension NSPersistentHistoryTransaction {
    /// The transaction for a record, with its changes made for the coordinator's IDs, or none.
    @nonobjc static func make(_ record: HistoryTransaction, coordinator: NSPersistentStoreCoordinator, withChanges: Bool) -> NSPersistentHistoryTransaction {
        let transaction = (self as AnyObject).perform(NSSelectorFromString("new"))!.takeRetainedValue() as! NSPersistentHistoryTransaction
        transaction.record = record
        if withChanges {
            transaction.storedChanges = record.changes.map { NSPersistentHistoryChange.make($0, transaction: transaction, coordinator: coordinator) }
        }
        return transaction
    }

    /// The transaction as text: its number, time, bundle, process, context name, author and changes.
    public override var description: String {
        let changes = storedChanges.map { ($0 as NSArray).description } ?? "(null)"
        return "<NSPersistentHistoryTransaction: \(record.number), \(timestamp), \(record.bundleID), \(record.processID), "
            + "\(record.contextName ?? "(null)"), \(record.author ?? "(null)"), \(changes)>"
    }
}
