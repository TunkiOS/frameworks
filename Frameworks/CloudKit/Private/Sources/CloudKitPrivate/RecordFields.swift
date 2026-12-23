/// A record's fields: plain ones, encrypted ones, and which of them were set.
public struct RecordFields<Value> {
    /// The two places that a value is kept in.
    @frozen public enum Store: Int, Sendable { case plain, encrypted }

    /// What a value is, for the rules on what a field holds.
    @frozen public enum Kind: Int, Sendable {
        case unsupported, simple, reference, asset, array

        var isEncryptable: Bool { self != .reference && self != .asset }
    }

    private var values: [Store: [String: Value]] = [:]
    /// Where the fields that were set are, those that were removed too.
    private var stores: [String: Store] = [:]
    private var changes: [String] = []

    public init() {}

    public subscript(key: String, store: Store) -> Value? { values[store]?[key] }

    /// Sets a field, or removes it when there is no value. A field is either plain or encrypted, and the answer is why it
    /// can't be set, if so.
    public mutating func set(_ value: Value?, for key: String, in store: Store) -> String? {
        if let problem = CloudName.problem(with: key, called: "recordKey", rule: .field) { return problem }
        if let other = stores[key], other != store, values[other]?[key] != nil {
            return "You cannot set the same key \(key) on both CKRecord and -[CKRecord encryptedValues]"
        }
        values[store, default: [:]][key] = value
        stores[key] = store
        if !changes.contains(key) { changes.append(key) }
        return nil
    }

    /// The names of the fields with values: all of them, or the encrypted ones alone.
    public func keys(encryptedOnly: Bool) -> [String] {
        let encrypted = Array((values[.encrypted] ?? [:]).keys)
        return (encryptedOnly ? encrypted : encrypted + Array((values[.plain] ?? [:]).keys)).sorted()
    }

    /// The names of the fields that were set or removed, in the order of the first time.
    public func changedKeys(encryptedOnly: Bool) -> [String] { encryptedOnly ? changes.filter { stores[$0] == .encrypted } : changes }

    /// Makes the fields as an archive has them.
    public init(plain: [String: Value], encrypted: [String: Value], changes: [String]) {
        values = [.plain: plain, .encrypted: encrypted]
        for key in changes { stores[key] = .plain }
        for key in plain.keys { stores[key] = .plain }
        for key in encrypted.keys { stores[key] = .encrypted }
        self.changes = changes
    }

    /// Why a value can't be in a field, or nil if it can. An array has the kinds and class names of its members.
    public static func problem(withMembers members: [(kind: Kind, name: String)]) -> String? {
        for (kind, name) in members {
            if kind == .array { return "Nested arrays are not allowed as CKRecord value" }
            if kind == .unsupported { return "Objects of class \(name) cannot be set on CKRecordValueStore" }
            if name != members[0].name { return "Array members can't be mixed class (\(name) != \(members[0].name))" }
        }
        return nil
    }

    /// The same, for a value of `kind` that goes to `store`.
    public static func problem(with kind: Kind, called name: String, in store: Store) -> String? {
        if kind == .unsupported { return "Objects of class \(name) cannot be set on CKRecordValueStore" }
        return store == .encrypted && !kind.isEncryptable ? "Illegal value of type \(name) for the encrypted store" : nil
    }
}
