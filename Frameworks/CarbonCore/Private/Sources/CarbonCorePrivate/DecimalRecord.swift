// Numbers as decimal digits, a sign and a power of ten, and the text they are written as and read from.

#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// How many digits a number is written with.
public enum DecimalStyle: Equatable, Sendable {
    /// This many digits altogether, in the form 1.5e+3.
    case floating(digits: Int)
    /// This many digits after the point.
    case fixed(digits: Int)
}

/// digits × 10^exponent. The digits are ASCII; "I" stands for infinity, and "N" for a NaN with hexadecimal digits of its
/// code after it.
public struct DecimalRecord: Equatable, Sendable {

    public static let maximumDigits = 36

    /// The room there is for a number's text, with the zero that ends it.
    public static let maximumTextLength = 80

    public var isNegative: Bool
    public var exponent: Int
    public var digits: [UInt8]

    public init(isNegative: Bool = false, exponent: Int = 0, digits: [UInt8]) {
        self.isNegative = isNegative
        self.exponent = exponent
        self.digits = digits
    }

    private static let zero = UInt8(ascii: "0")

    private var isInfinity: Bool { digits.first == UInt8(ascii: "I") }
    private var isNaN: Bool { digits.first == UInt8(ascii: "N") }
    public var isFinite: Bool { !isInfinity && !isNaN }
    private var isZero: Bool { digits.allSatisfy { $0 == Self.zero } }

    /// The digits and the exponent of the first one, of a finite number rounded to a count of digits.
    private static func scientific(_ value: Double, digits: Int) -> (digits: [UInt8], exponent: Int) {
        let text = printed("%.*e", digits - 1, value)
        let parts = text.split(separator: UInt8(ascii: "e"))
        return (parts[0].filter { $0 != UInt8(ascii: ".") }, Int(String(decoding: parts[1], as: UTF8.self)) ?? 0)
    }

    private static func printed(_ format: String, _ precision: Int, _ value: Double) -> [UInt8] {
        var buffer = [CChar](repeating: 0, count: 512)
        let count = withVaList([Int32(precision), value]) { vsnprintf(&buffer, buffer.count, format, $0) }
        return buffer.prefix(Int(count)).map { UInt8(bitPattern: $0) }
    }

    /// The digits of a number, rounded as the style asks. There are at least one and at most 36.
    public init(_ value: Double, style: DecimalStyle) {
        self.init(isNegative: value.sign == .minus, digits: [Self.zero])
        let magnitude = value.magnitude
        guard magnitude.isFinite else {
            digits = magnitude.isNaN ? Array("N4000".utf8) : [UInt8(ascii: "I")]
            return
        }
        guard magnitude != 0 else { return }
        var count: Int
        switch style {
        case .floating(let wanted):
            count = max(wanted, 1)
        case .fixed(let places):
            let whole = Self.scientific(magnitude, digits: Self.maximumDigits)
            count = whole.exponent + 1 + places
            if count <= 0 {
                // Too small to have a digit there, unless it is more than half of one.
                exponent = -places
                let half = [UInt8(ascii: "5")] + [UInt8](repeating: Self.zero, count: Self.maximumDigits - 1)
                if count == 0, half.lexicographicallyPrecedes(whole.digits) { digits = [UInt8(ascii: "1")] }
                return
            }
        }
        count = min(count, Self.maximumDigits)
        let rounded = Self.scientific(magnitude, digits: count)
        digits = rounded.digits
        exponent = rounded.exponent - (count - 1)
        if exponent < 0, count < Self.maximumDigits { roundTieUp(magnitude) }
        // Rounded up to one digit more: 9.99 with one place is 10.0.
        if case .fixed(let places) = style, exponent > -places, digits.count < Self.maximumDigits {
            digits.append(Self.zero)
            exponent -= 1
        }
    }

    /// Makes an even last digit the next one if the number is just between the two.
    ///
    /// QUIRK: just between two numbers of digits, one with digits after the point goes up, while integers go to the even one. Observed on macOS
    /// 27.0, where a few such as 1.25 and 3.125 go down, for no rule that shows. Pinned by ties in DecimalRecordTests.
    private mutating func roundTieUp(_ magnitude: Double) {
        let whole = Self.scientific(magnitude, digits: Self.maximumDigits).digits
        guard Array(whole.prefix(digits.count)) == digits, whole[digits.count] == UInt8(ascii: "5"), whole[(digits.count + 1)...].allSatisfy({ $0 == Self.zero }) else { return }
        digits[digits.count - 1] += 1
    }

    /// The number the digits stand for.
    public var value: Double {
        if isInfinity { return isNegative ? -.infinity : .infinity }
        if isNaN { return .nan }
        let magnitude = strtod(String(decoding: digits, as: UTF8.self) + "e\(exponent)", nil)
        return isNegative ? -magnitude : magnitude
    }

    /// The number as the nearest integer, halves to even; nil for one that isn't between the limits.
    public func integer(in limits: ClosedRange<Int64>) -> Int64? {
        let rounded = value.rounded(.toNearestOrEven)
        guard rounded >= -9.0e18, rounded <= 9.0e18, limits.contains(Int64(rounded)) else { return nil }
        return Int64(rounded)
    }

    /// The number as text, with no less than the digits the style asks for. "?" for one with too many digits.
    public func text(style: DecimalStyle) -> [UInt8] {
        var text: [UInt8] = isNegative ? [UInt8(ascii: "-")] : []
        if case .floating = style, !isNegative { text = [UInt8(ascii: " ")] }
        if isInfinity { return text + Array("INF".utf8) }
        if isNaN {
            let code = digits.count > 1 ? Int(String(decoding: digits.dropFirst(), as: UTF8.self), radix: 16) ?? 0 : 0
            let decimal = String(code & 0xFF)
            return text + Array("NAN(\(String(repeating: "0", count: max(0, 3 - decimal.count)))\(decimal))".utf8)
        }
        switch style {
        case .floating(let wanted):
            var shown = digits.isEmpty ? [Self.zero] : digits
            let power = isZero && !digits.isEmpty ? 0 : exponent + digits.count - 1
            let ending = Array("e\(power < 0 ? "-" : "+")\(power.magnitude)".utf8)
            let room = Self.maximumTextLength - 9
            if shown.count < wanted { shown += [UInt8](repeating: Self.zero, count: min(wanted, room + 1) - shown.count) }
            text.append(shown[0])
            if shown.count > 1 { text += [UInt8(ascii: ".")] + shown.dropFirst() }
            return text + ending
        case .fixed(let wanted):
            let places = max(wanted, isZero ? 0 : -exponent, 0)
            var shown = isZero ? [] : digits
            if isZero || exponent > -places {
                let added = isZero ? 0 : exponent + places
                guard added + shown.count < Self.maximumTextLength else { return [UInt8(ascii: "?")] }
                shown += [UInt8](repeating: Self.zero, count: added)
            }
            guard places < Self.maximumTextLength else { return [UInt8(ascii: "?")] }
            if shown.count <= places { shown = [UInt8](repeating: Self.zero, count: places + 1 - shown.count) + shown }
            text += shown.dropLast(places)
            if places > 0 { text += [UInt8(ascii: ".")] + shown.suffix(places) }
            return text.count < Self.maximumTextLength ? text : [UInt8(ascii: "?")]
        }
    }

    /// What reading a number from text found.
    public struct Scan: Equatable, Sendable {
        public var number: DecimalRecord
        /// The index after the number, or where reading began if there is none.
        public var end: Int
        /// Whether more text could still make the whole of it a number.
        public var isPrefix: Bool
    }

    /// Reads a number that begins at an index, after any spaces. The text ends where the array does.
    // QUIRK: with no number there the record is a NaN whose code is 0011 in hexadecimal. Observed on macOS 27.0, pinned by
    // reading in DecimalRecordTests.
    public static func scan(_ text: [UInt8], from start: Int = 0) -> Scan {
        var index = start
        func next(_ offset: Int = 0) -> UInt8? { index + offset < text.count ? text[index + offset] : nil }
        func isDigit(_ byte: UInt8?) -> Bool { byte.map { (0x30 ... 0x39).contains($0) } ?? false }
        while next() == 0x20 || next() == 0x09 { index += 1 }
        var number = DecimalRecord(digits: Array("N0011".utf8))
        if next() == UInt8(ascii: "-") || next() == UInt8(ascii: "+") {
            number.isNegative = next() == UInt8(ascii: "-")
            index += 1
        }
        /// Whether a word comes next, in any case; `whole` is false where the text ends inside it.
        func word(_ word: String) -> (begins: Bool, whole: Bool) {
            for (offset, letter) in word.utf8.enumerated() {
                guard let byte = next(offset) else { return (offset > 0, false) }
                guard byte & 0xDF == letter else { return (false, false) }
            }
            return (true, true)
        }
        for (name, digits) in [("INF", "I"), ("NAN", "N4000")] {
            let found = word(name)
            guard found.begins else { continue }
            guard found.whole else { return Scan(number: number, end: start, isPrefix: true) }
            index += 3
            number.digits = Array(digits.utf8)
            guard name == "NAN", next() == UInt8(ascii: "(") else { return Scan(number: number, end: index, isPrefix: next() == nil) }
            var code = 0, length = 1
            while let digit = next(length), isDigit(digit) {
                code = (code * 10 + Int(digit - zero)) & 0xFFFF
                length += 1
            }
            guard next(length) == UInt8(ascii: ")") else { return Scan(number: number, end: index, isPrefix: next(length) == nil) }
            index += length + 1
            let hexadecimal = String(code & 0xFF | 0x4000, radix: 16, uppercase: true)
            number.digits = [UInt8(ascii: "N")] + hexadecimal.utf8
            return Scan(number: number, end: index, isPrefix: next() == nil)
        }
        var digits: [UInt8] = [], places = 0, seen = false, point = false
        while let byte = next() {
            if isDigit(byte) {
                digits.append(byte)
                seen = true
                if point { places += 1 }
            } else if byte == UInt8(ascii: "."), !point {
                point = true
            } else {
                break
            }
            index += 1
        }
        guard seen else { return Scan(number: number, end: start, isPrefix: next() == nil) }
        var power = 0, isPrefix = next() == nil
        if let byte = next(), byte & 0xDF == UInt8(ascii: "E") {
            var length = 1
            let isNegative = next(1) == UInt8(ascii: "-")
            if isNegative || next(1) == UInt8(ascii: "+") { length = 2 }
            if isDigit(next(length)) {
                while let digit = next(length), isDigit(digit) {
                    power = min(power * 10 + Int(digit - zero), 1_000_000)
                    length += 1
                }
                if isNegative { power = -power }
                index += length
                isPrefix = next() == nil
            } else {
                isPrefix = next(length) == nil
            }
        }
        number.digits = Array(digits.drop { $0 == zero })
        while number.digits.last == zero { number.digits.removeLast(); places -= 1 }
        guard !number.digits.isEmpty else {
            number.digits = [zero]
            return Scan(number: number, end: index, isPrefix: isPrefix)
        }
        number.exponent = power - places
        number.limitDigits()
        number.exponent = min(max(number.exponent, -32768), 32767)
        return Scan(number: number, end: index, isPrefix: isPrefix)
    }

    /// Rounds to as many digits as a record holds.
    private mutating func limitDigits() {
        let extra = digits.count - Self.maximumDigits
        guard extra > 0 else { return }
        let roundsUp = digits[Self.maximumDigits] >= UInt8(ascii: "5")
        digits.removeLast(extra)
        exponent += extra
        guard roundsUp else { return }
        var index = digits.count - 1
        while index >= 0, digits[index] == UInt8(ascii: "9") {
            digits[index] = Self.zero
            index -= 1
        }
        if index >= 0 { digits[index] += 1 } else { digits = [UInt8(ascii: "1")] + digits.dropLast(); exponent += 1 }
    }
}

/// Interest, and random numbers.
public enum Finance {

    /// (1 + rate) to the power of the periods. The sum would lose the digits of a small rate, which has a way of its own.
    public static func compound(rate: Double, periods: Double) -> Double {
        guard rate >= -1 else { return .nan }
        guard rate != 0 else { return periods.isFinite ? 1 : .nan }
        return rate.magnitude > 0.01 ? pow(1 + rate, periods) : exp(periods * log1p(rate))
    }

    /// What a payment of 1 for each period is worth now: (1 - (1 + rate)^-periods) / rate.
    public static func annuity(rate: Double, periods: Double) -> Double {
        guard rate >= -1 else { return .nan }
        guard rate != 0 else { return periods }
        guard rate != -1 else { return periods < 0 ? -1 : periods == 0 ? 0 : periods.isNaN ? .nan : .infinity }
        guard rate.isFinite else { return periods >= 0 ? 0 : periods > -1 ? -0.0 : periods == -1 ? -1 : periods.isNaN ? .nan : -.infinity }
        return rate > 0.01 || rate < -0.01 ? (1 - pow(1 + rate, -periods)) / rate : -expm1(-periods * log1p(rate)) / rate
    }

    /// The number that follows a seed in the sequence x × 7^5 mod (2^31 - 1).
    public static func random(after seed: Double) -> Double {
        let modulus = 2_147_483_647.0
        let next = fmod(seed * 16807, modulus)
        return next < 0 ? next + modulus : next
    }
}

/// 80-bit extended numbers as they are kept in files: ten bytes, most significant first.
public struct ExtendedNumber: Equatable, Sendable {

    public var signAndExponent: UInt16
    public var significand: UInt64

    public init(signAndExponent: UInt16, significand: UInt64) {
        self.signAndExponent = signAndExponent
        self.significand = significand
    }

    private static let bias = 16383

    // QUIRK: an infinity and a NaN have no integer bit. Observed on macOS 27.0, pinned by extended in DecimalRecordTests.
    public init(_ value: Double) {
        let sign: UInt16 = value.sign == .minus ? 0x8000 : 0
        if !value.isFinite {
            self.init(signAndExponent: sign | 0x7FFF, significand: value.significandBitPattern << 11)
        } else if value == 0 {
            self.init(signAndExponent: sign, significand: 0)
        } else {
            let magnitude = value.magnitude
            self.init(signAndExponent: sign | UInt16(Int(magnitude.exponent) + Self.bias),
                      significand: UInt64(scalbn(magnitude.significand, 52)) << 11)
        }
    }

    public init(bytes: [UInt8]) {
        signAndExponent = UInt16(bytes[0]) << 8 | UInt16(bytes[1])
        significand = bytes[2 ..< 10].reduce(0) { $0 << 8 | UInt64($1) }
    }

    public var bytes: [UInt8] {
        [UInt8(signAndExponent >> 8), UInt8(truncatingIfNeeded: signAndExponent)]
            + (0 ..< 8).map { UInt8(truncatingIfNeeded: significand >> UInt64(56 - 8 * $0)) }
    }

    /// The nearest double, an infinity past the largest.
    public var value: Double {
        let exponent = Int(signAndExponent & 0x7FFF)
        let magnitude: Double
        if exponent == 0x7FFF {
            magnitude = significand << 1 == 0 ? .infinity : .nan
        } else {
            // In two steps, so that a denormal is rounded once.
            magnitude = rounded(exponent - Self.bias - 63)
        }
        return signAndExponent & 0x8000 != 0 ? -magnitude : magnitude
    }

    private func rounded(_ power: Int) -> Double {
        guard significand != 0 else { return 0 }
        let top = power + 63 - significand.leadingZeroBitCount
        if top > 1023 { return .infinity }
        // A denormal keeps fewer than 53 bits: what is left out is dropped here, with a bit that says there was some.
        var kept = significand, shift = power
        let lost = -1074 - 2 - power
        if lost > 0 {
            guard lost < 64 else { return 0 }
            let rest = kept & (1 << UInt64(lost) - 1)
            kept = kept >> UInt64(lost) | (rest == 0 ? 0 : 1)
            shift += lost
            let quarter = kept & 3
            kept >>= 2
            shift += 2
            if quarter > 2 || quarter == 2 && kept & 1 == 1 { kept += 1 }
        }
        return scalbn(scalbn(Double(kept), max(shift, -1000)), min(0, shift + 1000))
    }
}
