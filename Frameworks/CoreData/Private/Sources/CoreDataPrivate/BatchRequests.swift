import CoreModel

// Batch requests change the primary store's rows directly, without
// registering objects in the context or touching its unsaved changes: as
// with Core Data's, a context sees the result in its next fetch, or once it
// merges the changed IDs the result gives.

/// What a batch request returns; the raw values are those of the
/// `NSBatchUpdateRequestResultType` and `NSBatchDeleteRequestResultType` cases.
public enum BatchResultType: UInt, Sendable {
    /// Only whether it succeeded.
    case statusOnly = 0
    /// The IDs of the rows it changed.
    case objectIDs = 1
    /// How many rows it changed.
    case count = 2
}

/// The result of a batch request.
public enum BatchResult: Sendable {
    /// Whether the request succeeded.
    case status(Bool)
    /// The IDs of the rows changed.
    case objectIDs([ManagedObjectID])
    /// How many rows changed.
    case count(Int)
}

/// Sets attributes of every stored object that matches a predicate.
public struct BatchUpdateRequest: Sendable {
    /// The entity whose rows change.
    public var entityName: String
    /// The condition the rows meet, by property name; nil for every row.
    public var predicate: FetchRequest.Predicate?
    /// The new values, by attribute name.
    public var propertiesToUpdate: [String: AttributeValue]
    /// What the request returns.
    public var resultType: BatchResultType
    /// Whether rows of entities that inherit from this one change too.
    public var includesSubentities: Bool

    /// Describes a batch update.
    public init(entityName: String, predicate: FetchRequest.Predicate? = nil, propertiesToUpdate: [String: AttributeValue] = [:],
                resultType: BatchResultType = .statusOnly, includesSubentities: Bool = true) {
        self.entityName = entityName
        self.predicate = predicate
        self.propertiesToUpdate = propertiesToUpdate
        self.resultType = resultType
        self.includesSubentities = includesSubentities
    }
}

/// Deletes stored objects, chosen by a predicate or by ID.
public struct BatchDeleteRequest: Sendable {
    /// Which rows go.
    public enum Target: Sendable {
        /// The rows of an entity matching a predicate (nil for all of them).
        case matching(entityName: String, predicate: FetchRequest.Predicate?)
        /// The rows with these IDs.
        case objectIDs([ManagedObjectID])
    }

    /// Which rows go.
    public var target: Target
    /// What the request returns.
    public var resultType: BatchResultType

    /// Describes a batch delete.
    public init(_ target: Target, resultType: BatchResultType = .statusOnly) {
        self.target = target
        self.resultType = resultType
    }
}

extension ObjectContext {
    /// Runs a batch update against the primary store.
    public func execute(_ request: BatchUpdateRequest) throws -> BatchResult {
        let store = try batchStore()
        let rows = try storedRows(request.entityName, request.predicate, subentities: request.includesSubentities, store: store)
        var written: [ModelData] = []
        for var row in rows {
            for (name, value) in request.propertiesToUpdate {
                guard let attribute = model.property(named: name, in: row.entity.rawValue)?.attribute else {
                    throw CoreDataError(code: CoreDataError.undefinedKey,
                                        message: "The entity \(row.entity.rawValue) has no attribute named \"\(name)\".", key: name)
                }
                row.attributes[StoredName.key(name)] = attribute.kind.coerce(value)
            }
            written.append(row)
        }
        do {
            try store.backend.write(written, deleting: [])
        } catch {
            throw CoreDataError(code: CoreDataError.storeSave, message: "The batch update could not be saved: \(error)")
        }
        return result(written.map(\.id), store, request.resultType)
    }

    /// Runs a batch delete against the primary store. Links to the deleted
    /// rows are cleared; delete rules are not applied.
    public func execute(_ request: BatchDeleteRequest) throws -> BatchResult {
        let store = try batchStore()
        let keys: [ObjectID]
        switch request.target {
        case .matching(let entityName, let predicate):
            keys = try storedRows(entityName, predicate, subentities: true, store: store).map(\.id)
        case .objectIDs(let ids):
            keys = try ids.compactMap { id in
                try store.backend.fetch(EntityName(rawValue: id.entityName), id.rowKey) == nil ? nil : id.rowKey
            }
        }
        do {
            try store.backend.write([], deleting: keys.map { (EntityName(rawValue: RowKey.entity($0)), $0) })
        } catch {
            throw CoreDataError(code: CoreDataError.storeSave, message: "The batch delete could not be saved: \(error)")
        }
        return result(keys, store, request.resultType)
    }

    private func batchStore() throws -> PersistentStore {
        guard let store = coordinator.primaryStore else {
            throw CoreDataError(code: CoreDataError.general, message: "The coordinator has no persistent stores.")
        }
        guard !store.isReadOnly else { throw CoreDataError(code: CoreDataError.storeSave, message: "The store is read-only.") }
        return store
    }

    private func storedRows(_ entityName: String, _ predicate: FetchRequest.Predicate?, subentities: Bool,
                            store: PersistentStore) throws -> [ModelData] {
        guard let entity = model.entity(named: entityName) else {
            throw CoreDataError(code: CoreDataError.unknownEntity, message: "The model has no entity named '\(entityName)'.")
        }
        let targets = subentities ? model.descendants(of: entity.name).filter { !$0.isAbstract } : [entity]
        let stored = predicate.map(StoredQuery.predicate)
        do {
            return try targets.flatMap { target in
                try store.backend.fetch(FetchRequest(entity: EntityName(rawValue: target.name), predicate: stored))
            }
        } catch {
            throw CoreDataError(code: CoreDataError.general, message: "The batch request could not read the store: \(error)")
        }
    }

    private func result(_ keys: [ObjectID], _ store: PersistentStore, _ type: BatchResultType) -> BatchResult {
        switch type {
        case .statusOnly: return .status(true)
        case .count: return .count(keys.count)
        case .objectIDs:
            return .objectIDs(keys.map {
                ManagedObjectID(entityName: RowKey.entity($0), storeIdentifier: store.identifier, rowKey: $0)
            })
        }
    }
}
