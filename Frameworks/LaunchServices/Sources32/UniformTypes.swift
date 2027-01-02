// UTType.h's calls on uniform type identifiers in the 32-bit LaunchServices
// on Linux. Graphite's UniformTypeDatabase has the types and the rules; the
// strings, arrays and dictionaries here are Core Foundation's. Only the
// system's types are known: no bundle declares any here.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CoreFoundation
import Foundation
import GraphiteFiles

private let database = UniformTypeDatabase()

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

private func string(_ text: String) -> CFString? {
    let units = Array(text.utf16)
    return CFStringCreateWithCharacters(nil, units, units.count)
}

/// An array of strings, which keeps them.
private func array(_ texts: [String]) -> CFMutableArray? {
    var callBacks = kCFTypeArrayCallBacks
    guard let array = CFArrayCreateMutable(nil, 0, &callBacks) else { return nil }
    for text in texts {
        guard let string = string(text) else { return nil }
        CFArrayAppendValue(array, Unmanaged.passUnretained(string).toOpaque())
    }
    return array
}

private func set(_ dictionary: CFMutableDictionary, _ key: String, _ value: AnyObject?) {
    guard let key = string(key), let value else { return }
    CFDictionarySetValue(dictionary, Unmanaged.passUnretained(key).toOpaque(), Unmanaged.passUnretained(value).toOpaque())
}

private func dictionary() -> CFMutableDictionary? {
    var keys = kCFTypeDictionaryKeyCallBacks, values = kCFTypeDictionaryValueCallBacks
    return CFDictionaryCreateMutable(nil, 0, &keys, &values)
}

/// An object for a caller to release.
private func owned(_ object: AnyObject?) -> UnsafeRawPointer? {
    object.map { UnsafeRawPointer(Unmanaged.passRetained($0).toOpaque()) }
}

/// The types with a tag; none for a missing class or tag, or a tag its class can't have.
private func types(_ tagClass: UnsafeRawPointer?, _ tag: UnsafeRawPointer?, _ conformingTo: UnsafeRawPointer?) -> [UniformType] {
    guard let tagClass = text(tagClass), let tag = text(tag) else { return [] }
    return database.types(tag: tag, tagClass: tagClass, conformingTo: text(conformingTo))
}

/// UTTypeCreatePreferredIdentifierForTag: the identifier of the preferred
/// type with a tag that conforms to a type, if one is given, as a string
/// the caller releases. When no type is declared with the tag, it is a
/// dynamic identifier that holds the tag. NULL with no class or tag.
@c(UTTypeCreatePreferredIdentifierForTag)
public func utTypeCreatePreferredIdentifierForTag(_ tagClass: UnsafeRawPointer?, _ tag: UnsafeRawPointer?,
                                                  _ conformingTo: UnsafeRawPointer?) -> UnsafeRawPointer? {
    owned(types(tagClass, tag, conformingTo).first.flatMap { string($0.identifier) })
}

/// UTTypeCreateAllIdentifiersForTag: the identifiers of every type with a
/// tag, the preferred one first, as an array the caller releases; one
/// dynamic identifier when no type is declared with the tag.
@c(UTTypeCreateAllIdentifiersForTag)
public func utTypeCreateAllIdentifiersForTag(_ tagClass: UnsafeRawPointer?, _ tag: UnsafeRawPointer?,
                                             _ conformingTo: UnsafeRawPointer?) -> UnsafeRawPointer? {
    let identifiers = types(tagClass, tag, conformingTo).map(\.identifier)
    return identifiers.isEmpty ? nil : owned(array(identifiers))
}

/// UTTypeCopyPreferredTagWithClass: the first tag of a class that a type
/// has, as a string the caller releases, or NULL when it has none.
@c(UTTypeCopyPreferredTagWithClass)
public func utTypeCopyPreferredTagWithClass(_ identifier: UnsafeRawPointer?, _ tagClass: UnsafeRawPointer?) -> UnsafeRawPointer? {
    guard let identifier = text(identifier), let tagClass = text(tagClass) else { return nil }
    return owned(database.preferredTag(of: identifier, tagClass: tagClass).flatMap(string))
}

/// UTTypeEqual: whether two identifiers name the same type, in any case.
@c(UTTypeEqual)
public func utTypeEqual(_ identifier: UnsafeRawPointer?, _ other: UnsafeRawPointer?) -> UInt8 {
    guard let identifier = text(identifier), let other = text(other) else { return 0 }
    return database.areEqual(identifier, other) ? 1 : 0
}

/// UTTypeConformsTo: whether a type is another, or conforms to it, directly
/// or through the types it conforms to.
@c(UTTypeConformsTo)
public func utTypeConformsTo(_ identifier: UnsafeRawPointer?, _ other: UnsafeRawPointer?) -> UInt8 {
    guard let identifier = text(identifier), let other = text(other) else { return 0 }
    return database.conforms(identifier: identifier, to: other) ? 1 : 0
}

/// UTTypeCopyDescription: a declared type's description, as a string the
/// caller releases; NULL for a type that has none or isn't declared.
@c(UTTypeCopyDescription)
public func utTypeCopyDescription(_ identifier: UnsafeRawPointer?) -> UnsafeRawPointer? {
    guard let record = text(identifier).flatMap({ database.type($0) }), record.isDeclared else { return nil }
    return owned(record.description.flatMap(string))
}

/// UTTypeCopyDeclaration: a declared type's declaration, as a dictionary
/// the caller releases: its identifier, its description, the types it
/// conforms to, and its tags by class. NULL for a type that isn't declared.
@c(UTTypeCopyDeclaration)
public func utTypeCopyDeclaration(_ identifier: UnsafeRawPointer?) -> UnsafeRawPointer? {
    guard let record = text(identifier).flatMap({ database.type($0) }), record.isDeclared, !record.isDynamic,
          let declaration = dictionary(), let tags = dictionary() else { return nil }
    set(declaration, "UTTypeIdentifier", string(record.identifier))
    set(declaration, "UTTypeDescription", record.description.flatMap(string))
    set(declaration, "UTTypeReferenceURL", record.referenceURL.flatMap(string))
    if !record.conformsTo.isEmpty { set(declaration, "UTTypeConformsTo", array(record.conformsTo)) }
    for (tagClass, values) in record.tags { set(tags, tagClass, array(values)) }
    set(declaration, "UTTypeTagSpecification", tags)
    return owned(declaration)
}

/// UTTypeCopyDeclaringBundleURL: NULL. No bundle declares a type here.
@c(UTTypeCopyDeclaringBundleURL)
public func utTypeCopyDeclaringBundleURL(_ identifier: UnsafeRawPointer?) -> UnsafeRawPointer? { nil }
#endif
