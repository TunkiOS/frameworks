// HIToolbox is a macOS framework; the C interface also builds where there is no SDK.
#if os(macOS) || !canImport(Darwin)
import Foundation
import CoreFoundation
import HIToolboxPrivate

/// The Core Foundation class of input source references, registered on first
/// use: it has no callbacks, so instances compare by identity.
// QUIRK: the class's name is "TSMInputSource"; observed with
// CFCopyTypeIDDescription(TISInputSourceGetTypeID()) on macOS 27.0, pinned by
// Tests/TextInputSourcesABI.c.
private let inputSourceClass = RuntimeClass(name: "TSMInputSource")

private let paramErr: Int32 = -50
private let noErr: Int32 = 0

/// The Core Foundation objects behind the registry's sources: one reference
/// for each source, kept for the life of the process, and the property values
/// handed out under the Get rule.
private final class InputSourceObjects: @unchecked Sendable {
    static let shared = InputSourceObjects()

    private let lock = NSLock()
    private var references: [String: UnsafeRawPointer] = [:]
    private var identifiers: [UnsafeRawPointer: String] = [:]
    private var values: [String: [InputSourceProperty: CFTypeRef]] = [:]

    var registry: InputSourceRegistry { .shared }

    /// The reference for a source, made the first time it is asked for (+0).
    func reference(_ source: InputSourceDescriptor) -> UnsafeRawPointer {
        lock.withLock {
            if let reference = references[source.identifier] { return reference }
            guard let reference = inputSourceClass.makeInstance() else { preconditionFailure("Could not allocate an input source") }
            references[source.identifier] = reference
            identifiers[reference] = source.identifier
            return reference
        }
    }

    /// A retained reference for a source, or nil (+1).
    func copy(_ source: InputSourceDescriptor?) -> UnsafeRawPointer? {
        guard let source else { return nil }
        let reference = reference(source)
        _ = Unmanaged<AnyObject>.fromOpaque(reference).retain()
        return reference
    }

    /// The source a reference stands for.
    func identifier(_ reference: UnsafeRawPointer?) -> String? {
        guard let reference else { return nil }
        return lock.withLock { identifiers[reference] }
    }

    /// A property value, kept alive with its source (+0).
    func value(_ property: InputSourceProperty, of identifier: String) -> UnsafeRawPointer? {
        guard let value = registry.value(property, of: identifier) else { return nil }
        if case .boolean(let flag) = value {
            return UnsafeRawPointer(Unmanaged.passUnretained(flag ? kCFBooleanTrue! : kCFBooleanFalse!).toOpaque())
        }
        return lock.withLock {
            if let object = values[identifier]?[property] {
                return UnsafeRawPointer(Unmanaged.passUnretained(object).toOpaque())
            }
            guard let object = makeObject(value) else { return nil }
            values[identifier, default: [:]][property] = object
            return UnsafeRawPointer(Unmanaged.passUnretained(object).toOpaque())
        }
    }

    /// A new array of the sources' references (+1), or nil when there are none.
    func array(_ sources: [InputSourceDescriptor]) -> UnsafeRawPointer? {
        guard !sources.isEmpty else { return nil }
        var pointers: [UnsafeRawPointer?] = sources.map { reference($0) }
        let array = pointers.withUnsafeMutableBufferPointer { buffer in
            CFArrayCreate(nil, buffer.baseAddress, buffer.count, [kCFTypeArrayCallBacks])
        }
        return array.map { UnsafeRawPointer(Unmanaged.passRetained($0).toOpaque()) }
    }
}

/// A Core Foundation string made from a Swift string (+1).
func makeCFString(_ text: String) -> CFString {
    let bytes = Array(text.utf8)
    return CFStringCreateWithBytes(nil, bytes, bytes.count, CFStringBuiltInEncodings.UTF8.rawValue, false)
}

/// The Swift string a Core Foundation string holds, or nil for another type.
func swiftString(_ pointer: UnsafeRawPointer?) -> String? {
    guard let pointer else { return nil }
    let object = Unmanaged<AnyObject>.fromOpaque(pointer).takeUnretainedValue()
    guard CFGetTypeID(object) == CFStringGetTypeID() else { return nil }
    let string = unsafeBitCast(object, to: CFString.self)
    let length = CFStringGetLength(string)
    var used = 0
    _ = CFStringGetBytes(string, CFRange(location: 0, length: length), CFStringBuiltInEncodings.UTF8.rawValue, 0, false, nil, 0, &used)
    var bytes = [UInt8](repeating: 0, count: used)
    _ = CFStringGetBytes(string, CFRange(location: 0, length: length), CFStringBuiltInEncodings.UTF8.rawValue, 0, false, &bytes, used, nil)
    return String(decoding: bytes, as: UTF8.self)
}

private func makeObject(_ value: InputSourceValue) -> CFTypeRef? {
    switch value {
    case .string(let text):
        return makeCFString(text)
    case .strings(let texts):
        var strings: [UnsafeRawPointer?] = texts.map { UnsafeRawPointer(Unmanaged.passRetained(makeCFString($0)).toOpaque()) }
        defer { strings.forEach { Unmanaged<AnyObject>.fromOpaque($0!).release() } }
        return strings.withUnsafeMutableBufferPointer { buffer in
            CFArrayCreate(nil, buffer.baseAddress, buffer.count, [kCFTypeArrayCallBacks])
        }
    case .data(let bytes):
        return CFDataCreate(nil, bytes, bytes.count)
    case .boolean(let flag):
        return flag ? kCFBooleanTrue : kCFBooleanFalse
    case .unsupported:
        return nil
    }
}

/// The filter dictionary's entries as registry values; nil for no filter.
private func filterEntries(_ pointer: UnsafeRawPointer?) -> [String: InputSourceValue]? {
    guard let pointer else { return nil }
    let dictionary = unsafeBitCast(Unmanaged<AnyObject>.fromOpaque(pointer).takeUnretainedValue(), to: CFDictionary.self)
    let count = CFDictionaryGetCount(dictionary)
    var keys = [UnsafeRawPointer?](repeating: nil, count: count)
    var values = keys
    CFDictionaryGetKeysAndValues(dictionary, &keys, &values)
    var entries: [String: InputSourceValue] = [:]
    for index in 0..<count {
        // A key that is not a string can name no property.
        let key = swiftString(keys[index]) ?? "\u{0}"
        guard let value = values[index] else { entries[key] = .unsupported; continue }
        let object = Unmanaged<AnyObject>.fromOpaque(value).takeUnretainedValue()
        if let text = swiftString(value) {
            entries[key] = .string(text)
        } else if CFGetTypeID(object) == CFBooleanGetTypeID() {
            entries[key] = .boolean(CFBooleanGetValue(unsafeBitCast(object, to: CFBoolean.self)))
        } else {
            entries[key] = .unsupported
        }
    }
    return entries
}

private var objects: InputSourceObjects { .shared }
private var registry: InputSourceRegistry { .shared }

private func status(_ body: () throws(InputSourceError) -> Void) -> Int32 {
    do throws(InputSourceError) {
        try body()
        return noErr
    } catch {
        return error.status
    }
}

/// The Core Foundation type of input source references.
@c(TISInputSourceGetTypeID)
public func inputSourceTypeID() -> UInt { inputSourceClass.typeID }

/// A property of an input source, under the Get rule; NULL when the source
/// lacks it or the key names no property.
@c(TISGetInputSourceProperty)
public func inputSourceProperty(_ source: OpaquePointer?, _ key: UnsafeRawPointer?) -> UnsafeMutableRawPointer? {
    guard let identifier = objects.identifier(UnsafeRawPointer(source)),
          let name = swiftString(key), let property = InputSourceProperty(rawValue: name) else { return nil }
    return objects.value(property, of: identifier).map { UnsafeMutableRawPointer(mutating: $0) }
}

/// The sources matching a filter dictionary, NULL when none match (+1).
// QUIRK: no match gives NULL rather than an empty array, and the languages,
// layout data and icon keys are skipped in a filter. Observed with
// TISCreateInputSourceList on macOS 27.0, pinned by
// listFilterSkipsUnfilterableKeysAndFindsNothingForUnknownOnes.
@c(TISCreateInputSourceList)
public func createInputSourceList(_ properties: UnsafeRawPointer?, _ includeAllInstalled: UInt8) -> UnsafeRawPointer? {
    objects.array(registry.sources(matching: filterEntries(properties), includeAllInstalled: includeAllInstalled != 0))
}

/// The enabled ASCII-capable keyboard sources (+1).
@c(TISCreateASCIICapableInputSourceList)
public func createASCIICapableInputSourceList() -> UnsafeRawPointer? {
    objects.array(registry.asciiCapableKeyboardSources)
}

/// The selected keyboard source (+1).
@c(TISCopyCurrentKeyboardInputSource)
public func copyCurrentKeyboardInputSource() -> OpaquePointer? {
    objects.copy(registry.currentKeyboardSource).map(OpaquePointer.init)
}

/// The keyboard layout typing goes through now (+1).
@c(TISCopyCurrentKeyboardLayoutInputSource)
public func copyCurrentKeyboardLayoutInputSource() -> OpaquePointer? {
    objects.copy(registry.currentKeyboardLayout).map(OpaquePointer.init)
}

/// The most recently used ASCII-capable keyboard source (+1).
@c(TISCopyCurrentASCIICapableKeyboardInputSource)
public func copyCurrentASCIICapableKeyboardInputSource() -> OpaquePointer? {
    objects.copy(registry.currentASCIICapableKeyboardSource).map(OpaquePointer.init)
}

/// The most recently used ASCII-capable keyboard layout (+1).
@c(TISCopyCurrentASCIICapableKeyboardLayoutInputSource)
public func copyCurrentASCIICapableKeyboardLayoutInputSource() -> OpaquePointer? {
    objects.copy(registry.currentASCIICapableKeyboardLayout).map(OpaquePointer.init)
}

/// The enabled source to type a language with, or NULL (+1).
@c(TISCopyInputSourceForLanguage)
public func copyInputSourceForLanguage(_ language: UnsafeRawPointer?) -> OpaquePointer? {
    guard let tag = swiftString(language) else { return nil }
    return objects.copy(registry.source(forLanguage: tag)).map(OpaquePointer.init)
}

/// Selects a source; paramErr when it cannot be selected now.
@c(TISSelectInputSource)
public func selectInputSource(_ source: OpaquePointer?) -> Int32 {
    guard let identifier = objects.identifier(UnsafeRawPointer(source)) else { return paramErr }
    return status { () throws(InputSourceError) in try registry.select(identifier) }
}

/// Deselects a palette or ink source; paramErr for a keyboard source.
@c(TISDeselectInputSource)
public func deselectInputSource(_ source: OpaquePointer?) -> Int32 {
    guard let identifier = objects.identifier(UnsafeRawPointer(source)) else { return paramErr }
    return status { () throws(InputSourceError) in try registry.deselect(identifier) }
}

/// Enables a source; paramErr for an input mode whose input method is disabled.
// QUIRK: a NULL source succeeds with no effect. Observed with
// TISEnableInputSource(NULL) on macOS 27.0, pinned by
// Tests/TextInputSourcesABI.c.
@c(TISEnableInputSource)
public func enableInputSource(_ source: OpaquePointer?) -> Int32 {
    guard source != nil else { return noErr }
    guard let identifier = objects.identifier(UnsafeRawPointer(source)) else { return paramErr }
    return status { () throws(InputSourceError) in try registry.enable(identifier) }
}

/// Disables a source; paramErr when it is the last keyboard source left.
@c(TISDisableInputSource)
public func disableInputSource(_ source: OpaquePointer?) -> Int32 {
    guard let identifier = objects.identifier(UnsafeRawPointer(source)) else { return paramErr }
    return status { () throws(InputSourceError) in try registry.disable(identifier) }
}

/// Sets the selected input method's keyboard layout; paramErr for anything
/// but a keyboard layout.
@c(TISSetInputMethodKeyboardLayoutOverride)
public func setKeyboardLayoutOverride(_ source: OpaquePointer?) -> Int32 {
    guard let identifier = objects.identifier(UnsafeRawPointer(source)) else { return paramErr }
    return status { () throws(InputSourceError) in try registry.setKeyboardLayoutOverride(identifier) }
}

/// The selected input method's keyboard layout override, or NULL (+1).
@c(TISCopyInputMethodKeyboardLayoutOverride)
public func copyKeyboardLayoutOverride() -> OpaquePointer? {
    objects.copy(registry.keyboardLayoutOverride).map(OpaquePointer.init)
}

/// Installs the input method in a bundle, disabled, so a list can find it.
// QUIRK: the result is noErr for any location, NULL and unreadable ones
// included. Observed with TISRegisterInputSource on macOS 27.0, pinned by
// Tests/TextInputSourcesABI.c.
@c(TISRegisterInputSource)
public func registerInputSource(_ location: UnsafeRawPointer?) -> Int32 {
    if let location, let info = inputMethodInfo(at: location) {
        registry.install(info.descriptors)
    }
    return noErr
}

/// What an input method bundle's Info.plist says, or nil when the location
/// is no such bundle.
private func inputMethodInfo(at location: UnsafeRawPointer) -> InputMethodBundleInfo? {
    let object = Unmanaged<AnyObject>.fromOpaque(location).takeUnretainedValue()
    guard CFGetTypeID(object) == CFURLGetTypeID(),
          let bundle = CFBundleCreate(nil, unsafeBitCast(object, to: CFURL.self)),
          let plist = CFBundleGetInfoDictionary(bundle) else { return nil }
    func entry(_ dictionary: CFDictionary, _ key: String) -> UnsafeRawPointer? {
        let name = makeCFString(key)
        return withExtendedLifetime(name) {
            CFDictionaryGetValue(dictionary, UnsafeRawPointer(Unmanaged.passUnretained(name).toOpaque()))
        }
    }
    func dictionary(_ pointer: UnsafeRawPointer?) -> CFDictionary? {
        guard let pointer else { return nil }
        let object = Unmanaged<AnyObject>.fromOpaque(pointer).takeUnretainedValue()
        return CFGetTypeID(object) == CFDictionaryGetTypeID() ? unsafeBitCast(object, to: CFDictionary.self) : nil
    }
    guard let bundleIdentifier = swiftString(entry(plist, "CFBundleIdentifier")),
          !bundleIdentifier.contains(".keyboardlayout.") else { return nil }
    let modeList = dictionary(entry(plist, "ComponentInputModeDict")).flatMap { dictionary(entry($0, "tsInputModeListKey")) }
    guard modeList != nil || entry(plist, "InputMethodConnectionName") != nil || entry(plist, "TISInputSourceID") != nil else {
        return nil
    }
    var modes: [InputMethodBundleInfo.Mode] = []
    if let modeList {
        let count = CFDictionaryGetCount(modeList)
        var keys = [UnsafeRawPointer?](repeating: nil, count: count)
        var values = keys
        CFDictionaryGetKeysAndValues(modeList, &keys, &values)
        for index in 0..<count {
            guard let usage = swiftString(keys[index]) else { continue }
            let details = dictionary(values[index])
            modes.append(InputMethodBundleInfo.Mode(
                inputModeIdentifier: usage,
                sourceIdentifier: details.flatMap { swiftString(entry($0, "TISInputSourceID")) },
                intendedLanguage: details.flatMap { swiftString(entry($0, "TISIntendedLanguage")) }))
        }
        modes.sort { $0.inputModeIdentifier < $1.inputModeIdentifier }
    }
    return InputMethodBundleInfo(
        bundleIdentifier: bundleIdentifier,
        sourceIdentifier: swiftString(entry(plist, "TISInputSourceID")),
        intendedLanguage: swiftString(entry(plist, "TISIntendedLanguage")),
        name: swiftString(entry(plist, "CFBundleName")),
        modes: modes)
}
#endif
