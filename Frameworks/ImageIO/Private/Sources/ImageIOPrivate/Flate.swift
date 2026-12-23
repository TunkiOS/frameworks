/// Compressed data as RFC 1950 and 1951 lay it out.
public enum Flate {
    private static let lengthBase = [3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258]
    private static let lengthExtra = [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0]
    private static let distanceBase = [1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193, 257, 385, 513, 769, 1025, 1537, 2049, 3073,
                                       4097, 6145, 8193, 12289, 16385, 24577]
    private static let distanceExtra = [0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13]
    private static let codeOrder = [16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15]

    // MARK: - Reading

    /// The codes of a block, looked up by the next bits of the stream.
    private struct Lookup {
        let bits: Int
        /// The symbol, shifted by 4, and the length of its code; 0 where there is none.
        let entries: [UInt16]

        init?(_ lengths: [Int]) {
            let longest = lengths.max() ?? 0
            guard longest <= 15 else { return nil }
            bits = Swift.max(longest, 1)
            var table = [UInt16](repeating: 0, count: 1 << bits)
            var code = 0
            for length in stride(from: 1, through: longest, by: 1) {
                for (symbol, own) in lengths.enumerated() where own == length {
                    guard code < 1 << length else { return nil }
                    var place = Flate.reversed(code, length)
                    while place < table.count {
                        table[place] = UInt16(symbol << 4 | length)
                        place += 1 << length
                    }
                    code += 1
                }
                code <<= 1
            }
            entries = table
        }
    }

    private static func reversed(_ code: Int, _ length: Int) -> Int {
        var (code, result) = (code, 0)
        for _ in 0..<length { result = result << 1 | code & 1; code >>= 1 }
        return result
    }

    private static let fixedLiterals = Lookup((0..<288).map { $0 < 144 ? 8 : $0 < 256 ? 9 : $0 < 280 ? 7 : 8 })!
    private static let fixedDistances = Lookup([Int](repeating: 5, count: 30))!

    private struct BitReader {
        let bytes: UnsafeBufferPointer<UInt8>
        var at = 0
        var held: UInt64 = 0
        var count = 0
        /// Whether bits were asked for past the end.
        var isDry = false

        init(_ bytes: UnsafeBufferPointer<UInt8>) { self.bytes = bytes }

        @inline(__always) mutating func fill() {
            while count <= 48, at < bytes.count {
                held |= UInt64(bytes[at]) << UInt64(count)
                at += 1
                count += 8
            }
        }

        @inline(__always) mutating func take(_ wanted: Int) -> Int {
            fill()
            guard count >= wanted else { isDry = true; return 0 }
            let value = Int(held & (1 << UInt64(wanted) - 1))
            held >>= UInt64(wanted)
            count -= wanted
            return value
        }

        @inline(__always) mutating func symbol(_ table: Lookup) -> Int? {
            fill()
            let entry = Int(table.entries[Int(held) & (1 << table.bits - 1)])
            let length = entry & 15
            guard length > 0, length <= count else { isDry = true; return nil }
            held >>= UInt64(length)
            count -= length
            return entry >> 4
        }
    }

    /// Expands a stream without its header. What was read before the data ends or goes wrong is given with `isComplete` false.
    public static func inflate(_ data: [UInt8], limit: Int = .max) -> (bytes: [UInt8], isComplete: Bool) {
        data.withUnsafeBufferPointer { buffer in
            var input = BitReader(buffer)
            var output: [UInt8] = []
            output.reserveCapacity(Swift.min(limit, data.count * 4))
            while true {
                let isLast = input.take(1) == 1
                let kind = input.take(2)
                guard !input.isDry else { return (output, false) }
                var literals = fixedLiterals, distances = fixedDistances
                switch kind {
                case 0:
                    _ = input.take(input.count % 8)
                    let length = input.take(16), check = input.take(16)
                    guard !input.isDry, length == ~check & 0xffff else { return (output, false) }
                    for _ in 0..<length {
                        let byte = input.take(8)
                        guard !input.isDry, output.count < limit else { return (output, false) }
                        output.append(UInt8(byte))
                    }
                    if isLast { return (output, true) }
                    continue
                case 1: break
                case 2:
                    let literalCount = input.take(5) + 257, distanceCount = input.take(5) + 1, codeCount = input.take(4) + 4
                    var codeLengths = [Int](repeating: 0, count: 19)
                    for index in 0..<codeCount { codeLengths[codeOrder[index]] = input.take(3) }
                    guard !input.isDry, let codes = Lookup(codeLengths) else { return (output, false) }
                    var lengths: [Int] = []
                    while lengths.count < literalCount + distanceCount {
                        guard let symbol = input.symbol(codes) else { return (output, false) }
                        switch symbol {
                        case 16:
                            guard let last = lengths.last else { return (output, false) }
                            lengths += [Int](repeating: last, count: 3 + input.take(2))
                        case 17: lengths += [Int](repeating: 0, count: 3 + input.take(3))
                        case 18: lengths += [Int](repeating: 0, count: 11 + input.take(7))
                        default: lengths.append(symbol)
                        }
                    }
                    guard !input.isDry, lengths.count == literalCount + distanceCount,
                          let first = Lookup(Array(lengths[..<literalCount])), let second = Lookup(Array(lengths[literalCount...])) else {
                        return (output, false)
                    }
                    (literals, distances) = (first, second)
                default: return (output, false)
                }
                while true {
                    guard let symbol = input.symbol(literals) else { return (output, false) }
                    if symbol < 256 {
                        guard output.count < limit else { return (output, false) }
                        output.append(UInt8(symbol))
                        continue
                    }
                    if symbol == 256 { break }
                    guard symbol - 257 < lengthBase.count else { return (output, false) }
                    let length = lengthBase[symbol - 257] + input.take(lengthExtra[symbol - 257])
                    guard let code = input.symbol(distances), code < distanceBase.count else { return (output, false) }
                    let distance = distanceBase[code] + input.take(distanceExtra[code])
                    guard !input.isDry, distance <= output.count, output.count + length <= limit else { return (output, false) }
                    for _ in 0..<length { output.append(output[output.count - distance]) }
                }
                if isLast { return (output, true) }
            }
        }
    }

    /// Expands a stream with zlib's header. The check at its end isn't looked at.
    public static func expand(_ data: [UInt8], limit: Int = .max) -> (bytes: [UInt8], isComplete: Bool) {
        guard data.count >= 2, data[0] & 15 == 8, (Int(data[0]) << 8 | Int(data[1])) % 31 == 0, data[1] & 0x20 == 0 else { return ([], false) }
        return inflate(Array(data[2...]), limit: limit)
    }

    // MARK: - Writing

    private struct BitWriter {
        var bytes: [UInt8] = []
        var held = 0
        var count = 0

        mutating func put(_ value: Int, _ width: Int) {
            held |= value << count
            count += width
            while count >= 8 {
                bytes.append(UInt8(held & 0xff))
                held >>= 8
                count -= 8
            }
        }

        mutating func finish() { if count > 0 { put(0, 8 - count) } }
    }

    /// Lengths of codes for symbols by how often they come, none longer than a limit.
    static func codeLengths(_ frequencies: [Int], limit: Int) -> [Int] {
        var weights = frequencies
        while true {
            var nodes = weights.enumerated().filter { $0.element > 0 }.map { (weight: $0.element, symbols: [$0.offset]) }
            var lengths = [Int](repeating: 0, count: weights.count)
            if nodes.count == 1 { lengths[nodes[0].symbols[0]] = 1; return lengths }
            nodes.sort { $0.weight > $1.weight }
            while nodes.count > 1 {
                let first = nodes.removeLast(), second = nodes.removeLast()
                let joined = (weight: first.weight + second.weight, symbols: first.symbols + second.symbols)
                for symbol in joined.symbols { lengths[symbol] += 1 }
                // Kept in order, heaviest first.
                var (low, high) = (0, nodes.count)
                while low < high {
                    let middle = (low + high) / 2
                    if nodes[middle].weight > joined.weight { low = middle + 1 } else { high = middle }
                }
                nodes.insert(joined, at: low)
            }
            if lengths.allSatisfy({ $0 <= limit }) { return lengths }
            weights = weights.map { $0 > 0 ? ($0 + 1) / 2 : 0 }
        }
    }

    /// The codes for lengths, already turned round for writing.
    private static func codes(_ lengths: [Int]) -> [Int] {
        var result = [Int](repeating: 0, count: lengths.count)
        var code = 0
        for length in stride(from: 1, through: 15, by: 1) {
            for (symbol, own) in lengths.enumerated() where own == length {
                result[symbol] = reversed(code, length)
                code += 1
            }
            code <<= 1
        }
        return result
    }

    private static func place(_ value: Int, in bases: [Int]) -> Int {
        var (low, high) = (0, bases.count)
        while low + 1 < high {
            let middle = (low + high) / 2
            if bases[middle] <= value { low = middle } else { high = middle }
        }
        return low
    }

    /// Compresses bytes, with zlib's header and check around them.
    public static func compress(_ data: [UInt8]) -> [UInt8] {
        var output = BitWriter()
        output.bytes = [0x78, 0x9c]
        var heads = [Int](repeating: -1, count: 1 << 15)
        var previous = [Int](repeating: -1, count: data.count)
        data.withUnsafeBufferPointer { input in
            func hash(_ at: Int) -> Int { (Int(input[at]) << 10 ^ Int(input[at + 1]) << 5 ^ Int(input[at + 2])) & 0x7fff }
            func remember(_ at: Int) {
                guard at + 2 < input.count else { return }
                let key = hash(at)
                previous[at] = heads[key]
                heads[key] = at
            }
            func match(_ at: Int) -> (length: Int, distance: Int) {
                guard at + 2 < input.count else { return (0, 0) }
                let most = Swift.min(258, input.count - at)
                var best = (length: 0, distance: 0)
                var candidate = heads[hash(at)], tries = 32
                while candidate >= 0, at - candidate <= 32768, tries > 0 {
                    var length = 0
                    while length < most, input[candidate + length] == input[at + length] { length += 1 }
                    if length > best.length { best = (length, at - candidate) }
                    if length == most { break }
                    candidate = previous[candidate]
                    tries -= 1
                }
                return best.length >= 3 ? best : (0, 0)
            }
            var at = 0
            repeat {
                // A block: symbols of one byte (distance 0), or copies.
                var symbols: [(value: Int, distance: Int)] = []
                while at < input.count, symbols.count < 32768 {
                    let found = match(at)
                    if found.length > 0 {
                        symbols.append((found.length, found.distance))
                        for step in 0..<found.length { remember(at + step) }
                        at += found.length
                    } else {
                        symbols.append((Int(input[at]), 0))
                        remember(at)
                        at += 1
                    }
                }
                write(symbols, isLast: at >= input.count, to: &output)
            } while at < input.count
        }
        output.finish()
        var check = ByteBuilder()
        check.long(Int(adler(data)))
        return output.bytes + check.bytes
    }

    private static func write(_ symbols: [(value: Int, distance: Int)], isLast: Bool, to output: inout BitWriter) {
        var literalCounts = [Int](repeating: 0, count: 286), distanceCounts = [Int](repeating: 0, count: 30)
        literalCounts[256] = 1
        for symbol in symbols {
            if symbol.distance == 0 { literalCounts[symbol.value] += 1; continue }
            literalCounts[257 + place(symbol.value, in: lengthBase)] += 1
            distanceCounts[place(symbol.distance, in: distanceBase)] += 1
        }
        // A code by itself would be incomplete, which some readers refuse.
        if distanceCounts.filter({ $0 > 0 }).count < 2 { distanceCounts[0] += 1; distanceCounts[1] += 1 }
        let literalLengths = codeLengths(literalCounts, limit: 15), distanceLengths = codeLengths(distanceCounts, limit: 15)
        let literalCodes = codes(literalLengths), distanceCodes = codes(distanceLengths)
        let literalCount = Swift.max(257, literalLengths.lastIndex { $0 > 0 }! + 1), distanceCount = distanceLengths.lastIndex { $0 > 0 }! + 1
        // The lengths themselves are coded, with runs of zeros made short.
        var runs: [(symbol: Int, extra: Int, width: Int)] = []
        let all = Array(literalLengths[..<literalCount]) + Array(distanceLengths[..<distanceCount])
        var index = 0
        while index < all.count {
            var length = 1
            while index + length < all.count, all[index + length] == all[index], length < 138 { length += 1 }
            if all[index] == 0, length >= 11 { runs.append((18, length - 11, 7)) }
            else if all[index] == 0, length >= 3 { runs.append((17, length - 3, 3)) }
            else { length = 1; runs.append((all[index], 0, 0)) }
            index += length
        }
        var runCounts = [Int](repeating: 0, count: 19)
        for run in runs { runCounts[run.symbol] += 1 }
        if runCounts.filter({ $0 > 0 }).count < 2 { runCounts[0] += 1; runCounts[1] += 1 }
        let runLengths = codeLengths(runCounts, limit: 7), runCodes = codes(runLengths)
        let codeCount = Swift.max(4, codeOrder.lastIndex { runLengths[$0] > 0 }! + 1)
        output.put(isLast ? 1 : 0, 1)
        output.put(2, 2)
        output.put(literalCount - 257, 5)
        output.put(distanceCount - 1, 5)
        output.put(codeCount - 4, 4)
        for index in 0..<codeCount { output.put(runLengths[codeOrder[index]], 3) }
        for run in runs {
            output.put(runCodes[run.symbol], runLengths[run.symbol])
            output.put(run.extra, run.width)
        }
        for symbol in symbols {
            guard symbol.distance > 0 else {
                output.put(literalCodes[symbol.value], literalLengths[symbol.value])
                continue
            }
            let length = place(symbol.value, in: lengthBase), distance = place(symbol.distance, in: distanceBase)
            output.put(literalCodes[257 + length], literalLengths[257 + length])
            output.put(symbol.value - lengthBase[length], lengthExtra[length])
            output.put(distanceCodes[distance], distanceLengths[distance])
            output.put(symbol.distance - distanceBase[distance], distanceExtra[distance])
        }
        output.put(literalCodes[256], literalLengths[256])
    }

    // MARK: - Checks

    /// The check at the end of zlib's streams.
    static func adler(_ data: [UInt8]) -> UInt32 {
        var (a, b) = (UInt32(1), UInt32(0))
        for byte in data {
            a = (a + UInt32(byte)) % 65521
            b = (b + a) % 65521
        }
        return b << 16 | a
    }

    private static let crcTable: [UInt32] = (0..<256).map { index in
        (0..<8).reduce(UInt32(index)) { value, _ in value & 1 == 1 ? 0xedb88320 ^ value >> 1 : value >> 1 }
    }

    /// The check of PNG's chunks.
    static func crc(_ data: [UInt8]) -> UInt32 {
        ~data.reduce(~UInt32(0)) { crcTable[Int(($0 ^ UInt32($1)) & 0xff)] ^ $0 >> 8 }
    }
}
