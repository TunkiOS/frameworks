// FontPanel.h's font collections in the 32-bit CommonPanels on Linux: the
// lists of font descriptors a user names. Graphite's FontCollections keeps
// the lists; a descriptor here is an object of Foundation's, so that
// CFRetain, CFRelease and an array of them count references the usual way.
//
// The collections last as long as the program: on a Mac they are files of
// the user's, in a form that isn't documented, so none is read or written.
// A program starts with no collections.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CoreFoundation
import Foundation
import GraphiteCore
import GraphiteText

private let parameterError: Int32 = -50

/// The strings FontPanelKeys.c exports as the attributes' keys.
private enum AttributeKey: String {
    case family = "NSFontFamilyAttribute"
    case name = "NSFontNameAttribute"
    case face = "NSFontFaceAttribute"
    case size = "NSFontSizeAttribute"
    case visibleName = "NSFontVisibleNameAttribute"
    case color = "FCFontCGColorAttribute"
}

/// What an FCFontDescriptorRef points to.
final class FontDescriptor: NSObject {
    let font: FontDescription
    /// The font's color, a CGColorRef of the program's, kept for as long as the descriptor.
    let color: AnyObject?

    init(font: FontDescription, color: AnyObject? = nil) {
        self.font = font
        self.color = color
    }
}

/// The user's collections, and the descriptor objects they hold.
private final class Store {
    private let lock = NSLock()
    private var collections = FontCollections()
    private var objects: [String: [FontDescription: FontDescriptor]] = [:]

    var names: [String] { lock.withLock { collections.names } }

    func descriptors(in name: String) -> [FontDescriptor]? {
        lock.withLock { collections.descriptions(in: name)?.compactMap { objects[name]?[$0] } }
    }

    func change(_ body: (inout FontCollections, inout [String: [FontDescription: FontDescriptor]]) throws(MacError) -> Void) -> Int32 {
        lock.lock()
        defer { lock.unlock() }
        do throws(MacError) {
            try body(&collections, &objects)
            return 0
        } catch {
            return error.code
        }
    }
}

private let store = Store()

private func object(_ pointer: UnsafeRawPointer?) -> AnyObject? {
    pointer.map { Unmanaged<AnyObject>.fromOpaque($0).takeUnretainedValue() }
}

/// The text of a CFStringRef, or nil for NULL or another type.
private func text(_ pointer: UnsafeRawPointer?) -> String? {
    guard let object = object(pointer), CFGetTypeID(object) == CFStringGetTypeID() else { return nil }
    let string = unsafeBitCast(object, to: CFString.self), count = CFStringGetLength(string)
    var characters = [UInt16](repeating: 0, count: count)
    if count > 0 { CFStringGetCharacters(string, CFRange(location: 0, length: count), &characters) }
    return String(decoding: characters, as: UTF16.self)
}

private func descriptor(_ pointer: UnsafeRawPointer?) -> FontDescriptor? {
    object(pointer) as? FontDescriptor
}

private func owned(_ object: AnyObject) -> UnsafeRawPointer {
    UnsafeRawPointer(Unmanaged.passRetained(object).toOpaque())
}

/// FCCopyCollectionNames: the names of the user's font collections, in the order they were added, as an array
/// of strings the caller owns.
@c(FCCopyCollectionNames)
public func copyCollectionNames() -> UnsafeRawPointer? {
    owned(NSArray(array: store.names.map { NSString(string: $0) }))
}

/// FCCopyFontDescriptorsInCollection: the font descriptors of a collection, as an array the caller owns. NULL
/// when the name is no string or no collection has it.
@c(FCCopyFontDescriptorsInCollection)
public func copyFontDescriptorsInCollection(_ collection: UnsafeRawPointer?) -> UnsafeRawPointer? {
    guard let name = text(collection), let descriptors = store.descriptors(in: name) else { return nil }
    return owned(NSArray(array: descriptors))
}

/// FCAddCollection: adds an empty collection of a name. The options, of which there are none, aren't read.
/// paramErr with no name or an empty one, dupFNErr when the name is taken.
@c(FCAddCollection)
public func addCollection(_ collection: UnsafeRawPointer?, _ options: UInt32) -> Int32 {
    guard let name = text(collection) else { return parameterError }
    return store.change { collections, _ throws(MacError) in try collections.add(name) }
}

/// FCRemoveCollection: removes a collection and lets go of its descriptors. paramErr with no name, fnfErr when
/// no collection has it.
@c(FCRemoveCollection)
public func removeCollection(_ collection: UnsafeRawPointer?) -> Int32 {
    guard let name = text(collection) else { return parameterError }
    return store.change { collections, objects throws(MacError) in
        try collections.remove(name)
        objects[name] = nil
    }
}

/// FCAddFontDescriptorToCollection: adds a descriptor to a collection, which keeps its own reference. One that
/// describes the same font as a descriptor the collection has changes nothing. paramErr with no descriptor or
/// name, fnfErr when no collection has the name.
@c(FCAddFontDescriptorToCollection)
public func addFontDescriptorToCollection(_ descriptor: UnsafeRawPointer?, _ collection: UnsafeRawPointer?) -> Int32 {
    guard let added = CommonPanels32.descriptor(descriptor), let name = text(collection) else { return parameterError }
    return store.change { collections, objects throws(MacError) in
        let had = collections.descriptions(in: name)?.contains(added.font) ?? false
        try collections.add(added.font, to: name)
        if !had { objects[name, default: [:]][added.font] = added }
    }
}

/// FCRemoveFontDescriptorFromCollection: removes from a collection the descriptor that describes the same font
/// as the one given. paramErr with no descriptor or name, fnfErr when no collection has the name or it has no
/// such descriptor.
@c(FCRemoveFontDescriptorFromCollection)
public func removeFontDescriptorFromCollection(_ descriptor: UnsafeRawPointer?, _ collection: UnsafeRawPointer?) -> Int32 {
    guard let removed = CommonPanels32.descriptor(descriptor), let name = text(collection) else { return parameterError }
    return store.change { collections, objects throws(MacError) in
        try collections.remove(removed.font, from: name)
        objects[name]?[removed.font] = nil
    }
}

/// FCFontDescriptorCreateWithFontAttributes: a descriptor of the family, name, face, visible name, size and
/// color a dictionary has under the attributes' keys, which the caller owns. NULL when it isn't a dictionary or
/// has none of them.
@c(FCFontDescriptorCreateWithFontAttributes)
public func fontDescriptorCreateWithFontAttributes(_ attributes: UnsafeRawPointer?) -> UnsafeRawPointer? {
    guard let given = object(attributes), CFGetTypeID(given) == CFDictionaryGetTypeID() else { return nil }
    let dictionary = unsafeBitCast(given, to: CFDictionary.self)
    func value(_ key: AttributeKey) -> UnsafeRawPointer? {
        let units = Array(key.rawValue.utf16)
        guard let name = CFStringCreateWithCharacters(nil, units, units.count) else { return nil }
        return CFDictionaryGetValue(dictionary, Unmanaged.passUnretained(name).toOpaque())
    }
    var size: Double?
    if let number = object(value(.size)), CFGetTypeID(number) == CFNumberGetTypeID() {
        var read = 0.0
        if CFNumberGetValue(unsafeBitCast(number, to: CFNumber.self), .doubleType, &read) { size = read }
    }
    let font = FontDescription(name: text(value(.name)), family: text(value(.family)), face: text(value(.face)),
                               visibleName: text(value(.visibleName)), size: size)
    let color = object(value(.color))
    guard font != FontDescription() || color != nil else { return nil }
    return owned(FontDescriptor(font: font, color: color))
}

/// FCFontDescriptorCreateWithName: a descriptor of a font's name and size, which the caller owns. NULL with no
/// name.
@c(FCFontDescriptorCreateWithName)
public func fontDescriptorCreateWithName(_ fontName: UnsafeRawPointer?, _ size: Float) -> UnsafeRawPointer? {
    guard let name = text(fontName) else { return nil }
    return owned(FontDescriptor(font: FontDescription(name: name, size: Double(size))))
}
#endif
