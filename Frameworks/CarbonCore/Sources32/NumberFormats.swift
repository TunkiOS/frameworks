// NumberFormatting.h's calls on formats for numbers in the 32-bit CarbonCore off Apple platforms, over CarbonCorePrivate's NumberFormat.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate

private typealias Format = NumberFormat

/// A program's table of the characters in numbers, or the Roman script's without one.
private func symbols(_ table: UnsafeRawPointer?) -> NumberParts { table.map(NumberParts.init) ?? .roman }

private func bytes(_ string: UnsafePointer<UInt8>?) -> [UInt8] { string.map { Array(UnsafeBufferPointer(start: $0 + 1, count: Int($0.pointee))) } ?? [] }

private func store(_ text: [UInt8], in string: UnsafeMutablePointer<UInt8>?) {
    guard let string else { return }
    let text = text.prefix(255)
    string.pointee = UInt8(text.count)
    for (index, byte) in text.enumerated() { string[index + 1] = byte }
}

/// The format in a NumFormatString: one more than the size of what follows the first two bytes, the version, 0, and a layout of our own.
private func format(_ record: UnsafePointer<UInt8>?) -> Format? {
    guard let record, record[0] > 1, record[1] == 0 else { return nil }
    return Format(bytes: Array(UnsafeBufferPointer(start: record + 2, count: Int(record[0]) - 1)))
}

/// Reads a format for numbers from text such as "#,###.00;(#,###.00);0".
@c(StringToFormatRec)
public func stringToFormatRec(_ text: UnsafePointer<UInt8>?, _ table: UnsafeRawPointer?, _ record: UnsafeMutablePointer<UInt8>?) -> Int16 {
    guard let record else { return NumberFormatResult.notAFormat.rawValue }
    let (format, result) = Format.parse(bytes(text), symbols(table))
    record[0] = 1
    record[1] = 0
    guard let format else { return result.rawValue }
    guard let bytes = format.bytes else { return NumberFormatResult.overflow.rawValue }
    record[0] = UInt8(bytes.count + 1)
    (record + 2).update(from: bytes, count: bytes.count)
    return result.rawValue
}

/// The text of a format, and where in the string the parts for numbers above 0, below 0 and for 0 start, and their sizes. The
/// string's first character is at 1.
@c(FormatRecToString)
public func formatRecToString(_ record: UnsafePointer<UInt8>?, _ table: UnsafeRawPointer?, _ string: UnsafeMutablePointer<UInt8>?, _ places: UnsafeMutablePointer<Int16>?) -> Int16 {
    guard let format = format(record) else {
        store([], in: string)
        return NumberFormatResult.notAFormat.rawValue
    }
    let (text, found, result) = format.text(symbols(table))
    store(text, in: string)
    for (index, place) in found.enumerated() {
        places?[2 * index] = Int16(clamping: place.lowerBound + 1)
        places?[2 * index + 1] = Int16(clamping: place.count)
    }
    return result.rawValue
}

/// A number as text in a format.
@c(ExtendedToString)
public func extendedToString(_ number: UnsafePointer<UInt8>?, _ record: UnsafePointer<UInt8>?, _ table: UnsafeRawPointer?, _ string: UnsafeMutablePointer<UInt8>?) -> Int16 {
    guard let number, let format = format(record) else {
        store([], in: string)
        return NumberFormatResult.notAFormat.rawValue
    }
    let (text, result) = format.text(for: x80tod(number), symbols(table))
    store(text, in: string)
    return result.rawValue
}

/// The number that a text in a format stands for.
@c(StringToExtended)
public func stringToExtended(_ text: UnsafePointer<UInt8>?, _ record: UnsafePointer<UInt8>?, _ table: UnsafeRawPointer?, _ number: UnsafeMutablePointer<UInt8>?) -> Int16 {
    guard let number, let format = format(record) else { return NumberFormatResult.notAFormat.rawValue }
    let (value, result) = format.value(of: bytes(text), symbols(table))
    withUnsafePointer(to: value) { dtox80($0, number) }
    return result.rawValue
}
#endif
