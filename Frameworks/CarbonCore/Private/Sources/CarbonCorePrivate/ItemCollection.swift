// The Collection Manager's collections. An item is some bytes under a tag and an ID, with 32 attribute bits; a
// collection has one item for a tag and an ID, and keeps its items in the order of their tags and then their IDs,
// which is what an index counts in.

/// What a collection's calls can come to.
public enum CollectionStatus {
    public static let locked: Int16 = -5750
    public static let notFound: Int16 = -5751
    public static let badIndex: Int16 = -5752
    public static let badVersion: Int16 = -5753
}

/// An item of a collection.
public struct CollectionItem: Equatable, Sendable {
    public var tag: UInt32
    public var id: Int32
    public var attributes: UInt32
    public var bytes: [UInt8]

    public init(tag: UInt32, id: Int32, attributes: UInt32, bytes: [UInt8]) {
        self.tag = tag
        self.id = id
        self.attributes = attributes
        self.bytes = bytes
    }

    /// Whether the item can't be replaced.
    public var isLocked: Bool { attributes & 0x8000_0000 != 0 }

    fileprivate func comes(before tag: UInt32, _ id: Int32) -> Bool { self.tag == tag ? self.id < id : self.tag < tag }
}

public final class ItemCollection {

    /// The attribute of items FlattenCollection keeps, which new items have.
    public static let persistent: UInt32 = 0x4000_0000

    /// The attributes a program can change.
    ///
    /// QUIRK: bits 27 to 29 stay 0. Observed on macOS 27.0; pinned by TestCollectionAttributes.
    public static let changeable: UInt32 = 0xC7FF_FFFF

    /// The items, in order.
    public private(set) var items: [CollectionItem] = []
    /// The attributes a new item gets.
    public private(set) var defaults = ItemCollection.persistent

    public init() {}

    // MARK: - Finding

    /// Where an item is, or where it would go.
    private func place(_ tag: UInt32, _ id: Int32) -> Int {
        var start = 0, end = items.count
        while start < end {
            let middle = (start + end) / 2
            if items[middle].comes(before: tag, id) { start = middle + 1 } else { end = middle }
        }
        return start
    }

    /// The position (from 0) of the item with a tag and an ID.
    public func position(tag: UInt32, id: Int32) -> Int? {
        let found = place(tag, id)
        return found < items.count && items[found].tag == tag && items[found].id == id ? found : nil
    }

    /// The position (from 0) an index (from 1) means.
    public func position(index: Int32) -> Int? { index >= 1 && Int(index) <= items.count ? Int(index) - 1 : nil }

    /// The position (from 0) of the item that comes at a place (from 1) among a tag's.
    public func position(tag: UInt32, which: Int32) -> Int? {
        guard which >= 1 else { return nil }
        let found = place(tag, .min) + Int(which) - 1
        return found < items.count && items[found].tag == tag ? found : nil
    }

    /// The tags items have, each once, in order.
    public var tags: [UInt32] {
        var found: [UInt32] = []
        for item in items where item.tag != found.last { found.append(item.tag) }
        return found
    }

    /// How many items have a tag.
    public func count(of tag: UInt32) -> Int { items.count { $0.tag == tag } }

    // MARK: - Changing

    /// Adds an item with the default attributes, or gives the one with its tag and ID other bytes.
    public func add(tag: UInt32, id: Int32, bytes: [UInt8]) -> Int16 {
        if let found = position(tag: tag, id: id) {
            guard !items[found].isLocked else { return CollectionStatus.locked }
            items[found].bytes = bytes
        } else {
            items.insert(CollectionItem(tag: tag, id: id, attributes: defaults, bytes: bytes), at: place(tag, id))
        }
        return 0
    }

    /// Gives the item at a position other bytes; its attributes stay.
    public func replace(at position: Int, bytes: [UInt8]) -> Int16 {
        guard !items[position].isLocked else { return CollectionStatus.locked }
        items[position].bytes = bytes
        return 0
    }

    /// Removes the item at a position, locked or not.
    public func remove(at position: Int) { items.remove(at: position) }

    /// Removes the items whose attributes, of those asked about, are the ones given.
    public func purge(which: UInt32, matching: UInt32) { items.removeAll { $0.attributes & which == matching & which } }

    /// Removes a tag's items.
    public func purge(tag: UInt32) { items.removeAll { $0.tag == tag } }

    /// Removes every item, and leaves the default attributes.
    public func empty() { items = [] }

    /// Changes some of the attributes of the item at a position.
    public func setAttributes(at position: Int, which: UInt32, to new: UInt32) {
        items[position].attributes = Self.merge(items[position].attributes, which, new)
    }

    /// Changes some of the attributes new items get.
    public func setDefaults(which: UInt32, to new: UInt32) { defaults = Self.merge(defaults, which, new) }

    private static func merge(_ old: UInt32, _ which: UInt32, _ new: UInt32) -> UInt32 {
        let changed = which & changeable
        return (old & ~changed) | (new & changed)
    }

    /// Takes the items and the default attributes of another collection in place of its own.
    public func copy(_ other: ItemCollection) {
        items = other.items
        defaults = other.defaults
    }

    // MARK: - Flattening

    // The form a collection is saved in, and that of a 'cltn' resource. Every number is big-endian. First come a
    // version, the default attributes and the number of items. Then, if there are items: for each its tag, ID,
    // attributes and the offset of its bytes among the data; the length of the data; and the data, in which an
    // item is its size, its bytes and one more byte if the size is odd. An item without bytes has the offset 0
    // and no data.

    static let version: UInt32 = 0x0001_0000

    /// The pieces, in order, of the flattened form of the items whose attributes, of those asked about, are the
    /// ones given.
    public func flattened(which: UInt32 = persistent, matching: UInt32 = persistent) -> [[UInt8]] {
        let kept = items.filter { $0.attributes & which == matching & which }
        var header: [UInt8] = []
        for number in [Self.version, defaults, UInt32(kept.count)] { header.append(big: number) }
        guard !kept.isEmpty else { return [header] }
        var entries: [UInt8] = [], data: [UInt8] = []
        for item in kept {
            entries.append(big: item.tag)
            entries.append(big: UInt32(bitPattern: item.id))
            entries.append(big: item.attributes)
            entries.append(big: item.bytes.isEmpty ? 0 : UInt32(data.count + 4))
            guard !item.bytes.isEmpty else { continue }
            data.append(big: UInt32(item.bytes.count))
            data += item.bytes
            if item.bytes.count % 2 == 1 { data.append(0) }
        }
        var length: [UInt8] = []
        length.append(big: UInt32(data.count))
        return data.isEmpty ? [header, entries, length] : [header, entries, length, data]
    }

    /// Takes the items of a flattened collection in place of its own. `read` gives the next bytes of the form, or
    /// the reason it can't.
    public func unflatten(_ read: (Int) -> (status: Int16, bytes: [UInt8])) -> Int16 {
        empty()
        let header = read(12)
        guard header.status == 0 else { return header.status }
        guard header.bytes.big(0) == Self.version, let count = header.bytes.big(8), count < 0x0800_0000 else { return CollectionStatus.badVersion }
        setDefaults(which: .max, to: header.bytes.big(4)!)
        guard count > 0 else { return 0 }
        let entries = read(Int(count) * 16)
        guard entries.status == 0 else { return entries.status }
        let length = read(4)
        guard length.status == 0 else { return length.status }
        guard let dataLength = length.bytes.big(0), dataLength < 0x8000_0000 else { return CollectionStatus.badVersion }
        let data = dataLength == 0 ? (status: Int16(0), bytes: []) : read(Int(dataLength))
        guard data.status == 0 else { return data.status }
        for entry in 0..<Int(count) {
            guard let tag = entries.bytes.big(entry * 16), let id = entries.bytes.big(entry * 16 + 4),
                  let attributes = entries.bytes.big(entry * 16 + 8), let offset = entries.bytes.big(entry * 16 + 12) else { return CollectionStatus.badVersion }
            var bytes: [UInt8] = []
            if offset != 0 {
                guard offset >= 4, offset < 0x8000_0000, let size = data.bytes.big(Int(offset) - 4),
                      Int(size) <= data.bytes.count - Int(offset) else { return CollectionStatus.badVersion }
                bytes = Array(data.bytes[Int(offset)..<Int(offset) + Int(size)])
            }
            let item = CollectionItem(tag: tag, id: Int32(bitPattern: id), attributes: attributes, bytes: bytes)
            if let found = position(tag: tag, id: item.id) { items[found] = item } else { items.insert(item, at: place(tag, item.id)) }
        }
        return 0
    }

    /// Takes the items of a flattened collection that is all there.
    public func unflatten(from bytes: [UInt8]) -> Int16 {
        var start = 0
        return unflatten { size in
            guard size <= bytes.count - start else { return (CollectionStatus.badVersion, []) }
            defer { start += size }
            return (0, Array(bytes[start..<start + size]))
        }
    }
}

private extension [UInt8] {
    mutating func append(big number: UInt32) { for shift: UInt32 in [24, 16, 8, 0] { append(UInt8(truncatingIfNeeded: number >> shift)) } }

    /// The number at an offset, or nil past the end.
    func big(_ offset: Int) -> UInt32? {
        guard offset >= 0, offset + 4 <= count else { return nil }
        return self[offset..<offset + 4].reduce(0) { $0 << 8 | UInt32($1) }
    }
}
