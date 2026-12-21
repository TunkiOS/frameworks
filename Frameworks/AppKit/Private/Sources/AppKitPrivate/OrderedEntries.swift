import Foundation

/// The entries of a color list: keys in order, each with its value.
public struct OrderedEntries<Value> {
    /// The keys in order.
    public private(set) var keys: [String] = []
    /// The values by key.
    public private(set) var values: [String: Value] = [:]

    /// No entries.
    public init() {}

    /// The value of the key, or nil.
    public subscript(key: String) -> Value? { values[key] }

    /// Sets the key's value; a new key goes at the end.
    public mutating func set(_ value: Value, for key: String) {
        if values[key] == nil { keys.append(key) }
        values[key] = value
    }

    /// Inserts the key at the index (clamped). A key already there is taken
    /// out first, and an index past its old place counts one less.
    /// QUIRK: insertColor:key:atIndex: with a key the list has moves the key: out of its place, then in at the index, less one when the index was past the old place; observed on macOS 27.0.1 with NSColorList, pinned by ChoiceTests.
    public mutating func insert(_ value: Value, for key: String, at index: Int) {
        var target = index
        if let old = keys.firstIndex(of: key) {
            keys.remove(at: old)
            if old < target { target -= 1 }
        }
        keys.insert(key, at: min(max(target, 0), keys.count))
        values[key] = value
    }

    /// Removes the key and its value.
    public mutating func remove(_ key: String) {
        keys.removeAll { $0 == key }
        values[key] = nil
    }
}
