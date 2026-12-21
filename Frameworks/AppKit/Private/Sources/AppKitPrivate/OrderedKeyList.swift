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
    /// for an index beyond it. A key that is already in the list keeps its
    /// place and takes the new value.
    ///
    /// QUIRK: inserting under a key the list has replaces the value without
    /// moving the key; observed on macOS 27.0.1, pinned by ColorTests.
    public mutating func insert(_ value: Value, forKey key: String, at index: Int) -> Bool {
        guard index >= 0, index <= keys.count else { return false }
        if values[key] != nil {
            values[key] = value
        } else {
            keys.insert(key, at: index)
            values[key] = value
        }
        return true
    }

    /// Takes a key out of the list; an absent key is ignored.
    public mutating func remove(key: String) {
        guard values.removeValue(forKey: key) != nil else { return }
        keys.removeAll { $0 == key }
    }
}
