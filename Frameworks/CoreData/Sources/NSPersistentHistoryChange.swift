import Foundation
import CoreDataPrivate

@objc @implementation
extension NSPersistentHistoryChange {
    @nonobjc final var record = HistoryChange(number: 0, objectID: ManagedObjectID(entityName: "", storeIdentifier: nil, rowKey: .init(rawValue: "")),
                                              kind: .insert, updatedProperties: [], tombstone: [:])
    @nonobjc final var storedObjectID: NSManagedObjectID?
    @nonobjc final var storedProperties: Set<NSPropertyDescription>?
    @nonobjc final var storedTombstone: [AnyHashable: Any]?
    @nonobjc final weak var storedTransaction: NSPersistentHistoryTransaction?

    /// The description of the history's changes, for fetch requests that narrow a history request.
    @objc(entityDescriptionWithContext:)
    class func entityDescription(with context: NSManagedObjectContext) -> NSEntityDescription? {
        HistoryEntities.change
    }

    /// Nil: the description needs a context.
    @objc(entityDescription)
    class var entityDescription: NSEntityDescription? { nil }

    /// Nil: a fetch request needs the description, which needs a context.
    @objc(fetchRequest)
    class var fetchRequest: NSFetchRequest<any NSFetchRequestResult>? { nil }

    /// The change's number, unique in its store.
    @objc(changeID)
    var changeID: Int64 { record.number }

    /// The ID of the object changed.
    @objc(changedObjectID)
    var changedObjectID: NSManagedObjectID { unsafeBitCast(storedObjectID, to: NSManagedObjectID.self) }

    /// Whether the object was inserted, updated or deleted.
    @objc(changeType)
    var changeType: NSPersistentHistoryChangeType { NSPersistentHistoryChangeType(rawValue: record.kind.rawValue) ?? .insert }

    /// For a deletion, the values of the attributes preserved in history; nil otherwise.
    @objc(tombstone)
    var tombstone: [AnyHashable : Any]? { storedTombstone }

    /// The transaction the change belongs to; nil when the request asked for changes only.
    @objc(transaction)
    var transaction: NSPersistentHistoryTransaction? { storedTransaction }

    /// For an update, the properties that changed; nil otherwise.
    @objc(updatedProperties)
    var updatedProperties: Set<NSPropertyDescription>? { storedProperties }

    /// Changes do not change, so a copy is the change itself.
    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        self
    }
}

extension NSPersistentHistoryChange {
    /// The change for a record, its ID and properties those of the coordinator's model.
    @nonobjc static func make(_ record: HistoryChange, transaction: NSPersistentHistoryTransaction?, coordinator: NSPersistentStoreCoordinator) -> NSPersistentHistoryChange {
        let change = (self as AnyObject).perform(NSSelectorFromString("new"))!.takeRetainedValue() as! NSPersistentHistoryChange
        change.record = record
        change.storedTransaction = transaction
        change.storedObjectID = coordinator.objectID(for: record.objectID)
        let entity = coordinator.entityDescription(named: record.objectID.entityName)
        if record.kind == .update, let properties = entity?.propertiesByName {
            change.storedProperties = Set(record.updatedProperties.compactMap { properties[$0] })
        }
        if record.kind == .delete, !record.tombstone.isEmpty {
            var values: [AnyHashable: Any] = [:]
            for (name, value) in record.tombstone {
                let attribute = coordinator.engineCoordinator.model.attributes(of: record.objectID.entityName).first { $0.name == name }
                values[name] = AttributeObjects.object(value, attribute: attribute) ?? NSNull()
            }
            change.storedTombstone = values
        }
        return change
    }

    /// The change as text: its number, object, kind, tombstone and updated properties.
    public override var description: String {
        let kind: String = ["Insert", "Update", "Delete"][record.kind.rawValue]
        let tombstone: String = storedTombstone.map { ($0 as NSDictionary).description } ?? "(null)"
        let updated: String = storedProperties.map { NSSet(set: $0).description } ?? "(null)"
        let object: String = storedObjectID?.description ?? ""
        let transactionNumber: Int64 = storedTransaction?.transactionNumber ?? 0
        return "<NSPersistentHistoryChange: \(record.number) \(object) \(kind) \(transactionNumber) \(tombstone) \(updated)>"
    }
}
