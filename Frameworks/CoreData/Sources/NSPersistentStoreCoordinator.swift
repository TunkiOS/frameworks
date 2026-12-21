import Foundation

@objc @implementation
extension NSPersistentStoreCoordinator {
    @objc(initWithManagedObjectModel:)
    init(managedObjectModel model: NSManagedObjectModel) {
        fatalError("not implemented")
    }

    @objc(managedObjectModel)
    var managedObjectModel: NSManagedObjectModel { fatalError("not implemented") }

    @objc(persistentStores)
    var persistentStores: [NSPersistentStore] { fatalError("not implemented") }

    @objc(name)
    var name: String? {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(persistentStoreForURL:)
    func persistentStore(for URL: URL) -> NSPersistentStore? {
        fatalError("not implemented")
    }

    @objc(URLForPersistentStore:)
    func url(for store: NSPersistentStore) -> URL {
        fatalError("not implemented")
    }

    @objc(setURL:forPersistentStore:)
    func setURL(_ url: URL, for store: NSPersistentStore) -> Bool {
        fatalError("not implemented")
    }

    @objc(addPersistentStoreWithType:configuration:URL:options:error:)
    func addPersistentStore(ofType storeType: String, configurationName configuration: String?, at storeURL: URL?, options: [AnyHashable : Any]? = nil) throws -> NSPersistentStore {
        fatalError("not implemented")
    }

    @objc(addPersistentStoreWithDescription:completionHandler:)
    func addPersistentStore(with storeDescription: NSPersistentStoreDescription, completionHandler block: @escaping (NSPersistentStoreDescription, (any Error)?) -> Void) {
        fatalError("not implemented")
    }

    @objc(removePersistentStore:error:)
    func remove(_ store: NSPersistentStore) throws {
        fatalError("not implemented")
    }

    @objc(setMetadata:forPersistentStore:)
    func setMetadata(_ metadata: [String : Any]?, for store: NSPersistentStore) {
        fatalError("not implemented")
    }

    @objc(metadataForPersistentStore:)
    func metadata(for store: NSPersistentStore) -> [String : Any] {
        fatalError("not implemented")
    }

    @objc(managedObjectIDForURIRepresentation:)
    func managedObjectID(forURIRepresentation url: URL) -> NSManagedObjectID? {
        fatalError("not implemented")
    }

    @objc(executeRequest:withContext:error:)
    func execute(_ request: NSPersistentStoreRequest, with context: NSManagedObjectContext) throws -> Any {
        fatalError("not implemented")
    }

    @objc(registeredStoreTypes)
    class var registeredStoreTypes: [String : NSValue] { fatalError("not implemented") }

    @objc(registerStoreClass:forStoreType:)
    class func registerStoreClass(_ storeClass: AnyClass?, forStoreType storeType: String) {
        fatalError("not implemented")
    }

    @objc(metadataForPersistentStoreOfType:URL:options:error:)
    class func metadataForPersistentStore(ofType storeType: String, at url: URL, options: [AnyHashable : Any]? = nil) throws -> [String : Any] {
        fatalError("not implemented")
    }

    @objc(setMetadata:forPersistentStoreOfType:URL:options:error:)
    class func setMetadata(_ metadata: [String : Any]?, forPersistentStoreOfType storeType: String, at url: URL, options: [AnyHashable : Any]? = nil) throws {
        fatalError("not implemented")
    }

    @objc(cachedModelForPersistentStoreAtURL:options:error:)
    class func cachedModelForPersistentStore(at url: URL, options: [AnyHashable : Any]? = nil) throws -> NSManagedObjectModel {
        fatalError("not implemented")
    }

#if targetEnvironment(macCatalyst)
    @objc(metadataForPersistentStoreWithURL:error:)
    class func metadataForPersistentStore(with url: URL) throws -> [AnyHashable : Any] {
        fatalError("not implemented")
    }
#endif

#if os(macOS)
    @objc(elementsDerivedFromExternalRecordURL:)
    class func elementsDerived(fromExternalRecordAt fileURL: URL) -> [AnyHashable : Any] {
        fatalError("not implemented")
    }
#endif

#if os(macOS)
    @objc(importStoreWithIdentifier:fromExternalRecordsDirectory:toURL:options:withType:error:)
    func importStore(withIdentifier storeIdentifier: String?, fromExternalRecordsDirectoryAt externalRecordsURL: URL, to destinationURL: URL, options: [AnyHashable : Any]? = nil, ofType storeType: String) throws -> NSPersistentStore {
        fatalError("not implemented")
    }
#endif

    @objc(migratePersistentStore:toURL:options:withType:error:)
    func migratePersistentStore(_ store: NSPersistentStore, to URL: URL, options: [AnyHashable : Any]? = nil, withType storeType: String) throws -> NSPersistentStore {
        fatalError("not implemented")
    }

    @objc(destroyPersistentStoreAtURL:withType:options:error:)
    func destroyPersistentStore(at url: URL, ofType storeType: String, options: [AnyHashable : Any]? = nil) throws {
        fatalError("not implemented")
    }

    @objc(replacePersistentStoreAtURL:destinationOptions:withPersistentStoreFromURL:sourceOptions:storeType:error:)
    func replacePersistentStore(at destinationURL: URL, destinationOptions: [AnyHashable : Any]? = nil, withPersistentStoreFrom sourceURL: URL, sourceOptions: [AnyHashable : Any]? = nil, ofType storeType: String) throws {
        fatalError("not implemented")
    }

    @objc(performBlock:)
    func perform(_ block: @escaping @Sendable () -> Void) {
        fatalError("not implemented")
    }

    @objc(performBlockAndWait:)
    func performAndWait(_ block: @Sendable () -> Void) {
        fatalError("not implemented")
    }

    @objc(currentPersistentHistoryTokenFromStores:)
    func currentPersistentHistoryToken(fromStores stores: [Any]?) -> NSPersistentHistoryToken? {
        fatalError("not implemented")
    }

    @objc(finishDeferredLightweightMigration:)
    func finishDeferredLightweightMigration() throws {
        fatalError("not implemented")
    }

    @objc(finishDeferredLightweightMigrationTask:)
    func finishDeferredLightweightMigrationTask() throws {
        fatalError("not implemented")
    }

    @objc(managedObjectIDFromUTF8String:length:)
    func __managedObjectID(fromUTF8String utf8string: UnsafePointer<CChar>, length len: UInt) -> NSManagedObjectID {
        fatalError("not implemented")
    }

    @objc(lock)
    func lock() {
        fatalError("not implemented")
    }

    @objc(unlock)
    func unlock() {
        fatalError("not implemented")
    }

    @objc(tryLock)
    func tryLock() -> Bool {
        fatalError("not implemented")
    }

    @objc(metadataForPersistentStoreOfType:URL:error:)
    class func metadataForPersistentStore(ofType storeType: String?, at url: URL) throws -> [String : Any] {
        fatalError("not implemented")
    }

    @objc(setMetadata:forPersistentStoreOfType:URL:error:)
    class func setMetadata(_ metadata: [String : Any]?, forPersistentStoreOfType storeType: String?, at url: URL) throws {
        fatalError("not implemented")
    }

    @objc(removeUbiquitousContentAndPersistentStoreAtURL:options:error:)
    class func removeUbiquitousContentAndPersistentStore(at storeURL: URL, options: [AnyHashable : Any]? = nil) throws {
        fatalError("not implemented")
    }
}
