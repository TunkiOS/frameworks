#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif

/// How a container is to add one store.
public struct StoreDescription: Sendable {
    /// The store's type.
    public var type: StoreType
    /// Where its file is.
    public var url: URL?
    /// The model configuration it uses.
    public var configuration: String?
    /// Whether saving to it is refused.
    public var isReadOnly: Bool
    /// Whether the store is to be added in the background; recorded only, stores are added at once.
    public var shouldAddStoreAsynchronously: Bool
    /// Whether an older store is to be migrated; recorded only, as stores gain new tables as they open.
    public var shouldMigrateStoreAutomatically: Bool
    /// Whether a mapping model is to be inferred; recorded only.
    public var shouldInferMappingModelAutomatically: Bool
    /// Further options, by key.
    public var options: [String: String]

    /// Describes a store of a type at a location.
    public init(type: StoreType = .sqlite, url: URL? = nil) {
        self.type = type
        self.url = url
        self.configuration = nil
        self.isReadOnly = false
        self.shouldAddStoreAsynchronously = false
        self.shouldMigrateStoreAutomatically = true
        self.shouldInferMappingModelAutomatically = true
        self.options = [:]
    }
}

/// A model, a coordinator for it and the stores to add, with a context for
/// the main queue and new ones for background work.
public final class PersistentContainer {
    /// The container's name, which names its default store file.
    public let name: String
    /// The model.
    public let model: ManagedModel
    /// The coordinator the stores are added to.
    public let coordinator: StoreCoordinator
    /// The stores to add when loading.
    public var storeDescriptions: [StoreDescription]

    private var mainContext: ObjectContext?

    /// Makes a container whose default store is an SQLite file named after
    /// the container, in the given directory.
    public init(name: String, model: ManagedModel, directory: URL) {
        self.name = name
        self.model = model
        self.coordinator = StoreCoordinator(model: model)
        self.storeDescriptions = [StoreDescription(type: .sqlite, url: directory.appendingPathComponent(name + ".sqlite"))]
    }

    /// The directory an application keeps its stores in, under a home
    /// directory: Library/Application Support.
    public static func defaultDirectory(home: String) -> URL {
        URL(fileURLWithPath: home).appendingPathComponent("Library").appendingPathComponent("Application Support")
    }

    /// Adds each description's store, calling the handler once per store,
    /// before returning. An SQLite store's directory is made if it is missing.
    public func loadPersistentStores(_ handler: (StoreDescription, CoreDataError?) -> Void) {
        for description in storeDescriptions {
            do {
                if description.type == .sqlite, let directory = description.url?.deletingLastPathComponent() {
                    try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
                }
                try coordinator.addStore(type: description.type, url: description.url, configuration: description.configuration,
                                         options: description.options, isReadOnly: description.isReadOnly)
                handler(description, nil)
            } catch let error as CoreDataError {
                handler(description, error)
            } catch {
                handler(description, CoreDataError(code: CoreDataError.storeOpen, message: "\(error)"))
            }
        }
    }

    /// The context for the main queue, made when first asked for.
    public var viewContext: ObjectContext {
        if let mainContext { return mainContext }
        let context = ObjectContext(coordinator: coordinator, concurrencyType: .mainQueue)
        mainContext = context
        return context
    }

    /// A new context for its own queue.
    public func newBackgroundContext() -> ObjectContext {
        ObjectContext(coordinator: coordinator, concurrencyType: .privateQueue)
    }
}
