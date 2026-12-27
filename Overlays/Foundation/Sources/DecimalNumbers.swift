// The members of NSNumber and NSDecimalNumber that take or give a Decimal, over those of the C structure, which is
// another type to Swift. An SDK whose headers don't leave them to Swift has its own.

#if FOUNDATION_DECIMAL_REFINED
extension NSNumber {
    /// The number as a decimal.
    @nonobjc public var decimalValue: Decimal {
        let number = __decimalValue
        return Decimal(_exponent: number._exponent, _length: number._length, _isNegative: number._isNegative,
                       _isCompact: number._isCompact, _reserved: number._reserved, _mantissa: number._mantissa)
    }
}

extension NSDecimalNumber {
    /// Makes a number of a decimal.
    @nonobjc public convenience init(decimal: Decimal) {
        var number = NSDecimalNumber.zero.__decimalValue
        number._exponent = decimal._exponent
        number._length = decimal._length
        number._isNegative = decimal._isNegative
        number._isCompact = decimal._isCompact
        number._reserved = decimal._reserved
        number._mantissa = decimal._mantissa
        self.init(__decimal: number)
    }
}
#endif
