import CarbonCorePrivate
import Darwin

// fp.h's decimal records, extended numbers, interest and random numbers.

/// A program's `decform`: a style byte, an unused one, and how many digits.
private func style(_ form: UnsafeRawPointer) -> DecimalStyle {
    let digits = Int(form.loadUnaligned(fromByteOffset: 2, as: Int16.self))
    return form.load(as: UInt8.self) == 1 ? .fixed(digits: digits) : .floating(digits: digits)
}

/// A program's `decimal`: a sign byte, an unused one, a 16-bit exponent, the count of digits and the digits.
private enum DecimalLayout {
    static let exponent = 2, length = 4, digits = 5
}

private func read(_ record: UnsafeRawPointer) -> DecimalRecord {
    let count = min(Int(record.load(fromByteOffset: DecimalLayout.length, as: UInt8.self)), DecimalRecord.maximumDigits)
    return DecimalRecord(isNegative: record.load(as: UInt8.self) != 0,
                         exponent: Int(record.loadUnaligned(fromByteOffset: DecimalLayout.exponent, as: Int16.self)),
                         digits: Array(UnsafeRawBufferPointer(start: record + DecimalLayout.digits, count: count)))
}

private func write(_ number: DecimalRecord, to record: UnsafeMutableRawPointer) {
    record.storeBytes(of: number.isNegative ? 1 : 0, as: UInt8.self)
    record.storeBytes(of: Int16(clamping: number.exponent), toByteOffset: DecimalLayout.exponent, as: Int16.self)
    record.storeBytes(of: UInt8(number.digits.count), toByteOffset: DecimalLayout.length, as: UInt8.self)
    number.digits.withUnsafeBytes { (record + DecimalLayout.digits).copyMemory(from: $0.baseAddress!, byteCount: $0.count) }
}

/// The value of an ordinary annuity: what a payment of 1 at the end of each period is worth at the start.
@_cdecl("annuity")
public func annuity(_ rate: Double, _ periods: Double) -> Double { Finance.annuity(rate: rate, periods: periods) }

/// What 1 grows to at a rate of interest for each period.
@_cdecl("compound")
public func compound(_ rate: Double, _ periods: Double) -> Double { Finance.compound(rate: rate, periods: periods) }

/// The next number of the pseudorandom sequence, which also becomes the seed.
@_cdecl("randomx")
public func randomx(_ seed: UnsafeMutablePointer<Double>) -> Double {
    seed.pointee = Finance.random(after: seed.pointee)
    return seed.pointee
}

/// How two numbers compare: GREATERTHAN, LESSTHAN, EQUALTO or UNORDERED.
private func order<Number: FloatingPoint>(_ x: Number, _ y: Number) -> Int16 { x > y ? 0 : x < y ? 1 : x == y ? 2 : 3 }

/// Compares two doubles.
@_cdecl("relation")
public func relation(_ x: Double, _ y: Double) -> Int16 { order(x, y) }

/// Compares two long doubles.
@_cdecl("relationl")
public func relationl(_ x: CLongDouble, _ y: CLongDouble) -> Int16 { order(x, y) }

/// A double as decimal digits.
@_cdecl("num2dec")
public func num2dec(_ form: UnsafeRawPointer, _ value: Double, _ record: UnsafeMutableRawPointer) {
    write(DecimalRecord(value, style: style(form)), to: record)
}

/// A long double as decimal digits, with a double's precision.
@_cdecl("num2decl")
public func num2decl(_ form: UnsafeRawPointer, _ value: CLongDouble, _ record: UnsafeMutableRawPointer) {
    write(DecimalRecord(Double(value), style: style(form)), to: record)
}

/// The double that decimal digits stand for.
@_cdecl("dec2num")
public func dec2num(_ record: UnsafeRawPointer) -> Double { read(record).value }

/// The long double that decimal digits stand for, with a double's precision.
@_cdecl("dec2numl")
public func dec2numl(_ record: UnsafeRawPointer) -> CLongDouble { CLongDouble(read(record).value) }

/// The float that decimal digits stand for.
@_cdecl("dec2f")
public func dec2f(_ record: UnsafeRawPointer) -> Float { Float(read(record).value) }

/// The short nearest to decimal digits, the smallest one where none is near.
@_cdecl("dec2s")
public func dec2s(_ record: UnsafeRawPointer) -> Int16 { Int16(read(record).integer(in: -32768 ... 32767) ?? -32768) }

/// The 32-bit integer nearest to decimal digits, the smallest one where none is near.
// QUIRK: an infinity and a NaN give 2147483648, which is not a 32-bit integer. Observed on macOS 27.0, pinned by
// TestNumbers in Tests/main.m.
@_cdecl("dec2l")
public func dec2l(_ record: UnsafeRawPointer) -> Int {
    let number = read(record)
    guard number.isFinite else { return 2_147_483_648 }
    return Int(number.integer(in: Int64(Int32.min) ... Int64(Int32.max)) ?? Int64(Int32.min))
}

/// Decimal digits as a C string of at most 80 bytes.
@_cdecl("dec2str")
public func dec2str(_ form: UnsafeRawPointer, _ record: UnsafeRawPointer, _ text: UnsafeMutablePointer<UInt8>) {
    let characters = read(record).text(style: style(form)) + [0]
    text.update(from: characters, count: characters.count)
}

/// Reads decimal digits from a C string at an index, which moves past them. The last result says whether the string could
/// go on to be a longer number.
@_cdecl("str2dec")
public func str2dec(_ text: UnsafePointer<CChar>, _ index: UnsafeMutablePointer<Int16>, _ record: UnsafeMutableRawPointer, _ isPrefix: UnsafeMutablePointer<Int16>) {
    let start = Int(index.pointee)
    let characters = UnsafeBufferPointer(start: text + start, count: strlen(text + start)).map { UInt8(bitPattern: $0) }
    let scan = DecimalRecord.scan(characters)
    write(scan.number, to: record)
    index.pointee = Int16(truncatingIfNeeded: start + scan.end)
    isPrefix.pointee = scan.isPrefix ? 1 : 0
}

/// A double as an 80-bit extended number.
@_cdecl("dtox80")
public func dtox80(_ value: UnsafePointer<Double>, _ extended: UnsafeMutablePointer<UInt8>) {
    extended.update(from: ExtendedNumber(value.pointee).bytes, count: 10)
}

/// An 80-bit extended number as the nearest double.
@_cdecl("x80tod")
public func x80tod(_ extended: UnsafePointer<UInt8>) -> Double {
    ExtendedNumber(bytes: Array(UnsafeBufferPointer(start: extended, count: 10))).value
}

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
