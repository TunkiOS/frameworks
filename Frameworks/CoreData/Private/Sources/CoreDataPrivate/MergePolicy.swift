import CoreModel

// Merge conflicts. When a root context saves an object it changed or
// deleted, the store's row is compared with the values the object was last
// read or saved with; if the row changed meanwhile (another context saved
// it, or deleted it), the two disagree, and the context's merge policy
// decides what is written.

/// How a save resolves a conflict; the raw values are those of `NSMergePolicyType`.
public enum MergePolicy: UInt, Sendable, CaseIterable {
    /// The save fails, reporting the conflicts.
    case error = 0
    /// Property by property, the store's changes win over the object's.
    case mergeByPropertyStoreTrump = 1
    /// Property by property, the object's changes win over the store's.
    case mergeByPropertyObjectTrump = 2
    /// The object's values are written as they are.
    case overwrite = 3
    /// The object's changes are dropped for the store's values.
    case rollback = 4
}

/// An object whose stored row changed since the context read it.
public struct MergeConflict {
    /// The object being saved.
    public let object: ManagedObject
    /// Its values when last read or saved, by property name.
    public let committedValues: [String: AttributeValue]
    /// The store's values now, by property name; nil when the row was deleted.
    public let persistedValues: [String: AttributeValue]?

    let snapshot: ModelData
    let persisted: ModelData?

    init(object: ManagedObject, snapshot: ModelData, persisted: ModelData?) {
        self.object = object
        self.snapshot = snapshot
        self.persisted = persisted
        committedValues = MergeConflict.named(snapshot)
        persistedValues = persisted.map(MergeConflict.named)
    }

    private static func named(_ row: ModelData) -> [String: AttributeValue] {
        var values: [String: AttributeValue] = [:]
        for (key, value) in row.attributes { values[StoredName.propertyName(key)] = value }
        return values
    }
}

extension MergePolicy {
    /// What became of a conflicting object.
    enum Outcome {
        /// Write the object's (possibly merged) values, or its delete.
        case write
        /// Write nothing for it: the context took the store's state.
        case skip
    }

    /// Resolves one conflict, changing the object as the policy says.
    func resolve(_ conflict: MergeConflict, in context: ObjectContext) -> Outcome {
        let object = conflict.object
        let local = object.storedData
        let model = context.model
        guard let persisted = conflict.persisted.map({ MergePolicy.restrict($0, like: conflict.snapshot) }) else {
            // The row is gone: write the object again, or let it go.
            switch self {
            case .mergeByPropertyObjectTrump, .overwrite, .error:
                return object.isDeleted ? .skip : .write
            case .mergeByPropertyStoreTrump, .rollback:
                context.forget(object)
                return .skip
            }
        }
        switch self {
        case .error, .overwrite:
            return .write
        case .rollback:
            object.load(persisted, model: model)
            object.isUpdated = false
            object.isDeleted = false
            context.removeChange(object)
            return .skip
        case .mergeByPropertyObjectTrump:
            if object.isDeleted { return .write }
            var merged = persisted
            for key in ChangeComparison.changedKeys(local, conflict.snapshot) { take(key, from: local, into: &merged) }
            object.load(merged, model: model, asSnapshot: false)
            return .write
        case .mergeByPropertyStoreTrump:
            if object.isDeleted { return .write }
            var merged = local
            for key in ChangeComparison.changedKeys(persisted, conflict.snapshot) { take(key, from: persisted, into: &merged) }
            object.load(merged, model: model, asSnapshot: false)
            return .write
        }
    }

    /// The row with only the keys another row of the same object has, so
    /// values a store adds (links it keeps for itself) are not compared.
    static func restrict(_ row: ModelData, like other: ModelData) -> ModelData {
        var result = ModelData(entity: row.entity, id: row.id)
        for key in other.attributes.keys { result.attributes[key] = row.attributes[key] ?? .null }
        for key in other.relationships.keys { result.relationships[key] = row.relationships[key] ?? .null }
        return result
    }

    private func take(_ key: PropertyKey, from source: ModelData, into target: inout ModelData) {
        if source.attributes[key] != nil || target.attributes[key] != nil {
            target.attributes[key] = source.attributes[key] ?? .null
        }
        if source.relationships[key] != nil || target.relationships[key] != nil {
            target.relationships[key] = source.relationships[key] ?? .null
        }
    }
}
