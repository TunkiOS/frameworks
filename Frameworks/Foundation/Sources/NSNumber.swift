import FoundationPrivate
import ObjectiveC
import Darwin

private final class NumericStorage {
    var value = NumberValue(.signed(0))
}

@objc @implementation
extension NSNumber {
    @nonobjc private let number = NumericStorage()

    @nonobjc private final func assign(_ value: NumberValue) {
        number.value = value
        if let boxed = value.boxed { assignBoxedValue(boxed) }
    }

    @objc override init() {
        super.init()
        assign(NumberValue(.signed(0)))
    }

    @objc(initWithChar:)
    init(char value: Int8) {
        super.init()
        assign(NumberValue(.signed(Int64(value)), encoding: "c"))
    }

    @objc(initWithUnsignedChar:)
    init(unsignedChar value: UInt8) {
        super.init()
        assign(NumberValue(.unsigned(UInt64(value)), encoding: "s"))
    }

    @objc(initWithShort:)
    init(short value: Int16) {
        super.init()
        assign(NumberValue(.signed(Int64(value)), encoding: "s"))
    }

    @objc(initWithUnsignedShort:)
    init(unsignedShort value: UInt16) {
        super.init()
        assign(NumberValue(.unsigned(UInt64(value)), encoding: "i"))
    }

    @objc(initWithInt:)
    init(int value: Int32) {
        super.init()
        assign(NumberValue(.signed(Int64(value)), encoding: "i"))
    }

    @objc(initWithUnsignedInt:)
    init(unsignedInt value: UInt32) {
        super.init()
        assign(NumberValue(.unsigned(UInt64(value)), encoding: "q"))
    }

    @objc(initWithLong:)
    init(long value: Int) {
        super.init()
        assign(NumberValue(.signed(Int64(value))))
    }

    @objc(initWithUnsignedLong:)
    init(unsignedLong value: UInt) {
        super.init()
        assign(NumberValue(.unsigned(UInt64(value))))
    }

    @objc(initWithLongLong:)
    init(longLong value: Int64) {
        super.init()
        assign(NumberValue(.signed(value)))
    }

    @objc(initWithUnsignedLongLong:)
    init(unsignedLongLong value: UInt64) {
        super.init()
        assign(NumberValue(.unsigned(value)))
    }

    @objc(initWithFloat:)
    init(float value: Float) {
        super.init()
        assign(NumberValue(.double(Double(value)), encoding: "f"))
    }

    @objc(initWithDouble:)
    init(double value: Double) {
        super.init()
        assign(NumberValue(.double(value)))
    }

    @objc(initWithBool:)
    init(bool value: Bool) {
        super.init()
        assign(NumberValue(.bool(value)))
    }

    @objc(initWithInteger:)
    init(integer value: Int) {
        super.init()
        assign(NumberValue(.signed(Int64(value))))
    }

    @objc(initWithUnsignedInteger:)
    init(unsignedInteger value: UInt) {
        super.init()
        assign(NumberValue(.unsigned(UInt64(value))))
    }

    @objc public override class var supportsSecureCoding: Bool { true }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        super.init()
        let archive = ObjectiveCCoding(object: coder)
        guard let bytes = archive.rawBytes(forKey: "NS.number.bytes"),
              let type = archive.rawBytes(forKey: "NS.number.type"),
              let boxed = BoxedValue(bytes: bytes, type: String(decoding: type, as: UTF8.self)),
              let value = NumberValue(boxed: boxed) else { return nil }
        assign(value)
    }

    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        guard let boxed = number.value.boxed else { return }
        let archive = ObjectiveCCoding(object: coder)
        archive.encodeRawBytes(boxed.bytes, forKey: "NS.number.bytes")
        archive.encodeRawBytes(Array(boxed.type.utf8), forKey: "NS.number.type")
    }

    @objc var charValue: Int8 { Int8(truncatingIfNeeded: number.value.int64) }
    @objc var unsignedCharValue: UInt8 { UInt8(truncatingIfNeeded: number.value.uint64) }
    @objc var shortValue: Int16 { Int16(truncatingIfNeeded: number.value.int64) }
    @objc var unsignedShortValue: UInt16 { UInt16(truncatingIfNeeded: number.value.uint64) }
    @objc var intValue: Int32 { Int32(truncatingIfNeeded: number.value.int64) }
    @objc var unsignedIntValue: UInt32 { UInt32(truncatingIfNeeded: number.value.uint64) }
    @objc var longValue: Int { Int(truncatingIfNeeded: number.value.int64) }
    @objc var unsignedLongValue: UInt { UInt(truncatingIfNeeded: number.value.uint64) }
    @objc var longLongValue: Int64 { number.value.int64 }
    @objc var unsignedLongLongValue: UInt64 { number.value.uint64 }
    @objc var floatValue: Float { Float(number.value.double) }
    @objc var doubleValue: Double { number.value.double }
    @objc var boolValue: Bool { number.value.bool }
    @objc var integerValue: Int { Int(truncatingIfNeeded: number.value.int64) }
    @objc var unsignedIntegerValue: UInt { UInt(truncatingIfNeeded: number.value.uint64) }

    @objc(compare:) func compare(_ otherNumber: NSNumber) -> NSComparisonResult {
        let type = String(cString: otherNumber.objCType)
        let other: NumberValue
        switch type {
        case "f", "d": other = NumberValue(.double(otherNumber.doubleValue), encoding: type)
        case "C", "S", "I", "L", "Q": other = NumberValue(.unsigned(otherNumber.unsignedLongLongValue), encoding: type)
        default: other = NumberValue(.signed(otherNumber.longLongValue), encoding: type)
        }
        return NSComparisonResult(rawValue: number.value.compare(other))!
    }
    @objc(isEqualToNumber:) func isEqual(to number: NSNumber) -> Bool { compare(number).rawValue == 0 }

    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSNumber else { return false }
        return isEqual(to: other)
    }
    @objc public override var hash: Int { number.value.hashValue }

    @objc(_numberStringObjectWithDecimalSeparator:) private func stringObject(decimalSeparator: AnyObject?) -> AnyObject? {
        var text = number.value.description
        if let decimalSeparator, let decimal = text.firstIndex(of: ".") {
            let separator = readNSString(Unmanaged.passUnretained(decimalSeparator).toOpaque())
            if !separator.isEmpty && separator != "." {
                text.replaceSubrange(decimal...decimal, with: separator)
            }
        }
        return makeNSString(text).map { Unmanaged<AnyObject>.fromOpaque($0).takeUnretainedValue() }
    }

}

@objc(NSDecimalNumberExtensions) @implementation
extension NSNumber {
    @objc var decimalValue: NSDecimal {
        let decimal = DecimalRepresentation(number.value)
        var result = NSDecimal()
        // NSDecimal stores its bitfields in a 32-bit word followed by eight
        // little-endian 16-bit mantissa words on the supported SDK targets.
        var flags = UInt32(UInt8(bitPattern: decimal.exponent))
        flags |= UInt32(decimal.mantissa.count) << 8
        if decimal.isNegative { flags |= 1 << 12 }
        if decimal.isCompact { flags |= 1 << 13 }
        withUnsafeMutableBytes(of: &result) { bytes in
            bytes.storeBytes(of: flags, as: UInt32.self)
            for (index, word) in decimal.mantissa.enumerated() {
                bytes.storeBytes(of: word, toByteOffset: 4 + index * 2, as: UInt16.self)
            }
        }
        return result
    }
}
