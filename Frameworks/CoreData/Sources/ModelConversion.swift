import Foundation
import CoreDataPrivate
import CoreModel
import CommonCrypto

// Models between the two layers: the descriptions a program builds or loads,
// and the plain model the engine works with. Also the table of the classes
// models name for their entities, and the version hashes that tell model
// versions apart.

extension NSManagedObjectModel {
    /// The model as the engine describes it.
    @nonobjc final var engineModel: ManagedModel {
        ManagedModel(entities: entities.map(\.engineEntity))
    }

    /// Descriptions of an engine model: entities linked to their sub- and
    /// superentities, relationships to their destinations and inverses.
    @nonobjc static func described(_ model: ManagedModel) -> NSManagedObjectModel {
        let described = NSManagedObjectModel()
        var byName: [String: NSEntityDescription] = [:]
        var pending: [(NSRelationshipDescription, ModelRelationship)] = []
        let entities = model.entities.map { entity -> NSEntityDescription in
            let description = NSEntityDescription()
            description.name = entity.name
            description.managedObjectClassName = entity.className
            description.isAbstract = entity.isAbstract
            description.properties = entity.properties.map { property -> NSPropertyDescription in
                switch property {
                case .attribute(let attribute):
                    let made = blankInstance(of: NSAttributeDescription.self)
                    made.name = attribute.name
                    made.attributeType = NSAttributeType(rawValue: attribute.kind.rawValue) ?? .undefinedAttributeType
                    made.isOptional = attribute.isOptional
                    made.isTransient = attribute.isTransient
                    made.defaultValue = AttributeObjects.object(attribute.defaultValue, attribute: attribute)
                    if let className = attribute.valueClassName, className != made.attributeValueClassName {
                        made.attributeValueClassName = className
                    }
                    made.valueTransformerName = attribute.valueTransformerName
                    return made
                case .relationship(let relationship):
                    let made = blankInstance(of: NSRelationshipDescription.self)
                    made.name = relationship.name
                    made.minCount = UInt(max(0, relationship.minCount))
                    made.maxCount = UInt(max(0, relationship.maxCount))
                    made.deleteRule = NSDeleteRule(rawValue: relationship.deleteRule.rawValue) ?? .nullifyDeleteRule
                    made.isOptional = relationship.isOptional
                    made.isTransient = relationship.isTransient
                    pending.append((made, relationship))
                    return made
                }
            }
            byName[entity.name] = description
            return description
        }
        for entity in model.entities {
            guard let parent = entity.superentityName.flatMap({ byName[$0] }), let child = byName[entity.name] else { continue }
            parent.subentities = parent.subentities + [child]
        }
        for (description, relationship) in pending {
            let destination = byName[relationship.destinationEntity]
            description.destinationEntity = destination
            if let destination, let inverse = relationship.inverseName {
                description.inverseRelationship = destination.relationship(named: inverse)
            }
        }
        described.entities = entities
        return described
    }

    /// The entity of the given name.
    @nonobjc final func entity(named name: String) -> NSEntityDescription? {
        entities.first { $0.name == name }
    }
}

extension NSEntityDescription {
    /// The entity as the engine describes it, with the properties it declares itself.
    @nonobjc final var engineEntity: ModelEntity {
        ModelEntity(name: name ?? "", className: managedObjectClassName, isAbstract: isAbstract,
                    superentityName: superentity?.name,
                    properties: properties.compactMap(\.engineProperty))
    }

    /// The relationship of the given name, the entity's own or an inherited one.
    @nonobjc final func relationship(named name: String) -> NSRelationshipDescription? {
        var current: NSEntityDescription? = self
        while let entity = current {
            if let found = entity.relationshipsByName[name] { return found }
            current = entity.superentity
        }
        return nil
    }

    /// The property of the given name, the entity's own or an inherited one.
    @nonobjc final func property(named name: String) -> NSPropertyDescription? {
        var current: NSEntityDescription? = self
        while let entity = current {
            if let found = entity.propertiesByName[name] { return found }
            current = entity.superentity
        }
        return nil
    }

    /// Every property, inherited ones first, a redeclared one in its inherited place.
    @nonobjc final var allProperties: [NSPropertyDescription] {
        var chain: [NSEntityDescription] = []
        var current: NSEntityDescription? = self
        while let entity = current, !chain.contains(where: { $0 === entity }) {
            chain.insert(entity, at: 0)
            current = entity.superentity
        }
        var result: [NSPropertyDescription] = []
        for entity in chain {
            for property in entity.properties {
                if let index = result.firstIndex(where: { $0.name == property.name }) {
                    result[index] = property
                } else {
                    result.append(property)
                }
            }
        }
        return result
    }
}

extension NSPropertyDescription {
    /// The property as the engine describes it; nil for kinds the engine does not store.
    @nonobjc final var engineProperty: ModelProperty? {
        if let relationship = self as? NSRelationshipDescription {
            return .relationship(ModelRelationship(
                name: name, destinationEntity: relationship.destinationEntity?.name ?? "",
                inverseName: relationship.inverseRelationship?.name,
                minCount: Int(relationship.minCount), maxCount: Int(relationship.maxCount),
                deleteRule: DeleteRule(rawValue: relationship.deleteRule.rawValue) ?? .nullify,
                isOptional: isOptional, isTransient: isTransient))
        }
        if let attribute = self as? NSAttributeDescription {
            var described = ModelAttribute(name: name, kind: AttributeKind(code: attribute.attributeType.rawValue),
                                           isOptional: isOptional, isTransient: isTransient,
                                           valueClassName: attribute.attributeValueClassName,
                                           valueTransformerName: attribute.valueTransformerName)
            described.defaultValue = AttributeObjects.value(attribute.defaultValue, attribute: described) ?? .null
            described.preservesValueInHistoryOnDeletion = attribute.preservesValueInHistoryOnDeletion
            return .attribute(described)
        }
        return nil
    }
}

// MARK: - Entity classes

/// The classes the models in use name for their entities, so that a class
/// can find its entity and objects of an entity are made of its class.
enum EntityClasses {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var entities: [ObjectIdentifier: NSEntityDescription] = [:]

    /// Remembers each entity of a model under its class; a later model's entity wins.
    static func register(_ model: NSManagedObjectModel) {
        let pairs = model.entities.map { (objectClass(for: $0), $0) }
        lock.lock()
        defer { lock.unlock() }
        for (cls, entity) in pairs where cls != NSManagedObject.self {
            entities[ObjectIdentifier(cls)] = entity
        }
    }

    /// The entity a model in use names the class for.
    static func entity(for cls: AnyClass) -> NSEntityDescription? {
        lock.lock()
        defer { lock.unlock() }
        return entities[ObjectIdentifier(cls)]
    }

    /// The class of an entity's objects: the one it names, if that is a
    /// managed object class, else NSManagedObject.
    static func objectClass(for entity: NSEntityDescription) -> NSManagedObject.Type {
        var name = entity.managedObjectClassName ?? "NSManagedObject"
        if name.hasPrefix(".") { name.removeFirst() }
        return (NSClassFromString(name) as? NSManagedObject.Type) ?? NSManagedObject.self
    }
}

// MARK: - Version hashes

/// Hashes describing a model's structure: equal when two versions store the
/// same way. They are SHA-256 digests of a text listing what matters for
/// storage, so they are stable across runs.
enum VersionHashes {
    static func digest(_ text: String) -> Data {
        var digest = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        let bytes = Array(text.utf8)
        _ = CC_SHA256(bytes, CC_LONG(bytes.count), &digest)
        return Data(digest)
    }

    static func property(_ property: NSPropertyDescription) -> Data {
        var parts = [property.name, property.isOptional ? "o" : "r", property.isTransient ? "t" : "s",
                     property.versionHashModifier ?? ""]
        if let attribute = property as? NSAttributeDescription {
            parts += ["a", String(attribute.attributeType.rawValue)]
        } else if let relationship = property as? NSRelationshipDescription {
            parts += ["r", relationship.destinationEntity?.name ?? "", relationship.inverseRelationship?.name ?? "",
                      String(relationship.minCount), String(relationship.maxCount), relationship.isOrdered ? "o" : "u"]
        }
        return digest(parts.joined(separator: "\u{1}"))
    }

    static func entity(_ entity: NSEntityDescription) -> Data {
        let properties = entity.properties.sorted { $0.name < $1.name }
            .map { $0.name + ":" + property($0).base64EncodedString() }
        let parts = [entity.name ?? "", entity.isAbstract ? "a" : "c", entity.superentity?.name ?? "",
                     entity.versionHashModifier ?? ""] + properties
        return digest(parts.joined(separator: "\u{1}"))
    }
}
