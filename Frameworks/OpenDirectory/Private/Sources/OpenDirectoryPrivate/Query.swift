import Foundation

/// How a query compares, with the numbers of ODMatchType.
public enum Match: UInt32, Sendable {
    case any = 0x0001
    case equal = 0x2001
    case beginning = 0x2002
    case ending = 0x2003
    case containing = 0x2004
    case greater = 0x2006
    case less = 0x2007
    case insensitiveEqual = 0x2101
    case insensitiveBeginning = 0x2102
    case insensitiveEnding = 0x2103
    case insensitiveContaining = 0x2104

    /// Whether a value is what the query looks for.
    ///
    /// QUIRK: names are compared without case even by the types that are not named insensitive: on macOS 27, a query
    /// for the user ROOT finds root. Pinned by `matching`.
    func accepts(_ value: String, _ wanted: String) -> Bool {
        switch self {
        case .any: true
        case .equal, .insensitiveEqual: value.lowercased() == wanted.lowercased()
        case .beginning, .insensitiveBeginning: value.lowercased().hasPrefix(wanted.lowercased())
        case .ending, .insensitiveEnding: value.lowercased().hasSuffix(wanted.lowercased())
        case .containing, .insensitiveContaining: value.range(of: wanted, options: .caseInsensitive) != nil
        case .greater: Match.compare(value, wanted) { $0 > $1 }
        case .less: Match.compare(value, wanted) { $0 < $1 }
        }
    }

    private static func compare(_ value: String, _ wanted: String, _ isOrdered: (Int64, Int64) -> Bool) -> Bool {
        guard let value = Int64(value), let wanted = Int64(wanted) else { return false }
        return isOrdered(value, wanted)
    }
}

/// A search for records.
public struct Query: Sendable {
    /// The types to look in, or nil for all of them.
    public var types: [String]?
    /// The attribute to compare, or nil for the record's name.
    public var attribute: String?
    /// nil for a way to compare that isn't known, which finds nothing.
    public var match: Match?
    /// Any of these is a match; nil finds every record.
    public var values: [String]?
    /// The most records to find, or 0 for any number.
    public var limit: Int

    public init(types: [String]?, attribute: String? = nil, match: Match? = .any, values: [String]? = nil, limit: Int = 0) {
        (self.types, self.attribute, self.match, self.values, self.limit) = (types, attribute, match, values, limit)
    }

    /// Whether every type is one that a node can be asked for.
    public var isValid: Bool { types?.allSatisfy(RecordTypes.all.contains) ?? true }

    public func run(in directory: some Directory) -> [Entry] {
        guard let match else { return [] }
        var found: [Entry] = []
        for type in types ?? RecordTypes.all {
            for entry in directory.records(type: type) where accepts(entry, match, directory) {
                found.append(entry)
                if limit > 0, found.count == limit { return found }
            }
        }
        return found
    }

    private func accepts(_ entry: Entry, _ match: Match, _ directory: some Directory) -> Bool {
        guard match != .any, let values else { return true }
        let own = entry.attributes(in: directory)[attribute ?? Attributes.recordName] ?? []
        return own.contains { value in values.contains { match.accepts(value, $0) } }
    }
}
