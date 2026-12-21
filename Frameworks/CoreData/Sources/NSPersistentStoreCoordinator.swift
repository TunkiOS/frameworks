import Foundation
import CoreDataPrivate
import CoreModel

@objc @implementation
extension NSPersistentStoreCoordinator {
    /// The engine's coordinator, made for the model when the coordinator is.
    @nonobjc final var engineCoordinator: StoreCoordinator = StoreCoordinator(model: ManagedModel())
    @nonobjc final var storedModel: NSManagedObjectModel?
    /// The model's entities by name, read once when the coordinator is made.
    @nonobjc final var modelEntities: [String: NSEntityDescription] = [:]
    @nonobjc final var addedStores: [NSPersistentStore] = []
    @nonobjc final var storedName: String?
    @nonobjc final var coordinatorLock = NSRecursiveLock()
    @nonobjc final var coordinatorQueue = DispatchQueue(label: "NSPersistentStoreCoordinator")
    /// The contexts that save straight to these stores.
    @nonobjc final var rootContexts: [WeakReference<NSManagedObjectContext>] = []

    /// Makes a coordinator for a model, with no stores yet. The model should not change after this.
    @objc(initWithManagedObjectModel:)
    init(managedObjectModel model: NSManagedObjectModel) {
        storedModel = model
        engineCoordinator = StoreCoordinator(model: model.engineModel)
        modelEntities = model.entitiesByName
        super.init()
        EntityClasses.register(model)
    }

    /// The model the stores are laid out for.
    @objc(managedObjectModel)
    var managedObjectModel: NSManagedObjectModel { unsafeBitCast(storedModel, to: NSManagedObjectModel.self) }

    /// The stores, in the order they were added; new objects are saved to the first.
    @objc(persistentStores)
    var persistentStores: [NSPersistentStore] { addedStores }

    /// A name a program gives the coordinator.
    @objc(name)
    var name: String? {
        get { storedName }
        set { storedName = newValue }
    }

    /// The store whose file is at the URL.
    @objc(persistentStoreForURL:)
    func persistentStore(for URL: URL) -> NSPersistentStore? {
        addedStores.first { $0.url?.standardizedFileURL == URL.standardizedFileURL }
    }

    /// The location of a store.
    @objc(URLForPersistentStore:)
    func url(for store: NSPersistentStore) -> URL {
        store.url ?? URL(fileURLWithPath: "/dev/null")
    }

    /// Records a new location for a store; its file is not moved.
    @objc(setURL:forPersistentStore:)
    func setURL(_ url: URL, for store: NSPersistentStore) -> Bool {
        guard addedStores.contains(where: { $0 === store }) else { return false }
        store.url = url
        return true
    }

    /// Adds a store of one of the built-in types: an SQLite file (created if missing), or a store
    /// in memory. Binary and XML stores are kept in memory too.
    @objc(addPersistentStoreWithType:configuration:URL:options:error:)
    func addPersistentStore(ofType storeType: String, configurationName configuration: String?, at storeURL: URL?, options: [AnyHashable : Any]? = nil) throws -> NSPersistentStore {
        if StoreFiles.engineType(storeType) == nil, let storeClass = CustomStores.storeClass(for: storeType) {
            let store = try CustomStores.add(storeClass, type: storeType, to: self, configuration: configuration, url: storeURL, options: options)
            addedStores.append(store)
            do {
                try CustomStores.load(store, coordinator: self)
            } catch {
                addedStores.removeAll { $0 === store }
                if let engineStore = store.engineStore { engineCoordinator.removeStore(engineStore) }
                throw error
            }
            store.didAdd(to: self)
            postStoresDidChange([NSAddedPersistentStoresKey: [store]])
            return store
        }
        guard var engineType = StoreFiles.engineType(storeType) else { throw StoreFiles.invalidType(storeType) }
        // QUIRK: an SQLite store at /dev/null works and keeps its rows in memory (programs use it for
        // previews), still reporting the SQLite type. Observed on macOS 27 by adding such a store,
        // saving an object, fetching it back and finding /dev/null still empty; pinned by the
        // "stores" block of Tests/main.swift.
        if engineType == .sqlite, storeURL?.path == "/dev/null" { engineType = .inMemory }
        let readOnly = (options?[NSReadOnlyPersistentStoreOption] as? NSNumber)?.boolValue ?? false
        if let storeURL, let existing = StoreFiles.rawMetadata(type: storeType, at: storeURL) {
            try migrateIfNeeded(storeURL, type: storeType, metadata: existing, configuration: configuration, options: options)
        }
        var strings: [String: String] = [:]
        for (key, value) in options ?? [:] {
            guard let key = key as? String else { continue }
            if let value = value as? String { strings[key] = value } else if let value = value as? NSNumber { strings[key] = value.stringValue }
        }
        let engineStore = try translatingErrors {
            try engineCoordinator.addStore(type: engineType, url: storeURL, configuration: configuration,
                                           options: strings, isReadOnly: readOnly)
        }
        let store = NSPersistentStore(persistentStoreCoordinator: self, configurationName: configuration,
                                      at: storeURL ?? URL(fileURLWithPath: "/dev/null"), options: options)
        // QUIRK: a store added without a URL reports a memory: URL. Observed on macOS 27 by adding an
        // in-memory store with a nil URL and reading its URL; pinned by the "stores" block of Tests/main.swift.
        store.storedURL = (storeURL ?? URL(string: "memory://" + String(UInt(bitPattern: Unmanaged.passUnretained(store).toOpaque()), radix: 16))) as NSURL?
        store.engineStore = engineStore
        store.reportedType = storeType
        if !readOnly, engineStore.metadata[StoreMetadata.modelCacheKey] == nil {
            try translatingErrors { try StoreMetadata.record(managedObjectModel, in: engineStore) }
        }
        addedStores.append(store)
        store.didAdd(to: self)
        postStoresDidChange([NSAddedPersistentStoresKey: [store]])
        return store
    }

    /// Adds the store a description describes and calls the handler, at once or, for a description
    /// that asks for it, in the background.
    @objc(addPersistentStoreWithDescription:completionHandler:)
    func addPersistentStore(with storeDescription: NSPersistentStoreDescription, completionHandler block: @escaping (NSPersistentStoreDescription, (any Error)?) -> Void) {
        var options: [AnyHashable: Any] = storeDescription.options
        if storeDescription.isReadOnly { options[NSReadOnlyPersistentStoreOption] = NSNumber(value: true) }
        let add = { [self] in
            do {
                _ = try addPersistentStore(ofType: storeDescription.type, configurationName: storeDescription.configuration,
                                           at: storeDescription.url, options: options)
                block(storeDescription, nil)
            } catch {
                block(storeDescription, error)
            }
        }
        if storeDescription.shouldAddStoreAsynchronously {
            DispatchQueue.global().async(execute: add)
        } else {
            add()
        }
    }

    /// Removes a store; objects already read from it stay as they are.
    @objc(removePersistentStore:error:)
    func remove(_ store: NSPersistentStore) throws {
        guard let index = addedStores.firstIndex(where: { $0 === store }) else {
            throw NSError(domain: NSCocoaErrorDomain, code: NSPersistentStoreOperationError,
                          userInfo: [NSLocalizedDescriptionKey: "The store is not one of the coordinator's."])
        }
        store.willRemove(from: self)
        NotificationCenter.default.post(name: .NSPersistentStoreCoordinatorWillRemoveStore, object: store)
        if let engineStore = store.engineStore { engineCoordinator.removeStore(engineStore) }
        addedStores.remove(at: index)
        postStoresDidChange([NSRemovedPersistentStoresKey: [store]])
    }

    /// Replaces the metadata a program keeps in a store.
    @objc(setMetadata:forPersistentStore:)
    func setMetadata(_ metadata: [String : Any]?, for store: NSPersistentStore) {
        store.metadata = metadata
    }

    /// A store's metadata.
    @objc(metadataForPersistentStore:)
    func metadata(for store: NSPersistentStore) -> [String : Any] {
        store.metadata
    }

    /// The ID an x-coredata URI names, if one of the stores has the object's entity.
    @objc(managedObjectIDForURIRepresentation:)
    func managedObjectID(forURIRepresentation url: URL) -> NSManagedObjectID? {
        engineCoordinator.objectID(forURI: url.absoluteString).map(objectID(for:))
    }

    /// Runs a request in a context: a fetch gives its results, other requests their result object.
    @objc(executeRequest:withContext:error:)
    func execute(_ request: NSPersistentStoreRequest, with context: NSManagedObjectContext) throws -> Any {
        if request.requestType == .fetchRequestType, !request.responds(to: NSSelectorFromString("completionBlock")) {
            return try context.__execute(unsafeBitCast(request, to: NSFetchRequest<any NSFetchRequestResult>.self))
        }
        return try context.execute(request)
    }

    /// The store types and the classes behind them.
    @objc(registeredStoreTypes)
    class var registeredStoreTypes: [String : NSValue] { StoreClasses.registered }

    /// Records a class for a store type.
    @objc(registerStoreClass:forStoreType:)
    class func registerStoreClass(_ storeClass: AnyClass?, forStoreType storeType: String) {
        StoreClasses.register(storeClass, for: storeType)
    }

    /// The metadata of a store file, without adding it.
    @objc(metadataForPersistentStoreOfType:URL:options:error:)
    class func metadataForPersistentStore(ofType storeType: String, at url: URL, options: [AnyHashable : Any]? = nil) throws -> [String : Any] {
        try StoreFiles.metadata(type: storeType, at: url)
    }

    /// Replaces the metadata a program keeps in a store file, without adding it.
    @objc(setMetadata:forPersistentStoreOfType:URL:options:error:)
    class func setMetadata(_ metadata: [String : Any]?, forPersistentStoreOfType storeType: String, at url: URL, options: [AnyHashable : Any]? = nil) throws {
        try StoreFiles.setMetadata(metadata ?? [:], type: storeType, at: url)
    }

    /// The model the store file at a URL was last opened with, which the store keeps.
    @objc(cachedModelForPersistentStoreAtURL:options:error:)
    class func cachedModelForPersistentStore(at url: URL, options: [AnyHashable : Any]? = nil) throws -> NSManagedObjectModel {
        guard let metadata = StoreFiles.rawMetadata(type: NSSQLiteStoreType, at: url) else {
            throw NSError(domain: NSCocoaErrorDomain, code: NSFileReadNoSuchFileError, userInfo: [NSFilePathErrorKey: url.path])
        }
        guard let model = StoreMetadata.cachedModel(metadata) else {
            throw NSError(domain: NSCocoaErrorDomain, code: NSMigrationMissingSourceModelError,
                          userInfo: [NSLocalizedDescriptionKey: "The store keeps no model.", NSFilePathErrorKey: url.path])
        }
        return model
    }

#if targetEnvironment(macCatalyst)
    /// The metadata of an SQLite store file, without adding it.
    @objc(metadataForPersistentStoreWithURL:error:)
    class func metadataForPersistentStore(with url: URL) throws -> [AnyHashable : Any] {
        try StoreFiles.metadata(type: NSSQLiteStoreType, at: url)
    }
#endif

#if os(macOS)
    // QUIRK: external records for Spotlight are no longer read: the elements of any file are nil.
    // Observed on macOS 27 by passing a missing file; pinned by Tests/Remaining.swift.
    /// The elements of an external record file; there are none, as external records are gone.
    @objc(elementsDerivedFromExternalRecordURL:)
    class func elementsDerived(fromExternalRecordAt fileURL: URL) -> [AnyHashable : Any]! {
        nil
    }
#endif

#if os(macOS)
    @objc(importStoreWithIdentifier:fromExternalRecordsDirectory:toURL:options:withType:error:)
    // QUIRK: importing a store from external records fails with NSFeatureUnsupportedError (3328).
    // Observed on macOS 27 by importing from an empty directory; pinned by Tests/Remaining.swift.
    /// Fails: stores are no longer made from external records.
    func importStore(withIdentifier storeIdentifier: String?, fromExternalRecordsDirectoryAt externalRecordsURL: URL, to destinationURL: URL, options: [AnyHashable : Any]? = nil, ofType storeType: String) throws -> NSPersistentStore {
        throw NSError(domain: NSCocoaErrorDomain, code: NSFeatureUnsupportedError)
    }
#endif

    /// Moves a store to a new location or type: a new store is added with the old one's objects
    /// and metadata, and the old one is removed. Its file is left in place.
    @objc(migratePersistentStore:toURL:options:withType:error:)
    func migratePersistentStore(_ store: NSPersistentStore, to URL: URL, options: [AnyHashable : Any]? = nil, withType storeType: String) throws -> NSPersistentStore {
        guard addedStores.contains(where: { $0 === store }), let source = store.engineStore else {
            throw NSError(domain: NSCocoaErrorDomain, code: NSPersistentStoreOperationError,
                          userInfo: [NSLocalizedDescriptionKey: "The store is not one of the coordinator's."])
        }
        let moved = try addPersistentStore(ofType: storeType, configurationName: store.storedConfiguration, at: URL, options: options)
        if let destination = moved.engineStore {
            try translatingErrors {
                try source.copyRows(of: managedObjectModel.entities.compactMap(\.name), to: destination)
            }
            var metadata = store.metadata ?? [:]
            metadata[NSStoreUUIDKey] = nil
            metadata[NSStoreTypeKey] = nil
            moved.metadata = metadata
        }
        try remove(store)
        return moved
    }

    /// Deletes a store's files, removing the store first if the coordinator has it.
    @objc(destroyPersistentStoreAtURL:withType:options:error:)
    func destroyPersistentStore(at url: URL, ofType storeType: String, options: [AnyHashable : Any]? = nil) throws {
        guard let engineType = StoreFiles.engineType(storeType) else { throw StoreFiles.invalidType(storeType) }
        if let store = persistentStore(for: url) { try remove(store) }
        try StoreCoordinator.destroyStore(at: url, type: engineType)
    }

    /// Replaces the store files at one location with copies of those at another.
    @objc(replacePersistentStoreAtURL:destinationOptions:withPersistentStoreFromURL:sourceOptions:storeType:error:)
    func replacePersistentStore(at destinationURL: URL, destinationOptions: [AnyHashable : Any]? = nil, withPersistentStoreFrom sourceURL: URL, sourceOptions: [AnyHashable : Any]? = nil, ofType storeType: String) throws {
        guard let engineType = StoreFiles.engineType(storeType) else { throw StoreFiles.invalidType(storeType) }
        guard engineType == .sqlite, destinationURL.standardizedFileURL != sourceURL.standardizedFileURL else { return }
        try StoreCoordinator.destroyStore(at: destinationURL, type: engineType)
        for suffix in ["", "-wal", "-shm"] {
            let source = sourceURL.path + suffix
            guard FileManager.default.fileExists(atPath: source) else { continue }
            try FileManager.default.copyItem(atPath: source, toPath: destinationURL.path + suffix)
        }
    }

    /// Runs a block on the coordinator's queue, later.
    @objc(performBlock:)
    func perform(_ block: @escaping @Sendable () -> Void) {
        coordinatorQueue.async(execute: block)
    }

    /// Runs a block on the coordinator's queue and waits for it.
    @objc(performBlockAndWait:)
    func performAndWait(_ block: @Sendable () -> Void) {
        coordinatorLock.lock()
        defer { coordinatorLock.unlock() }
        block()
    }

    /// The history token of the stores; nil, as the stores here keep no history.
    // QUIRK: the token names every tracking store among those given (all of them for nil or an
    // empty array) with its last transaction number, 0 before the first save; with no tracking store
    // there is no token. Observed on macOS 27 by reading the token before and after saves, of
    // tracking and untracked stores; pinned by Tests/History.swift.
    /// A token marking the last transaction of each store that records history.
    @objc(currentPersistentHistoryTokenFromStores:)
    func currentPersistentHistoryToken(fromStores stores: [Any]?) -> NSPersistentHistoryToken? {
        let chosen = (stores ?? []).compactMap { $0 as? NSPersistentStore }
        var numbers: [String: Int64] = [:]
        for store in chosen.isEmpty ? addedStores : chosen {
            guard let engineStore = store.engineStore, engineStore.tracksHistory,
                  let number = try? engineStore.lastHistoryTransactionNumber() else { continue }
            numbers[engineStore.identifier] = number
        }
        return numbers.isEmpty ? nil : NSPersistentHistoryToken.make(numbers)
    }

    /// Finishes migrations left for later; stores here are never left mid-migration.
    @objc(finishDeferredLightweightMigration:)
    func finishDeferredLightweightMigration() throws {
    }

    /// Finishes one step of migrations left for later; there are none.
    @objc(finishDeferredLightweightMigrationTask:)
    func finishDeferredLightweightMigrationTask() throws {
    }

    /// The ID a URI string names, if one of the stores has the object's entity.
    @objc(managedObjectIDFromUTF8String:length:)
    func __managedObjectID(fromUTF8String utf8string: UnsafePointer<CChar>, length len: UInt) -> NSManagedObjectID {
        let bytes = UnsafeRawBufferPointer(start: utf8string, count: Int(len))
        let found = managedObjectID(forURIString: String(decoding: bytes, as: UTF8.self))
        return unsafeBitCast(found, to: NSManagedObjectID.self)
    }

    /// Takes the coordinator's lock.
    @objc(lock)
    func lock() {
        coordinatorLock.lock()
    }

    /// Releases the coordinator's lock.
    @objc(unlock)
    func unlock() {
        coordinatorLock.unlock()
    }

    /// Takes the coordinator's lock if it is free.
    @objc(tryLock)
    func tryLock() -> Bool {
        coordinatorLock.try()
    }

    /// The metadata of a store file, without adding it; a nil type reads an SQLite file.
    @objc(metadataForPersistentStoreOfType:URL:error:)
    class func metadataForPersistentStore(ofType storeType: String?, at url: URL) throws -> [String : Any] {
        try StoreFiles.metadata(type: storeType, at: url)
    }

    /// Replaces the metadata a program keeps in a store file; a nil type means SQLite.
    @objc(setMetadata:forPersistentStoreOfType:URL:error:)
    class func setMetadata(_ metadata: [String : Any]?, forPersistentStoreOfType storeType: String?, at url: URL) throws {
        try StoreFiles.setMetadata(metadata ?? [:], type: storeType, at: url)
    }

    // QUIRK: removing ubiquitous content always fails with error 134060 and leaves the store file
    // alone. Observed on macOS 27 with an existing and a missing store file; pinned by
    // Tests/Remaining.swift.
    /// Fails: iCloud ubiquitous content is no longer supported, so nothing is removed.
    @objc(removeUbiquitousContentAndPersistentStoreAtURL:options:error:)
    class func removeUbiquitousContentAndPersistentStore(at storeURL: URL, options: [AnyHashable : Any]? = nil) throws {
        throw NSError(domain: NSCocoaErrorDomain, code: NSCoreDataError, userInfo: [
            NSLocalizedFailureReasonErrorKey: "Ubiquitous content is no longer supported; use NSPersistentCloudKitContainer instead."])
    }
}

extension NSPersistentStoreCoordinator {
    // QUIRK: opening a store made for another model fails with NSPersistentStoreIncompatibleVersionHashError
    // (its userInfo holding the store's metadata and a reason) unless migration is asked for; with
    // migration but no mapping model and no inference, it fails with NSMigrationMissingMappingModelError
    // (holding both models). A migrated store keeps its identifier. Observed on macOS 27 by opening a
    // store with a model that renames and adds attributes under each combination of options;
    // pinned by Tests/Migration.swift.
    /// Migrates the store file at a URL to the coordinator's model when the model it was made for
    /// differs, as the options allow: with NSMigratePersistentStoresAutomaticallyOption, through a
    /// mapping model found in the main bundle or, with NSInferMappingModelAutomaticallyOption, an
    /// inferred one. The source model is the one the store keeps, or one in the main bundle.
    @nonobjc final func migrateIfNeeded(_ url: URL, type: String, metadata raw: [String: String], configuration: String?, options: [AnyHashable: Any]?) throws {
        let metadata = StoreMetadata.decode(raw)
        guard metadata[NSStoreModelVersionHashesKey] != nil,
              !managedObjectModel.isConfiguration(withName: configuration, compatibleWithStoreMetadata: metadata) else { return }
        let flag = { (key: String) in (options?[key] as? NSNumber)?.boolValue ?? false }
        guard flag(NSMigratePersistentStoresAutomaticallyOption) else {
            throw NSError(domain: NSCocoaErrorDomain, code: NSPersistentStoreIncompatibleVersionHashError,
                          userInfo: ["metadata": metadata, "reason": "The model used to open the store is incompatible with the one used to create the store"])
        }
        guard let source = StoreMetadata.cachedModel(raw) ?? NSManagedObjectModel.mergedModel(from: nil, forStoreMetadata: metadata) else {
            throw NSError(domain: NSCocoaErrorDomain, code: NSMigrationMissingSourceModelError,
                          userInfo: ["metadata": metadata, "reason": "Can't find model for source store"])
        }
        let destination = managedObjectModel
        var mapping = MappingFiles.mappingModel(in: nil, source: source, destination: destination)
        if mapping == nil, flag(NSInferMappingModelAutomaticallyOption) {
            mapping = try NSMappingModel.inferredMappingModel(forSourceModel: source, destinationModel: destination)
        }
        guard let mapping else {
            throw NSError(domain: NSCocoaErrorDomain, code: NSMigrationMissingMappingModelError,
                          userInfo: ["sourceModel": source, "destinationModel": destination, "reason": "Can't find mapping model for migration"])
        }
        let temporary = url.deletingLastPathComponent().appendingPathComponent(".\(url.lastPathComponent)-migrating-\(UUID().uuidString)")
        defer { try? StoreCoordinator.destroyStore(at: temporary, type: .sqlite) }
        try NSMigrationManager(sourceModel: source, destinationModel: destination)
            .migrateStore(from: url, sourceType: type, options: options, with: mapping, toDestinationURL: temporary, destinationType: type, destinationOptions: nil)
        try translatingErrors {
            let carrier = StoreCoordinator(model: ManagedModel())
            let migrated = try carrier.addStore(type: .sqlite, url: temporary)
            var kept = metadata
            for (key, value) in StoreMetadata.modelValues(destination) { kept[key] = value }
            var strings = StoreMetadata.encode(kept)
            strings[StoreMetadata.modelCacheKey] = (try? NSKeyedArchiver.archivedData(withRootObject: destination, requiringSecureCoding: false))?.base64EncodedString()
            try migrated.setMetadata(strings)
            if let identifier = metadata[NSStoreUUIDKey] as? String { try migrated.recordIdentifier(identifier) }
            carrier.removeStore(migrated)
        }
        try replacePersistentStore(at: url, withPersistentStoreFrom: temporary, ofType: type)
    }

    /// The ID for an engine identity, with its entity and store.
    @nonobjc final func objectID(for id: ManagedObjectID) -> NSManagedObjectID {
        let store = id.storeIdentifier.flatMap { identifier in addedStores.first { $0.identifier == identifier } }
        return NSManagedObjectID.make(id, entity: modelEntities[id.entityName], store: store)
    }

    /// The model's entity of the given name.
    @nonobjc final func entityDescription(named name: String) -> NSEntityDescription? {
        modelEntities[name]
    }

    /// The ID a URI string names.
    @nonobjc final func managedObjectID(forURIString string: String) -> NSManagedObjectID? {
        engineCoordinator.objectID(forURI: string).map(objectID(for:))
    }

    /// Posts the stores-did-change notification, then the ones the Swift message types observe.
    @nonobjc final func postStoresDidChange(_ info: [String: Any]) {
        NotificationCenter.default.post(name: .NSPersistentStoreCoordinatorStoresDidChange, object: self, userInfo: info)
        for companion in MessageNames.companions(of: .NSPersistentStoreCoordinatorStoresDidChange, mainQueue: false) {
            NotificationCenter.default.post(name: companion, object: self, userInfo: info)
        }
    }

    /// Remembers a context that saves straight to the stores.
    @nonobjc final func registerRootContext(_ context: NSManagedObjectContext) {
        coordinatorLock.lock()
        defer { coordinatorLock.unlock() }
        rootContexts.removeAll { $0.object == nil }
        rootContexts.append(WeakReference(context))
    }

    /// The contexts that save straight to the stores, other than the given one.
    @nonobjc final func rootContexts(besides context: NSManagedObjectContext) -> [NSManagedObjectContext] {
        coordinatorLock.lock()
        defer { coordinatorLock.unlock() }
        return rootContexts.compactMap(\.object).filter { $0 !== context }
    }
}

/// A reference that does not keep its object alive.
struct WeakReference<Object: AnyObject> {
    weak var object: Object?
    init(_ object: Object) { self.object = object }
}

/// The store classes programs register by type.
enum StoreClasses {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var classes: [String: AnyClass] = [:]

    /// The registered classes, and the built-in types, which NSPersistentStore stands for.
    static var registered: [String: NSValue] {
        lock.lock()
        defer { lock.unlock() }
        var values: [String: NSValue] = [:]
        var builtIn = [NSSQLiteStoreType, NSInMemoryStoreType, NSBinaryStoreType]
        #if os(macOS)
        builtIn.append(NSXMLStoreType)
        #endif
        for type in builtIn {
            values[type] = NSValue(nonretainedObject: NSPersistentStore.self)
        }
        for (type, cls) in classes { values[type] = NSValue(nonretainedObject: cls) }
        return values
    }

    /// Records a class for a type; nil removes it.
    static func register(_ cls: AnyClass?, for type: String) {
        lock.lock()
        defer { lock.unlock() }
        classes[type] = cls
    }
}
