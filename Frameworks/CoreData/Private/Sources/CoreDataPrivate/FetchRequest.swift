import CoreModel

/// What a fetch returns; the raw values are those of `NSFetchRequestResultType`.
public enum FetchResultType: UInt, Sendable {
    /// The matching objects.
    case managedObject = 0
    /// The IDs of the matching objects.
    case managedObjectID = 1
    /// A dictionary of property values per match.
    case dictionary = 2
    /// The number of matches.
    case count = 4
}

/// One value of a dictionary result: an attribute's value, or the ID of a to-one relationship's object.
public enum ResultValue: Hashable, Sendable {
    /// An attribute's value.
    case attribute(AttributeValue)
    /// The ID of a related object.
    case objectID(ManagedObjectID)
}

/// A description of objects to find.
///
/// The predicate and sort descriptors use property names and are evaluated
/// by the store where possible. A condition or order CoreModel cannot
/// express is given as a closure instead, run over the objects once they are
/// registered; the fetch limit and offset then apply after it.
public struct ObjectFetchRequest {
    /// The entity whose objects are found.
    public var entityName: String
    /// The condition matches meet, by property name.
    public var predicate: FetchRequest.Predicate?
    /// A further condition, run over the registered objects.
    public var filter: ((ManagedObject) -> Bool)?
    /// The order of the results, by property name.
    public var sortDescriptors: [FetchRequest.SortDescriptor]
    /// An order run over the registered objects, in place of the sort descriptors.
    public var sortComparator: ((ManagedObject, ManagedObject) -> Bool)?
    /// The most results; zero for no limit.
    public var fetchLimit: Int
    /// How many leading results to skip.
    public var fetchOffset: Int
    /// What the fetch returns.
    public var resultType: FetchResultType
    /// Whether unsaved changes in the context count.
    public var includesPendingChanges: Bool
    /// Whether objects of entities that inherit from this one are found too.
    public var includesSubentities: Bool
    /// The properties a dictionary result holds; empty for every attribute.
    public var propertiesToFetch: [String]
    /// Whether a dictionary result leaves out repeats.
    public var returnsDistinctResults: Bool
    /// Whether results may be returned without their values read; recorded only.
    public var returnsObjectsAsFaults: Bool
    /// How many results to read at a time; recorded only.
    public var fetchBatchSize: Int

    /// Describes a fetch of an entity's objects.
    public init(entityName: String, predicate: FetchRequest.Predicate? = nil,
                sortDescriptors: [FetchRequest.SortDescriptor] = [], fetchLimit: Int = 0, fetchOffset: Int = 0,
                resultType: FetchResultType = .managedObject) {
        self.entityName = entityName
        self.predicate = predicate
        self.filter = nil
        self.sortDescriptors = sortDescriptors
        self.sortComparator = nil
        self.fetchLimit = fetchLimit
        self.fetchOffset = fetchOffset
        self.resultType = resultType
        self.includesPendingChanges = true
        self.includesSubentities = true
        self.propertiesToFetch = []
        self.returnsDistinctResults = false
        self.returnsObjectsAsFaults = true
        self.fetchBatchSize = 0
    }
}

/// The result of a fetch, as its result type asks.
public enum FetchResult {
    /// The matching objects.
    case objects([ManagedObject])
    /// Their IDs.
    case objectIDs([ManagedObjectID])
    /// A dictionary of values per match.
    case dictionaries([[String: ResultValue]])
    /// The number of matches.
    case count(Int)

    /// The objects, for an object result.
    public var objects: [ManagedObject] {
        if case .objects(let objects) = self { return objects }
        return []
    }

    /// The number of results of any kind.
    public var count: Int {
        switch self {
        case .objects(let objects): return objects.count
        case .objectIDs(let ids): return ids.count
        case .dictionaries(let rows): return rows.count
        case .count(let count): return count
        }
    }
}

/// Renaming predicates and sort descriptors from property names to stored names.
enum StoredQuery {
    static func predicate(_ predicate: FetchRequest.Predicate) -> FetchRequest.Predicate {
        switch predicate {
        case .value: return predicate
        case .compound(.and(let parts)): return .compound(.and(parts.map(self.predicate)))
        case .compound(.or(let parts)): return .compound(.or(parts.map(self.predicate)))
        case .compound(.not(let part)): return .compound(.not(self.predicate(part)))
        case .comparison(var comparison):
            comparison.left = expression(comparison.left)
            comparison.right = expression(comparison.right)
            return .comparison(comparison)
        }
    }

    static func expression(_ expression: FetchRequest.Predicate.Expression) -> FetchRequest.Predicate.Expression {
        guard case .keyPath(let path) = expression else { return expression }
        return .keyPath(PredicateKeyPath(rawValue: StoredName.keyPath(path.rawValue)))
    }

    static func sort(_ descriptor: FetchRequest.SortDescriptor) -> FetchRequest.SortDescriptor {
        guard case .property(let key) = descriptor.term else { return descriptor }
        return FetchRequest.SortDescriptor(property: PropertyKey(rawValue: StoredName.keyPath(key.rawValue)),
                                           ascending: descriptor.ascending)
    }
}

/// What a context asks its source for: rows of some entities, matching a
/// predicate, in order, limited.
struct RowQuery {
    var entities: [String]
    var predicate: FetchRequest.Predicate?
    var sorts: [FetchRequest.SortDescriptor]
    var limit: Int
    var offset: Int

    var unlimited: RowQuery {
        var query = self
        query.limit = 0
        query.offset = 0
        return query
    }

    func page(_ rows: [ModelData]) -> [ModelData] {
        var rows = rows
        if offset > 0 { rows = Array(rows.dropFirst(offset)) }
        if limit > 0 { rows = Array(rows.prefix(limit)) }
        return rows
    }
}
