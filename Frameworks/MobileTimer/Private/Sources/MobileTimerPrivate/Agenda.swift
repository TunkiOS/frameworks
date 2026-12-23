import Foundation

private struct Entry<Item> {
    var id: UUID
    var item: Item
    var due: Date?
}

/// Things that happen at some time, by their identifiers and in the order they were added.
///
/// The time is saved with each, so what was missed while the program didn't run isn't lost.
public struct Agenda<Item> {
    private var entries: [Entry<Item>] = []

    public init() {}

    public var items: [Item] { entries.map(\.item) }
    public subscript(id: UUID) -> Item? { entries.first { $0.id == id }?.item }

    /// Adds one or replaces the one with its identifier. Says whether it is new.
    @discardableResult
    public mutating func put(_ item: Item, id: UUID, due: Date?) -> Bool {
        let entry = Entry(id: id, item: item, due: due)
        if let index = entries.firstIndex(where: { $0.id == id }) {
            entries[index] = entry
            return false
        }
        entries.append(entry)
        return true
    }
    public mutating func remove(_ id: UUID) -> Item? {
        entries.firstIndex { $0.id == id }.map { entries.remove(at: $0).item }
    }

    public func due(of id: UUID) -> Date? { entries.first { $0.id == id }?.due }

    /// When the next one is due.
    public var nextDue: Date? { entries.compactMap(\.due).min() }
    /// Those that are due, the earliest first.
    public func due(at now: Date) -> [Item] {
        entries.compactMap { entry in entry.due.flatMap { $0 <= now ? ($0, entry.item) : nil } }.sorted { $0.0 < $1.0 }.map(\.1)
    }
}

extension Entry: Codable where Item: Codable {}
extension Agenda: Codable where Item: Codable {}
extension Entry: Sendable where Item: Sendable {}
extension Agenda: Sendable where Item: Sendable {}
