/// Values under unique keys that keep the order they were added in, the
/// shape of a list of named colors.
public struct OrderedKeyList<Value> {
    /// The keys, in order.
    public private(set) var keys: [String] = []
    private var values: [String: Value] = [:]

    /// Makes an empty list.
    public init() {}

    /// The value of the key, or nil.
    public subscript(key: String) -> Value? { values[key] }

    /// Sets the value of a key: in place if the list has the key, else at the end.
    public mutating func set(_ value: Value, forKey key: String) {
        if values[key] == nil { keys.append(key) }
        values[key] = value
    }

    /// Inserts a value at an index from 0 through the count, answering false
    /// for an index beyond it. A key that is already in the list is taken out
    /// of its place first, and an index past that place counts one less.
    ///
    /// QUIRK: insertColor:key:atIndex: with a key the list has moves the key:
    /// out of its place, then in at the index, less one when the index was
    /// past the old place; observed on macOS 27.0.1 with NSColorList, pinned
    /// by ChoiceTests and ServicesTests.
    public mutating func insert(_ value: Value, forKey key: String, at index: Int) -> Bool {
        guard index >= 0, index <= keys.count else { return false }
        var target = index
        if let old = keys.firstIndex(of: key) {
            keys.remove(at: old)
            if old < target { target -= 1 }
        }
        keys.insert(key, at: min(target, keys.count))
        values[key] = value
        return true
    }

    /// Takes a key out of the list; an absent key is ignored.
    public mutating func remove(key: String) {
        guard values.removeValue(forKey: key) != nil else { return }
        keys.removeAll { $0 == key }
    }
}
