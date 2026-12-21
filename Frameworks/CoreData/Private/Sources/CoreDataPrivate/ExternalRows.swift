#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import CoreModel

// Rows of stores whose contents live outside the engine, such as stores a program writes itself:
// the engine keeps them in memory, and the program's store is told what was saved.

/// A row a store outside the engine supplies: its object's ID, attribute values, and the IDs each
/// relationship links to, by property name.
public struct ExternalRow: Sendable {
    /// The object the row is for.
    public var id: ManagedObjectID
    /// Attribute values by name; attributes left out have no value.
    public var attributes: [String: AttributeValue]
    /// The objects each relationship links to, by name; relationships left out link to none.
    public var relationships: [String: [ManagedObjectID]]

    /// Describes a row.
    public init(id: ManagedObjectID, attributes: [String: AttributeValue] = [:], relationships: [String: [ManagedObjectID]] = [:]) {
        self.id = id
        self.attributes = attributes
        self.relationships = relationships
    }
}

extension ManagedObjectID {
    /// The permanent ID in a store of an object whose row a program names: "p" and the name, kept
    /// as it is when it is plain and escaped otherwise; "r" in place of "p" gives a second form,
    /// for a name whose first form is taken.
    public static func external(entityName: String, storeIdentifier: String, row: String, alternate: Bool = false) -> ManagedObjectID {
        var safe = ""
        for byte in row.utf8 {
            let character = Character(Unicode.Scalar(byte))
            if byte < 0x80, character.isLetter || character.isNumber {
                safe.append(character)
            } else {
                safe += "%" + String(byte, radix: 16, uppercase: true).leftPadded(to: 2)
            }
        }
        return ManagedObjectID(entityName: entityName, storeIdentifier: storeIdentifier, rowKey: RowKey.make(entityName, (alternate ? "r" : "p") + safe))
    }
}

extension String {
    fileprivate func leftPadded(to width: Int) -> String {
        String(repeating: "0", count: max(0, width - count)) + self
    }
}

extension StoreCoordinator {
    /// Writes rows a program's store supplied into the engine's copy of that store, replacing rows
    /// of the same keys. Each relationship is written as the row gives it: inverses are not added.
    public func importRows(_ rows: [ExternalRow], into store: PersistentStore) throws {
        var written: [ModelData] = []
        for row in rows {
            var data = ModelData(entity: EntityName(rawValue: row.id.entityName), id: row.id.rowKey)
            for (name, value) in row.attributes { data.attributes[StoredName.key(name)] = value }
            for relationship in model.relationships(of: row.id.entityName) {
                let targets = (row.relationships[relationship.name] ?? []).map(\.rowKey)
                data.relationships[StoredName.key(relationship.name)] = link(targets, toMany: relationship.isToMany)
            }
            written.append(data)
        }
        try store.backend.write(written, deleting: [])
    }

    /// Removes rows from the engine's copy of a program's store.
    public func removeRows(_ ids: [ManagedObjectID], from store: PersistentStore) throws {
        try store.backend.write([], deleting: ids.map { (EntityName(rawValue: $0.entityName), $0.rowKey) })
    }

    /// The row the engine keeps for an object, as attribute values and linked IDs.
    public func exportRow(_ id: ManagedObjectID, from store: PersistentStore) throws -> ExternalRow? {
        guard let data = try store.backend.fetch(EntityName(rawValue: id.entityName), id.rowKey) else { return nil }
        var row = ExternalRow(id: id)
        for (key, value) in data.attributes { row.attributes[StoredName.propertyName(key)] = value }
        for (key, value) in data.relationships {
            let keys: [ObjectID]
            switch value {
            case .toOne(let target): keys = [target]
            case .toMany(let targets): keys = targets
            case .null: keys = []
            }
            row.relationships[StoredName.propertyName(key)] = keys.map {
                ManagedObjectID(entityName: RowKey.entity($0), storeIdentifier: store.identifier, rowKey: $0)
            }
        }
        return row
    }

    private func link(_ keys: [ObjectID], toMany: Bool) -> RelationshipValue {
        if toMany { return .toMany(keys) }
        return keys.first.map { .toOne($0) } ?? .null
    }
}
