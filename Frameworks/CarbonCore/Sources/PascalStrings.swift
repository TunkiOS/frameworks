import CarbonCorePrivate
#if canImport(Darwin)
import Darwin
#else
import Foundation
#endif

// PLStringFuncs.h: the C library's string functions, for strings with a length byte.

typealias PascalPointer = UnsafePointer<UInt8>

/// The bytes after a string's length byte.
func pascalBytes(_ string: PascalPointer) -> UnsafeBufferPointer<UInt8> { UnsafeBufferPointer(start: string + 1, count: Int(string.pointee)) }

private func place(_ string: PascalPointer, _ index: Int?) -> UnsafeMutablePointer<UInt8>? {
    index.map { UnsafeMutablePointer(mutating: string + 1 + $0) }
}

/// Compares two strings byte by byte.
// QUIRK: the result is the difference of the first two bytes that differ, and 1 or -1 for lengths. Observed on macOS
// 27.0 for PLstrcmp and PLstrncmp, pinned by TestPascalStrings in Tests/main.m.
@_cdecl("PLstrcmp")
public func plstrcmp(_ a: UnsafePointer<UInt8>, _ b: UnsafePointer<UInt8>) -> Int16 { Int16(PascalBytes.compare(pascalBytes(a), pascalBytes(b))) }

/// Compares no more than a count of bytes of two strings.
@_cdecl("PLstrncmp")
public func plstrncmp(_ a: UnsafePointer<UInt8>, _ b: UnsafePointer<UInt8>, _ count: Int16) -> Int16 {
    Int16(PascalBytes.compare(pascalBytes(a), pascalBytes(b), limit: max(0, Int(count))))
}

/// Copies a string.
@_cdecl("PLstrcpy")
public func plstrcpy(_ destination: UnsafeMutablePointer<UInt8>, _ source: UnsafePointer<UInt8>) -> UnsafeMutablePointer<UInt8> {
    memmove(destination, source, 1 + Int(source.pointee))
    return destination
}

/// Copies no more than a count of bytes of a string. A shorter one is followed by zeros up to the count.
@_cdecl("PLstrncpy")
public func plstrncpy(_ destination: UnsafeMutablePointer<UInt8>, _ source: UnsafePointer<UInt8>, _ count: Int16) -> UnsafeMutablePointer<UInt8> {
    let length = min(Int(source.pointee), max(0, Int(count)))
    memmove(destination + 1, source + 1, length)
    memset(destination + 1 + length, 0, max(0, Int(count)) - length)
    destination.pointee = UInt8(length)
    return destination
}

/// Adds a string to the end of another, as much as 255 bytes hold.
@_cdecl("PLstrcat")
public func plstrcat(_ string: UnsafeMutablePointer<UInt8>, _ added: UnsafePointer<UInt8>) -> UnsafeMutablePointer<UInt8> {
    plstrncat(string, added, 255)
}

/// Adds no more than a count of bytes of a string to the end of another.
@_cdecl("PLstrncat")
public func plstrncat(_ string: UnsafeMutablePointer<UInt8>, _ added: UnsafePointer<UInt8>, _ count: Int16) -> UnsafeMutablePointer<UInt8> {
    let start = Int(string.pointee), length = min(Int(added.pointee), max(0, Int(count)), 255 - start)
    memmove(string + 1 + start, added + 1, length)
    string.pointee = UInt8(start + length)
    return string
}

/// The first place of a character.
@_cdecl("PLstrchr")
public func plstrchr(_ string: UnsafePointer<UInt8>, _ character: Int16) -> UnsafeMutablePointer<UInt8>? {
    place(string, pascalBytes(string).firstIndex(of: UInt8(truncatingIfNeeded: character)))
}

/// The last place of a character.
@_cdecl("PLstrrchr")
public func plstrrchr(_ string: UnsafePointer<UInt8>, _ character: Int16) -> UnsafeMutablePointer<UInt8>? {
    place(string, pascalBytes(string).lastIndex(of: UInt8(truncatingIfNeeded: character)))
}

/// The first place of any character of a set.
@_cdecl("PLstrpbrk")
public func plstrpbrk(_ string: UnsafePointer<UInt8>, _ set: UnsafePointer<UInt8>) -> UnsafeMutablePointer<UInt8>? {
    place(string, pascalBytes(string).firstIndex { pascalBytes(set).contains($0) })
}

/// How many characters at the start are of a set.
@_cdecl("PLstrspn")
public func plstrspn(_ string: UnsafePointer<UInt8>, _ set: UnsafePointer<UInt8>) -> Int16 {
    Int16(pascalBytes(string).prefix { pascalBytes(set).contains($0) }.count)
}

/// The place where a string first occurs in another.
@_cdecl("PLstrstr")
public func plstrstr(_ string: UnsafePointer<UInt8>, _ wanted: UnsafePointer<UInt8>) -> UnsafeMutablePointer<UInt8>? {
    place(string, PascalBytes.find(Array(pascalBytes(wanted)), in: Array(pascalBytes(string))))
}

/// The place where a string first occurs in another as a number from 1, or 0.
@_cdecl("PLpos")
public func plpos(_ string: UnsafePointer<UInt8>, _ wanted: UnsafePointer<UInt8>) -> Int16 {
    PascalBytes.find(Array(pascalBytes(wanted)), in: Array(pascalBytes(string))).map { Int16($0 + 1) } ?? 0
}

/// The length of a string.
@_cdecl("PLstrlen")
public func plstrlen(_ string: UnsafePointer<UInt8>) -> Int16 { Int16(string.pointee) }

/// A number in decimal digits, as a C string.
@_cdecl("numtostring")
public func numtostring(_ number: Int, _ text: UnsafeMutablePointer<UInt8>) {
    let characters = Array(String(number).utf8) + [0]
    text.update(from: characters, count: characters.count)
}
