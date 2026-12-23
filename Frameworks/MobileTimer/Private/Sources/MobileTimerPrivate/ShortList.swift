/// A list in the person's order that has each item once, and only so many.
public struct ShortList<Item: Equatable> {
    public private(set) var items: [Item] = []
    public let limit: Int

    public init(_ items: [Item] = [], limit: Int) {
        self.limit = limit
        for item in items { _ = add(item) }
    }

    public var isFull: Bool { items.count >= limit }
    /// Adds an item to the end. Returns its place, which is the old one if it is there already, or nil if the list is full.
    public mutating func add(_ item: Item) -> Int? {
        if let index = items.firstIndex(of: item) { return index }
        guard !isFull else { return nil }
        items.append(item)
        return items.count - 1
    }
    /// Moves an item, so that it has the other place afterwards. Places that don't exist change nothing.
    public mutating func move(from source: Int, to destination: Int) {
        guard items.indices.contains(source), items.indices.contains(destination) else { return }
        items.insert(items.remove(at: source), at: destination)
    }
    public mutating func remove(at index: Int) { if items.indices.contains(index) { items.remove(at: index) } }
    public mutating func remove(_ item: Item) { items.removeAll { $0 == item } }
    public mutating func removeAll() { items = [] }
}
