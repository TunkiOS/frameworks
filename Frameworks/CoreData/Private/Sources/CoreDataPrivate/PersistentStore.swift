#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import Synchronization
import CoreModel

/// The name of a kind of store, as Core Data's store type constants give it.
public struct StoreType: RawRepresentable, Hashable, Sendable {
    /// The type's name.
    public let rawValue: String
    /// Names a store type.
    public init(rawValue: String) { self.rawValue = rawValue }

    /// A database file.
    public static let sqlite = StoreType(rawValue: "SQLite")
    /// Rows kept in memory only.
    public static let inMemory = StoreType(rawValue: "InMemory")
    /// A binary file; kept in memory here.
    public static let binary = StoreType(rawValue: "Binary")
    /// An XML file; kept in memory here.
    public static let xml = StoreType(rawValue: "XML")
}

/// A persistent store: where a coordinator's saved objects live.
public final class PersistentStore: @unchecked Sendable {
    /// The store's type.
    public let type: StoreType
    /// Where the store's file is, for file-based types.
    public let url: URL?
    /// The configuration of the model the store was added with.
    public let configuration: String?
    /// The options the store was added with.
    public let options: [String: String]
    /// Whether saving to the store is refused.
    public let isReadOnly: Bool
    /// The store's unique identifier, which object ID URIs carry; an SQLite
    /// store keeps its identifier in its file.
    public let identifier: String

    let backend: StoreBackend
    private let numbering = Mutex<[String: Int]>([:])
    /// The highest transaction and change numbers of the store's history, once read.
    let historyNumbering = Mutex<(Int64, Int64)?>(nil)

    init(type: StoreType, url: URL?, configuration: String?, options: [String: String], isReadOnly: Bool,
         backend: StoreBackend, identifier preferred: String? = nil) throws {
        self.type = type
        self.url = url
        self.configuration = configuration
        self.options = options
        self.isReadOnly = isReadOnly
        self.backend = backend
        let saved = try PersistentStore.readMetadata(backend)
        if let identifier = saved[PersistentStore.identifierKey] {
            self.identifier = identifier
        } else {
            identifier = preferred ?? UUID().uuidString
            try PersistentStore.writeMetadata([PersistentStore.identifierKey: identifier], backend, removing: [])
        }
    }

    /// The key the store's identifier is kept under in its metadata.
    public static let identifierKey = "NSStoreUUID"
    /// The key the store's type is given under in its metadata.
    public static let typeKey = "NSStoreType"

    /// The store's metadata: what a program set, plus its type and identifier.
    public var metadata: [String: String] {
        var values = (try? PersistentStore.readMetadata(backend)) ?? [:]
        values[PersistentStore.typeKey] = type.rawValue
        values[PersistentStore.identifierKey] = identifier
        return values
    }

    /// Replaces the metadata a program keeps with the store; its type and identifier stay.
    public func setMetadata(_ values: [String: String]) throws {
        let old = Set((try PersistentStore.readMetadata(backend)).keys)
        var kept = values
        kept[PersistentStore.typeKey] = nil
        kept[PersistentStore.identifierKey] = identifier
        try PersistentStore.writeMetadata(kept, backend, removing: Array(old.subtracting(kept.keys)))
    }

    /// Records another identifier in the store's metadata, which the store has once it is added
    /// again: a migrated store keeps the identifier of the one it replaces.
    public func recordIdentifier(_ newIdentifier: String) throws {
        try PersistentStore.writeMetadata([PersistentStore.identifierKey: newIdentifier], backend, removing: [])
    }

    /// Writes every row of the entities into another store, under the same keys, replacing rows
    /// it has of those keys.
    public func copyRows(of entities: [String], to other: PersistentStore) throws {
        for entity in entities {
            let rows = try backend.fetch(FetchRequest(entity: EntityName(rawValue: entity)))
            if !rows.isEmpty { try other.backend.write(rows, deleting: []) }
        }
    }

    /// The next key for a new row of an entity: "Entity/p1" and up, after
    /// the highest the store already has.
    func newRowKey(for entity: String) throws -> ObjectID {
        try numbering.withLock { numbers in
            if numbers[entity] == nil {
                let existing = try backend.keys(EntityName(rawValue: entity))
                numbers[entity] = existing.compactMap(RowKey.number).max() ?? 0
            }
            let next = numbers[entity]! + 1
            numbers[entity] = next
            return RowKey.make(entity, "p\(next)")
        }
    }

    private static let metadataEntity = EntityName(rawValue: StoredName.metadataEntity)
    private static let valueKey = PropertyKey(rawValue: "value")

    static func readMetadata(_ backend: StoreBackend) throws -> [String: String] {
        var values: [String: String] = [:]
        for row in try backend.fetch(FetchRequest(entity: metadataEntity)) {
            if case .string(let value)? = row.attributes[valueKey] { values[row.id.rawValue] = value }
        }
        return values
    }

    static func writeMetadata(_ values: [String: String], _ backend: StoreBackend, removing: [String]) throws {
        let rows = values.map { ModelData(entity: metadataEntity, id: ObjectID(rawValue: $0.key), attributes: [valueKey: .string($0.value)]) }
        try backend.write(rows, deleting: removing.map { (metadataEntity, ObjectID(rawValue: $0)) })
    }
}
