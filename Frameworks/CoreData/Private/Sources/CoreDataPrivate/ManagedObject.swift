import CoreModel

/// A property's value as a program reads or writes it.
public enum PropertyValue {
    /// An attribute's value.
    case attribute(AttributeValue)
    /// A to-one relationship's object, or nil.
    case object(ManagedObject?)
    /// A to-many relationship's objects.
    case objects([ManagedObject])
    /// The value of an attribute of undefined kind, kept as it was given.
    case opaque(Any?)

    /// The attribute value, if this is one.
    public var attributeValue: AttributeValue? {
        if case .attribute(let value) = self { return value }
        return nil
    }

    /// The objects a relationship value holds: none, one or many.
    public var relatedObjects: [ManagedObject] {
        switch self {
        case .object(let object): return object.map { [$0] } ?? []
        case .objects(let objects): return objects
        default: return []
        }
    }
}

/// Moments in a managed object's life a program can act on, as Core Data
/// calls its objects' hook methods.
public enum LifecycleEvent: Sendable, Hashable {
    /// The object was just inserted.
    case awakeFromInsert
    /// The object's values were just read from its store or parent.
    case awakeFromFetch
    /// The object is about to be saved.
    case willSave
    /// The object was just saved.
    case didSave
    /// The object is about to be deleted.
    case prepareForDeletion
    /// The object's values are about to be dropped.
    case willTurnIntoFault
    /// The object's values were just dropped.
    case didTurnIntoFault
}

/// A managed object: one object of an entity, registered in one context,
/// with its values, its last saved values and its change state.
///
/// Relationship values are kept as the row keys of the related objects, so
/// an object never holds another directly; its context finds them.
public final class ManagedObject {
    /// The object's entity.
    public let entity: ModelEntity
    /// The object's ID: temporary until it is saved to a store.
    public internal(set) var objectID: ManagedObjectID
    /// The context the object is registered in; nil once it is forgotten.
    public internal(set) weak var context: ObjectContext?
    /// Whatever the Objective-C layer pairs with this object; the context
    /// keeps it while the object is registered and lets go when it forgets
    /// the object.
    public var owner: AnyObject?

    /// Whether the object was inserted since its context last saved.
    public internal(set) var isInserted = false
    /// Whether the object's values changed since they were last saved or read.
    public internal(set) var isUpdated = false
    /// Whether the object was deleted since its context last saved.
    public internal(set) var isDeleted = false
    /// Whether the object's values have not been read yet, or were dropped.
    public internal(set) var isFault = false

    /// The key the object's row is stored under.
    public var rowKey: ObjectID { objectID.rowKey }
    /// The name of the object's entity.
    public var entityName: String { entity.name }
    /// Whether the object was inserted, updated or deleted since the last save.
    public var hasChanges: Bool { isInserted || isUpdated || isDeleted }

    var store: PersistentStore?
    var attributes: [String: AttributeValue] = [:]
    var relationships: [String: RelationshipValue] = [:]
    var opaque: [String: Any] = [:]
    /// The values last saved or read, as stored, for rollback and conflict checks.
    var snapshot: ModelData?

    init(entity: ModelEntity, objectID: ManagedObjectID, context: ObjectContext?, store: PersistentStore?) {
        self.entity = entity
        self.objectID = objectID
        self.context = context
        self.store = store
    }

    // MARK: Reading and writing

    /// A property's value; a fault's values are read first.
    public func value(forKey key: String) throws -> PropertyValue {
        try context?.fireFault(self)
        guard let property = context?.model.property(named: key, in: entity.name) ?? localProperty(key) else {
            throw undefinedKey(key)
        }
        switch property {
        case .attribute(let attribute):
            if attribute.kind == .undefined { return .opaque(opaque[key]) }
            return .attribute(attributes[key] ?? .null)
        case .relationship(let relationship):
            let targets = try relatedObjects(relationship)
            return relationship.isToMany ? .objects(targets) : .object(targets.first)
        }
    }

    /// An attribute's value.
    public func attribute(_ key: String) throws -> AttributeValue {
        try value(forKey: key).attributeValue ?? .null
    }

    /// The objects a relationship holds.
    public func related(_ key: String) throws -> [ManagedObject] {
        try value(forKey: key).relatedObjects
    }

    /// The value at a dotted key path, following to-one relationships; nil
    /// where a step has no object.
    public func value(forKeyPath path: String) throws -> PropertyValue? {
        var current: ManagedObject? = self
        var result: PropertyValue?
        for key in path.split(separator: ".") {
            guard let object = current else { return nil }
            let value = try object.value(forKey: String(key))
            result = value
            if case .object(let next) = value { current = next } else { current = nil }
        }
        return result
    }

    /// Sets a property's value. An attribute's value is converted to the
    /// attribute's kind; a relationship is set to the objects given, its
    /// inverse updated to match.
    public func setValue(_ value: PropertyValue, forKey key: String) throws {
        guard let context else {
            throw CoreDataError(code: CoreDataError.wrongContext, message: "The object is not registered in a context.", object: self)
        }
        try context.setValue(value, forKey: key, of: self)
    }

    /// Sets an attribute's value.
    public func setAttribute(_ value: AttributeValue, forKey key: String) throws {
        try setValue(.attribute(value), forKey: key)
    }

    /// Adds objects to a to-many relationship.
    public func addRelated(_ objects: [ManagedObject], forKey key: String) throws {
        guard let context else { throw CoreDataError(code: CoreDataError.wrongContext, message: "The object is not registered in a context.") }
        try context.link(self, key: key, objects, adding: true)
    }

    /// Removes objects from a to-many relationship.
    public func removeRelated(_ objects: [ManagedObject], forKey key: String) throws {
        guard let context else { throw CoreDataError(code: CoreDataError.wrongContext, message: "The object is not registered in a context.") }
        try context.link(self, key: key, objects, adding: false)
    }

    /// The properties whose values differ from those last saved or read, with their current values.
    public func changedValues() throws -> [String: PropertyValue] {
        try context?.fireFault(self)
        let current = storedData
        var changed: [String: PropertyValue] = [:]
        for key in ChangeComparison.changedKeys(current, snapshot) {
            let name = StoredName.propertyName(key)
            changed[name] = try value(forKey: name)
        }
        return changed
    }

    /// The values last saved or read, by property name; empty for a new object.
    public func committedValues() -> [String: AttributeValue] {
        guard let snapshot else { return [:] }
        var values: [String: AttributeValue] = [:]
        for (key, value) in snapshot.attributes { values[StoredName.propertyName(key)] = value }
        return values
    }

    // MARK: Stored form

    /// The object's values as a store row: stored properties only, under their stored names.
    var storedData: ModelData {
        var data = ModelData(entity: EntityName(rawValue: entity.name), id: rowKey)
        let model = context?.model
        for (name, value) in attributes {
            if let model, model.property(named: name, in: entity.name)?.isTransient == true { continue }
            data.attributes[StoredName.key(name)] = value
        }
        for (name, value) in relationships {
            if let model, model.property(named: name, in: entity.name)?.isTransient == true { continue }
            data.relationships[StoredName.key(name)] = value
        }
        return data
    }

    /// The values of the attributes whose values history keeps when the object is deleted.
    func tombstone() -> [String: AttributeValue] {
        guard let model = context?.model else { return [:] }
        var values: [String: AttributeValue] = [:]
        for attribute in model.attributes(of: entity.name) where attribute.preservesValueInHistoryOnDeletion {
            values[attribute.name] = attributes[attribute.name] ?? snapshot?.attributes[StoredName.key(attribute.name)] ?? .null
        }
        return values
    }

    /// Takes values from a store row, keeping only the entity's properties,
    /// and, unless told otherwise, remembers them as the last saved values.
    func load(_ data: ModelData, model: ManagedModel, asSnapshot: Bool = true) {
        let transientAttributes = attributes.filter { model.property(named: $0.key, in: entity.name)?.isTransient == true }
        attributes = transientAttributes
        relationships = relationships.filter { model.property(named: $0.key, in: entity.name)?.isTransient == true }
        for property in model.properties(of: entity.name) where !property.isTransient {
            let key = StoredName.key(property.name)
            switch property {
            case .attribute(let attribute) where attribute.kind.isStored:
                attributes[attribute.name] = data.attributes[key] ?? .null
            case .relationship(let relationship):
                relationships[relationship.name] = data.relationships[key] ?? (relationship.isToMany ? .toMany([]) : .null)
            default:
                break
            }
        }
        if asSnapshot { snapshot = storedData }
        isFault = false
    }

    private func relatedObjects(_ relationship: ModelRelationship) throws -> [ManagedObject] {
        guard let context else { return [] }
        return context.objects(forKeys: RelationshipLinks.keys(relationships[relationship.name] ?? .null))
    }

    private func localProperty(_ key: String) -> ModelProperty? {
        entity.properties.first { $0.name == key }
    }

    private func undefinedKey(_ key: String) -> CoreDataError {
        CoreDataError(code: CoreDataError.undefinedKey,
                      message: "The entity \(entity.name) has no property named \"\(key)\".", key: key, object: self)
    }
}

extension ManagedObject: CustomStringConvertible {
    /// The entity name and ID URI, for logs.
    public var description: String { "<\(entity.name) \(objectID.uri)>" }
}

/// The row keys a relationship value holds.
enum RelationshipLinks {
    static func keys(_ value: RelationshipValue) -> [ObjectID] {
        switch value {
        case .null: return []
        case .toOne(let key): return [key]
        case .toMany(let keys): return keys
        }
    }
}

/// Comparing stored values the way change tracking needs: a missing value
/// is null, and a to-many relationship's order does not matter.
enum ChangeComparison {
    static func same(_ lhs: AttributeValue?, _ rhs: AttributeValue?) -> Bool {
        (lhs ?? .null) == (rhs ?? .null)
    }

    static func same(_ lhs: RelationshipValue?, _ rhs: RelationshipValue?) -> Bool {
        switch (lhs ?? .null, rhs ?? .null) {
        case (.toMany(let a), .toMany(let b)): return Set(a) == Set(b)
        case (.toMany(let a), .null), (.null, .toMany(let a)): return a.isEmpty
        case (let a, let b): return a == b
        }
    }

    /// The stored keys whose values differ between two rows of one object;
    /// with no earlier row, every key with a value.
    static func changedKeys(_ current: ModelData, _ earlier: ModelData?, within keys: Set<PropertyKey>? = nil) -> [PropertyKey] {
        var changed: [PropertyKey] = []
        let attributeKeys = Set(current.attributes.keys).union(earlier.map { Array($0.attributes.keys) } ?? [])
        for key in attributeKeys.sorted(by: { $0.rawValue < $1.rawValue }) where keys?.contains(key) ?? true {
            if !same(current.attributes[key], earlier?.attributes[key]) { changed.append(key) }
        }
        let relationshipKeys = Set(current.relationships.keys).union(earlier.map { Array($0.relationships.keys) } ?? [])
        for key in relationshipKeys.sorted(by: { $0.rawValue < $1.rawValue }) where keys?.contains(key) ?? true {
            if !same(current.relationships[key], earlier?.relationships[key]) { changed.append(key) }
        }
        return changed
    }
}
