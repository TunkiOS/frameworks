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
    /// The Core Spotlight delegate made for the store.
    @nonobjc final weak var storedExporter: NSCoreDataCoreSpotlightDelegate?
    /// Whether the store keeps its metadata itself, as stores of a program's class do.
    @nonobjc final var keepsOwnMetadata = false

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

    /// The store's metadata: its type and identifier, the version hashes of the model it was made
    /// for, and what a program set. Values of every property list type are kept in the store.
    @objc(metadata)
    var metadata: [String : Any]! {
        get {
            guard let engineStore, !keepsOwnMetadata else {
                if keepsOwnMetadata { return extraMetadata }
                var values: [String: Any] = extraMetadata
                values[NSStoreTypeKey] = type
                if let storedIdentifier { values[NSStoreUUIDKey] = storedIdentifier }
                return values
            }
            return StoreMetadata.decode(engineStore.metadata)
        }
        set {
            let values = newValue ?? [:]
            guard let engineStore, !keepsOwnMetadata else {
                extraMetadata = values
                return
            }
            var strings = StoreMetadata.encode(values)
            strings[StoreMetadata.modelCacheKey] = engineStore.metadata[StoreMetadata.modelCacheKey]
            try? engineStore.setMetadata(strings)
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

    // QUIRK: a store has no exporter until a Core Spotlight delegate is made for it, and then has
    // that delegate. Observed on macOS 27 by reading coreSpotlightExporter before and after making a
    // delegate for an SQLite store; pinned by Tests/Remaining.swift.
    /// The Core Spotlight delegate made for the store, if any.
    @objc(coreSpotlightExporter)
    var coreSpotlightExporter: NSCoreDataCoreSpotlightDelegate! { storedExporter }
}

/// Store metadata as the engine keeps it: string values as they are, values of other property list
/// types together in one binary property list, and the model the store was made for, archived.
enum StoreMetadata {
    /// The key the values that are not strings are kept under.
    static let propertyListKey = "_CDPropertyListMetadata"
    /// The key the archived model is kept under.
    static let modelCacheKey = "_CDModelCache"

    /// The metadata a program sees, from what the engine keeps.
    static func decode(_ strings: [String: String]) -> [String: Any] {
        var values: [String: Any] = [:]
        for (key, value) in strings where key != propertyListKey && key != modelCacheKey { values[key] = value }
        if let encoded = strings[propertyListKey], let data = Data(base64Encoded: encoded),
           let others = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] {
            for (key, value) in others { values[key] = value }
        }
        return values
    }

    /// What the engine keeps for metadata; values that are not property list values are dropped.
    static func encode(_ values: [String: Any]) -> [String: String] {
        var strings: [String: String] = [:]
        var others: [String: Any] = [:]
        for (key, value) in values {
            if let text = value as? String { strings[key] = text }
            else if PropertyListSerialization.propertyList(value, isValidFor: .binary) { others[key] = value }
        }
        if !others.isEmpty, let data = try? PropertyListSerialization.data(fromPropertyList: others, format: .binary, options: 0) {
            strings[propertyListKey] = data.base64EncodedString()
        }
        return strings
    }

    /// The metadata that records a model: its entities' version hashes, identifiers and checksum.
    static func modelValues(_ model: NSManagedObjectModel) -> [String: Any] {
        [NSStoreModelVersionHashesKey: model.entityVersionHashesByName,
         NSStoreModelVersionIdentifiersKey: Array(model.versionIdentifiers),
         "NSStoreModelVersionChecksumKey": model.versionChecksum,
         "NSStoreModelVersionHashesVersion": 3]
    }

    /// The archived model kept in engine metadata.
    static func cachedModel(_ strings: [String: String]) -> NSManagedObjectModel? {
        guard let encoded = strings[modelCacheKey], let data = Data(base64Encoded: encoded),
              let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: data) else { return nil }
        unarchiver.requiresSecureCoding = false
        unarchiver.useFrameworkClasses()
        defer { unarchiver.finishDecoding() }
        return unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NSManagedObjectModel
    }

    /// Records a model in a store: its hashes and the model itself, archived.
    static func record(_ model: NSManagedObjectModel, in store: PersistentStore) throws {
        var values = decode(store.metadata)
        for (key, value) in modelValues(model) { values[key] = value }
        var strings = encode(values)
        if let data = try? NSKeyedArchiver.archivedData(withRootObject: model, requiringSecureCoding: false) {
            strings[modelCacheKey] = data.base64EncodedString()
        }
        try store.setMetadata(strings)
    }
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
        return StoreMetadata.decode(try translatingErrors { try StoreCoordinator.metadata(ofStoreAt: url, type: engineType) })
    }

    /// The metadata of the store file at a URL as the engine keeps it; nil when there is no file
    /// of a type that keeps one.
    static func rawMetadata(type: String?, at url: URL) -> [String: String]? {
        guard let engineType = engineType(type), engineType == .sqlite, url.isFileURL, url.path != "/dev/null",
              FileManager.default.fileExists(atPath: url.path) else { return nil }
        return try? StoreCoordinator.metadata(ofStoreAt: url, type: engineType)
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
            var strings = StoreMetadata.encode(metadata)
            strings[StoreMetadata.modelCacheKey] = store.metadata[StoreMetadata.modelCacheKey]
            try store.setMetadata(strings)
        }
    }
}
