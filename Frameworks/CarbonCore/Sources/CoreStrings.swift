import CoreFoundation

// Core Foundation's strings to Swift's and back, on every platform: only Apple's bridge between the two.

/// A Core Foundation string of some characters.
func coreString(_ text: String) -> CFString {
    let units = Array(text.utf16)
    return CFStringCreateWithCharacters(nil, units, units.count)
}

/// The characters of a Core Foundation string.
func characters(of string: CFString) -> [UInt16] {
    let count = CFStringGetLength(string)
    guard count > 0 else { return [] }
    var units = [UInt16](repeating: 0, count: count)
    CFStringGetCharacters(string, CFRange(location: 0, length: count), &units)
    return units
}

func text(of string: CFString) -> String { String(decoding: characters(of: string), as: UTF16.self) }

/// The string at a CFStringRef, which the caller keeps.
func coreString(at reference: UnsafeRawPointer?) -> CFString? { reference.map { Unmanaged<CFString>.fromOpaque($0).takeUnretainedValue() } }

/// A CFStringRef that the caller owns.
func reference(to string: CFString) -> UnsafeRawPointer { UnsafeRawPointer(Unmanaged.passRetained(string).toOpaque()) }

// MARK: Locales

#if canImport(Darwin)
/// A locale identifier is a type of its own to Swift on Apple platforms, and a string elsewhere.
func localeIdentifier(_ text: String) -> CFLocaleIdentifier { CFLocaleIdentifier(coreString(text)) }
func localeText(_ identifier: CFLocaleIdentifier) -> String { text(of: identifier.rawValue) }
let identifierKey = CFLocaleKey.identifier
#else
func localeIdentifier(_ text: String) -> CFLocaleIdentifier { coreString(text) }
func localeText(_ identifier: CFLocaleIdentifier) -> String { text(of: identifier) }
let identifierKey = kCFLocaleIdentifier
#endif
