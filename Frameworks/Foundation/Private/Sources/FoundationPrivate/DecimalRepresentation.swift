/// The fixed-size components of an Objective-C decimal number.
public struct DecimalRepresentation: Equatable, Sendable {
    /// The base-10 exponent.
    public let exponent: Int8
    /// The nonzero mantissa words ordered from least significant to most significant.
    public let mantissa: [UInt16]
    /// Whether the numeric value is negative.
    public let isNegative: Bool
    /// Whether redundant trailing decimal zeros have been removed.
    public let isCompact: Bool

    /// An invalid decimal.
    public static let notANumber = Self(exponent: 0, mantissa: [], isNegative: true, isCompact: false)

    /// Represents a number using its decimal text and up to 128 bits of mantissa.
    public init(_ number: NumberValue) {
        guard number.double.isFinite else { self = .notANumber; return }
        var text = number.description
        let negative = text.hasPrefix("-")
        if negative { text.removeFirst() }
        let parts = text.split(separator: "e", omittingEmptySubsequences: false)
        guard parts.count <= 2 else { self = .notANumber; return }
        let digits = parts[0].split(separator: ".", omittingEmptySubsequences: false)
        guard digits.count <= 2, let value = UInt128(digits.joined()) else { self = .notANumber; return }
        var mantissa = value
        var exponent = (parts.count == 2 ? Int(parts[1]) : 0) ?? 0
        if digits.count == 2 { exponent -= digits[1].count }
        if mantissa == 0 {
            self.init(exponent: 0, mantissa: [], isNegative: false, isCompact: true)
            return
        }
        while mantissa % 10 == 0 && exponent < Int(Int8.max) {
            mantissa /= 10
            exponent += 1
        }
        while exponent > Int(Int8.max) {
            let (product, overflow) = mantissa.multipliedReportingOverflow(by: 10)
            guard !overflow else { self = .notANumber; return }
            mantissa = product
            exponent -= 1
        }
        guard let compactExponent = Int8(exactly: exponent) else { self = .notANumber; return }
        var words: [UInt16] = []
        while mantissa != 0 {
            words.append(UInt16(truncatingIfNeeded: mantissa))
            mantissa >>= 16
        }
        self.init(exponent: compactExponent, mantissa: words, isNegative: negative, isCompact: true)
    }

    private init(exponent: Int8, mantissa: [UInt16], isNegative: Bool, isCompact: Bool) {
        self.exponent = exponent
        self.mantissa = mantissa
        self.isNegative = isNegative
        self.isCompact = isCompact
    }
}
