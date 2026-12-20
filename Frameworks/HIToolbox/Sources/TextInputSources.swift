#if os(macOS)
import CoreFoundation
import Foundation
import HIToolboxPrivate

@_silgen_name("HIToolboxInputSourceTypeID")
private func registeredInputSourceTypeID() -> UInt

@_silgen_name("HIToolboxCreateInputSourceReference")
private func createInputSourceReference() -> UnsafeRawPointer?

private enum KeyboardSources {
    static let descriptor = KeyboardInputSource.us
    static let properties: CFDictionary = [
        "TISPropertyInputSourceCategory": "TISCategoryKeyboardInputSource",
        "TISPropertyInputSourceType": "TISTypeKeyboardLayout",
        "TISPropertyInputSourceIsASCIICapable": true,
        "TISPropertyInputSourceIsEnableCapable": true,
        "TISPropertyInputSourceIsSelectCapable": true,
        "TISPropertyInputSourceIsEnabled": true,
        "TISPropertyInputSourceIsSelected": true,
        "TISPropertyInputSourceID": descriptor.identifier,
        "TISPropertyLocalizedName": descriptor.localizedName,
        "TISPropertyInputSourceLanguages": descriptor.languages,
        "TISPropertyUnicodeKeyLayoutData": Data(descriptor.unicodeLayout),
    ] as CFDictionary

    static let reference: CFTypeRef = {
        guard let pointer = createInputSourceReference() else { preconditionFailure("Could not allocate input source") }
        return Unmanaged<AnyObject>.fromOpaque(pointer).takeRetainedValue()
    }()

    static let lock = NSLock()
    nonisolated(unsafe) static var override = false

    static var source: OpaquePointer { OpaquePointer(Unmanaged.passUnretained(reference).toOpaque()) }

    static func copy() -> OpaquePointer { OpaquePointer(Unmanaged.passRetained(reference).toOpaque()) }

    static func list(matching filter: UnsafeRawPointer? = nil) -> UnsafeRawPointer {
        var matches = true
        if let filter {
            let dictionary = Unmanaged<CFDictionary>.fromOpaque(filter).takeUnretainedValue()
            let count = CFDictionaryGetCount(dictionary)
            var keys = [UnsafeRawPointer?](repeating: nil, count: count)
            var values = keys
            CFDictionaryGetKeysAndValues(dictionary, &keys, &values)
            for index in 0..<count {
                guard let key = keys[index], let value = values[index],
                      let stored = CFDictionaryGetValue(properties, key),
                      CFEqual(Unmanaged<AnyObject>.fromOpaque(stored).takeUnretainedValue(),
                              Unmanaged<AnyObject>.fromOpaque(value).takeUnretainedValue()) else {
                    matches = false
                    break
                }
            }
        }
        let sources: [CFTypeRef] = matches ? [reference] : []
        return UnsafeRawPointer(Unmanaged.passRetained(sources as CFArray).toOpaque())
    }
}

@c(TISInputSourceGetTypeID)
public func inputSourceTypeID() -> UInt { registeredInputSourceTypeID() }

@c(TISGetInputSourceProperty)
public func inputSourceProperty(_ source: OpaquePointer?, _ key: UnsafeRawPointer?) -> UnsafeMutableRawPointer? {
    guard source == KeyboardSources.source, let key,
          let value = CFDictionaryGetValue(KeyboardSources.properties, key) else { return nil }
    return UnsafeMutableRawPointer(mutating: value)
}

@c(TISCreateInputSourceList)
public func createInputSourceList(_ properties: UnsafeRawPointer?, _ includeAllInstalled: UInt8) -> UnsafeRawPointer? {
    KeyboardSources.list(matching: properties)
}

@c(TISCreateASCIICapableInputSourceList)
public func createASCIICapableInputSourceList() -> UnsafeRawPointer? { KeyboardSources.list() }

@c(TISCopyCurrentKeyboardInputSource)
public func copyCurrentKeyboardInputSource() -> OpaquePointer? { KeyboardSources.copy() }

@c(TISCopyCurrentKeyboardLayoutInputSource)
public func copyCurrentKeyboardLayoutInputSource() -> OpaquePointer? { KeyboardSources.copy() }

@c(TISCopyCurrentASCIICapableKeyboardInputSource)
public func copyCurrentASCIICapableKeyboardInputSource() -> OpaquePointer? { KeyboardSources.copy() }

@c(TISCopyCurrentASCIICapableKeyboardLayoutInputSource)
public func copyCurrentASCIICapableKeyboardLayoutInputSource() -> OpaquePointer? { KeyboardSources.copy() }

@c(TISCopyInputSourceForLanguage)
public func copyInputSourceForLanguage(_ language: UnsafeRawPointer?) -> OpaquePointer? {
    guard let language else { return nil }
    let name = Unmanaged<CFString>.fromOpaque(language).takeUnretainedValue() as String
    let normalized = name.lowercased().replacingOccurrences(of: "_", with: "-")
    guard let base = normalized.split(separator: "-").first,
          KeyboardSources.descriptor.languages.contains(String(base)) else { return nil }
    return KeyboardSources.copy()
}

@c(TISSelectInputSource)
public func selectInputSource(_ source: OpaquePointer?) -> Int32 { source == KeyboardSources.source ? 0 : -50 }

@c(TISEnableInputSource)
public func enableInputSource(_ source: OpaquePointer?) -> Int32 { source == KeyboardSources.source ? 0 : -50 }

@c(TISDeselectInputSource)
public func deselectInputSource(_ source: OpaquePointer?) -> Int32 { -50 }

@c(TISDisableInputSource)
public func disableInputSource(_ source: OpaquePointer?) -> Int32 { -50 }

@c(TISSetInputMethodKeyboardLayoutOverride)
public func setKeyboardLayoutOverride(_ source: OpaquePointer?) -> Int32 {
    guard source == nil || source == KeyboardSources.source else { return -50 }
    KeyboardSources.lock.lock()
    defer { KeyboardSources.lock.unlock() }
    KeyboardSources.override = source != nil
    return 0
}

@c(TISCopyInputMethodKeyboardLayoutOverride)
public func copyKeyboardLayoutOverride() -> OpaquePointer? {
    KeyboardSources.lock.lock()
    defer { KeyboardSources.lock.unlock() }
    return KeyboardSources.override ? KeyboardSources.copy() : nil
}

@c(TISRegisterInputSource)
public func registerInputSource(_ location: UnsafeRawPointer?) -> Int32 { location == nil ? -50 : -4 }
#endif
