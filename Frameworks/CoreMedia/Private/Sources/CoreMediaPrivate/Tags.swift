import Foundation

/// A value of a category, which tells something of a media buffer.
public struct MediaTag: Sendable, Hashable {
    /// What the bits of the value are.
    public struct Kind: RawRepresentable, Sendable, Hashable {
        public var rawValue: UInt32
        public init(rawValue: UInt32) { self.rawValue = rawValue }
        public static let invalid = Kind(rawValue: 0), integer = Kind(rawValue: 2), float = Kind(rawValue: 3)
        public static let code = Kind(rawValue: 5), flags = Kind(rawValue: 7)
    }

    public var category: UInt32
    public var kind: Kind
    public var bits: UInt64

    public init(category: UInt32, kind: Kind, bits: UInt64) { (self.category, self.kind, self.bits) = (category, kind, bits) }

    public static let invalid = MediaTag(category: 0, kind: .invalid, bits: 0)

    public var float: Double { Double(bitPattern: bits) }

    /// -1, 0 or 1 as a tag comes before, with or after another: by category, kind and value.
    public func compare(_ other: MediaTag) -> Int {
        func order<Value: Comparable>(_ first: Value, _ second: Value) -> Int { first < second ? -1 : first > second ? 1 : 0 }
        if category != other.category { return order(category, other.category) }
        if kind != other.kind { return order(kind.rawValue, other.kind.rawValue) }
        // QUIRK: whole numbers are in the order of their bits, so that those below 0 come last, and what isn't a number is with every
        // number. Observed on macOS 27.0; orderOfTags pins it.
        return kind == .float ? order(float, other.float) : order(bits, other.bits)
    }
}

extension MediaTag: CustomStringConvertible {
    public var description: String {
        let start = "{category:'\(fourCharacterText(category))'"
        return switch kind {
        case .invalid: start + "{INVALID}"
        case .integer: start + " value:\(Int64(bitPattern: bits)) <int64>}"
        case .float: start + " value:\(String(format: "%.2f", float)) <Flt64>}"
        case .code: start + " value:'\(fourCharacterText(UInt32(truncatingIfNeeded: bits)))' <OSType>}"
        case .flags: start + " value:0x\(String(bits, radix: 16)) <flags>}"
        default: start + " value:<raw:0x\(String(bits, radix: 16)) type:\(kind.rawValue)>}"
        }
    }
}

/// Different tags in their order.
public struct MediaTagSet: Sendable, Hashable {
    public private(set) var tags: [MediaTag] = []

    public init() {}

    public init(_ tags: some Sequence<MediaTag>) {
        for tag in tags { insert(tag) }
    }

    /// Where a tag is, or where it would be.
    private func position(of tag: MediaTag) -> (index: Int, isThere: Bool) {
        var (low, high) = (0, tags.count)
        while low < high {
            let middle = (low + high) / 2
            switch tags[middle].compare(tag) {
            case 0: return (middle, true)
            case ..<0: low = middle + 1
            default: high = middle
            }
        }
        return (low, false)
    }

    public func contains(_ tag: MediaTag) -> Bool { position(of: tag).isThere }
    public func contains(_ others: some Sequence<MediaTag>) -> Bool { others.allSatisfy(contains) }
    public func tags(in category: UInt32) -> [MediaTag] { tags.filter { $0.category == category } }

    public mutating func insert(_ tag: MediaTag) {
        let (index, isThere) = position(of: tag)
        if !isThere { tags.insert(tag, at: index) }
    }

    /// Whether there was such a tag.
    public mutating func remove(_ tag: MediaTag) -> Bool {
        let (index, isThere) = position(of: tag)
        if isThere { tags.remove(at: index) }
        return isThere
    }

    public mutating func removeAll(where matches: (MediaTag) -> Bool = { _ in true }) { tags.removeAll(where: matches) }

    public func union(_ other: MediaTagSet) -> MediaTagSet { MediaTagSet(tags + other.tags) }
    public func intersection(_ other: MediaTagSet) -> MediaTagSet { MediaTagSet(tags.filter(other.contains)) }
    public func subtracting(_ other: MediaTagSet) -> MediaTagSet { MediaTagSet(tags.filter { !other.contains($0) }) }
    public func symmetricDifference(_ other: MediaTagSet) -> MediaTagSet { subtracting(other).union(other.subtracting(self)) }
}

extension MediaTagSet: CustomStringConvertible {
    public var description: String { "CMTagCollection{ " + tags.map { "\($0) " }.joined() + "}" }
}

// MARK: - As bytes

/// The form in which tags are stored: a box with one that says what follows, and one with the tags.
///
/// QUIRK: no document describes the form. It is what CMTagCollectionCopyAsData returns on macOS 27.0; bytesOfTags pins it.
extension MediaTagSet {
    public var bytes: [UInt8] {
        var writer = BigEndianWriter()
        writer.writeBox("tgco") { writer in
            writer.writeBox("tgin") { writer in
                writer.write(UInt32(0))
                writer.write(fourCharacterCode("tag "))
                writer.write(fourCharacterCode("coll"))
            }
            writer.writeBox("tgli") { writer in
                writer.write(UInt32(0))
                writer.write(UInt32(tags.count))
                for tag in tags {
                    writer.write(tag.category)
                    writer.write(tag.kind.rawValue)
                    writer.write(tag.bits)
                }
            }
        }
        return writer.bytes
    }

    public init?(bytes: some Collection<UInt8>) {
        var reader = BigEndianReader(bytes)
        guard var collection = reader.readBox("tgco"), var information = collection.readBox("tgin"), information.read(UInt32.self) == 0,
              information.read(UInt32.self) == fourCharacterCode("tag "), information.read(UInt32.self) == fourCharacterCode("coll"),
              var list = collection.readBox("tgli"), list.read(UInt32.self) == 0, let count = list.read(UInt32.self) else { return nil }
        self.init()
        for _ in 0..<count {
            guard let category = list.read(UInt32.self), let kind = list.read(UInt32.self), let bits = list.read(UInt64.self) else { return nil }
            insert(MediaTag(category: category, kind: Kind(rawValue: kind), bits: bits))
        }
    }

    private typealias Kind = MediaTag.Kind
}

// MARK: - Groups

extension Collection where Element == MediaTagSet, Index == Int {
    /// How many of the sets have all tags of another.
    public func countOfMatches(for tags: MediaTagSet) -> Int { count { $0.contains(tags.tags) } }

    /// The only set with all tags of another, or nil if there is none or more than one.
    public func onlyMatch(for tags: MediaTagSet) -> Int? {
        guard countOfMatches(for: tags) == 1 else { return nil }
        return firstIndex { $0.contains(tags.tags) }
    }
}
