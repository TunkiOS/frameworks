import CarbonCorePrivate
import Darwin

// fp.h's functions of long doubles, whose form depends on the machine.

/// Compares two long doubles.
@_cdecl("relationl")
public func relationl(_ x: CLongDouble, _ y: CLongDouble) -> Int16 { numberOrder(x, y) }

/// A long double as decimal digits, with a double's precision.
@_cdecl("num2decl")
public func num2decl(_ form: UnsafeRawPointer, _ value: CLongDouble, _ record: UnsafeMutableRawPointer) {
    writeDecimal(DecimalRecord(Double(value), style: decimalStyle(form)), to: record)
}

/// The long double that decimal digits stand for, with a double's precision.
@_cdecl("dec2numl")
public func dec2numl(_ record: UnsafeRawPointer) -> CLongDouble { CLongDouble(readDecimal(record).value) }

/// A long double as an 80-bit extended number.
@_cdecl("ldtox80")
public func ldtox80(_ value: UnsafePointer<CLongDouble>, _ extended: UnsafeMutablePointer<UInt8>) {
    #if arch(x86_64)
    let number = ExtendedNumber(signAndExponent: UInt16(value.pointee.sign == .minus ? 0x8000 : 0) | UInt16(value.pointee.exponentBitPattern),
                                significand: value.pointee.significandBitPattern | (value.pointee.isNormal ? 1 << 63 : 0))
    #else
    let number = ExtendedNumber(value.pointee)
    #endif
    extended.update(from: number.bytes, count: 10)
}

/// An 80-bit extended number as a long double.
@_cdecl("x80told")
public func x80told(_ extended: UnsafePointer<UInt8>, _ value: UnsafeMutablePointer<CLongDouble>) {
    let number = ExtendedNumber(bytes: Array(UnsafeBufferPointer(start: extended, count: 10)))
    #if arch(x86_64)
    let isUsual = number.significand >> 63 == 1 && number.signAndExponent & 0x7FFF != 0x7FFF
    value.pointee = isUsual ? Float80(sign: number.signAndExponent & 0x8000 != 0 ? .minus : .plus, exponentBitPattern: UInt(number.signAndExponent & 0x7FFF),
                                      significandBitPattern: number.significand & (1 << 63 - 1)) : Float80(number.value)
    #else
    value.pointee = number.value
    #endif
}
