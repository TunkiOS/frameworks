import Foundation
import CoreData

// Persistent history, as the system framework was observed to record and return it.

/// A model of one entity, Item, whose number history keeps when an item is deleted.
private func itemModel() -> (NSManagedObjectModel, NSEntityDescription) {
    let item = NSEntityDescription()
    item.name = "Item"
    item.managedObjectClassName = "NSManagedObject"
    let number = attribute("n", .integer64)
    number.preservesValueInHistoryOnDeletion = true
    item.properties = [number, attribute("s", .string)]
    let model = NSManagedObjectModel()
    model.entities = [item]
    return (model, item)
}

/// A main-queue context on a new store of the type.
private func context(_ model: NSManagedObjectModel, type: String = NSSQLiteStoreType, tracking: Bool) -> NSManagedObjectContext {
    let coordinator = NSPersistentStoreCoordinator(managedObjectModel: model)
    let url = type == NSInMemoryStoreType ? nil : FileManager.default.temporaryDirectory
        .appendingPathComponent("history-\(UUID().uuidString).sqlite")
    _ = try! coordinator.addPersistentStore(ofType: type, configurationName: nil, at: url,
                                            options: tracking ? [NSPersistentHistoryTrackingKey: true] : nil)
    let context = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
    context.persistentStoreCoordinator = coordinator
    return context
}

/// The result of a history request.
private func run(_ request: NSPersistentHistoryChangeRequest, in context: NSManagedObjectContext) -> NSPersistentHistoryResult {
    try! context.execute(request) as! NSPersistentHistoryResult
}

/// A request for all the history, returning the result type.
private func everything(_ type: NSPersistentHistoryResultType = .transactionsAndChanges) -> NSPersistentHistoryChangeRequest {
    let request = NSPersistentHistoryChangeRequest.fetchHistory(after: nil as NSPersistentHistoryToken?)
    request.resultType = type
    return request
}

func testHistory() {
    let (model, item) = itemModel()

    // Entities: two of one model, with the properties of transactions and changes; none without
    // a context.
    let probe = context(model, tracking: true)
    precondition(NSPersistentHistoryTransaction.entityDescription == nil && NSPersistentHistoryTransaction.fetchRequest == nil)
    precondition(NSPersistentHistoryChange.entityDescription == nil && NSPersistentHistoryChange.fetchRequest == nil)
    let transactionEntity = NSPersistentHistoryTransaction.entityDescription(with: probe)!
    let changeEntity = NSPersistentHistoryChange.entityDescription(with: probe)!
    precondition(transactionEntity.name == "Transaction" && changeEntity.name == "Change")
    precondition(Set(transactionEntity.propertiesByName.keys) == ["timestamp", "transactionNumber", "token", "bundleID", "processID",
                                                                  "contextName", "author", "changes"])
    precondition(Set(changeEntity.propertiesByName.keys) == ["changeID", "changedEntity", "changedObjectID", "changeType", "transaction"])
    precondition((changeEntity.propertiesByName["changedObjectID"] as! NSAttributeDescription).attributeType == .objectIDAttributeType)

    // Stores without history: no token, and requests fail.
    for (type, reason) in [(NSInMemoryStoreType, "Store Type does not support Persistent History"),
                           (NSSQLiteStoreType, "No history tracking option detected on store")] {
        let plain = context(model, type: type, tracking: type == NSInMemoryStoreType)
        precondition(plain.persistentStoreCoordinator!.currentPersistentHistoryToken(fromStores: nil) == nil)
        do {
            _ = try plain.execute(everything())
            preconditionFailure("history of a store without it")
        } catch let error as NSError {
            precondition(error.code == NSPersistentStoreUnsupportedRequestTypeError && error.userInfo["Reason"] as? String == reason)
        }
    }

    // A tracked store: a token of 0 before any save, then one transaction per save.
    let tracked = context(model, tracking: true)
    let coordinator = tracked.persistentStoreCoordinator!
    let storeID = coordinator.persistentStores[0].identifier!
    tracked.name = "editor"
    tracked.transactionAuthor = "tester"
    let start = coordinator.currentPersistentHistoryToken(fromStores: nil)!
    precondition(start.description.contains("\"\(storeID)\" = 0;"))
    precondition(coordinator.currentPersistentHistoryToken(fromStores: []) == start)
    let object = NSManagedObject(entity: item, insertInto: tracked)
    object.setValue(1, forKey: "n")
    try! tracked.save()
    let first = coordinator.currentPersistentHistoryToken(fromStores: nil)!
    precondition(first != start && first == first.copy() as! NSPersistentHistoryToken)
    object.setValue(2, forKey: "n")
    object.setValue("x", forKey: "s")
    try! tracked.save()
    tracked.delete(object)
    try! tracked.save()

    let transactions = run(everything(), in: tracked).result as! [NSPersistentHistoryTransaction]
    precondition(transactions.map(\.transactionNumber) == [1, 2, 3])
    for transaction in transactions {
        precondition(transaction.storeID == storeID && transaction.author == "tester" && transaction.contextName == "editor")
        precondition(transaction.processID == ProcessInfo.processInfo.processName && !transaction.bundleID.isEmpty)
        precondition(abs(transaction.timestamp.timeIntervalSinceNow) < 60)
        precondition(transaction.token.description.contains("\"\(storeID)\" = \(transaction.transactionNumber);"))
    }
    precondition(transactions[0].token == first)
    let changes = transactions.flatMap { $0.changes! }
    precondition(changes.map(\.changeID) == [1, 2, 3] && changes.map(\.changeType) == [.insert, .update, .delete])
    precondition(changes.allSatisfy { $0.changedObjectID == object.objectID })
    precondition(changes[0].transaction === transactions[0] && changes[0].updatedProperties == nil && changes[0].tombstone == nil)
    precondition(Set(changes[1].updatedProperties!.map(\.name)) == ["n", "s"])
    precondition(changes[2].tombstone as? [String: Int] == ["n": 2])

    // The notification of a transaction names its objects.
    let notification = transactions[0].objectIDNotification()
    precondition(notification.name == .NSManagedObjectContextDidSaveObjectIDs && notification.object == nil)
precondition(notification.userInfo?.count == 1)
    precondition((notification.userInfo?[NSInsertedObjectIDsKey] as? NSSet) == NSSet(object: object.objectID))

    // Result types: counts of transactions, net object IDs, transactions alone, changes alone.
    precondition(run(everything(.statusOnly), in: tracked).result as? Int == 3)
    precondition(run(everything(.count), in: tracked).result as? Int == 3)
    let ids = run(everything(.objectIDs), in: tracked).result as! [String: NSSet]
    precondition(ids[NSDeletedObjectIDsKey] == NSSet(object: object.objectID) && ids[NSInsertedObjectIDsKey]?.count == 0
                 && ids[NSUpdatedObjectIDsKey]?.count == 0)
    precondition((run(everything(.transactionsOnly), in: tracked).result as! [NSPersistentHistoryTransaction]).allSatisfy { $0.changes == nil })
    let alone = run(everything(.changesOnly), in: tracked).result as! [NSPersistentHistoryChange]
    precondition(alone.count == 3 && alone.allSatisfy { $0.transaction == nil })

    // Narrowing: after a token, a transaction or a date, and by a fetch request.
    precondition((run(.fetchHistory(after: first), in: tracked).result as! [Any]).count == 2)
    precondition((run(.fetchHistory(after: transactions[1]), in: tracked).result as! [Any]).count == 1)
    precondition((run(.fetchHistory(after: Date(timeIntervalSinceNow: 60)), in: tracked).result as! [Any]).isEmpty)
    let byAuthor = NSFetchRequest<NSFetchRequestResult>(entityName: "Transaction")
    byAuthor.entity = transactionEntity
    byAuthor.predicate = NSPredicate(format: "transactionNumber > 1")
    precondition((run(.fetchHistory(withFetch: byAuthor), in: tracked).result as! [NSPersistentHistoryTransaction]).map(\.transactionNumber) == [2, 3])
    let inserts = NSFetchRequest<NSFetchRequestResult>(entityName: "Change")
    inserts.entity = changeEntity
    inserts.predicate = NSPredicate(format: "changeType == 0")
    precondition((run(.fetchHistory(withFetch: inserts), in: tracked).result as! [NSPersistentHistoryChange]).map(\.changeID) == [1])

    // Deleting: before a token, then before a date with a count; numbers are not reused.
    let deleted = run(.deleteHistory(before: transactions[1].token), in: tracked)
    precondition(deleted.resultType == .statusOnly && deleted.result as? Bool == true)
    precondition((run(everything(), in: tracked).result as! [NSPersistentHistoryTransaction]).map(\.transactionNumber) == [2, 3])
    let byDate = NSPersistentHistoryChangeRequest.deleteHistory(before: Date(timeIntervalSinceNow: 60))
    byDate.resultType = .count
    let counted = run(byDate, in: tracked)
    precondition(counted.resultType == .count && counted.result as? Int == 2)
    _ = NSManagedObject(entity: item, insertInto: tracked)
    try! tracked.save()
    let after = run(everything(), in: tracked).result as! [NSPersistentHistoryTransaction]
    precondition(after.map(\.transactionNumber) == [4] && after[0].changes!.map(\.changeID) == [4])

    // History is kept in the store's file.
    let url = coordinator.persistentStores[0].url!
    let reopened = NSPersistentStoreCoordinator(managedObjectModel: model)
    _ = try! reopened.addPersistentStore(ofType: NSSQLiteStoreType, configurationName: nil, at: url,
                                         options: [NSPersistentHistoryTrackingKey: true])
    precondition(reopened.currentPersistentHistoryToken(fromStores: nil)!.description.contains("\"\(storeID)\" = 4;"))

    // Tokens archive securely and compare equal after.
    let data = try! NSKeyedArchiver.archivedData(withRootObject: first, requiringSecureCoding: true)
    let unarchiver = try! NSKeyedUnarchiver(forReadingFrom: data)
    unarchiver.setClass(ownClass("NSPersistentHistoryToken"), forClassName: "NSPersistentHistoryToken")
    precondition(unarchiver.decodeObject(of: NSPersistentHistoryToken.self, forKey: NSKeyedArchiveRootObjectKey) == first)
}
