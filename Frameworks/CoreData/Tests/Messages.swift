import Foundation
import CoreData

// The Swift message types of the notifications: their names, how they read notifications and
// make them back, and that contexts and coordinators post the notifications they observe. The
// expected values were recorded by running the same steps against the system framework on macOS 27.

func testMessages() {
    guard #available(macOS 27, *) else { return }
    MainActor.assumeIsolated { checkMessages() }
}

@available(macOS 27, *)
@MainActor
private func checkMessages() {
    precondition(NSManagedObjectContext.WillSaveMessage.name.rawValue == "_NSManagedObjectContextWillSaveMainQueueNotification")
    precondition(NSManagedObjectContext.DidSaveMessage.name.rawValue == "_NSManagedObjectContextDidSaveMainQueueNotification")
    precondition(NSManagedObjectContext.ObjectsDidChangeMessage.name.rawValue == "_NSManagedObjectContextObjectsDidChangeMainQueueNotification")
    precondition(NSManagedObjectContext.DidSaveObjectIDsAsyncMessage.name.rawValue == "_NSManagedObjectContextDidSaveObjectIDsPrivateQueueNotification")
    precondition(NSManagedObjectContext.DidMergeChangesMessage.name.rawValue == "_NSManagedObjectContextDidMergeChangesObjectIDsMainQueueNotification")
    precondition(NSPersistentStoreCoordinator.StoresDidChangeAsyncMessage.name.rawValue == "_NSPersistentStoreCoordinatorStoresDidChangeAsyncNotification")
    precondition(NSPersistentStoreCoordinator.RemoteChangeMessage.name == .NSPersistentStoreRemoteChange)
    precondition(NSPersistentCloudKitContainer.EventChangedMessage.name == NSPersistentCloudKitContainer.eventChangedNotification)
    precondition(NSCoreDataCoreSpotlightDelegate.indexDidUpdateNotification.rawValue == "NSCoreDataCoreSpotlightDelegateIndexDidUpdateNotification")

    let coordinator = NSPersistentStoreCoordinator(managedObjectModel: libraryModel())
    let store = try! coordinator.addPersistentStore(ofType: NSInMemoryStoreType, configurationName: nil, at: nil)
    let context = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
    context.persistentStoreCoordinator = coordinator
    let book = Book.made(in: context)

    // Object sets may be sets or arrays; a notification without a context gives no message.
    let changed = Notification(name: .NSManagedObjectContextObjectsDidChange, object: context,
                               userInfo: [NSInsertedObjectsKey: Set([book]), NSRefreshedObjectsKey: [book]])
    let message = NSManagedObjectContext.ObjectsDidChangeMessage.makeMessage(changed)!
    precondition(message.inserted == [book] && message.refreshed == [book] && message.updated.isEmpty && message.invalidatedAll == nil)
    let back = NSManagedObjectContext.ObjectsDidChangeMessage.makeNotification(message)
    precondition(back.name == NSManagedObjectContext.ObjectsDidChangeMessage.name && back.object as AnyObject === context)
    precondition(Set(back.userInfo!.keys.compactMap { $0 as? String }) == [NSInsertedObjectsKey, NSRefreshedObjectsKey])
    precondition(NSManagedObjectContext.ObjectsDidChangeMessage.makeMessage(Notification(name: changed.name, object: nil)) == nil)
    let flagged = NSManagedObjectContext.ObjectsDidChangeMessage.makeMessage(
        Notification(name: changed.name, object: context, userInfo: [NSInvalidatedAllObjectsKey: NSNumber(value: true)]))!
    precondition(flagged.invalidatedAll == true)
    let listed = NSManagedObjectContext.ObjectsDidChangeMessage.makeMessage(
        Notification(name: changed.name, object: context, userInfo: [NSInvalidatedAllObjectsKey: [book]]))!
    precondition(listed.invalidatedAll == nil)
    let empty = NSManagedObjectContext.ObjectsDidChangeMessage.makeMessage(Notification(name: changed.name, object: context))!
    precondition(NSManagedObjectContext.ObjectsDidChangeMessage.makeNotification(empty).userInfo == nil)

    let ids = NSManagedObjectContext.DidSaveObjectIDsMessage.makeMessage(Notification(
        name: .NSManagedObjectContextDidSaveObjectIDs, object: context, userInfo: [NSInsertedObjectIDsKey: [book.objectID]]))!
    precondition(ids.insertedIDs == [book.objectID] && ids.deletedIDs.isEmpty && ids.historyToken == nil)
    precondition(NSManagedObjectContext.DidSaveObjectIDsMessage.makeNotification(ids).userInfo?.count == 1)

    let added = NSPersistentStoreCoordinator.StoresDidChangeMessage.makeMessage(Notification(
        name: .NSPersistentStoreCoordinatorStoresDidChange, object: coordinator, userInfo: [NSAddedPersistentStoresKey: [store]]))!
    precondition(added.addedStores == [store] && added.removedStores.isEmpty && added.uuidChangedStores == nil)
    let renamed = NSPersistentStoreCoordinator.StoresDidChangeMessage.makeMessage(Notification(
        name: .NSPersistentStoreCoordinatorStoresDidChange, object: coordinator, userInfo: [NSUUIDChangedPersistentStoresKey: [store, store]]))!
    precondition(renamed.uuidChangedStores?.newValue === store)
    let single = NSPersistentStoreCoordinator.StoresDidChangeMessage.makeMessage(Notification(
        name: .NSPersistentStoreCoordinatorStoresDidChange, object: coordinator, userInfo: [NSUUIDChangedPersistentStoresKey: [store]]))!
    precondition(single.uuidChangedStores == nil)

    let url = URL(fileURLWithPath: "/tmp/store.sqlite")
    let remote = NSPersistentStoreCoordinator.RemoteChangeMessage.makeMessage(Notification(
        name: .NSPersistentStoreRemoteChange, object: coordinator, userInfo: [NSStoreUUIDKey: "store", NSPersistentStoreURLKey: url]))!
    precondition(remote.storeUUID == "store" && remote.storeURL == url && remote.historyToken == nil)
    precondition(NSPersistentStoreCoordinator.RemoteChangeMessage.makeMessage(Notification(
        name: .NSPersistentStoreRemoteChange, object: coordinator, userInfo: [:])) == nil)
    let indexed = NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage.makeMessage(Notification(
        name: NSCoreDataCoreSpotlightDelegate.indexDidUpdateNotification, object: nil, userInfo: [NSStoreUUIDKey: "store"]))!
    precondition(indexed.storeUUID == "store")
    let indexNote = NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage.makeNotification(indexed)
    precondition(indexNote.object == nil && indexNote.userInfo?[NSStoreUUIDKey] as? String == "store")
    precondition(NSPersistentCloudKitContainer.EventChangedMessage.makeMessage(Notification(
        name: NSPersistentCloudKitContainer.eventChangedNotification, object: nil, userInfo: [:])) == nil)

    // A main-queue context posts the notifications its messages observe.
    var saved: [NSManagedObjectContext.DidSaveMessage] = []
    var willSave = 0
    var savedIDs: [NSManagedObjectContext.DidSaveObjectIDsMessage] = []
    let center = NotificationCenter.default
    let tokens = [
        center.addObserver(of: context, for: .didSave) { saved.append($0) },
        center.addObserver(of: context, for: .willSave) { _ in willSave += 1 },
        center.addObserver(of: context, for: .didSaveObjectIDs) { savedIDs.append($0) },
    ]
    book.title = "Messages"
    try! context.save()
    precondition(willSave == 1 && saved.count == 1 && saved[0].inserted == [book] && saved[0].context === context)
    precondition(savedIDs.count == 1 && savedIDs[0].insertedIDs == [book.objectID])
    tokens.forEach(center.removeObserver)

    // Merging posts the did-merge notification with the merged IDs.
    let merged = NotificationLog(.NSManagedObjectContextDidMergeChangesObjectIDs, from: context)
    context.mergeChanges(fromContextDidSave: Notification(name: .NSManagedObjectContextDidSave, object: nil,
                                                          userInfo: [NSUpdatedObjectsKey: NSSet(object: book)]))
    precondition(merged.notifications.count == 1)
    precondition((merged.notifications[0].userInfo?[NSUpdatedObjectIDsKey] as? NSSet)?.contains(book.objectID) == true)

    // Errors carry Core Data's user info values.
    let error = CocoaError(.validationMissingMandatoryProperty, userInfo: [NSValidationKeyErrorKey: "title", NSValidationObjectErrorKey: book])
    precondition(error.validationKey == "title" && error.validationObject as AnyObject === book && error.affectedStores == nil)
}
