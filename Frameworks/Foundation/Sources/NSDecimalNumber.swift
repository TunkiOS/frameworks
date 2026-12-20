import FoundationPrivate
import ObjectiveC

private final class DecimalNumberStorage {
    var value = DecimalValue.zero
}

private func integerDecimal(_ value: UInt64, negative: Bool = false) -> DecimalValue {
    DecimalValue(coefficient: UInt128(value), isNegative: value != 0 && negative).compacted()
}

private func wholeNumberBits(_ value: DecimalValue) -> UInt64 {
    var coefficient = value.coefficient
    let exponent = Int(value.exponent)
    if exponent < 0 {
        for _ in 0..<(-exponent) { coefficient /= 10 }
    }
    var bits = UInt64(truncatingIfNeeded: coefficient)
    if exponent > 0 { for _ in 0..<exponent { bits = bits &* 10 } }
    return value.isNegative ? 0 &- bits : bits
}

@objc @implementation
extension NSDecimalNumber {
    @nonobjc private let decimalStorage = DecimalNumberStorage()
    @nonobjc private final var value: DecimalValue { decimalStorage.value }

    @nonobjc private final func setDecimal(_ value: DecimalValue) {
        decimalStorage.value = value
        assign(NumberValue(.double(value.double)))
    }

    @objc override init() { super.init(); setDecimal(.zero) }

    @objc(initWithDecimal:)
    init(decimal: NSDecimal) { super.init(); setDecimal(decodedDecimal(decimal)) }

    @objc(initWithMantissa:exponent:isNegative:)
    convenience init(mantissa: UInt64, exponent: Int16, isNegative: Bool) {
        self.init(decimal: decimalStruct(DecimalValue(mantissa: mantissa, exponent: Int(exponent), isNegative: isNegative)))
    }

    @objc(initWithChar:) override init(char: Int8) { super.init(); setDecimal(integerDecimal(UInt64(char.magnitude), negative: char < 0)) }
    @objc(initWithUnsignedChar:) override init(unsignedChar: UInt8) { super.init(); setDecimal(integerDecimal(UInt64(unsignedChar))) }
    @objc(initWithShort:) override init(short: Int16) { super.init(); setDecimal(integerDecimal(UInt64(short.magnitude), negative: short < 0)) }
    @objc(initWithUnsignedShort:) override init(unsignedShort: UInt16) { super.init(); setDecimal(integerDecimal(UInt64(unsignedShort))) }
    @objc(initWithInt:) override init(int: Int32) { super.init(); setDecimal(integerDecimal(UInt64(int.magnitude), negative: int < 0)) }
    @objc(initWithUnsignedInt:) override init(unsignedInt: UInt32) { super.init(); setDecimal(integerDecimal(UInt64(unsignedInt))) }
    @objc(initWithLong:) override init(long: Int) { super.init(); setDecimal(integerDecimal(UInt64(long.magnitude), negative: long < 0)) }
    @objc(initWithUnsignedLong:) override init(unsignedLong: UInt) { super.init(); setDecimal(integerDecimal(UInt64(unsignedLong))) }
    @objc(initWithLongLong:) override init(longLong: Int64) { super.init(); setDecimal(integerDecimal(longLong.magnitude, negative: longLong < 0)) }
    @objc(initWithUnsignedLongLong:) override init(unsignedLongLong: UInt64) { super.init(); setDecimal(integerDecimal(unsignedLongLong)) }
    @objc(initWithFloat:) override init(float: Float) { super.init(); setDecimal(DecimalValue(binaryDouble: Double(float))) }
    @objc(initWithDouble:) override init(double: Double) { super.init(); setDecimal(DecimalValue(binaryDouble: double)) }
    @objc(initWithBool:) override init(bool: Bool) { super.init(); setDecimal(bool ? .one : .zero) }
    @objc(initWithInteger:) override init(integer: Int) { super.init(); setDecimal(integerDecimal(UInt64(integer.magnitude), negative: integer < 0)) }
    @objc(initWithUnsignedInteger:) override init(unsignedInteger: UInt) { super.init(); setDecimal(integerDecimal(UInt64(unsignedInteger))) }

    /// Decimal archives contain only bounded scalar fields and coefficient bytes.
    @objc public override class var supportsSecureCoding: Bool { true }

    /// Decodes the coefficient words and flags used by keyed decimal archives.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        let archive = ObjectiveCCoding(object: coder)
        guard let bytes = archive.rawBytes(forKey: "NS.mantissa"), bytes.count == 16,
              let exponent = archive.signedInteger(forKey: "NS.exponent").flatMap(Int8.init(exactly:)),
              let length = archive.integer(forKey: "NS.length"), length <= 8 else { return nil }
        let bigEndian = archive.integer(forKey: "NS.mantissa.bo") == 2
        var coefficient: UInt128 = 0
        for index in 0..<Int(length) {
            let first = UInt16(bytes[index * 2]), second = UInt16(bytes[index * 2 + 1])
            let word = bigEndian ? first << 8 | second : second << 8 | first
            coefficient |= UInt128(word) << (index * 16)
        }
        setDecimal(DecimalValue(coefficient: coefficient, exponent: exponent, isNegative: archive.bool(forKey: "NS.negative"),
                                isCompact: archive.bool(forKey: "NS.compact")))
    }

    /// Encodes the decimal coefficient and exponent using the SDK's observed keyed fields.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        let archive = ObjectiveCCoding(object: coder)
        archive.encodeSignedInteger(Int(value.exponent), forKey: "NS.exponent")
        archive.encode(UInt((128 - value.coefficient.leadingZeroBitCount + 15) / 16), forKey: "NS.length")
        archive.encodeBool(value.isNegative, forKey: "NS.negative")
        archive.encodeBool(value.isCompact, forKey: "NS.compact")
        archive.encode(1, forKey: "NS.mantissa.bo")
        let bytes = (0..<16).map { UInt8(truncatingIfNeeded: value.coefficient >> ($0 * 8)) }
        archive.encodeRawBytes(bytes, forKey: "NS.mantissa")
    }

    /// Initializes the value from an Objective-C string at the string boundary.
    @objc(_initializeDecimalString:locale:)
    private func initializeDecimalString(_ text: AnyObject?, locale: AnyObject?) {
        let text = text.map { readNSString(Unmanaged.passUnretained($0).toOpaque()) } ?? ""
        let separator = decimalSeparator(locale.map { Unmanaged.passUnretained($0).toOpaque() })
        setDecimal(DecimalValue(string: text, separator: separator))
    }

    @objc(_decimalStringObjectWithLocale:)
    private func decimalStringObject(locale: AnyObject?) -> AnyObject? {
        let separator = decimalSeparator(locale.map { Unmanaged.passUnretained($0).toOpaque() })
        return makeNSString(value.string(separator: separator)).map { Unmanaged<AnyObject>.fromOpaque($0).takeUnretainedValue() }
    }

    @objc public override var doubleValue: Double { value.double }
    @objc public override var floatValue: Float { Float(value.double) }
    @objc public override var decimalValue: NSDecimal { decimalStruct(value) }
    @objc public override var boolValue: Bool { !value.isZero && !value.isNaN }
    @objc public override var longLongValue: Int64 { Int64(bitPattern: wholeNumberBits(value)) }
    @objc public override var unsignedLongLongValue: UInt64 { wholeNumberBits(value) }
    @objc public override var longValue: Int { Int(truncatingIfNeeded: longLongValue) }
    @objc public override var unsignedLongValue: UInt { UInt(truncatingIfNeeded: unsignedLongLongValue) }
    @objc public override var integerValue: Int { longValue }
    @objc public override var unsignedIntegerValue: UInt { unsignedLongValue }
    @objc public override var intValue: Int32 {
        let number = value.double
        return number.isNaN ? 0 : number >= Double(Int32.max) ? .max : number <= Double(Int32.min) ? .min : Int32(number)
    }
    @objc public override var unsignedIntValue: UInt32 {
        let number = value.double
        return number.isNaN || number <= 0 ? 0 : number >= Double(UInt32.max) ? .max : UInt32(number)
    }
    @objc public override var shortValue: Int16 { Int16(truncatingIfNeeded: intValue) }
    @objc public override var unsignedShortValue: UInt16 { UInt16(truncatingIfNeeded: intValue) }
    @objc public override var charValue: Int8 { Int8(truncatingIfNeeded: intValue) }
    @objc public override var unsignedCharValue: UInt8 { UInt8(truncatingIfNeeded: intValue) }

    @objc(compare:) public override func compare(_ other: NSNumber) -> NSComparisonResult {
        NSComparisonResult(rawValue: value.compare(decodedDecimal(other.decimalValue)))!
    }

    @objc public override var hash: Int { NumberValue(.double(value.double)).hashValue }

    @nonobjc private static func make(_ value: DecimalValue) -> NSDecimalNumber { NSDecimalNumber(decimal: decimalStruct(value)) }

    private enum Constants {
        static let zero = make(.zero)
        static let one = make(.one)
        static let nan = make(.notANumber)
        static let maximum = make(DecimalValue(coefficient: .max, exponent: 127, isCompact: true))
        static let minimum = make(DecimalValue(coefficient: .max, exponent: 127, isNegative: true, isCompact: true))
    }

    @objc class var zero: NSDecimalNumber { Constants.zero }
    @objc class var one: NSDecimalNumber { Constants.one }
    @objc(notANumber) class var notA: NSDecimalNumber { Constants.nan }
    @objc(maximumDecimalNumber) class var maximum: NSDecimalNumber { Constants.maximum }
    @objc(minimumDecimalNumber) class var minimum: NSDecimalNumber { Constants.minimum }

    @objc class var defaultBehavior: any NSDecimalNumberBehaviors {
        get { DecimalThreadBehavior.current ?? DecimalHandlerDefaults.shared }
        set { DecimalThreadBehavior.set(newValue) }
    }

    @nonobjc private final func calculate(_ selector: String, _ other: NSDecimalNumber?, _ behavior: (any NSDecimalNumberBehaviors)?,
                                   _ operation: (DecimalValue, DecimalRounding) -> (value: DecimalValue, error: DecimalCalculation)) -> NSDecimalNumber {
        let behavior = behavior ?? NSDecimalNumber.defaultBehavior
        let mode = DecimalRounding(rawValue: behavior.roundingMode().rawValue) ?? .plain
        let result = operation(value, mode)
        if result.error != .success,
           let replacement = behavior.exceptionDuringOperation(sel_registerName(selector), error: NSCalculationError(rawValue: result.error.rawValue)!, leftOperand: self, rightOperand: other) {
            return replacement
        }
        return Self.make(result.value.rounded(scale: Int(behavior.scale()), mode: mode))
    }

    @objc(decimalNumberByAdding:) func adding(_ other: NSDecimalNumber) -> NSDecimalNumber { adding(other, withBehavior: nil) }
    @objc(decimalNumberByAdding:withBehavior:) func adding(_ other: NSDecimalNumber, withBehavior behavior: (any NSDecimalNumberBehaviors)?) -> NSDecimalNumber {
        calculate("decimalNumberByAdding:withBehavior:", other, behavior) { $0.adding(decodedDecimal(other.decimalValue), mode: $1) }
    }
    @objc(decimalNumberBySubtracting:) func subtracting(_ other: NSDecimalNumber) -> NSDecimalNumber { subtracting(other, withBehavior: nil) }
    @objc(decimalNumberBySubtracting:withBehavior:) func subtracting(_ other: NSDecimalNumber, withBehavior behavior: (any NSDecimalNumberBehaviors)?) -> NSDecimalNumber {
        calculate("decimalNumberBySubtracting:withBehavior:", other, behavior) { $0.subtracting(decodedDecimal(other.decimalValue), mode: $1) }
    }
    @objc(decimalNumberByMultiplyingBy:) func multiplying(by other: NSDecimalNumber) -> NSDecimalNumber { multiplying(by: other, withBehavior: nil) }
    @objc(decimalNumberByMultiplyingBy:withBehavior:) func multiplying(by other: NSDecimalNumber, withBehavior behavior: (any NSDecimalNumberBehaviors)?) -> NSDecimalNumber {
        calculate("decimalNumberByMultiplyingBy:withBehavior:", other, behavior) { value, _ in value.multiplying(decodedDecimal(other.decimalValue)) }
    }
    @objc(decimalNumberByDividingBy:) func dividing(by other: NSDecimalNumber) -> NSDecimalNumber { dividing(by: other, withBehavior: nil) }
    @objc(decimalNumberByDividingBy:withBehavior:) func dividing(by other: NSDecimalNumber, withBehavior behavior: (any NSDecimalNumberBehaviors)?) -> NSDecimalNumber {
        calculate("decimalNumberByDividingBy:withBehavior:", other, behavior) { value, _ in value.dividing(decodedDecimal(other.decimalValue)) }
    }
    @objc(decimalNumberByRaisingToPower:) func raising(toPower power: UInt) -> NSDecimalNumber { raising(toPower: power, withBehavior: nil) }
    @objc(decimalNumberByRaisingToPower:withBehavior:) func raising(toPower power: UInt, withBehavior behavior: (any NSDecimalNumberBehaviors)?) -> NSDecimalNumber {
        calculate("decimalNumberByRaisingToPower:withBehavior:", nil, behavior) { value, _ in value.raised(to: power) }
    }
    @objc(decimalNumberByMultiplyingByPowerOf10:) func multiplying(byPowerOf10 power: Int16) -> NSDecimalNumber { multiplying(byPowerOf10: power, withBehavior: nil) }
    @objc(decimalNumberByMultiplyingByPowerOf10:withBehavior:) func multiplying(byPowerOf10 power: Int16, withBehavior behavior: (any NSDecimalNumberBehaviors)?) -> NSDecimalNumber {
        calculate("decimalNumberByMultiplyingByPowerOf10:withBehavior:", nil, behavior) { value, _ in value.scaled(by: Int(power)) }
    }
    @objc(decimalNumberByRoundingAccordingToBehavior:) func rounding(accordingToBehavior behavior: (any NSDecimalNumberBehaviors)?) -> NSDecimalNumber {
        calculate("decimalNumberByRoundingAccordingToBehavior:", nil, behavior) { value, _ in (value, .success) }
    }
}
