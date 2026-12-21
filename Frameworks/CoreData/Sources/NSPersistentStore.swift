import Foundation

@objc @implementation
extension NSPersistentStore {
    @objc(metadataForPersistentStoreWithURL:error:)
    class func metadataForPersistentStore(with url: URL) throws -> [String : Any] {
        fatalError("not implemented")
    }

    @objc(setMetadata:forPersistentStoreWithURL:error:)
    class func setMetadata(_ metadata: [String : Any]?, forPersistentStoreAt url: URL) throws {
        fatalError("not implemented")
    }

    @objc(migrationManagerClass)
    class func migrationManagerClass() -> AnyClass {
        fatalError("not implemented")
    }

    @objc(initWithPersistentStoreCoordinator:configurationName:URL:options:)
    init(persistentStoreCoordinator root: NSPersistentStoreCoordinator?, configurationName name: String?, at url: URL, options: [AnyHashable : Any]? = nil) {
        fatalError("not implemented")
    }

    @objc(loadMetadata:)
    func loadMetadata() throws {
        fatalError("not implemented")
    }

    @objc(persistentStoreCoordinator)
    weak var persistentStoreCoordinator: NSPersistentStoreCoordinator? { fatalError("not implemented") }

    @objc(configurationName)
    var configurationName: String { fatalError("not implemented") }

    @objc(options)
    var options: [AnyHashable : Any]? { fatalError("not implemented") }

    @objc(URL)
    var url: URL? {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(identifier)
    var identifier: String! {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(type)
    var type: String { fatalError("not implemented") }

    @objc(readOnly)
    var isReadOnly: Bool {
        @objc(isReadOnly) get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(metadata)
    var metadata: [String : Any]! {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(didAddToPersistentStoreCoordinator:)
    func didAdd(to coordinator: NSPersistentStoreCoordinator) {
        fatalError("not implemented")
    }

    @objc(willRemoveFromPersistentStoreCoordinator:)
    func willRemove(from coordinator: NSPersistentStoreCoordinator?) {
        fatalError("not implemented")
    }

    @objc(coreSpotlightExporter)
    var coreSpotlightExporter: NSCoreDataCoreSpotlightDelegate { fatalError("not implemented") }
}
