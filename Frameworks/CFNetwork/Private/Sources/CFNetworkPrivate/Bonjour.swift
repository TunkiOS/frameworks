import Foundation

/// The TXT records of services: entries of a length and "key=value", as RFC 6763 has them.
public enum ServiceText {
    /// The record of a dictionary, in the order of the keys. A key with no value, or an empty one, stands alone. Nil without entries,
    /// and when one can't be written: its key isn't printable ASCII or has a "=", or it is longer than 254 bytes.
    /// QUIRK: a length byte could say 255, but the system doesn't write such an entry. Observed on macOS 27.0; `ServiceTextTests` pins it.
    public static func record(_ entries: [String: Data?]) -> Data? {
        guard !entries.isEmpty else { return nil }
        var record = Data()
        for (key, value) in entries.sorted(by: { $0.key < $1.key }) {
            let name = Array(key.utf8)
            guard isKey(name) else { return nil }
            var entry = name
            if let value, !value.isEmpty { entry += [UInt8(ascii: "=")] + value }
            guard entry.count < 255 else { return nil }
            record.append(UInt8(entry.count))
            record.append(contentsOf: entry)
        }
        return record
    }

    /// What a record says: a nil value where there is no "=". The first of the entries with a key counts, in any case. Nil if there is
    /// no record, and nothing if the record ends too early.
    public static func entries(_ record: Data) -> [String: Data?]? {
        guard !record.isEmpty else { return nil }
        let bytes = Array(record)
        var entries: [String: Data?] = [:], known: Set<String> = [], start = 0
        while start < bytes.count {
            let end = start + 1 + Int(bytes[start])
            guard end <= bytes.count else { return [:] }
            let entry = bytes[(start + 1)..<end]
            start = end
            let equals = entry.firstIndex(of: UInt8(ascii: "="))
            let name = Array(entry[..<(equals ?? entry.endIndex)])
            guard isKey(name) else { continue }
            let key = String(decoding: name, as: UTF8.self)
            guard known.insert(key.lowercased()).inserted else { continue }
            entries.updateValue(equals.map { Data(entry[($0 + 1)...]) }, forKey: key)
        }
        return entries
    }

    private static func isKey(_ name: [UInt8]) -> Bool {
        !name.isEmpty && name.allSatisfy { (0x20...0x7e).contains($0) && $0 != UInt8(ascii: "=") }
    }
}

/// The codes that programs get for the errors of the Bonjour daemon.
public enum ServiceError {
    public static let unknown = -72000, collision = -72001, notFound = -72002, inProgress = -72003, badArgument = -72004
    public static let timeout = -72007, missingConfiguration = -72008

    public static func code(daemon error: Int) -> Int {
        switch error {
        case -65540: return badArgument
        case -65548: return collision
        case -65554: return notFound
        case -65555: return missingConfiguration
        default: return unknown
        }
    }
}

/// What a search has found. The daemon tells of each network interface by itself; a program hears of a service when it is on the
/// first one and when it is gone from the last. Nothing is told while the daemon says that more is coming.
public struct ServiceTally {
    public struct Item: Hashable, Sendable {
        public var name: String, type: String, domain: String
        public init(name: String, type: String, domain: String) { self.name = name; self.type = type; self.domain = domain }
    }
    public struct Change: Equatable, Sendable {
        public var item: Item, isFound: Bool, hasMore: Bool
        public init(item: Item, isFound: Bool, hasMore: Bool) { self.item = item; self.isFound = isFound; self.hasMore = hasMore }
    }
    private var interfaces: [Item: Set<Int>] = [:]
    /// The items that this batch has touched, in order, with whether each was there before it.
    private var touched: [(item: Item, wasThere: Bool)] = []

    public init() {}

    /// Notes one answer, and returns the changes when it is the last of its batch.
    public mutating func note(_ item: Item, isFound: Bool, interface: Int, hasMore: Bool) -> [Change] {
        if !touched.contains(where: { $0.item == item }) { touched.append((item, interfaces[item] != nil)) }
        var there = interfaces[item] ?? []
        if isFound { there.insert(interface) } else { there.remove(interface) }
        interfaces[item] = there.isEmpty ? nil : there
        guard !hasMore else { return [] }
        let changed = touched.filter { $0.wasThere != (interfaces[$0.item] != nil) }
        touched = []
        return changed.enumerated().map { Change(item: $1.item, isFound: !$1.wasThere, hasMore: $0 < changed.count - 1) }
    }
}
