/// Which of Adobe's character collections a font's glyphs are numbered by, as its CFF table's top dictionary tells (Adobe Technical Note 5176).
extension FontTables {
    /// The collection's number in Core Text; nil for a font that has none of those.
    var collection: UInt16? { table("CFF ").flatMap(FontTables.collection) }

    /// The collection a CFF table tells of.
    static func collection(_ table: TableBytes) -> UInt16? {
        guard let header = table.u8(2), let names = CompactIndex(table, header), let tops = CompactIndex(table, names.end),
              let strings = CompactIndex(table, tops.end), let top = tops.ranges.first, let ordering = FontTables.ordering(table, top) else { return nil }
        // The first strings are the format's own, and none is the name of a collection.
        guard strings.ranges.indices.contains(ordering - 391), let name = table.slice(strings.ranges[ordering - 391]) else { return nil }
        return [1: "CNS1", 2: "GB1", 3: "Japan1", 4: "Japan2", 5: "Korea1"].first { $0.value.utf8.elementsEqual(name) }?.key
    }

    /// The string that the second operand of a dictionary's ROS operator gives.
    private static func ordering(_ table: TableBytes, _ dictionary: Range<Int>) -> Int? {
        var offset = dictionary.lowerBound, operands: [Int] = []
        while offset < dictionary.upperBound, let byte = table.u8(offset) {
            offset += 1
            switch byte {
            case 0 ... 21:
                if byte == 12 {
                    if table.u8(offset) == 30 { return operands.count == 3 ? operands[1] : nil }
                    offset += 1
                }
                operands = []
            case 28:
                operands.append(table.i16(offset) ?? 0)
                offset += 2
            case 29:
                operands.append(table.u32(offset).map { Int(Int32(bitPattern: $0)) } ?? 0)
                offset += 4
            case 30:
                // A real number ends with a half byte of ones.
                while let digits = table.u8(offset), digits & 15 != 15, digits >> 4 != 15 { offset += 1 }
                offset += 1
                operands.append(0)
            case 32 ... 246: operands.append(byte - 139)
            case 247 ... 254:
                let low = table.u8(offset) ?? 0
                operands.append(byte < 251 ? (byte - 247) * 256 + low + 108 : -(byte - 251) * 256 - low - 108)
                offset += 1
            default: return nil
            }
        }
        return nil
    }
}

/// Where the objects of one of a CFF table's indexes are.
private struct CompactIndex {
    var ranges: [Range<Int>] = []
    /// Where what comes after it is.
    var end: Int

    init?(_ table: TableBytes, _ start: Int) {
        guard let count = table.u16(start) else { return nil }
        end = start + 2
        guard count > 0 else { return }
        guard let size = table.u8(start + 2), 1 ... 4 ~= size else { return nil }
        let base = start + 2 + (count + 1) * size
        func offset(_ index: Int) -> Int? {
            var value = 0
            for byte in 0 ..< size {
                guard let next = table.u8(start + 3 + index * size + byte) else { return nil }
                value = value << 8 | next
            }
            return base + value
        }
        for index in 0 ..< count {
            guard let from = offset(index), let to = offset(index + 1), from <= to else { return nil }
            ranges.append(from ..< to)
        }
        end = ranges.last?.upperBound ?? end
    }
}
