/// An immutable list of unsigned indexes, with lexicographic ordering.
public struct IndexPathValue: Equatable, Hashable, Sendable {
    public let indexes: [UInt]

    public init(_ indexes: [UInt] = []) {
        self.indexes = indexes
    }

    public var length: UInt { UInt(indexes.count) }

    public func index(at position: UInt) -> UInt? {
        guard position < length else { return nil }
        return indexes[Int(position)]
    }

    public func adding(_ index: UInt) -> Self {
        Self(indexes + [index])
    }

    public func removingLast() -> Self {
        Self(Array(indexes.dropLast()))
    }

    public func compare(_ other: Self) -> Int {
        for (left, right) in zip(indexes, other.indexes) where left != right {
            return left < right ? -1 : 1
        }
        if indexes.count == other.indexes.count { return 0 }
        return indexes.count < other.indexes.count ? -1 : 1
    }

    public func indexes(in range: RangeValue) -> ArraySlice<UInt>? {
        guard range.location <= length, range.length <= length - range.location else { return nil }
        let lower = Int(range.location)
        return indexes[lower..<(lower + Int(range.length))]
    }

    /// The index sequence as unsigned variable-length base-128 integers.
    public var archiveBytes: [UInt8] {
        var bytes: [UInt8] = []
        for index in indexes {
            var remaining = index
            repeat {
                let low = UInt8(remaining & 0x7F)
                remaining >>= 7
                bytes.append(low | (remaining == 0 ? 0 : 0x80))
            } while remaining != 0
        }
        return bytes
    }

    /// Decodes the archive representation and verifies the expected count.
    public init?(archiveBytes bytes: [UInt8], count: UInt) {
        guard count <= UInt(bytes.count) || count == 0 else { return nil }
        var values: [UInt] = []
        var value: UInt = 0
        var shift = 0
        for byte in bytes {
            let low = UInt(byte & 0x7F)
            guard shift < UInt.bitWidth, low <= UInt.max >> shift else { return nil }
            value |= low << shift
            if byte & 0x80 == 0 {
                values.append(value)
                guard UInt(values.count) <= count else { return nil }
                value = 0
                shift = 0
            } else {
                shift += 7
            }
        }
        guard shift == 0, UInt(values.count) == count else { return nil }
        self.init(values)
    }

    public var stableHash: UInt {
        indexes.reduce(UInt(indexes.count)) { $0 &* 31 &+ $1 }
    }
}
