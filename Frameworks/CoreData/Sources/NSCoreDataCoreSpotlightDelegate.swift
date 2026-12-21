import Foundation

@objc @implementation
extension NSCoreDataCoreSpotlightDelegate {
    @objc(indexingEnabled)
    var isIndexingEnabled: Bool { @objc(isIndexingEnabled) get { fatalError("not implemented") } }

    @objc(domainIdentifier)
    func domainIdentifier() -> String {
        fatalError("not implemented")
    }

    @objc(indexName)
    func indexName() -> String? {
        fatalError("not implemented")
    }

    @objc(initForStoreWithDescription:coordinator:)
    init(forStoreWith description: NSPersistentStoreDescription, coordinator psc: NSPersistentStoreCoordinator) {
        fatalError("not implemented")
    }

    @objc(initForStoreWithDescription:model:)
    convenience init(forStoreWith description: NSPersistentStoreDescription, model: NSManagedObjectModel) {
        fatalError("not implemented")
    }

    @objc(startSpotlightIndexing)
    func startSpotlightIndexing() {
        fatalError("not implemented")
    }

    @objc(stopSpotlightIndexing)
    func stopSpotlightIndexing() {
        fatalError("not implemented")
    }

    @objc(deleteSpotlightIndexWithCompletionHandler:)
    func deleteSpotlightIndex(completionHandler: @escaping @Sendable ((any Error)?) -> Void) {
        fatalError("not implemented")
    }
}
