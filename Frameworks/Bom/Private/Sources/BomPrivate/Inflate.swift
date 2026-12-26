/// Data compressed by DEFLATE ([RFC 1951](https://www.rfc-editor.org/rfc/rfc1951)).
public enum Inflate {
    public struct Invalid: Error {}

    /// The data, and how many bytes of the input it took. `limit` is the most that there may be.
    public static func expanded(_ input: UnsafeRawBufferPointer, limit: Int) throws(Invalid) -> (data: [UInt8], used: Int) {
        var bits = Bits(input: input), out: [UInt8] = []
        var isLast = false
        while !isLast {
            isLast = try bits.take(1) == 1
            switch try bits.take(2) {
            case 0:
                bits.align()
                let length = try bits.take(16), other = try bits.take(16)
                guard length == ~other & 0xFFFF, out.count + length <= limit else { throw Invalid() }
                out += try bits.bytes(length)
            case 1: try block(&bits, &out, fixedLengths, fixedDistances, limit)
            case 2:
                let (lengths, distances) = try tables(&bits)
                try block(&bits, &out, lengths, distances, limit)
            default: throw Invalid()
            }
        }
        return (out, bits.used)
    }

    private struct Bits {
        let input: UnsafeRawBufferPointer
        var next = 0, held: UInt64 = 0, count = 0

        /// The bytes that were begun.
        var used: Int { next - count / 8 }

        mutating func fill() {
            while count <= 48, next < input.count {
                held |= UInt64(input[next]) << UInt64(count)
                next += 1
                count += 8
            }
        }

        mutating func take(_ wanted: Int) throws(Invalid) -> Int {
            if count < wanted { fill() }
            guard count >= wanted else { throw Invalid() }
            defer { held >>= UInt64(wanted); count -= wanted }
            return Int(held & (1 << UInt64(wanted) - 1))
        }

        mutating func align() { held >>= UInt64(count % 8); count -= count % 8 }

        mutating func bytes(_ wanted: Int) throws(Invalid) -> UnsafeRawBufferPointer.SubSequence {
            let start = used
            guard start + wanted <= input.count else { throw Invalid() }
            (next, held, count) = (start + wanted, 0, 0)
            return input[start..<start + wanted]
        }
    }

    /// The canonical codes for some lengths: how many there are of each length, and the symbols in order.
    private struct Codes {
        var counts = [Int](repeating: 0, count: 16), symbols: [Int]

        init(_ lengths: [Int]) throws(Invalid) {
            for length in lengths { counts[length] += 1 }
            counts[0] = 0
            var left = 1
            for length in 1..<16 {
                left = left * 2 - counts[length]
                if left < 0 { throw Invalid() }
            }
            symbols = lengths.indices.filter { lengths[$0] > 0 }.sorted { (lengths[$0], $0) < (lengths[$1], $1) }
        }

        func next(_ bits: inout Bits) throws(Invalid) -> Int {
            if bits.count < 15 { bits.fill() }
            var code = 0, first = 0, index = 0
            for length in 1..<16 {
                guard bits.count >= length else { throw Invalid() }
                code |= Int(bits.held >> UInt64(length - 1)) & 1
                if code - first < counts[length] {
                    bits.held >>= UInt64(length)
                    bits.count -= length
                    return symbols[index + code - first]
                }
                index += counts[length]
                first = (first + counts[length]) * 2
                code *= 2
            }
            throw Invalid()
        }
    }

    private static let fixedLengths = try! Codes([Int](repeating: 8, count: 144) + [Int](repeating: 9, count: 112) + [Int](repeating: 7, count: 24) + [Int](repeating: 8, count: 8))
    private static let fixedDistances = try! Codes([Int](repeating: 5, count: 30))
    private static let lengthOrder = [16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15]

    private static func tables(_ bits: inout Bits) throws(Invalid) -> (Codes, Codes) {
        let lengthCount = try bits.take(5) + 257, distanceCount = try bits.take(5) + 1, orderCount = try bits.take(4) + 4
        var short = [Int](repeating: 0, count: 19)
        for index in 0..<orderCount { short[lengthOrder[index]] = try bits.take(3) }
        let codes = try Codes(short)
        var all: [Int] = []
        while all.count < lengthCount + distanceCount {
            switch try codes.next(&bits) {
            case let length where length < 16: all.append(length)
            case 16:
                guard let last = all.last else { throw Invalid() }
                all += [Int](repeating: last, count: try bits.take(2) + 3)
            case 17: all += [Int](repeating: 0, count: try bits.take(3) + 3)
            default: all += [Int](repeating: 0, count: try bits.take(7) + 11)
            }
        }
        guard all.count == lengthCount + distanceCount else { throw Invalid() }
        return (try Codes(Array(all[..<lengthCount])), try Codes(Array(all[lengthCount...])))
    }

    private static func block(_ bits: inout Bits, _ out: inout [UInt8], _ lengths: Codes, _ distances: Codes, _ limit: Int) throws(Invalid) {
        while true {
            let symbol = try lengths.next(&bits)
            if symbol == 256 { return }
            if symbol < 256 {
                guard out.count < limit else { throw Invalid() }
                out.append(UInt8(symbol))
                continue
            }
            // Four lengths, or two distances, for each count of extra bits.
            let long = symbol - 257
            guard long < 29 else { throw Invalid() }
            let extra = long < 8 || long == 28 ? 0 : long / 4 - 1
            let length = long == 28 ? 258 : long < 8 ? long + 3 : (4 + long % 4) << extra + 3 + (try bits.take(extra))
            let far = try distances.next(&bits)
            guard far < 30 else { throw Invalid() }
            let farExtra = far < 4 ? 0 : far / 2 - 1
            let distance = far < 4 ? far + 1 : (2 + far % 2) << farExtra + 1 + (try bits.take(farExtra))
            guard distance <= out.count, out.count + length <= limit else { throw Invalid() }
            let start = out.count - distance
            for index in 0..<length { out.append(out[start + index]) }
        }
    }

    /// What a gzip file has ([RFC 1952](https://www.rfc-editor.org/rfc/rfc1952)), or nil if it isn't one.
    public static func gunzipped(_ input: UnsafeRawBufferPointer) -> [UInt8]? {
        guard input.count > 18, input[0] == 0x1F, input[1] == 0x8B, input[2] == 8 else { return nil }
        let flags = input[3]
        var at = 10
        if flags & 4 != 0 { at += 2 + Int(input[at]) + Int(input[at + 1]) << 8 }
        for flag: UInt8 in [8, 16] where flags & flag != 0 {
            while at < input.count, input[at] != 0 { at += 1 }
            at += 1
        }
        if flags & 2 != 0 { at += 2 }
        guard at < input.count else { return nil }
        return try? expanded(UnsafeRawBufferPointer(rebasing: input[at...]), limit: 1 << 32).data
    }
}
