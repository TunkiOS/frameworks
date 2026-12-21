import CoreModel

// Fetching. A root context asks its primary store for rows, entity by
// entity when subentities count; a child asks its parent, which answers
// with its own unsaved changes laid over its source's rows. Each context
// lays its own unsaved changes over what its source gives: changed and
// deleted rows leave the source's answer, and changed and new objects are
// judged by their current values.

extension ObjectContext {
    /// Runs a fetch request.
    public func fetch(_ request: ObjectFetchRequest) throws -> FetchResult {
        processPendingChanges()
        guard let entity = model.entity(named: request.entityName) else {
            throw CoreDataError(code: CoreDataError.unknownEntity, message: "The model has no entity named '\(request.entityName)'.")
        }
        let targets = request.includesSubentities
            ? model.descendants(of: entity.name).filter { !$0.isAbstract }.map(\.name)
            : (entity.isAbstract ? [] : [entity.name])
        let inMemory = request.filter != nil || request.sortComparator != nil
        let query = RowQuery(entities: targets,
                             predicate: request.predicate.map(StoredQuery.predicate),
                             sorts: request.sortDescriptors.map(StoredQuery.sort),
                             limit: inMemory ? 0 : max(0, request.fetchLimit),
                             offset: inMemory ? 0 : max(0, request.fetchOffset))
        let found = try rows(for: query, includingPendingChanges: request.includesPendingChanges)
        if !inMemory {
            switch request.resultType {
            case .count: return .count(found.count)
            case .managedObjectID: return .objectIDs(found.map { registered[$0.id]?.objectID ?? identity(forRowKey: $0.id).0 })
            case .dictionary: return .dictionaries(dictionaries(found.map { rowValues($0) }, request))
            case .managedObject: break
            }
        }
        var objects = found.compactMap(materialize)
        if let filter = request.filter { objects = objects.filter(filter) }
        if let comparator = request.sortComparator { objects.sort(by: comparator) }
        if inMemory {
            if request.fetchOffset > 0 { objects = Array(objects.dropFirst(request.fetchOffset)) }
            if request.fetchLimit > 0 { objects = Array(objects.prefix(request.fetchLimit)) }
        }
        switch request.resultType {
        case .managedObject: return .objects(objects)
        case .managedObjectID: return .objectIDs(objects.map(\.objectID))
        case .count: return .count(objects.count)
        case .dictionary: return .dictionaries(dictionaries(objects.map { rowValues($0.storedData) }, request))
        }
    }

    /// The objects a request matches, whatever its result type.
    public func objects(matching request: ObjectFetchRequest) throws -> [ManagedObject] {
        var request = request
        request.resultType = .managedObject
        return try fetch(request).objects
    }

    /// The number of objects a request matches.
    public func count(for request: ObjectFetchRequest) throws -> Int {
        var request = request
        request.resultType = .count
        return try fetch(request).count
    }

    // MARK: Rows

    /// The rows a query matches, this context's unsaved changes laid over its source's.
    func rows(for query: RowQuery, includingPendingChanges: Bool) throws -> [ModelData] {
        let names = Set(query.entities)
        let pending = includingPendingChanges ? (inserted + updated + deleted).filter { names.contains($0.entityName) } : []
        if pending.isEmpty { return try sourceRows(for: query) }
        let changed = Set(pending.map(\.rowKey))
        var rows = try sourceRows(for: query.unlimited).filter { !changed.contains($0.id) }
        let candidates = pending.filter { !$0.isDeleted }.map(\.storedData)
        if let predicate = query.predicate {
            let index = lookupIndex(rows + candidates)
            rows += candidates.filter { predicate.evaluate(with: $0, objects: index) }
        } else {
            rows += candidates
        }
        return query.page(rows.sorted(by: query.sorts))
    }

    /// The rows the source gives: the parent's, or the primary store's.
    func sourceRows(for query: RowQuery) throws -> [ModelData] {
        if let parent { return try parent.rows(for: query, includingPendingChanges: true) }
        guard let store = coordinator.primaryStore else { return [] }
        do {
            if query.entities.count == 1 {
                return try store.backend.fetch(FetchRequest(entity: EntityName(rawValue: query.entities[0]), sortDescriptors: query.sorts,
                                                            predicate: query.predicate, fetchLimit: query.limit, fetchOffset: query.offset))
            }
            var rows: [ModelData] = []
            for entity in query.entities {
                rows += try store.backend.fetch(FetchRequest(entity: EntityName(rawValue: entity), sortDescriptors: query.sorts,
                                                             predicate: query.predicate))
            }
            return query.page(rows.sorted(by: query.sorts))
        } catch {
            throw CoreDataError(code: CoreDataError.general, message: "The fetch failed: \(error)")
        }
    }

    /// The row for a key as the source has it: the parent's current values
    /// (nil if it deleted the object), or the primary store's row.
    func sourceRow(forKey key: ObjectID) throws -> ModelData? {
        if let parent { return try parent.currentRow(forKey: key) }
        guard let store = coordinator.primaryStore else { return nil }
        do {
            return try store.backend.fetch(EntityName(rawValue: RowKey.entity(key)), key)
        } catch {
            throw CoreDataError(code: CoreDataError.general, message: "The fetch failed: \(error)")
        }
    }

    /// The row for a key with this context's changes: what a child reads.
    func currentRow(forKey key: ObjectID) throws -> ModelData? {
        if let object = registered[key] {
            if object.isDeleted { return nil }
            try fireFault(object)
            return object.storedData
        }
        return try sourceRow(forKey: key)
    }

    /// Rows by key, for predicates whose key paths go through relationships:
    /// the given rows, then every registered object's current values.
    private func lookupIndex(_ rows: [ModelData]) -> [ObjectID: ModelData] {
        var index: [ObjectID: ModelData] = [:]
        for row in rows where index[row.id] == nil { index[row.id] = row }
        for (key, object) in registered where index[key] == nil && !object.isFault && !object.isDeleted {
            index[key] = object.storedData
        }
        return index
    }

    // MARK: Dictionaries

    /// A row's values by property name: attributes as they are, to-one relationships as IDs.
    private func rowValues(_ row: ModelData) -> [String: ResultValue] {
        var values: [String: ResultValue] = [:]
        for (key, value) in row.attributes where value != .null {
            values[StoredName.propertyName(key)] = .attribute(value)
        }
        for (key, link) in row.relationships {
            guard case .toOne(let target) = link else { continue }
            values[StoredName.propertyName(key)] = .objectID(registered[target]?.objectID ?? identity(forRowKey: target).0)
        }
        return values
    }

    private func dictionaries(_ rows: [[String: ResultValue]], _ request: ObjectFetchRequest) -> [[String: ResultValue]] {
        let wanted = request.propertiesToFetch.isEmpty
            ? Set(model.attributes(of: request.entityName).filter { $0.kind.isStored && !$0.isTransient }.map(\.name))
            : Set(request.propertiesToFetch)
        var results = rows.map { $0.filter { wanted.contains($0.key) } }
        if request.returnsDistinctResults {
            var seen = Set<[String: ResultValue]>()
            results = results.filter { seen.insert($0).inserted }
        }
        return results
    }
}
