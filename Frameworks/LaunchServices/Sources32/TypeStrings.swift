// UTType.h's two calls that go between an OSType and the string a uniform
// type identifier's tag holds, in the 32-bit LaunchServices on Linux.
// Graphite has the rule; the string here is Core Foundation's.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CoreFoundation
import Foundation
import GraphiteCore

/// The text of a CFStringRef, or nil for NULL or another type.
private func text(_ pointer: UnsafeRawPointer?) -> String? {
    guard let pointer else { return nil }
    let object = Unmanaged<AnyObject>.fromOpaque(pointer).takeUnretainedValue()
    guard CFGetTypeID(object) == CFStringGetTypeID() else { return nil }
    let string = unsafeBitCast(object, to: CFString.self), count = CFStringGetLength(string)
    var characters = [UInt16](repeating: 0, count: count)
    if count > 0 { CFStringGetCharacters(string, CFRange(location: 0, length: count), &characters) }
    return String(decoding: characters, as: UTF16.self)
}

/// UTCreateStringForOSType: the type's four MacRoman characters, zero bytes
/// included, as a string the caller releases; an empty string for zero.
@c(UTCreateStringForOSType)
public func utCreateStringForOSType(_ type: UInt32) -> UnsafeRawPointer? {
    let units = Array(GraphiteCore.FourCharCode(type).tagString.utf16)
    guard let string = CFStringCreateWithCharacters(nil, units, units.count) else { return nil }
    return UnsafeRawPointer(Unmanaged.passRetained(string).toOpaque())
}

/// UTGetOSTypeFromString: the type of a string's first four characters,
/// with zero bytes after a shorter string; zero when one of them isn't a
/// MacRoman character, or for no string.
@c(UTGetOSTypeFromString)
public func utGetOSTypeFromString(_ string: UnsafeRawPointer?) -> UInt32 {
    text(string).map { GraphiteCore.FourCharCode(tagString: $0).rawValue } ?? 0
}
#endif
