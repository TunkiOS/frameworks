import CoreModel

// The managed object model as plain values: entities name their
// superentity, relationships name their destination and inverse, so the
// model can be built, compared and copied without any object graph. A
// model is resolved once, when it is made: each entity's inherited
// properties and subentities are looked up from tables built then.

/// An attribute of an entity: a named value of one kind.
public struct ModelAttribute: Hashable, Sendable {
    /// The attribute's name.
    public var name: String
    /// The kind of value it holds.
    public var kind: AttributeKind
    /// Whether it may be left empty when its object is saved.
    public var isOptional: Bool
    /// Whether it lives only in memory and is never stored.
    public var isTransient: Bool
    /// The value new objects start with.
    public var defaultValue: AttributeValue
    /// The class a program named for the values, if any.
    public var valueClassName: String?
    /// The name of the transformer for a transformable attribute, if any.
    public var valueTransformerName: String?
    /// Whether persistent history keeps the value when its object is deleted.
    public var preservesValueInHistoryOnDeletion = false

    /// Describes an attribute.
    public init(name: String, kind: AttributeKind, isOptional: Bool = true, isTransient: Bool = false,
                defaultValue: AttributeValue = .null, valueClassName: String? = nil, valueTransformerName: String? = nil) {
        self.name = name
        self.kind = kind
        self.isOptional = isOptional
        self.isTransient = isTransient
        self.defaultValue = defaultValue
        self.valueClassName = valueClassName
        self.valueTransformerName = valueTransformerName
    }
}

/// A relationship of an entity: a link to one or many objects of another entity.
public struct ModelRelationship: Hashable, Sendable {
    /// The relationship's name.
    public var name: String
    /// The name of the entity it points to.
    public var destinationEntity: String
    /// The name of the relationship on the destination that points back, if any.
    public var inverseName: String?
    /// The fewest objects a to-many relationship may hold when saved.
    public var minCount: Int
    /// The most objects it may hold; 1 makes it to-one, 0 means no limit.
    public var maxCount: Int
    /// What deleting the source object does to the related objects.
    public var deleteRule: DeleteRule
    /// Whether it may be left empty when its object is saved.
    public var isOptional: Bool
    /// Whether it lives only in memory and is never stored.
    public var isTransient: Bool

    /// Describes a relationship.
    public init(name: String, destinationEntity: String, inverseName: String? = nil, minCount: Int = 0, maxCount: Int = 1,
                deleteRule: DeleteRule = .nullify, isOptional: Bool = true, isTransient: Bool = false) {
        self.name = name
        self.destinationEntity = destinationEntity
        self.inverseName = inverseName
        self.minCount = minCount
        self.maxCount = maxCount
        self.deleteRule = deleteRule
        self.isOptional = isOptional
        self.isTransient = isTransient
    }

    /// Whether it holds any number of objects rather than at most one.
    public var isToMany: Bool { maxCount != 1 }
}

/// A property of an entity: an attribute or a relationship.
public enum ModelProperty: Hashable, Sendable {
    /// A value of the object itself.
    case attribute(ModelAttribute)
    /// A link to other objects.
    case relationship(ModelRelationship)

    /// The property's name.
    public var name: String {
        switch self {
        case .attribute(let attribute): return attribute.name
        case .relationship(let relationship): return relationship.name
        }
    }

    /// Whether it may be left empty when its object is saved.
    public var isOptional: Bool {
        switch self {
        case .attribute(let attribute): return attribute.isOptional
        case .relationship(let relationship): return relationship.isOptional
        }
    }

    /// Whether it lives only in memory.
    public var isTransient: Bool {
        switch self {
        case .attribute(let attribute): return attribute.isTransient
        case .relationship(let relationship): return relationship.isTransient
        }
    }

    /// The attribute, if this is one.
    public var attribute: ModelAttribute? {
        if case .attribute(let attribute) = self { return attribute }
        return nil
    }

    /// The relationship, if this is one.
    public var relationship: ModelRelationship? {
        if case .relationship(let relationship) = self { return relationship }
        return nil
    }
}

/// An entity: a kind of object, its own properties, and the entity it inherits from.
public struct ModelEntity: Hashable, Sendable {
    /// The entity's name, unique in its model.
    public var name: String
    /// The name of the class a program uses for its objects.
    public var className: String
    /// Whether objects of exactly this entity cannot be made.
    public var isAbstract: Bool
    /// The name of the entity it inherits properties from, if any.
    public var superentityName: String?
    /// The properties it declares itself, in order.
    public var properties: [ModelProperty]

    /// Describes an entity.
    public init(name: String, className: String = "NSManagedObject", isAbstract: Bool = false,
                superentityName: String? = nil, properties: [ModelProperty] = []) {
        self.name = name
        self.className = className
        self.isAbstract = isAbstract
        self.superentityName = superentityName
        self.properties = properties
    }
}

/// A managed object model: entities, resolved for lookup.
public struct ManagedModel: Hashable, Sendable {
    /// The entities, in order.
    public let entities: [ModelEntity]

    private let positions: [String: Int]
    private let inherited: [String: [ModelProperty]]
    private let children: [String: [String]]

    /// Resolves a model from its entities. An entity whose name repeats an
    /// earlier one's is left out, as is a superentity that names no entity.
    public init(entities: [ModelEntity] = []) {
        var unique: [ModelEntity] = []
        var positions: [String: Int] = [:]
        for entity in entities where positions[entity.name] == nil {
            positions[entity.name] = unique.count
            unique.append(entity)
        }
        for index in unique.indices {
            if let parent = unique[index].superentityName, positions[parent] == nil || parent == unique[index].name {
                unique[index].superentityName = nil
            }
        }
        var children: [String: [String]] = [:]
        for entity in unique {
            if let parent = entity.superentityName { children[parent, default: []].append(entity.name) }
        }
        var inherited: [String: [ModelProperty]] = [:]
        for entity in unique {
            // The chain from the root down to the entity, stopping at a cycle.
            var chain: [ModelEntity] = []
            var seen = Set<String>()
            var next: ModelEntity? = entity
            while let current = next, seen.insert(current.name).inserted {
                chain.insert(current, at: 0)
                next = current.superentityName.flatMap { positions[$0] }.map { unique[$0] }
            }
            var properties: [ModelProperty] = []
            for level in chain {
                for property in level.properties {
                    if let existing = properties.firstIndex(where: { $0.name == property.name }) {
                        properties[existing] = property
                    } else {
                        properties.append(property)
                    }
                }
            }
            inherited[entity.name] = properties
        }
        self.entities = unique
        self.positions = positions
        self.inherited = inherited
        self.children = children
    }

    /// The entity with the given name.
    public func entity(named name: String) -> ModelEntity? {
        positions[name].map { entities[$0] }
    }

    /// The entity's properties: those it inherits, then its own, a property
    /// it declares again replacing the inherited one in place.
    public func properties(of entityName: String) -> [ModelProperty] {
        inherited[entityName] ?? []
    }

    /// The entity's attributes, inherited ones included.
    public func attributes(of entityName: String) -> [ModelAttribute] {
        properties(of: entityName).compactMap(\.attribute)
    }

    /// The entity's relationships, inherited ones included.
    public func relationships(of entityName: String) -> [ModelRelationship] {
        properties(of: entityName).compactMap(\.relationship)
    }

    /// The entity's property with the given name.
    public func property(named name: String, in entityName: String) -> ModelProperty? {
        properties(of: entityName).first { $0.name == name }
    }

    /// The entities that inherit directly from the given one.
    public func subentities(of entityName: String) -> [ModelEntity] {
        (children[entityName] ?? []).compactMap(entity(named:))
    }

    /// The entity and every entity that inherits from it, at any depth, parents first.
    public func descendants(of entityName: String) -> [ModelEntity] {
        guard let entity = entity(named: entityName) else { return [] }
        var result = [entity]
        var index = 0
        while index < result.count {
            for child in subentities(of: result[index].name) where !result.contains(where: { $0.name == child.name }) {
                result.append(child)
            }
            index += 1
        }
        return result
    }

    /// The entity and the entities it inherits from, nearest first.
    public func ancestry(of entityName: String) -> [ModelEntity] {
        var result: [ModelEntity] = []
        var next = entity(named: entityName)
        while let current = next, !result.contains(where: { $0.name == current.name }) {
            result.append(current)
            next = current.superentityName.flatMap(entity(named:))
        }
        return result
    }

    /// Whether the entity is the other one or inherits from it.
    public func isEntity(_ entityName: String, kindOf other: String) -> Bool {
        ancestry(of: entityName).contains { $0.name == other }
    }

    /// The entity at the top of the given one's inheritance.
    public func rootEntity(of entityName: String) -> ModelEntity? {
        ancestry(of: entityName).last
    }

    /// The first entity whose class name is the given one.
    public func entity(forClassName className: String) -> ModelEntity? {
        entities.first { $0.className == className }
    }

    /// A model holding these entities followed by the other model's, as a
    /// program merges the models of several bundles.
    public func merged(with other: ManagedModel) -> ManagedModel {
        ManagedModel(entities: entities + other.entities)
    }

    /// Whether two models have the same entities.
    public static func == (lhs: ManagedModel, rhs: ManagedModel) -> Bool {
        lhs.entities == rhs.entities
    }

    /// Hashes the entities.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(entities)
    }
}
