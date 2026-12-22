import Foundation

/// An item of an index, with what its owner keeps of it.
public struct IndexEntry<Payload> {
    public var identifier: String
    public var domain: String?
    public var expiration: Date
    /// Whether it only changes an item that is there.
    public var isUpdate: Bool
    public var attributes: [String: AttributeValue]
    public var payload: Payload

    public init(identifier: String, domain: String?, expiration: Date, isUpdate: Bool = false, attributes: [String: AttributeValue], payload: Payload) {
        (self.identifier, self.domain, self.expiration, self.isUpdate) = (identifier, domain, expiration, isUpdate)
        (self.attributes, self.payload) = (attributes, payload)
    }
}

@frozen public enum IndexFailure: Error, Equatable, Sendable {
    /// The index has no batches, or none was begun.
    case unsupported
    /// The state to keep is larger than it may be.
    case invalidClientState
    /// The state that was kept isn't the one that was expected.
    case mismatchedClientState
}

/// The items of an index, which are in memory only.
public final class SearchIndex<Payload>: @unchecked Sendable {
    public typealias Entry = IndexEntry<Payload>
    private enum Change {
        case index([Entry]), delete([String]), deleteDomains([String]), deleteAll
    }

    /// A client's state has fewer bytes than this, as the SDK's headers say.
    public static var clientStateLimit: Int { 250 }

    private let hasBatches: Bool
    /// Changes the item that is there, with an update to it.
    private let update: (Entry, Entry) -> Entry
    private let lock = NSLock()
    private var entries: [String: Entry] = [:]
    private var batch: [Change]?
    private var state: Data?

    public init(hasBatches: Bool, update: @escaping (Entry, Entry) -> Entry) {
        (self.hasBatches, self.update) = (hasBatches, update)
    }

    private func locked<T>(_ body: () throws -> T) rethrows -> T {
        lock.lock()
        defer { lock.unlock() }
        return try body()
    }

    // MARK: Changes

    public func index(_ entries: [Entry]) { change(.index(entries)) }
    public func delete(_ identifiers: [String]) { change(.delete(identifiers)) }
    /// Deletes the items of the domains and of those within them, whose names go on after a period.
    public func delete(domains: [String]) { change(.deleteDomains(domains)) }
    public func deleteAll() { change(.deleteAll) }

    /// Makes a change, or keeps it for the end of the batch.
    private func change(_ change: Change) {
        locked { if batch != nil { batch?.append(change) } else { apply(change) } }
    }

    private func apply(_ change: Change) {
        switch change {
        case .index(let new):
            for entry in new {
                if !entry.isUpdate { entries[entry.identifier] = entry }
                else if let old = entries[entry.identifier] { entries[entry.identifier] = update(old, entry) }
            }
        case .delete(let identifiers): for identifier in identifiers { entries[identifier] = nil }
        case .deleteDomains(let domains):
            entries = entries.filter { _, entry in
                guard let domain = entry.domain else { return true }
                return !domains.contains { domain == $0 || domain.hasPrefix($0 + ".") }
            }
        case .deleteAll:
            // This forgets the client's state too.
            entries = [:]
            state = nil
        }
    }

    // MARK: Batches

    public func beginBatch() { locked { if hasBatches, batch == nil { batch = [] } } }

    /// Makes the batch's changes and keeps the state. A batch that fails is forgotten.
    public func endBatch(expecting expected: Data?? = nil, state new: Data) throws {
        try locked {
            guard let changes = batch else { throw IndexFailure.unsupported }
            batch = nil
            guard new.count < Self.clientStateLimit else { throw IndexFailure.invalidClientState }
            if let expected, expected != state { throw IndexFailure.mismatchedClientState }
            changes.forEach(apply)
            state = new
        }
    }

    public var clientState: Data? { locked { state } }

    // MARK: Searching

    /// The items that haven't expired and are found, in the order of their identifiers.
    public func entries(at date: Date = Date(), where isFound: ([String: AttributeValue]) -> Bool) -> [Entry] {
        let all = locked {
            entries = entries.filter { $0.value.expiration > date }
            return Array(entries.values)
        }
        return all.filter { isFound($0.attributes) }.sorted { $0.identifier < $1.identifier }
    }
}

/// When an item expires that says nothing else: at the start of a day, in GMT, a month later.
///
/// QUIRK: the documentation says a month. The start of the day was observed on macOS 27.0; the test is "expirations" in
/// CoreSpotlightPrivateTests.
public func defaultExpiration(from date: Date) -> Date {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(secondsFromGMT: 0)!
    return calendar.date(byAdding: .month, value: 1, to: calendar.startOfDay(for: date)) ?? date
}
