// The Keyboard Layout API and KeyTranslate for 32-bit programs, over
// HIToolboxPrivate's KeyboardLayoutCatalog and GraphiteEvents' U.S.
// layout. A KeyboardLayoutRef is the address of a block kept for the
// layout's place in the catalog; the layout's data and names are made
// once and kept, since the program reads them in place.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteEvents
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50

/// What is kept for one layout: its reference, its Unicode layout data
/// and its name as a string object.
private struct KeptLayout {
    let reference: UnsafeMutableRawPointer
    let unicodeData: UnsafeMutableRawPointer?
    let name: UnsafeMutableRawPointer?
}

// Made once and never written after.
nonisolated(unsafe) private let keptLayouts: [KeptLayout] = KeyboardLayoutCatalog.layouts.indices.map { index in
    var unicodeData: UnsafeMutableRawPointer?
    if case .data(let bytes)? = KeyboardLayoutCatalog.property(1, ofLayoutAt: index), !bytes.isEmpty {
        let block = UnsafeMutableRawPointer.allocate(byteCount: bytes.count, alignment: 4)
        bytes.withUnsafeBytes { block.copyMemory(from: $0.baseAddress!, byteCount: bytes.count) }
        unicodeData = block
    }
    var name: UnsafeMutableRawPointer?
    if case .text(let text)? = KeyboardLayoutCatalog.property(5, ofLayoutAt: index) { name = createString(text) }
    return KeptLayout(reference: UnsafeMutableRawPointer.allocate(byteCount: 4, alignment: 4),
                      unicodeData: unicodeData, name: name)
}

/// The catalog index a reference stands for.
private func index(of layout: OpaquePointer?) -> Int? {
    guard let layout else { return nil }
    return keptLayouts.firstIndex { UnsafeRawPointer($0.reference) == UnsafeRawPointer(layout) }
}

private func give(_ index: Int?, to output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return parameterError }
    guard let index else {
        output.pointee = nil
        return parameterError
    }
    output.pointee = OpaquePointer(keptLayouts[index].reference)
    return noError
}

/// KLGetKeyboardLayoutCount: how many layouts there are.
@c(KLGetKeyboardLayoutCount)
public func keyboardLayoutCount(_ count: UnsafeMutablePointer<Int>?) -> Int32 {
    guard let count else { return parameterError }
    count.pointee = keptLayouts.count
    return noError
}

/// KLGetKeyboardLayoutAtIndex: the layout at a place from 0; `paramErr`
/// past the last.
@c(KLGetKeyboardLayoutAtIndex)
public func keyboardLayout(atIndex index: Int, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    give(KeyboardLayoutCatalog.contains(index: index) ? index : nil, to: output)
}

/// KLGetKeyboardLayoutWithIdentifier: the layout with an identifier;
/// `paramErr` for one no layout has.
@c(KLGetKeyboardLayoutWithIdentifier)
public func keyboardLayout(identifier: Int32, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    give(KeyboardLayoutCatalog.index(identifier: identifier), to: output)
}

/// KLGetKeyboardLayoutWithName: the layout with a name that isn't
/// localized; `paramErr` for one no layout has.
@c(KLGetKeyboardLayoutWithName)
public func keyboardLayout(named name: UnsafeRawPointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    give(string(name).flatMap { KeyboardLayoutCatalog.index(named: $0) }, to: output)
}

/// KLGetCurrentKeyboardLayout: the layout keys are typed with.
@c(KLGetCurrentKeyboardLayout)
public func currentKeyboardLayout(_ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    give(0, to: output)
}

/// KLSetCurrentKeyboardLayout: a layout of the catalog becomes current.
/// With one layout that changes nothing.
@c(KLSetCurrentKeyboardLayout)
public func setCurrentKeyboardLayout(_ layout: OpaquePointer?) -> Int32 {
    index(of: layout) == nil ? parameterError : noError
}

/// KLGetKeyboardLayoutProperty: a property by its tag. Data and names
/// come as pointers the layout keeps; numbers as the pointer's value; a
/// property the layout has nothing for, its 'KCHR' data or its icon, as
/// NULL. An unknown tag answers `paramErr`.
@c(KLGetKeyboardLayoutProperty)
public func keyboardLayoutProperty(_ layout: OpaquePointer?, _ tag: UInt32,
                                   _ value: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let index = index(of: layout), let value,
          let property = KeyboardLayoutCatalog.property(tag, ofLayoutAt: index) else { return parameterError }
    switch property {
    case .data: value.pointee = UnsafeRawPointer(keptLayouts[index].unicodeData)
    case .text: value.pointee = UnsafeRawPointer(keptLayouts[index].name)
    case .number(let number): value.pointee = UnsafeRawPointer(bitPattern: Int(number))
    case .nothing: value.pointee = nil
    }
    return noError
}

/// KeyTranslate: the MacRoman character a virtual key types on the U.S.
/// layout, with the shift and caps lock of the key code's high byte. The
/// resource given isn't read, and with no dead keys the state is left as
/// it is and no second character comes back.
@c(KeyTranslate)
public func keyTranslate(_ resource: UnsafeRawPointer?, _ keyCode: UInt16, _ state: UnsafeMutablePointer<UInt32>?) -> UInt32 {
    KeyboardLayout.us.keyTranslate(keyCode)
}
#endif
