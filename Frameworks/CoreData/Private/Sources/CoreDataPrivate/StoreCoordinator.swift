#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import Synchronization
import CoreModel

/// Connects a model to its persistent stores: adds and removes stores,
/// hands out row keys for new objects, and resolves object ID URIs.
public final class StoreCoordinator: @unchecked Sendable {
    /// The model every store is laid out for.
    public let model: ManagedModel
    /// The model in CoreModel's form, as the stores are made with it.
    public let storedModel: Model
    /// A name a program gives the coordinator.
    public var name: String?

    private let state = Mutex<State>(State())

    private struct State {
        var stores: [PersistentStore] = []
        var detachedNumbers: [String: Int] = [:]
        var contexts: [WeakContext] = []
    }

    /// Makes a coordinator for a model, with no stores yet.
    public init(model: ManagedModel) {
        self.model = model
        self.storedModel = model.storedModel
    }

    /// The stores, in the order they were added.
    public var stores: [PersistentStore] { state.withLock { $0.stores } }

    /// The store new objects are saved to: the first one added.
    public var primaryStore: PersistentStore? { state.withLock { $0.stores.first } }

    /// Adds a store. An SQLite store opens (or creates) the database file at
    /// the URL; every other type keeps its rows in memory.
    @discardableResult
    public func addStore(type: StoreType, url: URL? = nil, configuration: String? = nil,
                         options: [String: String] = [:], isReadOnly: Bool = false,
                         identifier: String? = nil) throws -> PersistentStore {
        let backend: StoreBackend
        if type == .sqlite {
            guard let url, url.isFileURL else {
                throw CoreDataError(code: CoreDataError.storeOpen, message: "An SQLite store needs a file URL.")
            }
            do {
                backend = try SQLiteBackend(path: url.path, model: storedModel)
            } catch {
                throw CoreDataError(code: CoreDataError.storeOpen, message: "The store could not be opened: \(error)")
            }
        } else {
            backend = MemoryBackend()
        }
        let store: PersistentStore
        do {
            store = try PersistentStore(type: type, url: url, configuration: configuration, options: options,
                                        isReadOnly: isReadOnly, backend: backend, identifier: identifier)
        } catch {
            throw CoreDataError(code: CoreDataError.storeOpen, message: "The store could not be opened: \(error)")
        }
        state.withLock { $0.stores.append(store) }
        return store
    }

    /// Removes a store; objects already fetched from it stay as they are.
    public func removeStore(_ store: PersistentStore) {
        state.withLock { $0.stores.removeAll { $0 === store } }
    }

    /// The store with the given identifier.
    public func store(identifier: String) -> PersistentStore? {
        stores.first { $0.identifier == identifier }
    }

    /// The store at the given location.
    public func store(at url: URL) -> PersistentStore? {
        stores.first { $0.url?.standardizedFileURL == url.standardizedFileURL }
    }

    /// The permanent object ID a URI names, if one of the stores and the
    /// model's entities match it. A temporary ID's URI names no store, and
    /// gives nil.
    public func objectID(forURI uri: String) -> ManagedObjectID? {
        guard let parts = ManagedObjectID.parse(uri: uri), let store = store(identifier: parts.store),
              model.entity(named: parts.entity) != nil else { return nil }
        return ManagedObjectID(entityName: parts.entity, storeIdentifier: store.identifier,
                               rowKey: RowKey.make(parts.entity, parts.row))
    }

    /// Deletes an SQLite store's files; other types have none.
    public static func destroyStore(at url: URL, type: StoreType) throws {
        guard type == .sqlite else { return }
        for suffix in ["", "-wal", "-shm", "-journal"] {
            let path = url.path + suffix
            if FileManager.default.fileExists(atPath: path) { try FileManager.default.removeItem(atPath: path) }
        }
    }

    /// The metadata of the store file at a URL, without adding it: its type,
    /// identifier and what a program set. Fails with the file-not-found code
    /// when there is no file.
    public static func metadata(ofStoreAt url: URL, type: StoreType) throws -> [String: String] {
        guard url.isFileURL, FileManager.default.fileExists(atPath: url.path) else {
            throw CoreDataError(code: CoreDataError.fileNotFound, message: "The file doesn’t exist.")
        }
        var values: [String: String] = [PersistentStore.typeKey: type.rawValue]
        if type == .sqlite {
            let backend = try SQLiteBackend(path: url.path, model: ManagedModel().storedModel)
            for (key, value) in try PersistentStore.readMetadata(backend) where key != PersistentStore.typeKey {
                values[key] = value
            }
        }
        return values
    }

    /// The next row key for a new object of an entity, from the primary
    /// store; while there is none, one no store hands out ("Entity/d1").
    func newRowKey(for entity: String) throws -> (ObjectID, PersistentStore?) {
        if let store = primaryStore {
            do {
                return (try store.newRowKey(for: entity), store)
            } catch {
                throw CoreDataError(code: CoreDataError.general, message: "The store could not number a new object: \(error)")
            }
        }
        let number = state.withLock { state -> Int in
            let next = (state.detachedNumbers[entity] ?? 0) + 1
            state.detachedNumbers[entity] = next
            return next
        }
        return (RowKey.make(entity, "d\(number)"), nil)
    }

    // MARK: Contexts

    func register(_ context: ObjectContext) {
        state.withLock { state in
            state.contexts.removeAll { $0.context == nil }
            state.contexts.append(WeakContext(context: context))
        }
    }

    /// The contexts saving straight to these stores, other than the one given.
    func rootContexts(besides context: ObjectContext) -> [ObjectContext] {
        state.withLock { $0.contexts.compactMap(\.context) }.filter { $0 !== context }
    }
}

/// A context held without keeping it alive.
struct WeakContext {
    weak var context: ObjectContext?
}
