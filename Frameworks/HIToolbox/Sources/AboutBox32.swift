// The standard about box of the 32-bit HIToolbox, off Apple platforms.
// HIToolboxPrivate's AboutBox says what it shows and where.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import CoreFoundation
import GraphiteCore
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50

/// The about box that is open, if one is: another call replaces it.
private nonisolated(unsafe) var openBox: UInt = 0

/// A string of a dictionary, by a key; nil if it has none.
private func text(_ dictionary: CFDictionary?, _ key: String) -> String? {
    guard let dictionary else { return nil }
    let name = makeCFString(key)
    return withExtendedLifetime(name) {
        string(CFDictionaryGetValue(dictionary, UnsafeRawPointer(Unmanaged.passUnretained(name).toOpaque())))
    }
}

/// A string of a strings file of the application's, or nil. One that isn't
/// there comes back as the value given for that.
private func text(inFile file: String, _ key: String) -> String? {
    let missing = "\u{1}"
    guard let bundle = CFBundleGetMainBundle(),
          let found = CFBundleCopyLocalizedString(bundle, makeCFString(key), makeCFString(missing), makeCFString(file)) else { return nil }
    let value = string(UnsafeRawPointer(Unmanaged.passUnretained(found).toOpaque()))
    return value == missing ? nil : value
}

/// HIAboutBox: a window with the application's name, version and copyright,
/// or the strings the options give, and a close box. It returns while the
/// window is open.
@c(HIAboutBox)
public func showAboutBox(_ options: UnsafeRawPointer?) -> Int32 {
    var given: CFDictionary?
    if let options {
        let value = Unmanaged<CFTypeRef>.fromOpaque(options).takeUnretainedValue()
        guard CFGetTypeID(value) == CFDictionaryGetTypeID() else { return parameterError }
        given = unsafeBitCast(value, to: CFDictionary.self)
    }
    let file = text(given, "HIAboutBoxStringFile")
    let information = CFBundleGetMainBundle().flatMap { CFBundleGetInfoDictionary($0) }
    let box = AboutBox(file: { key in file.flatMap { text(inFile: $0, key) } }, options: { text(given, $0) },
                       information: { text(information, $0) })
    let (lines, height) = box.layout
    var bounds = HIToolboxHeaders.Rect(top: 0, left: 0, bottom: height, right: AboutBox.width)
    var window: OpaquePointer?
    // A document window with a close box and the standard handler.
    let status = createNewWindow(6, 1 << 0 | 1 << 25, &bounds, &window)
    guard status == noError else { return status }
    var style = ControlFontStyleRec()
    style.flags = 0x40 // kControlUseJustMask
    style.just = 1 // teCenter
    for (text, place) in lines {
        var place = HIToolboxHeaders.Rect(top: place.top, left: place.left, bottom: place.bottom, right: place.right)
        var control: OpaquePointer?
        let line = makeCFString(text)
        let made = withExtendedLifetime(line) {
            createStaticTextControl(window, &place, UnsafeRawPointer(Unmanaged.passUnretained(line).toOpaque()), &style, &control)
        }
        guard made == noError else {
            disposeWindow(window)
            return made
        }
    }
    if let old = OpaquePointer(bitPattern: openBox), windowModel(old) != nil { disposeWindow(old) }
    openBox = UInt(bitPattern: UnsafeRawPointer(window))
    _ = repositionWindow(window, nil, 1) // kWindowCenterOnMainScreen
    selectWindow(window)
    showWindow(window)
    return noError
}
#endif
