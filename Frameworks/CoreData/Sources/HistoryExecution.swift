import Foundation
import CoreDataPrivate

/// The entities that describe history, for fetch requests that narrow a history request.
enum HistoryEntities {
    /// The transactions' entity.
    nonisolated(unsafe) static let transaction: NSEntityDescription = model.entitiesByName["Transaction"]!
    /// The changes' entity.
    nonisolated(unsafe) static let change: NSEntityDescription = model.entitiesByName["Change"]!

    // QUIRK: the history entities are named Transaction and Change, share one model, and have the
    // properties a transaction and a change answer to; a change's object ID is an object ID
    // attribute. Observed on macOS 27 by reading +entityDescriptionWithContext: of both classes;
    // pinned by Tests/History.swift.
    nonisolated(unsafe) private static let model: NSManagedObjectModel = {
        func attribute(_ name: String, _ type: NSAttributeType) -> NSAttributeDescription {
            let attribute = blankInstance(of: NSAttributeDescription.self)
            attribute.name = name
            attribute.attributeType = type
            return attribute
        }
        let transaction = NSEntityDescription()
        transaction.name = "Transaction"
        transaction.managedObjectClassName = "NSManagedObject"
        let change = NSEntityDescription()
        change.name = "Change"
        change.managedObjectClassName = "NSManagedObject"
        let changes = blankInstance(of: NSRelationshipDescription.self)
        changes.name = "changes"
        changes.maxCount = 0
        changes.destinationEntity = change
        let owner = blankInstance(of: NSRelationshipDescription.self)
        owner.name = "transaction"
        owner.maxCount = 1
        owner.destinationEntity = transaction
        changes.inverseRelationship = owner
        owner.inverseRelationship = changes
        transaction.properties = [attribute("timestamp", .dateAttributeType), attribute("transactionNumber", .integer64AttributeType),
                                  attribute("token", .integer64AttributeType), attribute("bundleID", .stringAttributeType),
                                  attribute("processID", .stringAttributeType), attribute("contextName", .stringAttributeType),
                                  attribute("author", .stringAttributeType), changes]
        change.properties = [attribute("changeID", .integer64AttributeType), attribute("changedEntity", .integer64AttributeType),
                             attribute("changedObjectID", .objectIDAttributeType), attribute("changeType", .integer64AttributeType), owner]
        let model = NSManagedObjectModel()
        model.entities = [change, transaction]
        return model
    }()
}

/// Runs history requests: fetching a store's recorded transactions and deleting them.
enum HistoryExecution {
    // QUIRK: a fetch counts transactions for the status and count result types; the object ID
    // result holds each object once, as deleted if any change deleted it, else as inserted if one
    // inserted it, else as updated; a fetch request on the change entity returns changes, without
    // their transactions. A delete reports its count for the count type and a YES status for every
    // other type. Transactions after a token, transaction or date are those with a greater number or
    // a later time; a delete removes those with a smaller number or an earlier time. A store that
    // does not record history fails the request with NSPersistentStoreUnsupportedRequestTypeError.
    // Observed on macOS 27 by running each request and result type against an SQLite store with
    // tracking, an untracked SQLite store and an in-memory store; pinned by Tests/History.swift.
    /// Runs a history request in a context's coordinator's stores.
    static func execute(_ request: NSPersistentHistoryChangeRequest, in context: NSManagedObjectContext) throws -> NSPersistentStoreResult {
        guard let coordinator = context.persistentStoreCoordinator else {
            raiseException(.internalInconsistencyException, "The context has no coordinator.")
        }
        var stores: [PersistentStore] = []
        for store in coordinator.persistentStores {
            guard let engineStore = store.engineStore else { continue }
            guard engineStore.type == .sqlite else { throw unsupported("Store Type does not support Persistent History") }
            guard engineStore.tracksHistory else { throw unsupported("No history tracking option detected on store") }
            stores.append(engineStore)
        }
        let result = blankInstance(of: NSPersistentHistoryResult.self)
        if request.storedDeletes {
            var count = 0
            for store in stores {
                count += try translatingErrors { try store.deleteHistory { isBefore($0, request) } }
            }
            if request.resultType == .count {
                result.storedResultType = .count
                result.storedResult = NSNumber(value: count)
            } else {
                result.storedResultType = .statusOnly
                result.storedResult = NSNumber(value: true)
            }
            return result
        }

        var records: [HistoryTransaction] = []
        for store in stores { records += try translatingErrors { try store.historyTransactions() } }
        records = records.filter { isAfter($0, request) }.sorted { ($0.timestamp, $0.number) < ($1.timestamp, $1.number) }
        var transactions = records.map { NSPersistentHistoryTransaction.make($0, coordinator: coordinator, withChanges: true) }
        var changes: [NSPersistentHistoryChange]?
        if let fetch = request.storedFetchRequest {
            if fetch.entity?.name == "Change" || fetch.entityName == "Change" {
                changes = transactions.flatMap { $0.changes ?? [] }.filter { fetch.predicate?.evaluate(with: $0) ?? true }
            } else {
                transactions = transactions.filter { fetch.predicate?.evaluate(with: $0) ?? true }
            }
            if fetch.fetchLimit > 0 {
                transactions = Array(transactions.prefix(Int(fetch.fetchLimit)))
                changes = changes.map { Array($0.prefix(Int(fetch.fetchLimit))) }
            }
        }

        result.storedResultType = request.resultType
        switch request.resultType {
        case .statusOnly, .count:
            result.storedResult = NSNumber(value: changes?.count ?? transactions.count)
        case .objectIDs:
            result.storedResult = netObjectIDs(changes ?? transactions.flatMap { $0.changes ?? [] }) as NSDictionary
        case .transactionsOnly where changes == nil:
            result.storedResult = transactions.map { NSPersistentHistoryTransaction.make($0.record, coordinator: coordinator, withChanges: false) }
        case .transactionsAndChanges where changes == nil:
            result.storedResult = transactions
        default:
            let chosen = changes ?? transactions.flatMap { $0.changes ?? [] }
            result.storedResult = chosen.map { NSPersistentHistoryChange.make($0.record, transaction: nil, coordinator: coordinator) }
        }
        return result
    }

    /// Whether a transaction comes after the request's token, transaction or date.
    private static func isAfter(_ record: HistoryTransaction, _ request: NSPersistentHistoryChangeRequest) -> Bool {
        if let token = request.storedToken, let number = token.storedNumbers[record.storeIdentifier] { return record.number > number }
        if let transaction = request.storedTransaction {
            if transaction.storeID == record.storeIdentifier { return record.number > transaction.transactionNumber }
            return record.timestamp > transaction.record.timestamp
        }
        if let date = request.storedDate { return record.timestamp > date.timeIntervalSinceReferenceDate }
        return true
    }

    /// Whether a transaction comes before the request's token, transaction or date; every
    /// transaction does when the request names none.
    private static func isBefore(_ record: HistoryTransaction, _ request: NSPersistentHistoryChangeRequest) -> Bool {
        if let token = request.storedToken {
            guard let number = token.storedNumbers[record.storeIdentifier] else { return false }
            return record.number < number
        }
        if let transaction = request.storedTransaction {
            if transaction.storeID == record.storeIdentifier { return record.number < transaction.transactionNumber }
            return record.timestamp < transaction.record.timestamp
        }
        if let date = request.storedDate { return record.timestamp < date.timeIntervalSinceReferenceDate }
        return true
    }

    /// The objects the changes touched, by what they amount to.
    private static func netObjectIDs(_ changes: [NSPersistentHistoryChange]) -> [String: NSSet] {
        let inserted = NSMutableSet(), updated = NSMutableSet(), deleted = NSMutableSet()
        for change in changes {
            let id = change.changedObjectID
            switch change.changeType {
            case .delete:
                inserted.remove(id)
                updated.remove(id)
                deleted.add(id)
            case .insert where !deleted.contains(id):
                updated.remove(id)
                inserted.add(id)
            case .update where !deleted.contains(id) && !inserted.contains(id):
                updated.add(id)
            default:
                break
            }
        }
        return [NSInsertedObjectIDsKey: inserted, NSUpdatedObjectIDsKey: updated, NSDeletedObjectIDsKey: deleted]
    }

    /// The error of a request a store cannot run.
    private static func unsupported(_ reason: String) -> NSError {
        NSError(domain: NSCocoaErrorDomain, code: NSPersistentStoreUnsupportedRequestTypeError, userInfo: ["Reason": reason])
    }
}
