import Foundation
import CoreDataPrivate
import CoreModel

@objc @implementation
extension NSPersistentStore {
    /// The engine's store, once a coordinator has added it.
    @nonobjc final var engineStore: PersistentStore?
    @nonobjc final weak var owningCoordinator: NSPersistentStoreCoordinator?
    @nonobjc final var storedConfiguration: String?
    @nonobjc final var storedOptions: [AnyHashable: Any]?
    @nonobjc final var storedURL: NSURL?
    @nonobjc final var storedIdentifier: String?
    @nonobjc final var storedReadOnly = false
    /// The type the store was added as, when the engine keeps it as another.
    @nonobjc final var reportedType: String?
    /// Metadata values that are not strings, which the store file does not keep.
    @nonobjc final var extraMetadata: [String: Any] = [:]

    /// The metadata of the SQLite store file at a URL, without adding the store.
    @objc(metadataForPersistentStoreWithURL:error:)
    class func metadataForPersistentStore(with url: URL) throws -> [String : Any] {
        try StoreFiles.metadata(type: NSSQLiteStoreType, at: url)
    }

    /// Replaces the metadata a program keeps in the SQLite store file at a URL.
    @objc(setMetadata:forPersistentStoreWithURL:error:)
    class func setMetadata(_ metadata: [String : Any]?, forPersistentStoreAt url: URL) throws {
        try StoreFiles.setMetadata(metadata ?? [:], type: NSSQLiteStoreType, at: url)
    }

    /// The class that migrates stores of this kind.
    @objc(migrationManagerClass)
    class func migrationManagerClass() -> AnyClass {
        NSMigrationManager.self
    }

    /// Makes a store for a coordinator, with its location and options; a coordinator adds it.
    @objc(initWithPersistentStoreCoordinator:configurationName:URL:options:)
    init(persistentStoreCoordinator root: NSPersistentStoreCoordinator?, configurationName name: String?, at url: URL, options: [AnyHashable : Any]? = nil) {
        owningCoordinator = root
        storedConfiguration = name
        storedURL = url as NSURL?
        storedOptions = options
        storedReadOnly = (options?[NSReadOnlyPersistentStoreOption] as? NSNumber)?.boolValue ?? false
        super.init()
    }

    /// Reads the store's metadata; the stores here read theirs when they are added.
    @objc(loadMetadata:)
    func loadMetadata() throws {
    }

    /// The coordinator the store belongs to.
    @objc(persistentStoreCoordinator)
    weak var persistentStoreCoordinator: NSPersistentStoreCoordinator? { owningCoordinator }

    // QUIRK: a store added with no configuration reports "PF_DEFAULT_CONFIGURATION_NAME". Observed on
    // macOS 27 by reading configurationName of SQLite and in-memory stores added with a nil
    // configuration; pinned by the "stores" block of Tests/main.swift.
    /// The model configuration the store holds.
    @objc(configurationName)
    var configurationName: String { storedConfiguration ?? "PF_DEFAULT_CONFIGURATION_NAME" }

    /// The options the store was added with.
    @objc(options)
    var options: [AnyHashable : Any]? { storedOptions }

    /// Where the store's file is.
    @objc(URL)
    var url: URL? {
        get { storedURL as URL? }
        set { storedURL = newValue as NSURL? }
    }

    /// The store's unique identifier, which its object IDs carry.
    @objc(identifier)
    var identifier: String! {
        get { engineStore?.identifier ?? storedIdentifier }
        set { storedIdentifier = newValue }
    }

    /// The store's type: one of the store type constants for the built-in stores.
    @objc(type)
    var type: String { reportedType ?? engineStore?.type.rawValue ?? "" }

    /// Whether saving to the store is refused.
    @objc(readOnly)
    var isReadOnly: Bool {
        @objc(isReadOnly) get { engineStore?.isReadOnly ?? storedReadOnly }
        set { storedReadOnly = newValue }
    }

    /// The store's metadata: its type and identifier, and what a program set.
    @objc(metadata)
    var metadata: [String : Any]! {
        get {
            var values: [String: Any] = extraMetadata
            if let engineStore {
                for (key, value) in engineStore.metadata { values[key] = value }
            } else {
                values[NSStoreTypeKey] = type
                if let storedIdentifier { values[NSStoreUUIDKey] = storedIdentifier }
            }
            return values
        }
        set {
            let values = newValue ?? [:]
            extraMetadata = values.filter { !($0.value is String) }
            try? engineStore?.setMetadata(values.compactMapValues { $0 as? String })
        }
    }

    /// Called once a coordinator has added the store; subclasses override it.
    @objc(didAddToPersistentStoreCoordinator:)
    func didAdd(to coordinator: NSPersistentStoreCoordinator) {
    }

    /// Called before a coordinator removes the store; subclasses override it.
    @objc(willRemoveFromPersistentStoreCoordinator:)
    func willRemove(from coordinator: NSPersistentStoreCoordinator?) {
    }

    @objc(coreSpotlightExporter)
    var coreSpotlightExporter: NSCoreDataCoreSpotlightDelegate { fatalError("not implemented") }
}

/// Store files read and written without a coordinator.
enum StoreFiles {
    /// The engine's type for a store type name, or nil for one this module does not provide.
    static func engineType(_ type: String?) -> StoreType? {
        switch type ?? NSSQLiteStoreType {
        case NSSQLiteStoreType: return .sqlite
        case NSInMemoryStoreType: return .inMemory
        case NSBinaryStoreType: return .binary
        #if os(macOS)
        case NSXMLStoreType: return .xml
        #endif
        default: return nil
        }
    }

    /// An error for a store type the framework does not provide.
    static func invalidType(_ type: String?) -> NSError {
        NSError(domain: NSCocoaErrorDomain, code: NSPersistentStoreInvalidTypeError,
                userInfo: [NSLocalizedDescriptionKey: "The store type '\(type ?? "")' is not one this framework provides."])
    }

    /// The metadata of the store file at a URL.
    static func metadata(type: String?, at url: URL) throws -> [String: Any] {
        guard let engineType = engineType(type) else { throw invalidType(type) }
        return try translatingErrors { try StoreCoordinator.metadata(ofStoreAt: url, type: engineType) }
    }

    /// Replaces the metadata a program keeps in the store file at a URL.
    static func setMetadata(_ metadata: [String: Any], type: String?, at url: URL) throws {
        guard engineType(type) == .sqlite else { throw invalidType(type) }
        guard FileManager.default.fileExists(atPath: url.path) else {
            throw NSError(domain: NSCocoaErrorDomain, code: NSFileReadNoSuchFileError, userInfo: [NSFilePathErrorKey: url.path])
        }
        try translatingErrors {
            let coordinator = StoreCoordinator(model: ManagedModel())
            let store = try coordinator.addStore(type: .sqlite, url: url)
            try store.setMetadata(metadata.compactMapValues { $0 as? String })
        }
    }
}
