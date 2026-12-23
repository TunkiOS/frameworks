/// What a DNS TXT record says about a service (RFC 6763, section 6): keys with values, each in a string of its own.
public struct TextRecord: Equatable, Sendable {
    public struct Entry: Equatable, Sendable {
        public let key: String
        /// `nil` if there is no equals sign.
        public let value: [UInt8]?

        public init(key: String, value: [UInt8]?) { (self.key, self.value) = (key, value) }

        /// The string, without the byte that has its length.
        public var bytes: [UInt8] { Array(key.utf8) + (value.map { [UInt8(ascii: "=")] + $0 } ?? []) }
    }

    /// What is known of a key.
    public enum Finding: Int32, Sendable { case absent = 1, noValue, emptyValue, value }

    public private(set) var entries: [Entry] = []
    /// The bytes, if they aren't strings with their lengths.
    private var malformed: [UInt8]?

    public init() {}

    public init(bytes: [UInt8]) {
        var rest = bytes[...]
        while let length = rest.popFirst() {
            guard rest.count >= Int(length) else {
                entries = []
                malformed = bytes
                return
            }
            let string = rest.prefix(Int(length))
            rest = rest.dropFirst(Int(length))
            guard !string.isEmpty else { continue }
            let sign = string.firstIndex(of: UInt8(ascii: "="))
            entries.append(Entry(key: String(decoding: string[..<(sign ?? string.endIndex)], as: UTF8.self), value: sign.map { Array(string[($0 + 1)...]) }))
        }
    }

    /// Whether the bytes are strings with their lengths.
    public var isWellFormed: Bool { malformed == nil }

    /// The record for a message. An empty one is a single zero byte.
    public var bytes: [UInt8] {
        if let malformed { return malformed }
        return entries.isEmpty ? [0] : entries.flatMap { entry in [UInt8(entry.bytes.count)] + entry.bytes }
    }

    private static func isSame(_ a: String, _ b: String) -> Bool { a.lowercased() == b.lowercased() }

    /// The first entry of a key, whose letters may be small or not.
    public func entry(_ key: String) -> Entry? { entries.first { Self.isSame($0.key, key) } }

    public func finding(_ key: String) -> Finding { Self.finding(entry(key)) }

    public static func finding(_ entry: Entry?) -> Finding {
        guard let entry else { return .absent }
        guard let value = entry.value else { return .noValue }
        return value.isEmpty ? .emptyValue : .value
    }

    /// The most bytes that a key and its value have, with the equals sign.
    public static let longestEntry = 254

    /// Gives a key a value, or none. It becomes the last one.
    ///
    /// `false` if the key has a character it can't have, if both are too long, or if the bytes of the record aren't well-formed.
    public mutating func set(_ key: String, _ value: [UInt8]?) -> Bool {
        let entry = Entry(key: key, value: value)
        guard isWellFormed, !key.isEmpty, key.utf8.allSatisfy({ 0x20...0x7e ~= $0 && $0 != UInt8(ascii: "=") }),
              entry.bytes.count <= Self.longestEntry else { return false }
        remove(key)
        entries.append(entry)
        return true
    }

    /// Takes the first entry of a key away. `false` if there is none.
    @discardableResult public mutating func remove(_ key: String) -> Bool {
        guard let index = entries.firstIndex(where: { Self.isSame($0.key, key) }) else { return false }
        entries.remove(at: index)
        return true
    }

    /// Whether two records say the same, in whatever order.
    public func says(sameAs other: TextRecord) -> Bool {
        if !isWellFormed || !other.isWellFormed { return self == other }
        guard entries.count == other.entries.count else { return false }
        var rest = other.entries
        return entries.allSatisfy { entry in
            guard let index = rest.firstIndex(where: { Self.isSame($0.key, entry.key) && $0.value == entry.value }) else { return false }
            rest.remove(at: index)
            return true
        }
    }

    /// A line for each entry.
    public var text: String {
        guard isWellFormed else {
            return String(decoding: bytes.map { 0x20...0x7e ~= $0 ? $0 : UInt8(ascii: ".") }, as: UTF8.self)
        }
        return entries.map { String(decoding: $0.bytes, as: UTF8.self) }.joined(separator: "\n")
    }
}
