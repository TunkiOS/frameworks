import Foundation

// A Core Spotlight delegate belongs to one store: making it makes it the store's exporter.
// Indexing is turned on and off here; items are not handed to Core Spotlight.

@objc @implementation
extension NSCoreDataCoreSpotlightDelegate {
    @nonobjc final private var storedEnabled = false
    @nonobjc final private var everStarted = false

    // QUIRK: indexing is off until started, and off again once stopped. Observed on macOS 27 by
    // reading isIndexingEnabled of a new delegate and after start and stop; pinned by
    // Tests/Remaining.swift.
    /// Whether the delegate is indexing its store.
    @objc(indexingEnabled)
    var isIndexingEnabled: Bool { @objc(isIndexingEnabled) get { storedEnabled } }

    /// The domain the store's items are indexed under; subclasses override it. The base class names
    /// none.
    @objc(domainIdentifier)
    func domainIdentifier() -> String {
        ""
    }

    /// The name of the index the items go in; nil for the default index. Subclasses override it.
    @objc(indexName)
    func indexName() -> String? {
        nil
    }

    /// Makes a delegate for the store the description names, in the coordinator; the store, once
    /// added, has it as its exporter.
    @objc(initForStoreWithDescription:coordinator:)
    init(forStoreWith description: NSPersistentStoreDescription, coordinator psc: NSPersistentStoreCoordinator) {
        super.init()
        if let url = description.url, let store = psc.persistentStore(for: url) { store.storedExporter = self }
    }

    /// Makes a delegate for the store the description names, with a coordinator of its own over
    /// the model.
    @objc(initForStoreWithDescription:model:)
    convenience init(forStoreWith description: NSPersistentStoreDescription, model: NSManagedObjectModel) {
        self.init(forStoreWith: description, coordinator: NSPersistentStoreCoordinator(managedObjectModel: model))
    }

    /// Turns indexing on.
    @objc(startSpotlightIndexing)
    func startSpotlightIndexing() {
        storedEnabled = true
        everStarted = true
    }

    /// Turns indexing off.
    @objc(stopSpotlightIndexing)
    func stopSpotlightIndexing() {
        storedEnabled = false
    }

    // QUIRK: deleting the index of a delegate that never indexed fails with error 134060. Observed
    // on macOS 27 by deleting the index of a new delegate; pinned by Tests/Remaining.swift.
    /// Deletes what the delegate indexed, then calls the handler on a background queue.
    @objc(deleteSpotlightIndexWithCompletionHandler:)
    func deleteSpotlightIndex(completionHandler: @escaping @Sendable ((any Error)?) -> Void) {
        let failure: NSError? = everStarted ? nil : NSError(domain: NSCocoaErrorDomain, code: NSCoreDataError,
                                                            userInfo: [NSLocalizedDescriptionKey: "The Spotlight index could not be deleted."])
        DispatchQueue.global().async { completionHandler(failure) }
    }
}
