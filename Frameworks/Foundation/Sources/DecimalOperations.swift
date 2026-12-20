import FoundationPrivate
import ObjectiveC

/// Reads the decimal struct using the shared representation.
func decodedDecimal(_ value: NSDecimal) -> DecimalValue {
    var value = value
    return withUnsafeBytes(of: &value) { DecimalValue(bytes: $0.baseAddress!) }
}

/// Writes a decimal value to the SDK-compatible C struct.
func decimalStruct(_ value: DecimalValue) -> NSDecimal {
    var result = NSDecimal()
    withUnsafeMutableBytes(of: &result) { value.store(to: $0.baseAddress!) }
    return result
}

private func roundingMode(_ raw: UInt) -> DecimalRounding { DecimalRounding(rawValue: raw) ?? .plain }

private func binaryCalculation(_ result: UnsafeMutablePointer<NSDecimal>?, _ lhs: UnsafePointer<NSDecimal>?,
                               _ rhs: UnsafePointer<NSDecimal>?,
                               operation: (DecimalValue, DecimalValue) -> (value: DecimalValue, error: DecimalCalculation)) -> UInt {
    guard let result, let lhs, let rhs else { return DecimalCalculation.overflow.rawValue }
    let calculated = operation(decodedDecimal(lhs.pointee), decodedDecimal(rhs.pointee))
    result.pointee = decimalStruct(calculated.value)
    return calculated.error.rawValue
}

/// Copies the decimal C representation, including its reserved bits.
@c(NSDecimalCopy)
public func copyDecimal(_ destination: UnsafeMutablePointer<NSDecimal>?, _ source: UnsafePointer<NSDecimal>?) {
    guard let destination, let source else { return }
    destination.pointee = source.pointee
}

/// Compacts the supplied decimal.
@c(NSDecimalCompact)
public func compactDecimal(_ value: UnsafeMutablePointer<NSDecimal>?) {
    guard let value else { return }
    value.pointee = decimalStruct(decodedDecimal(value.pointee).compacted())
}

/// Compares two numeric values.
@c(NSDecimalCompare)
public func compareDecimals(_ lhs: UnsafePointer<NSDecimal>?, _ rhs: UnsafePointer<NSDecimal>?) -> Int {
    guard let lhs, let rhs else { return 0 }
    return decodedDecimal(lhs.pointee).compare(decodedDecimal(rhs.pointee))
}

/// Rounds to the requested scale.
@c(NSDecimalRound)
public func roundDecimal(_ result: UnsafeMutablePointer<NSDecimal>?, _ value: UnsafePointer<NSDecimal>?, _ scale: Int, _ mode: UInt) {
    guard let result, let value else { return }
    result.pointee = decimalStruct(decodedDecimal(value.pointee).rounded(scale: scale, mode: roundingMode(mode)))
}

/// Aligns two decimals to a common exponent.
@c(NSDecimalNormalize)
public func normalizeDecimals(_ lhs: UnsafeMutablePointer<NSDecimal>?, _ rhs: UnsafeMutablePointer<NSDecimal>?, _ mode: UInt) -> UInt {
    guard let lhs, let rhs else { return DecimalCalculation.overflow.rawValue }
    let normalized = decodedDecimal(lhs.pointee).normalized(with: decodedDecimal(rhs.pointee), mode: roundingMode(mode))
    lhs.pointee = decimalStruct(normalized.left)
    rhs.pointee = decimalStruct(normalized.right)
    return normalized.error.rawValue
}

/// Adds two supported decimal operands.
@c(NSDecimalAdd)
public func addDecimals(_ result: UnsafeMutablePointer<NSDecimal>?, _ lhs: UnsafePointer<NSDecimal>?, _ rhs: UnsafePointer<NSDecimal>?, _ mode: UInt) -> UInt {
    binaryCalculation(result, lhs, rhs) { $0.adding($1, mode: roundingMode(mode)) }
}

/// Subtracts a decimal operand from another.
@c(NSDecimalSubtract)
public func subtractDecimals(_ result: UnsafeMutablePointer<NSDecimal>?, _ lhs: UnsafePointer<NSDecimal>?, _ rhs: UnsafePointer<NSDecimal>?, _ mode: UInt) -> UInt {
    binaryCalculation(result, lhs, rhs) { $0.subtracting($1, mode: roundingMode(mode)) }
}

/// Multiplies two decimal operands.
@c(NSDecimalMultiply)
public func multiplyDecimals(_ result: UnsafeMutablePointer<NSDecimal>?, _ lhs: UnsafePointer<NSDecimal>?, _ rhs: UnsafePointer<NSDecimal>?, _ mode: UInt) -> UInt {
    binaryCalculation(result, lhs, rhs) { $0.multiplying($1) }
}

/// Divides two decimal operands.
@c(NSDecimalDivide)
public func divideDecimals(_ result: UnsafeMutablePointer<NSDecimal>?, _ lhs: UnsafePointer<NSDecimal>?, _ rhs: UnsafePointer<NSDecimal>?, _ mode: UInt) -> UInt {
    binaryCalculation(result, lhs, rhs) { $0.dividing($1) }
}

/// Raises a decimal to a given integral power.
@c(NSDecimalPower)
public func powerDecimal(_ result: UnsafeMutablePointer<NSDecimal>?, _ number: UnsafePointer<NSDecimal>?, _ power: UInt, _ mode: UInt) -> UInt {
    guard let result, let number else { return DecimalCalculation.overflow.rawValue }
    let calculated = decodedDecimal(number.pointee).raised(to: power)
    result.pointee = decimalStruct(calculated.value)
    return calculated.error.rawValue
}

/// Multiplies a decimal by a power of ten.
@c(NSDecimalMultiplyByPowerOf10)
public func scaleDecimal(_ result: UnsafeMutablePointer<NSDecimal>?, _ number: UnsafePointer<NSDecimal>?, _ power: Int16, _ mode: UInt) -> UInt {
    guard let result, let number else { return DecimalCalculation.overflow.rawValue }
    let calculated = decodedDecimal(number.pointee).scaled(by: Int(power))
    result.pointee = decimalStruct(calculated.value)
    return calculated.error.rawValue
}

private func localeObject(_ locale: UnsafeMutableRawPointer, selector: String, argument: UnsafeMutableRawPointer? = nil) -> UnsafeMutableRawPointer? {
    let name = sel_registerName(selector)
    let object = Unmanaged<AnyObject>.fromOpaque(locale).takeUnretainedValue()
    guard let type = object_getClass(object), let method = class_getInstanceMethod(type, name) else { return nil }
    if let argument {
        typealias Send = @convention(c) (UnsafeMutableRawPointer, Selector, UnsafeMutableRawPointer) -> UnsafeMutableRawPointer?
        return unsafeBitCast(method_getImplementation(method), to: Send.self)(locale, name, argument)
    }
    typealias Send = @convention(c) (UnsafeMutableRawPointer, Selector) -> UnsafeMutableRawPointer?
    return unsafeBitCast(method_getImplementation(method), to: Send.self)(locale, name)
}

func decimalSeparator(_ locale: UnsafeMutableRawPointer?) -> String {
    guard let locale else { return "." }
    if let value = localeObject(locale, selector: "decimalSeparator") {
        let string = readNSString(value)
        if !string.isEmpty { return string }
    }
    for key in ["kCFLocaleDecimalSeparatorKey", "NSDecimalSeparator"] {
        if let argument = makeNSString(key), let value = localeObject(locale, selector: "objectForKey:", argument: argument) {
            let string = readNSString(value)
            if !string.isEmpty { return string }
        }
    }
    return "."
}

/// Returns an autoreleased string showing the supplied decimal.
@c(NSDecimalString)
public func decimalString(_ value: UnsafePointer<NSDecimal>?, _ locale: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? {
    guard let value else { return nil }
    return makeNSString(decodedDecimal(value.pointee).string(separator: decimalSeparator(locale)))
}
