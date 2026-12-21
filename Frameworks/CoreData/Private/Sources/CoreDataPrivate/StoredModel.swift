import CoreModel

// How a managed object model is laid out in CoreModel's stores. Every
// entity that is not abstract-only gets a table of every property it has,
// inherited ones included; transient properties are left out. A few names
// cannot be used as they are, and are stored under others.

/// The names properties are stored under.
public enum StoredName {
    /// CoreModel-SQLite names each table's key column "id", and SQLite does
    /// not tell column names apart by case, so a property named any case of
    /// "id" is stored with this in front.
    public static let reservedPrefix = "_property_"
    /// The start of the name of the to-many relationship made on a
    /// destination for a relationship that has no inverse: CoreModel needs
    /// every relationship to have one, to know where its links are kept.
    public static let inversePrefix = "_inverse_"
    /// The entity a store keeps its metadata in.
    public static let metadataEntity = "_StoreMetadata"

    /// Whether a property name collides with the key column.
    public static func isReserved(_ name: String) -> Bool { name.lowercased() == "id" }

    /// The stored key for a property name.
    public static func key(_ name: String) -> PropertyKey {
        PropertyKey(rawValue: isReserved(name) ? reservedPrefix + name : name)
    }

    /// The property name a stored key holds.
    public static func propertyName(_ key: PropertyKey) -> String {
        let raw = key.rawValue
        guard raw.hasPrefix(reservedPrefix) else { return raw }
        let name = String(raw.dropFirst(reservedPrefix.count))
        return isReserved(name) ? name : raw
    }

    /// The name of the inverse made for an entity's relationship that has none.
    static func madeInverse(_ entity: String, _ relationship: String) -> PropertyKey {
        PropertyKey(rawValue: inversePrefix + entity + "_" + relationship)
    }

    /// A dotted key path with each component renamed as it is stored.
    public static func keyPath(_ path: String) -> String {
        path.split(separator: ".", omittingEmptySubsequences: false)
            .map { key(String($0)).rawValue }
            .joined(separator: ".")
    }
}

extension ManagedModel {
    /// The model CoreModel's stores are made with.
    public var storedModel: Model {
        var described = entities.map { entity in
            EntityDescription(
                id: EntityName(rawValue: entity.name),
                attributes: attributes(of: entity.name).filter { !$0.isTransient && $0.kind.isStored }.map {
                    Attribute(id: StoredName.key($0.name), type: $0.kind.storedType)
                },
                relationships: relationships(of: entity.name).filter { !$0.isTransient }.map {
                    Relationship(id: StoredName.key($0.name), type: $0.isToMany ? .toMany : .toOne,
                                 destinationEntity: EntityName(rawValue: $0.destinationEntity),
                                 inverseRelationship: $0.inverseName.flatMap { $0.isEmpty ? nil : StoredName.key($0) }
                                    ?? StoredName.madeInverse(entity.name, $0.name))
                })
        }
        // A relationship with no inverse (or one the destination does not
        // have) gets a to-many inverse that no object property names.
        for index in described.indices {
            for position in described[index].relationships.indices {
                var relationship = described[index].relationships[position]
                guard let destination = described.firstIndex(where: { $0.id == relationship.destinationEntity }) else { continue }
                if described[destination].relationships.contains(where: { $0.id == relationship.inverseRelationship }) { continue }
                let made = StoredName.madeInverse(described[index].id.rawValue, relationship.id.rawValue)
                described[destination].relationships.append(
                    Relationship(id: made, type: .toMany, destinationEntity: described[index].id, inverseRelationship: relationship.id))
                relationship.inverseRelationship = made
                described[index].relationships[position] = relationship
            }
        }
        // Relationships whose destination is not in the model cannot be stored.
        let names = Set(described.map(\.id))
        for index in described.indices {
            described[index].relationships.removeAll { !names.contains($0.destinationEntity) }
        }
        described.append(contentsOf: HistoryLayout.entities)
        described.append(EntityDescription(
            id: EntityName(rawValue: StoredName.metadataEntity),
            attributes: [Attribute(id: PropertyKey(rawValue: "value"), type: .string)],
            relationships: []))
        return Model(entities: described)
    }
}
