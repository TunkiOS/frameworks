import Foundation

// HIArchive's keyed values, apart from Core Foundation and its property
// lists: what is stored under which key, in which object, and in what order
// calls are allowed. The archive has no object at its top; each HIObject in
// it is a record of its own, stored once however often it is encoded.

/// HIArchive's result codes.
public enum ObjectArchiveStatus {
    /// An encoder was asked to decode, or a decoder to encode.
    public static let typeMismatch: Int32 = -6780
    public static let keyNotAvailable: Int32 = -6781
    public static let encodingComplete: Int32 = -6782
    public static let objectIgnoresArchiving: Int32 = -6783
}

/// An archive being written or read. The host says what a value is.
public final class ObjectArchive<Value> {
    public enum Entry {
        case value(Value)
        /// The index of another record.
        case object(Int)
    }

    /// What is stored for an object; the first record is the archive's own.
    public struct Record {
        public var classIdentifier: String
        public var superclassIdentifier: String?
        public var customData: Value?
        public var entries: [String: Entry]

        public init(classIdentifier: String = "", superclassIdentifier: String? = nil, customData: Value? = nil,
                    entries: [String: Entry] = [:]) {
            self.classIdentifier = classIdentifier
            self.superclassIdentifier = superclassIdentifier
            self.customData = customData
            self.entries = entries
        }
    }

    private enum Mode { case encoding, complete, decoding }

    public private(set) var records: [Record]
    private var mode: Mode
    /// The records being written or read, the innermost last.
    private var scopes = [0]
    /// The records of objects already encoded, by their identity.
    private var encoded: [UInt: Int] = [:]
    /// The objects already decoded, by their record.
    public private(set) var decoded: [Int: UInt] = [:]

    /// An archive to write to.
    public init() {
        records = [Record()]
        mode = .encoding
    }

    /// An archive to read from; nil if its records don't hold together.
    public init?(reading records: [Record]) {
        guard !records.isEmpty else { return nil }
        for record in records {
            for case .object(let index) in record.entries.values where !records.indices.dropFirst().contains(index) { return nil }
        }
        self.records = records
        mode = .decoding
    }

    // MARK: Writing

    private func checkEncoding() throws(ToolboxStatus) {
        switch mode {
        case .encoding: return
        case .complete: throw ToolboxStatus(ObjectArchiveStatus.encodingComplete)
        case .decoding: throw ToolboxStatus(ObjectArchiveStatus.typeMismatch)
        }
    }

    private var scope: Int { scopes[scopes.count - 1] }

    public func encode(_ value: Value, for key: String) throws(ToolboxStatus) {
        try checkEncoding()
        records[scope].entries[key] = .value(value)
    }

    /// Encodes an object with what `write` encodes while it runs, unless it
    /// is in the archive already. One that fails leaves nothing behind.
    public func encodeObject(_ identity: UInt, as record: Record, for key: String, write: () -> Int32) throws(ToolboxStatus) {
        try checkEncoding()
        let outer = scope
        if let index = encoded[identity] {
            records[outer].entries[key] = .object(index)
            return
        }
        let index = records.count
        records.append(record)
        encoded[identity] = index
        scopes.append(index)
        let status = write()
        scopes.removeLast()
        guard status == 0 else {
            records.removeSubrange(index...)
            encoded = encoded.filter { $0.value < index }
            throw ToolboxStatus(status)
        }
        records[outer].entries[key] = .object(index)
    }

    /// Ends the writing. It can't end while an object is being written.
    public func finish() throws(ToolboxStatus) -> [Record] {
        guard mode != .decoding else { throw ToolboxStatus(ObjectArchiveStatus.typeMismatch) }
        guard scopes.count == 1 else { throw ToolboxStatus(HIObjectStatus.parameter) }
        mode = .complete
        return records
    }

    // MARK: Reading

    public func entry(for key: String) throws(ToolboxStatus) -> Entry {
        guard mode == .decoding else { throw ToolboxStatus(ObjectArchiveStatus.typeMismatch) }
        guard let entry = records[scope].entries[key] else { throw ToolboxStatus(ObjectArchiveStatus.keyNotAvailable) }
        return entry
    }

    /// The object of a record: the one `make` makes from what it decodes
    /// while it runs, or the one made before. An object asked for while it
    /// is itself being made can't be had.
    public func object(at index: Int, make: (Record) -> Result<UInt, ToolboxStatus>) throws(ToolboxStatus) -> UInt {
        if let object = decoded[index] { return object }
        guard !scopes.dropFirst().contains(index) else { throw ToolboxStatus(ObjectArchiveStatus.keyNotAvailable) }
        scopes.append(index)
        let made = make(records[index])
        scopes.removeLast()
        let object = try made.get()
        decoded[index] = object
        return object
    }
}
