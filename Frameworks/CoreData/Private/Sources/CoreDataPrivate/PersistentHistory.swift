#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import Synchronization
import CoreModel

// Persistent history: a store added with history tracking records, for each save, a transaction
// (its number, time, author, context name, and the bundle and process that saved) and one change
// per object inserted, updated or deleted. Transactions and changes are rows of two entities every
// stored model has, so they persist with the store's other rows.

/// How a recorded change changed its object.
public enum HistoryChangeKind: Int, Sendable {
    /// The object was inserted.
    case insert = 0
    /// The object was updated.
    case update = 1
    /// The object was deleted.
    case delete = 2
}

/// One object's change in a transaction.
public struct HistoryChange: Sendable, Equatable {
    /// The change's number, unique in its store.
    public var number: Int64
    /// The object changed.
    public var objectID: ManagedObjectID
    /// How it changed.
    public var kind: HistoryChangeKind
    /// For an update, the names of the properties that changed.
    public var updatedProperties: [String]
    /// For a deletion, the values of the object's attributes that are preserved in history.
    public var tombstone: [String: AttributeValue]

    /// Describes a change.
    public init(number: Int64, objectID: ManagedObjectID, kind: HistoryChangeKind, updatedProperties: [String] = [],
                tombstone: [String: AttributeValue] = [:]) {
        self.number = number
        self.objectID = objectID
        self.kind = kind
        self.updatedProperties = updatedProperties
        self.tombstone = tombstone
    }
}

/// The changes of one save.
public struct HistoryTransaction: Sendable, Equatable {
    /// The transaction's number, increasing in its store.
    public var number: Int64
    /// When the save happened, in seconds since 2001-01-01.
    public var timestamp: Double
    /// The author the saving context gave.
    public var author: String?
    /// The saving context's name.
    public var contextName: String?
    /// The bundle identifier of the program that saved.
    public var bundleID: String
    /// The process identifier of the program that saved.
    public var processID: String
    /// The identifier of the store.
    public var storeIdentifier: String
    /// The changes, in the order they were recorded.
    public var changes: [HistoryChange]

    /// Describes a transaction.
    public init(number: Int64, timestamp: Double, author: String? = nil, contextName: String? = nil, bundleID: String = "",
                processID: String = "", storeIdentifier: String, changes: [HistoryChange] = []) {
        self.number = number
        self.timestamp = timestamp
        self.author = author
        self.contextName = contextName
        self.bundleID = bundleID
        self.processID = processID
        self.storeIdentifier = storeIdentifier
        self.changes = changes
    }
}

/// Who made a save, as recorded with its transaction.
public struct HistoryAuthor: Sendable {
    /// The author the context gave.
    public var author: String?
    /// The context's name.
    public var contextName: String?
    /// The saving program's bundle identifier.
    public var bundleID: String
    /// The saving program's process identifier.
    public var processID: String

    /// Describes who saved.
    public init(author: String?, contextName: String?, bundleID: String, processID: String) {
        self.author = author
        self.contextName = contextName
        self.bundleID = bundleID
        self.processID = processID
    }
}

/// The stored layout of history.
enum HistoryLayout {
    static let transactionEntity = EntityName(rawValue: "_HistoryTransaction")
    static let changeEntity = EntityName(rawValue: "_HistoryChange")
    static let timestamp = PropertyKey(rawValue: "timestamp")
    static let author = PropertyKey(rawValue: "author")
    static let contextName = PropertyKey(rawValue: "contextName")
    static let bundleID = PropertyKey(rawValue: "bundleID")
    static let processID = PropertyKey(rawValue: "processID")
    static let transaction = PropertyKey(rawValue: "transaction")
    static let entity = PropertyKey(rawValue: "entity")
    static let row = PropertyKey(rawValue: "row")
    static let kind = PropertyKey(rawValue: "kind")
    static let updated = PropertyKey(rawValue: "updated")
    static let tombstone = PropertyKey(rawValue: "tombstone")
    /// The option that turns tracking on, as the store's options give it.
    static let trackingOption = "NSPersistentHistoryTrackingKey"

    /// The entities history is stored in.
    static var entities: [EntityDescription] {
        [EntityDescription(id: transactionEntity, attributes: [
            Attribute(id: timestamp, type: .double), Attribute(id: author, type: .string),
            Attribute(id: contextName, type: .string), Attribute(id: bundleID, type: .string),
            Attribute(id: processID, type: .string)], relationships: []),
         EntityDescription(id: changeEntity, attributes: [
            Attribute(id: transaction, type: .int64), Attribute(id: entity, type: .string), Attribute(id: row, type: .string),
            Attribute(id: kind, type: .int16), Attribute(id: updated, type: .string), Attribute(id: tombstone, type: .string)],
            relationships: [])]
    }

    static func number(_ key: ObjectID) -> Int64? { Int64(key.rawValue.dropFirst()) }
}

extension PersistentStore {
    /// Whether the store records history: an SQLite store added with the tracking option.
    public var tracksHistory: Bool {
        type == .sqlite && options[HistoryLayout.trackingOption] == "1"
    }

    /// Records a save's changes as a transaction; updated objects list the keys that changed.
    func recordHistory(inserted: [ManagedObjectID], updated: [(ManagedObjectID, [String])], deleted: [(ManagedObjectID, [String: AttributeValue])],
                       by saver: HistoryAuthor, at timestamp: Double) throws {
        let (transactionNumber, firstChange) = try nextHistoryNumbers()
        var rows: [ModelData] = [ModelData(entity: HistoryLayout.transactionEntity, id: ObjectID(rawValue: "t\(transactionNumber)"), attributes: [
            HistoryLayout.timestamp: .double(timestamp),
            HistoryLayout.author: saver.author.map { .string($0) } ?? .null,
            HistoryLayout.contextName: saver.contextName.map { .string($0) } ?? .null,
            HistoryLayout.bundleID: .string(saver.bundleID),
            HistoryLayout.processID: .string(saver.processID),
        ])]
        var number = firstChange
        func change(_ id: ManagedObjectID, _ kind: HistoryChangeKind, _ keys: [String], _ tombstone: [String: AttributeValue]) {
            let encodedTombstone = tombstone.sorted { $0.key < $1.key }
                .map { HistoryText.escape($0.key) + "=" + HistoryText.escape(HistoryText.encode($0.value)) }.joined(separator: "\n")
            rows.append(ModelData(entity: HistoryLayout.changeEntity, id: ObjectID(rawValue: "c\(number)"), attributes: [
                HistoryLayout.transaction: .int64(transactionNumber),
                HistoryLayout.entity: .string(id.entityName),
                HistoryLayout.row: .string(id.rowKey.rawValue),
                HistoryLayout.kind: .int16(Int16(kind.rawValue)),
                HistoryLayout.updated: .string(keys.joined(separator: ",")),
                HistoryLayout.tombstone: .string(encodedTombstone),
            ]))
            number += 1
        }
        for id in inserted { change(id, .insert, [], [:]) }
        for (id, keys) in updated { change(id, .update, keys, [:]) }
        for (id, tombstone) in deleted { change(id, .delete, [], tombstone) }
        try backend.write(rows, deleting: [])
        usedHistoryNumbers(transaction: transactionNumber, lastChange: number - 1)
    }

    /// The number of the last transaction recorded; 0 when there is none.
    public func lastHistoryTransactionNumber() throws -> Int64 {
        try backend.keys(HistoryLayout.transactionEntity).compactMap(HistoryLayout.number).max() ?? 0
    }

    /// Every transaction the store recorded, in order, with its changes.
    public func historyTransactions() throws -> [HistoryTransaction] {
        var changes: [Int64: [HistoryChange]] = [:]
        for row in try backend.fetch(FetchRequest(entity: HistoryLayout.changeEntity)) {
            guard let number = HistoryLayout.number(row.id),
                  case .int64(let transaction)? = row.attributes[HistoryLayout.transaction],
                  case .string(let entity)? = row.attributes[HistoryLayout.entity],
                  case .string(let key)? = row.attributes[HistoryLayout.row] else { continue }
            var kind = HistoryChangeKind.insert
            if case .int16(let code)? = row.attributes[HistoryLayout.kind] { kind = HistoryChangeKind(rawValue: Int(code)) ?? .insert }
            var updated: [String] = []
            if case .string(let joined)? = row.attributes[HistoryLayout.updated], !joined.isEmpty {
                updated = joined.split(separator: ",").map(String.init)
            }
            var tombstone: [String: AttributeValue] = [:]
            if case .string(let encoded)? = row.attributes[HistoryLayout.tombstone], !encoded.isEmpty {
                for line in encoded.split(separator: "\n") {
                    let parts = line.split(separator: "=", maxSplits: 1).map { HistoryText.unescape(String($0)) }
                    if parts.count == 2 { tombstone[parts[0]] = HistoryText.decode(parts[1]) }
                }
            }
            let id = ManagedObjectID(entityName: entity, storeIdentifier: identifier, rowKey: ObjectID(rawValue: key))
            changes[transaction, default: []].append(HistoryChange(number: number, objectID: id, kind: kind,
                                                                   updatedProperties: updated, tombstone: tombstone))
        }
        var transactions: [HistoryTransaction] = []
        for row in try backend.fetch(FetchRequest(entity: HistoryLayout.transactionEntity)) {
            guard let number = HistoryLayout.number(row.id) else { continue }
            func text(_ key: PropertyKey) -> String? {
                if case .string(let value)? = row.attributes[key] { return value }
                return nil
            }
            var timestamp = 0.0
            if case .double(let value)? = row.attributes[HistoryLayout.timestamp] { timestamp = value }
            transactions.append(HistoryTransaction(number: number, timestamp: timestamp, author: text(HistoryLayout.author),
                                                   contextName: text(HistoryLayout.contextName),
                                                   bundleID: text(HistoryLayout.bundleID) ?? "", processID: text(HistoryLayout.processID) ?? "",
                                                   storeIdentifier: identifier,
                                                   changes: (changes[number] ?? []).sorted { $0.number < $1.number }))
        }
        return transactions.sorted { $0.number < $1.number }
    }

    /// Deletes the transactions, and their changes, that the condition picks; returns how many.
    @discardableResult
    public func deleteHistory(where condition: (HistoryTransaction) -> Bool) throws -> Int {
        let doomed = try historyTransactions().filter(condition)
        var removals: [(EntityName, ObjectID)] = []
        for transaction in doomed {
            removals.append((HistoryLayout.transactionEntity, ObjectID(rawValue: "t\(transaction.number)")))
            for change in transaction.changes { removals.append((HistoryLayout.changeEntity, ObjectID(rawValue: "c\(change.number)"))) }
        }
        if !removals.isEmpty { try backend.write([], deleting: removals) }
        return doomed.count
    }

    /// The numbers of the next transaction and of its first change, after the highest the store
    /// has had: numbers are not reused after history is deleted.
    private func nextHistoryNumbers() throws -> (Int64, Int64) {
        try historyNumbering.withLock { numbers in
            if numbers == nil {
                let transaction = try backend.keys(HistoryLayout.transactionEntity).compactMap(HistoryLayout.number).max() ?? 0
                let change = try backend.keys(HistoryLayout.changeEntity).compactMap(HistoryLayout.number).max() ?? 0
                numbers = (transaction, change)
            }
            let next = (numbers!.0 + 1, numbers!.1 + 1)
            return next
        }
    }

    /// Notes the numbers a recorded transaction used.
    func usedHistoryNumbers(transaction: Int64, lastChange: Int64) {
        historyNumbering.withLock { $0 = (transaction, lastChange) }
    }
}

/// The text a tombstone is kept in: each value tagged with its kind, escaped.
enum HistoryText {
    /// A value as tagged text.
    static func encode(_ value: AttributeValue) -> String {
        switch value {
        case .null: return "n:"
        case .string(let text): return "s:" + text
        case .uuid(let uuid): return "u:" + uuid.uuidString
        case .url(let url): return "l:" + url.absoluteString
        case .data(let data): return "x:" + data.base64EncodedString()
        case .date(let date): return "t:" + String(date.timeIntervalSinceReferenceDate)
        case .bool(let flag): return "b:" + (flag ? "1" : "0")
        case .int16(let number): return "h:" + String(number)
        case .int32(let number): return "i:" + String(number)
        case .int64(let number): return "q:" + String(number)
        case .float(let number): return "f:" + String(number)
        case .double(let number): return "d:" + String(number)
        case .decimal(let number): return "m:" + number.description
        case .composite: return "n:"
        }
    }

    /// The value tagged text stands for; null for text that is not tagged.
    static func decode(_ text: String) -> AttributeValue {
        guard text.count >= 2, text.dropFirst().first == ":" else { return .null }
        let body = String(text.dropFirst(2))
        switch text.first {
        case "s": return .string(body)
        case "u": return UUID(uuidString: body).map { .uuid($0) } ?? .null
        case "l": return URL(string: body).map { .url($0) } ?? .null
        case "x": return Data(base64Encoded: body).map { .data($0) } ?? .null
        case "t": return Double(body).map { .date(Date(timeIntervalSinceReferenceDate: $0)) } ?? .null
        case "b": return .bool(body == "1")
        case "h": return Int16(body).map { .int16($0) } ?? .null
        case "i": return Int32(body).map { .int32($0) } ?? .null
        case "q": return Int64(body).map { .int64($0) } ?? .null
        case "f": return Float(body).map { .float($0) } ?? .null
        case "d": return Double(body).map { .double($0) } ?? .null
        case "m": return Decimal(string: body).map { .decimal($0) } ?? .null
        default: return .null
        }
    }

    static func escape(_ text: String) -> String {
        text.replacingOccurrences(of: "%", with: "%25").replacingOccurrences(of: "\n", with: "%0A").replacingOccurrences(of: "=", with: "%3D")
    }

    static func unescape(_ text: String) -> String {
        text.replacingOccurrences(of: "%3D", with: "=").replacingOccurrences(of: "%0A", with: "\n").replacingOccurrences(of: "%25", with: "%")
    }
}
