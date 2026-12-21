#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import CoreModel

// Object IDs. Every object has a row key from the moment it is inserted,
// "Entity/p1" and up per entity, which is what stores and relationships
// hold, so it never changes. Until the object is saved its ID is temporary:
// it carries a token of its own, which its URI uses instead of the store
// and row.

/// The identity of a managed object, across contexts.
public struct ManagedObjectID: Hashable, Sendable, CustomStringConvertible {
    /// The name of the object's entity.
    public let entityName: String
    /// The identifier of the store the object is saved in, for a permanent ID.
    public let storeIdentifier: String?
    /// The key the object's row is stored under.
    public let rowKey: ObjectID
    /// The token of a temporary ID; nil once the ID is permanent.
    public let temporaryToken: String?

    /// Makes an ID from its parts.
    public init(entityName: String, storeIdentifier: String?, rowKey: ObjectID, temporaryToken: String? = nil) {
        self.entityName = entityName
        self.storeIdentifier = storeIdentifier
        self.rowKey = rowKey
        self.temporaryToken = temporaryToken
    }

    /// A temporary ID for a new object's row.
    static func temporary(entityName: String, rowKey: ObjectID) -> ManagedObjectID {
        ManagedObjectID(entityName: entityName, storeIdentifier: nil, rowKey: rowKey,
                        temporaryToken: "t" + UUID().uuidString)
    }

    /// Whether the ID is temporary, its object not yet saved.
    public var isTemporary: Bool { temporaryToken != nil }

    /// The row part of the key: "p1" for "Entity/p1".
    public var rowName: String {
        rowKey.rawValue.split(separator: "/").last.map(String.init) ?? rowKey.rawValue
    }

    /// The ID as a URI: x-coredata://store/Entity/p1, or x-coredata:///Entity/tTOKEN while temporary.
    public var uri: String {
        if let temporaryToken { return "x-coredata:///\(entityName)/\(temporaryToken)" }
        return "x-coredata://\(storeIdentifier ?? "")/\(entityName)/\(rowName)"
    }

    /// The parts of a URI: store identifier (empty for a temporary ID), entity name and row or token.
    public static func parse(uri: String) -> (store: String, entity: String, row: String)? {
        let scheme = "x-coredata://"
        guard uri.hasPrefix(scheme) else { return nil }
        let parts = uri.dropFirst(scheme.count).split(separator: "/", omittingEmptySubsequences: false)
        guard parts.count == 3, !parts[1].isEmpty, !parts[2].isEmpty else { return nil }
        return (String(parts[0]), String(parts[1]), String(parts[2]))
    }

    /// The URI in angle brackets, for logs.
    public var description: String { "<\(uri)>" }
}

/// Row keys and the entities they belong to.
enum RowKey {
    /// The key for a row of an entity.
    static func make(_ entity: String, _ row: String) -> ObjectID {
        ObjectID(rawValue: entity + "/" + row)
    }

    /// The entity a row key belongs to.
    static func entity(_ key: ObjectID) -> String {
        guard let slash = key.rawValue.lastIndex(of: "/") else { return key.rawValue }
        return String(key.rawValue[..<slash])
    }

    /// The number of a store-assigned row ("p12" gives 12).
    static func number(_ key: ObjectID) -> Int? {
        let row = key.rawValue.split(separator: "/").last ?? ""
        guard row.first == "p" else { return nil }
        return Int(row.dropFirst())
    }
}
