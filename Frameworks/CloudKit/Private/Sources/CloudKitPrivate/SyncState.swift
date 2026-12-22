/// The zones or records that a sync engine is asked to work on.
public enum SyncScope<Zone: Hashable, Record: Hashable> {
    /// Every zone but these.
    case allBut(Set<Zone>)
    case zones(Set<Zone>)
    case records(Set<Record>)

    public func contains(zone: Zone) -> Bool {
        switch self {
        case .allBut(let zones): !zones.contains(zone)
        case .zones(let zones): zones.contains(zone)
        case .records: false
        }
    }

    public func contains(record: Record, in zone: Zone) -> Bool {
        if case .records(let records) = self { return records.contains(record) }
        return contains(zone: zone)
    }
}

/// The changes that a sync engine has yet to send, in the order they were added.
public struct PendingChanges<ID: Hashable, Change> {
    public private(set) var changes: [Change] = []
    private var ids: [ID] = []

    public init() {}

    /// Adds a change. An earlier one to the same thing makes way for it, as only the last is sent.
    public mutating func add(_ change: Change, to id: ID) {
        if let index = ids.firstIndex(of: id) {
            ids.remove(at: index)
            changes.remove(at: index)
        }
        ids.append(id)
        changes.append(change)
    }

    /// Removes the change to a thing if it is the one that is meant.
    public mutating func remove(from id: ID, where isMeant: (Change) -> Bool) {
        guard let index = ids.firstIndex(of: id), isMeant(changes[index]) else { return }
        ids.remove(at: index)
        changes.remove(at: index)
    }
}
