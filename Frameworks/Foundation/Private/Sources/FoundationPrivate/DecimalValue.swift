/// Rounding rules for a decimal calculation.
public enum DecimalRounding: UInt, Sendable {
    /// Rounds to the nearest value, with ties away from zero.
    case plain
    /// Rounds toward negative infinity.
    case down
    /// Rounds toward positive infinity.
    case up
    /// Rounds to the nearest value, with ties to an even last digit.
    case bankers
}

/// Calculation status values used by the decimal C interface.
public enum DecimalCalculation: UInt, Sendable {
    /// The calculation succeeded.
    case success
    /// A representation discarded significant digits.
    case lossOfPrecision
    /// The result is below the supported exponent range.
    case underflow
    /// The result exceeds the supported exponent range.
    case overflow
    /// The divisor is zero.
    case divideByZero
}

/// An unsigned integer represented as decimal digits, most significant first.
/// Intermediates can be wider than the 128-bit storage of a decimal value.
private struct DecimalDigits: Comparable {
    private(set) var digits: [UInt8]

    init(_ digits: [UInt8]) {
        self.digits = Array(digits.drop(while: { $0 == 0 }))
        if self.digits.isEmpty { self.digits = [0] }
    }

    init(_ value: UInt128) { self.init(String(value).utf8.map { $0 - 48 }) }

    var isZero: Bool { digits == [0] }
    var integer: UInt128? { UInt128(String(decoding: digits.map { $0 + 48 }, as: UTF8.self)) }

    static func < (lhs: Self, rhs: Self) -> Bool {
        if lhs.digits.count != rhs.digits.count { return lhs.digits.count < rhs.digits.count }
        return lhs.digits.lexicographicallyPrecedes(rhs.digits)
    }

    func shifted(_ places: Int) -> Self {
        guard places > 0, !isZero else { return self }
        return Self(digits + Array(repeating: 0, count: places))
    }

    static func + (lhs: Self, rhs: Self) -> Self {
        let a = Array(lhs.digits.reversed()), b = Array(rhs.digits.reversed())
        var result: [UInt8] = []
        var carry: UInt8 = 0
        for i in 0..<max(a.count, b.count) {
            let sum = (i < a.count ? a[i] : 0) + (i < b.count ? b[i] : 0) + carry
            result.append(sum % 10)
            carry = sum / 10
        }
        if carry != 0 { result.append(carry) }
        return Self(Array(result.reversed()))
    }

    /// The caller ensures that the minuend is at least as large as the subtrahend.
    static func - (lhs: Self, rhs: Self) -> Self {
        let a = Array(lhs.digits.reversed()), b = Array(rhs.digits.reversed())
        var result: [UInt8] = []
        var borrow = 0
        for i in a.indices {
            var difference = Int(a[i]) - (i < b.count ? Int(b[i]) : 0) - borrow
            borrow = difference < 0 ? 1 : 0
            if borrow != 0 { difference += 10 }
            result.append(UInt8(difference))
        }
        return Self(Array(result.reversed()))
    }

    static func * (lhs: Self, rhs: Self) -> Self {
        let a = Array(lhs.digits.reversed()), b = Array(rhs.digits.reversed())
        var words = [Int](repeating: 0, count: a.count + b.count)
        for i in a.indices {
            for j in b.indices { words[i + j] += Int(a[i]) * Int(b[j]) }
        }
        for i in 0..<words.count - 1 {
            words[i + 1] += words[i] / 10
            words[i] %= 10
        }
        return Self(words.reversed().map(UInt8.init))
    }

    func divided(by divisor: Self) -> (quotient: Self, remainder: Self) {
        var quotient: [UInt8] = []
        var remainder = Self(0)
        for digit in digits {
            remainder = Self(remainder.digits + [digit])
            var value: UInt8 = 0
            while remainder >= divisor {
                remainder = remainder - divisor
                value += 1
            }
            quotient.append(value)
        }
        return (Self(quotient), remainder)
    }

    func dropping(_ count: Int, negative: Bool, mode: DecimalRounding) -> (Self, Bool) {
        guard count > 0 else { return (self, false) }
        let retained = Self(Array(digits.dropLast(min(count, digits.count))))
        let discarded = digits.suffix(min(count, digits.count))
        guard discarded.contains(where: { $0 != 0 }) else { return (retained, false) }
        let increment: Bool
        switch mode {
        case .down: increment = negative
        case .up: increment = !negative
        case .plain, .bankers:
            let first = count > digits.count ? 0 : discarded.first ?? 0
            let aboveHalf = first > 5 || (first == 5 && discarded.dropFirst().contains(where: { $0 != 0 }))
            let tie = first == 5 && !aboveHalf
            increment = aboveHalf || (tie && (mode == .plain || retained.digits.last! % 2 != 0))
        }
        return (increment ? retained + Self(1) : retained, true)
    }
}

/// A base-10 numeric value represented by a 128-bit unsigned coefficient and an eight-bit exponent.
public struct DecimalValue: Equatable, Sendable {
    /// The magnitude of the significand.
    public let coefficient: UInt128
    /// The base-10 exponent applied to the coefficient.
    public let exponent: Int8
    /// The sign bit, including the invalid-number representation.
    public let isNegative: Bool
    /// Whether the representation is compact.
    public let isCompact: Bool

    /// Creates a value from the fixed-size decimal components.
    public init(coefficient: UInt128 = 0, exponent: Int8 = 0, isNegative: Bool = false, isCompact: Bool = false) {
        self.coefficient = coefficient
        self.exponent = exponent
        self.isNegative = isNegative
        self.isCompact = isCompact
    }

    /// A value representing an invalid calculation.
    public static let notANumber = Self(isNegative: true)
    /// The numeric value zero.
    public static let zero = Self()
    /// The numeric value one.
    public static let one = Self(coefficient: 1, isCompact: true)
    /// Whether the value is invalid.
    public var isNaN: Bool { coefficient == 0 && isNegative }
    /// Whether the value is numeric zero.
    public var isZero: Bool { coefficient == 0 && !isNegative }

    /// Initializes from the 20-byte Objective-C representation.
    public init(bytes: UnsafeRawPointer) {
        let flags = bytes.loadUnaligned(as: UInt32.self)
        let length = min(Int(flags >> 8 & 15), 8)
        var value: UInt128 = 0
        for index in 0..<length {
            value |= UInt128(bytes.loadUnaligned(fromByteOffset: 4 + index * 2, as: UInt16.self)) << (index * 16)
        }
        self.init(coefficient: value, exponent: Int8(truncatingIfNeeded: flags), isNegative: flags & 0x1000 != 0,
                  isCompact: flags & 0x2000 != 0)
    }

    /// Writes the 20-byte Objective-C decimal representation.
    public func store(to bytes: UnsafeMutableRawPointer) {
        let length = (128 - coefficient.leadingZeroBitCount + 15) / 16
        let flags = UInt32(UInt8(bitPattern: exponent)) | UInt32(length << 8) |
            (isNegative ? 0x1000 : 0) | (isCompact ? 0x2000 : 0)
        bytes.storeBytes(of: flags, as: UInt32.self)
        for index in 0..<8 {
            bytes.storeBytes(of: UInt16(truncatingIfNeeded: coefficient >> (index * 16)), toByteOffset: 4 + index * 2, as: UInt16.self)
        }
    }

    /// Forms a decimal from an integer mantissa and a power of ten.
    public init(mantissa: UInt64, exponent: Int, isNegative: Bool) {
        var coefficient = UInt128(mantissa)
        let initialExponent = Int8(truncatingIfNeeded: exponent)
        guard coefficient != 0 else {
            self.init(exponent: initialExponent, isNegative: isNegative)
            return
        }
        var compactPower = 0
        while coefficient % 10 == 0 { coefficient /= 10; compactPower += 1 }
        self.init(coefficient: coefficient, exponent: Int8(min(127, Int(initialExponent) + compactPower)),
                  isNegative: isNegative, isCompact: true)
    }

    /// Converts a binary floating-point number using a scaled 64-bit mantissa.
    public init(binaryDouble: Double) {
        guard binaryDouble.isFinite else { self = .notANumber; return }
        guard binaryDouble != 0 else { self = .zero; return }
        let limit = Double(UInt64.max)
        var scaled = abs(binaryDouble), power = 0
        while scaled < limit, power > -128 { scaled *= 10; power -= 1 }
        while scaled >= limit, power < 127 { scaled /= 10; power += 1 }
        let mantissa = scaled >= limit ? UInt64.max : UInt64(scaled)
        if mantissa == 0 { self = .zero; return }
        self = Self(coefficient: UInt128(mantissa), exponent: Int8(power), isNegative: binaryDouble < 0).compacted()
    }

    /// Parses a numeric prefix using the specified decimal separator.
    public init(string: String, separator: String = ".") {
        let source = Array(string.utf8), separator = Array(separator.isEmpty ? ".".utf8 : separator.utf8)
        var cursor = 0
        while cursor < source.count, [UInt8(9), 10, 11, 12, 13, 32].contains(source[cursor]) { cursor += 1 }
        var negative = false
        if cursor < source.count, source[cursor] == 43 || source[cursor] == 45 { negative = source[cursor] == 45; cursor += 1 }
        var digits: [UInt8] = []
        var fractionalCount = 0
        var fraction = false
        while cursor < source.count {
            let char = source[cursor]
            if (48...57).contains(char) {
                digits.append(char - 48)
                if fraction { fractionalCount += 1 }
                cursor += 1
            } else if !fraction, source[cursor...].starts(with: separator) {
                fraction = true
                cursor += separator.count
            } else { break }
        }
        guard !digits.isEmpty else { self = .notANumber; return }
        var power = -fractionalCount
        if cursor < source.count, source[cursor] == 101 || source[cursor] == 69 {
            cursor += 1
            var sign = 1
            if cursor < source.count, source[cursor] == 43 || source[cursor] == 45 { sign = source[cursor] == 45 ? -1 : 1; cursor += 1 }
            var value = 0
            let start = cursor
            while cursor < source.count, (48...57).contains(source[cursor]) {
                value = min(100_000, value * 10 + Int(source[cursor] - 48)); cursor += 1
            }
            if cursor != start { power += sign * value }
        }
        guard (-128...127).contains(power) else { self = .notANumber; return }
        let magnitude = DecimalDigits(digits)
        if magnitude.isZero { self.init(exponent: Int8(power)); return }
        self = Self.fit(magnitude, exponent: power, negative: negative).value
    }

    /// The digits of this value, with its scale and sign.
    public func string(separator: String = ".") -> String {
        if isNaN { return "NaN" }
        if isZero { return "0" }
        let digits = String(coefficient)
        let position = digits.count + Int(exponent)
        let number: String
        if exponent >= 0 { number = digits + String(repeating: "0", count: Int(exponent)) }
        else if position <= 0 { number = "0" + separator + String(repeating: "0", count: -position) + digits }
        else { number = String(digits.prefix(position)) + separator + String(digits.dropFirst(position)) }
        return (isNegative ? "-" : "") + number
    }

    /// Returns the nearest binary floating-point value.
    public var double: Double { Double(string()) ?? .nan }

    /// Removes redundant decimal zeros while keeping the exponent representable.
    public func compacted() -> Self {
        if coefficient == 0 { return self }
        var number = coefficient, power = Int(exponent)
        while number % 10 == 0, power < 127 { number /= 10; power += 1 }
        return Self(coefficient: number, exponent: Int8(power), isNegative: isNegative, isCompact: true)
    }

    private static func fit(_ digits: DecimalDigits, exponent: Int, negative: Bool) -> (value: Self, error: DecimalCalculation) {
        let extra = max(0, digits.digits.count - 39)
        var magnitude = DecimalDigits(Array(digits.digits.dropLast(extra))), power = exponent + extra
        while magnitude.integer == nil { magnitude = DecimalDigits(Array(magnitude.digits.dropLast())); power += 1 }
        guard power <= 127 else { return (.notANumber, .overflow) }
        guard power >= -128 else { return (.notANumber, .underflow) }
        guard let coefficient = magnitude.integer, coefficient != 0 else { return (.zero, .success) }
        return (Self(coefficient: coefficient, exponent: Int8(power), isNegative: negative).compacted(), .success)
    }

    /// Compares numeric values, with an invalid value ordered before ordinary numbers.
    public func compare(_ other: Self) -> Int {
        if isNaN || other.isNaN { return isNaN == other.isNaN ? 0 : isNaN ? -1 : 1 }
        if isZero && other.isZero { return 0 }
        if isNegative != other.isNegative { return isNegative ? -1 : 1 }
        let power = min(Int(exponent), Int(other.exponent))
        let left = DecimalDigits(coefficient).shifted(Int(exponent) - power)
        let right = DecimalDigits(other.coefficient).shifted(Int(other.exponent) - power)
        if left == right { return 0 }
        return (left < right) == isNegative ? 1 : -1
    }

    /// Adds a decimal to this value.
    public func adding(_ other: Self, mode: DecimalRounding = .plain) -> (value: Self, error: DecimalCalculation) {
        guard !isNaN, !other.isNaN else { return (.notANumber, .overflow) }
        let aligned = normalized(with: other, mode: mode)
        let power = Int(aligned.left.exponent)
        let left = DecimalDigits(aligned.left.coefficient), right = DecimalDigits(aligned.right.coefficient)
        let result: (value: Self, error: DecimalCalculation)
        if aligned.left.isNegative == aligned.right.isNegative {
            result = Self.fit(left + right, exponent: power, negative: aligned.left.isNegative)
        } else if left >= right {
            result = Self.fit(left - right, exponent: power, negative: aligned.left.isNegative)
        } else {
            result = Self.fit(right - left, exponent: power, negative: aligned.right.isNegative)
        }
        return (result.value, result.error == .success ? aligned.error : result.error)
    }

    /// Subtracts another decimal from this value.
    public func subtracting(_ other: Self, mode: DecimalRounding = .plain) -> (value: Self, error: DecimalCalculation) {
        guard !other.isNaN else { return (.notANumber, .overflow) }
        let result = adding(Self(coefficient: other.coefficient, exponent: other.exponent,
                                 isNegative: !other.isZero && !other.isNegative, isCompact: other.isCompact), mode: mode)
        // QUIRK: the SDK reports loss of precision from alignment for addition
        // but reports success for the corresponding subtraction (DecimalABI.m).
        return (result.value, result.error == .lossOfPrecision ? .success : result.error)
    }

    /// Multiplies two values.
    public func multiplying(_ other: Self) -> (value: Self, error: DecimalCalculation) {
        guard !isNaN, !other.isNaN else { return (.notANumber, .overflow) }
        if isZero || other.isZero { return (.zero, .success) }
        var power = Int(exponent) + Int(other.exponent)
        // QUIRK: macOS 27.0.1 multiplies 1e-128 by 0.1 with a wrapping exponent.
        // The public C arithmetic fixture verifies the observed result.
        if power < -128 { power = Int(Int8(truncatingIfNeeded: power)) }
        return Self.fit(DecimalDigits(coefficient) * DecimalDigits(other.coefficient), exponent: power, negative: isNegative != other.isNegative)
    }

    /// Divides this value by another, retaining the representable quotient digits.
    public func dividing(_ other: Self) -> (value: Self, error: DecimalCalculation) {
        guard !isNaN, !other.isNaN else { return (.notANumber, .overflow) }
        guard !other.isZero else { return (.notANumber, .divideByZero) }
        if isZero { return (.zero, .success) }
        let divisor = DecimalDigits(other.coefficient)
        var (quotient, remainder) = DecimalDigits(coefficient).divided(by: divisor)
        var power = Int(exponent) - Int(other.exponent)
        // QUIRK: the SDK first reserves 38 places for the quotient. The
        // exponent check occurs before compaction even for exact divisions.
        // Observed with 1e-91 / 1 and 1e-90 / 1 on macOS 27.0.1.
        guard power >= -90 else { return (.notANumber, .underflow) }
        // The public decimal division retains up to 38 fractional digits of
        // the unscaled coefficient quotient before fitting the binary mantissa.
        for _ in 0..<38 {
            if remainder.isZero { break }
            let step = remainder.shifted(1).divided(by: divisor)
            let next = quotient.shifted(1) + step.quotient
            guard next.integer != nil else { break }
            quotient = next
            remainder = step.remainder
            power -= 1
        }
        return Self.fit(quotient, exponent: power, negative: isNegative != other.isNegative)
    }

    /// Raises a decimal value to a nonnegative integral power.
    public func raised(to power: UInt) -> (value: Self, error: DecimalCalculation) {
        if isNaN { return (.notANumber, .overflow) }
        var result = Self.one, base = self, remaining = power
        while remaining != 0 {
            if remaining & 1 != 0 {
                let step = result.multiplying(base)
                guard step.error == .success else { return step }
                result = step.value
            }
            remaining >>= 1
            if remaining != 0 {
                let step = base.multiplying(base)
                guard step.error == .success else { return step }
                base = step.value
            }
        }
        return (result, .success)
    }

    /// Scales a decimal value by a power of ten without changing its coefficient.
    public func scaled(by power: Int) -> (value: Self, error: DecimalCalculation) {
        guard !isNaN else { return (.notANumber, .overflow) }
        if isZero { return (self, .success) }
        let exponent = Int(exponent) + power
        guard exponent <= 127 else { return (.notANumber, .overflow) }
        guard exponent >= -128 else { return (.notANumber, .underflow) }
        return (Self(coefficient: coefficient, exponent: Int8(exponent), isNegative: isNegative, isCompact: isCompact), .success)
    }

    /// Rounds to the specified number of decimal places.
    public func rounded(scale: Int, mode: DecimalRounding) -> Self {
        guard !isNaN, !isZero, scale != Int(Int16.max) else { return self }
        guard scale > Int.min else { return .zero }
        let power = -scale
        guard power > Int(exponent) else { return self }
        let count = power > Int.max - 128 ? Int.max : power - Int(exponent)
        let rounded = DecimalDigits(coefficient).dropping(count, negative: isNegative, mode: mode).0
        if rounded.isZero { return .zero }
        return Self.fit(rounded, exponent: power, negative: isNegative).value
    }

    /// Aligns the exponents of two decimals, preserving their values where possible.
    public func normalized(with other: Self, mode: DecimalRounding) -> (left: Self, right: Self, error: DecimalCalculation) {
        guard !isNaN, !other.isNaN else { return (self, other, .overflow) }
        if exponent == other.exponent { return (self, other, .success) }
        if exponent < other.exponent {
            let inverted = other.normalized(with: self, mode: mode)
            return (inverted.right, inverted.left, inverted.error)
        }
        let difference = Int(exponent) - Int(other.exponent)
        if let value = DecimalDigits(coefficient).shifted(difference).integer {
            return (Self(coefficient: value, exponent: other.exponent, isNegative: isNegative, isCompact: false), other, .success)
        }
        let magnitude = DecimalDigits(other.coefficient)
        let discarded = magnitude.digits.suffix(min(difference, magnitude.digits.count))
        // The SDK truncates the smaller coefficient during lossy alignment,
        // including when the caller supplies a directed rounding mode.
        let value = DecimalDigits(Array(magnitude.digits.dropLast(min(difference, magnitude.digits.count)))).integer ?? 0
        let lost = discarded.contains(where: { $0 != 0 })
        return (self, Self(coefficient: value, exponent: exponent, isNegative: value != 0 && other.isNegative, isCompact: false), lost ? .lossOfPrecision : .success)
    }
}
