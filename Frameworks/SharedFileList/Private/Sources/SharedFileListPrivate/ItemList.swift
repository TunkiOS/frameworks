/// Where in a list an item is put.
@frozen public enum Position: Sendable, Equatable {
    /// Before every other item.
    case first
    /// After every other item.
    case last
    /// Right after the item with an identifier.
    case after(UInt32)
}

/// One item of a list: its identifier, what it stands for, and whatever the caller keeps with it.
public struct Entry<Payload> {
    /// The number that tells this item from the others of its list. Never zero.
    public let id: UInt32
    /// What the item stands for, as text that is the same for two items meaning the same thing.
    public let key: String
    /// What the caller keeps with the item.
    public var payload: Payload
}

/// What putting an item in a list did.
public struct Insertion {
    /// The identifier of the item, new or already there.
    public let id: UInt32
    /// Whether the list already had an item for the key, which was moved instead of a new one being made.
    public let moved: Bool
    /// The identifiers of the items the list's bound pushed out.
    public let dropped: [UInt32]
}

/// The items of one shared file list, in order.
///
/// A list holds one item for each key: putting in a key that is already there moves its item. A bounded list
/// drops items from its end to stay within the bound, and never the one just put in.
public struct ItemList<Payload> {
    /// The items, first to last.
    public private(set) var entries: [Entry<Payload>] = []
    /// A number that is different after every change to the items.
    public private(set) var seed: UInt32
    /// The most items the list keeps, or nothing for no bound.
    public private(set) var limit: Int?
    private var nextID: UInt32 = 1

    /// An empty list with a bound and the number its seed starts from.
    public init(limit: Int? = nil, seed: UInt32 = 1) {
        self.limit = limit.map { max($0, 0) }
        self.seed = seed
    }

    /// Where the item with an identifier is, or nothing when the list has no such item.
    public func index(of id: UInt32) -> Int? { entries.firstIndex { $0.id == id } }

    /// Whether the list has the item with an identifier.
    public func contains(_ id: UInt32) -> Bool { index(of: id) != nil }

    private func slot(for position: Position) -> Int? {
        switch position {
        case .first: 0
        case .last: entries.count
        case .after(let id): index(of: id).map { $0 + 1 }
        }
    }

    private mutating func changed() { seed &+= 1 }

    /// Puts an item at a position, or moves the item that already has the key there and gives it the new
    /// payload. Answers nothing, and changes nothing, when the position names an item the list does not have.
    public mutating func insert(key: String, payload: Payload, at position: Position) -> Insertion? {
        guard slot(for: position) != nil else { return nil }
        var id = nextID
        var moved = false
        if let old = entries.firstIndex(where: { $0.key == key }) {
            if position == .after(entries[old].id) {
                entries[old].payload = payload
                changed()
                return Insertion(id: entries[old].id, moved: true, dropped: [])
            }
            id = entries.remove(at: old).id
            moved = true
        } else {
            nextID = nextID == .max ? 1 : nextID + 1
        }
        entries.insert(Entry(id: id, key: key, payload: payload), at: slot(for: position) ?? entries.count)
        let dropped = trim(keeping: id)
        changed()
        return Insertion(id: id, moved: moved, dropped: dropped)
    }

    /// Moves an item to a position. False when the list lacks the item or the one the position names, and when
    /// an item is to go after itself.
    public mutating func move(_ id: UInt32, to position: Position) -> Bool {
        guard let old = index(of: id), position != .after(id), slot(for: position) != nil else { return false }
        let entry = entries.remove(at: old)
        entries.insert(entry, at: slot(for: position) ?? entries.count)
        changed()
        return true
    }

    /// Takes an item out. False when the list has no such item.
    public mutating func remove(_ id: UInt32) -> Bool {
        guard let old = index(of: id) else { return false }
        entries.remove(at: old)
        changed()
        return true
    }

    /// Takes every item out, and answers their identifiers. An empty list is left as it is.
    public mutating func removeAll() -> [UInt32] {
        guard !entries.isEmpty else { return [] }
        let ids = entries.map(\.id)
        entries = []
        changed()
        return ids
    }

    /// Changes the bound, and answers the identifiers of the items a smaller one pushed out.
    public mutating func setLimit(_ newLimit: Int?) -> [UInt32] {
        limit = newLimit.map { max($0, 0) }
        let dropped = trim(keeping: nil)
        if !dropped.isEmpty { changed() }
        return dropped
    }

    /// Changes what is kept with an item. False when the list has no such item. The seed stays, since the
    /// items and their order do.
    public mutating func update(_ id: UInt32, _ change: (inout Payload) -> Void) -> Bool {
        guard let at = index(of: id) else { return false }
        change(&entries[at].payload)
        return true
    }

    private mutating func trim(keeping kept: UInt32?) -> [UInt32] {
        guard let limit else { return [] }
        var dropped: [UInt32] = []
        while entries.count > limit, let last = entries.lastIndex(where: { $0.id != kept }) {
            dropped.append(entries.remove(at: last).id)
        }
        return dropped
    }
}

extension Entry: Sendable where Payload: Sendable {}
extension ItemList: Sendable where Payload: Sendable {}
