// HIArchive.h, and what HIObject.h has for archiving and accessibility, for
// the 32-bit HIToolbox off Apple platforms. HIToolboxPrivate's ObjectArchive
// keeps the keys and objects; this file keeps the values as Core Foundation
// objects, calls the objects' handlers and turns the whole into a binary
// property list. The header names that format, but not what is in it: how the
// list is laid out is our own, so an archive made on a Mac isn't understood.

#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CoreFoundation
import GraphiteCore
import GraphiteEvents
import HIToolboxHeaders
import HIToolboxPrivate

@_silgen_name("HIToolboxSetArchiveFinalizer")
private func setArchiveFinalizer(_ finalizer: @convention(c) (UnsafeRawPointer?) -> Void)

@_silgen_name("HIToolboxArchiveTypeID")
private func archiveTypeID() -> UInt

@_silgen_name("HIToolboxCreateArchiveInstance")
private func createArchiveInstance() -> UnsafeRawPointer?

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let memoryFull: Int32 = -108

/// A Core Foundation object retained for as long as this is kept.
private final class Held {
    let address: UInt

    init(_ address: UInt) {
        retain(address)
        self.address = address
    }

    /// Takes over a reference the caller owns.
    init(owning value: CFTypeRef) { address = UInt(bitPattern: Unmanaged.passRetained(value).toOpaque()) }

    deinit { release(address) }

    var pointer: UnsafeRawPointer? { UnsafeRawPointer(bitPattern: address) }
}

private typealias Contents = ObjectArchive<Held>

private final class Archive {
    let contents: Contents
    let options: UInt32

    init(_ contents: Contents, options: UInt32 = 0) {
        self.contents = contents
        self.options = options
    }

    /// kHIArchiveDecodeSuperclassForUnregisteredObjects.
    var allowsSuperclass: Bool { options & 1 != 0 }
    /// kHIArchiveDecodingForEditor.
    var isForEditor: Bool { options & 2 != 0 }

    deinit { for object in contents.decoded.values { release(object) } }
}

private enum Archives {
    nonisolated(unsafe) static var all: [UInt: Archive] = [:]

    static let setUp: Void = setArchiveFinalizer { pointer in
        guard let pointer else { return }
        all[UInt(bitPattern: pointer)] = nil
    }

    /// A new archive reference, which the caller owns.
    static func make(_ archive: Archive) -> OpaquePointer? {
        _ = setUp
        guard let made = createArchiveInstance() else { return nil }
        all[UInt(bitPattern: made)] = archive
        return OpaquePointer(made)
    }
}

/// Does something with an archive and a key; the result code.
private func with(_ archive: OpaquePointer?, _ key: UnsafeRawPointer?,
                  _ work: (Archive, String) throws(ToolboxStatus) -> Void) -> Int32 {
    guard let archive, let found = Archives.all[UInt(bitPattern: UnsafeRawPointer(archive))], let name = string(key) else {
        return parameterError
    }
    do throws(ToolboxStatus) { try work(found, name) } catch { return error.status }
    return noError
}

private func type(of address: UInt) -> CFTypeID? {
    UnsafeRawPointer(bitPattern: address).map { CFGetTypeID(Unmanaged<CFTypeRef>.fromOpaque($0).takeUnretainedValue()) }
}

// MARK: Property lists

private func makeDictionary() -> CFMutableDictionary? {
    CFDictionaryCreateMutable(nil, 0, [kCFTypeDictionaryKeyCallBacks], [kCFTypeDictionaryValueCallBacks])
}

private func set(_ dictionary: CFMutableDictionary, _ key: String, _ value: UnsafeRawPointer?) {
    guard let value, let name = createString(key) else { return }
    CFDictionarySetValue(dictionary, name, value)
    release(UInt(bitPattern: name))
}

private func set(_ dictionary: CFMutableDictionary, _ key: String, text: String?) {
    guard let text, let made = createString(text) else { return }
    set(dictionary, key, made)
    release(UInt(bitPattern: made))
}

private func value(_ dictionary: CFDictionary, _ key: String) -> UnsafeRawPointer? {
    guard let name = createString(key) else { return nil }
    defer { release(UInt(bitPattern: name)) }
    return CFDictionaryGetValue(dictionary, name)
}

private func dictionary(_ pointer: UnsafeRawPointer?) -> CFDictionary? {
    guard let pointer else { return nil }
    let value = Unmanaged<CFTypeRef>.fromOpaque(pointer).takeUnretainedValue()
    return CFGetTypeID(value) == CFDictionaryGetTypeID() ? unsafeBitCast(value, to: CFDictionary.self) : nil
}

private func forEach(_ dictionary: CFDictionary, _ work: (String, UnsafeRawPointer) -> Void) {
    let count = CFDictionaryGetCount(dictionary)
    var keys = [UnsafeRawPointer?](repeating: nil, count: count), values = keys
    CFDictionaryGetKeysAndValues(dictionary, &keys, &values)
    for (key, value) in zip(keys, values) {
        if let name = string(key), let value { work(name, value) }
    }
}

/// The records as an array, each a dictionary with its class, its custom
/// data, its values, and the numbers of the records it refers to.
private func propertyList(_ records: [Contents.Record]) -> CFMutableArray? {
    guard let list = CFArrayCreateMutable(nil, 0, [kCFTypeArrayCallBacks]) else { return nil }
    for record in records {
        guard let entry = makeDictionary(), let values = makeDictionary(), let objects = makeDictionary() else { return nil }
        set(entry, "class", text: record.classIdentifier)
        set(entry, "superclass", text: record.superclassIdentifier)
        set(entry, "custom", record.customData?.pointer)
        for (key, stored) in record.entries {
            switch stored {
            case .value(let held): set(values, key, held.pointer)
            case .object(let index): set(objects, key, text: String(index))
            }
        }
        set(entry, "values", Unmanaged.passUnretained(values).toOpaque())
        set(entry, "objects", Unmanaged.passUnretained(objects).toOpaque())
        CFArrayAppendValue(list, Unmanaged.passUnretained(entry).toOpaque())
    }
    return list
}

/// The records an array holds, or nil if it isn't one of ours.
private func records(_ list: CFTypeRef) -> [Contents.Record]? {
    guard CFGetTypeID(list) == CFArrayGetTypeID() else { return nil }
    let array = unsafeBitCast(list, to: CFArray.self)
    var records: [Contents.Record] = []
    for index in 0 ..< CFArrayGetCount(array) {
        guard let entry = dictionary(CFArrayGetValueAtIndex(array, index)), let name = string(value(entry, "class")),
              let values = dictionary(value(entry, "values")), let objects = dictionary(value(entry, "objects")) else { return nil }
        var record = Contents.Record(classIdentifier: name, superclassIdentifier: string(value(entry, "superclass")))
        if let custom = value(entry, "custom") {
            guard dictionary(custom) != nil else { return nil }
            record.customData = Held(UInt(bitPattern: custom))
        }
        forEach(values) { key, value in record.entries[key] = .value(Held(UInt(bitPattern: value))) }
        // A number that isn't one refers to no record, which is refused.
        forEach(objects) { key, value in record.entries[key] = .object(string(value).flatMap { Int($0) } ?? -1) }
        records.append(record)
    }
    return records
}

// MARK: HIArchive

@c(HIArchiveGetTypeID)
public func hiArchiveGetTypeID() -> UInt { archiveTypeID() }

/// HIArchiveCreateForEncoding: a new, empty archive to write.
@c(HIArchiveCreateForEncoding)
public func hiArchiveCreateForEncoding(_ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = Archives.make(Archive(Contents()))
    return output.pointee == nil ? memoryFull : noError
}

/// HIArchiveCreateForDecoding: an archive read from data. Data that isn't
/// one of our archives is refused.
@c(HIArchiveCreateForDecoding)
public func hiArchiveCreateForDecoding(_ data: UnsafeRawPointer?, _ options: UInt32, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = nil
    guard let data, options & ~3 == 0 else { return parameterError }
    let given = Unmanaged<CFTypeRef>.fromOpaque(data).takeUnretainedValue()
    guard CFGetTypeID(given) == CFDataGetTypeID(),
          let list = CFPropertyListCreateWithData(nil, unsafeBitCast(given, to: CFData.self), 0, nil, nil)?.takeRetainedValue(),
          let found = records(list), let contents = Contents(reading: found) else { return parameterError }
    output.pointee = Archives.make(Archive(contents, options: options))
    return output.pointee == nil ? memoryFull : noError
}

/// HIArchiveCopyEncodedData: the archive as data, after which nothing more
/// can be written to it.
@c(HIArchiveCopyEncodedData)
public func hiArchiveCopyEncodedData(_ archive: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = nil
    guard let archive, let found = Archives.all[UInt(bitPattern: UnsafeRawPointer(archive))] else { return parameterError }
    let finished: [Contents.Record]
    do throws(ToolboxStatus) { finished = try found.contents.finish() } catch { return error.status }
    guard let list = propertyList(finished),
          let data = CFPropertyListCreateData(nil, list, .binaryFormat_v1_0, 0, nil)?.takeRetainedValue()
    else { return memoryFull }
    output.pointee = Unmanaged.passRetained(data).toOpaque()
    return noError
}

@c(HIArchiveEncodeBoolean)
public func hiArchiveEncodeBoolean(_ archive: OpaquePointer?, _ key: UnsafeRawPointer?, _ value: UInt8) -> Int32 {
    with(archive, key) { archive, key throws(ToolboxStatus) in
        guard let boolean: CFBoolean = value != 0 ? kCFBooleanTrue : kCFBooleanFalse else { throw ToolboxStatus(memoryFull) }
        try archive.contents.encode(Held(owning: boolean), for: key)
    }
}

@c(HIArchiveEncodeNumber)
public func hiArchiveEncodeNumber(_ archive: OpaquePointer?, _ key: UnsafeRawPointer?, _ type: Int, _ value: UnsafeRawPointer?) -> Int32 {
    with(archive, key) { archive, key throws(ToolboxStatus) in
        guard let value, let type = CFNumberType(rawValue: type) else { throw ToolboxStatus(parameterError) }
        guard let number = CFNumberCreate(nil, type, value) else { throw ToolboxStatus(memoryFull) }
        try archive.contents.encode(Held(owning: number), for: key)
    }
}

private func bytes<T>(of value: T) -> [UInt8] { withUnsafeBytes(of: value) { Array($0) } }

/// An HIObject event that carries an archive and whether it is an editor's.
private func event(_ type: GraphiteEvents.EventType, archive: OpaquePointer?, isForEditor: Bool? = nil) -> EventReference {
    let made = EventReference(CarbonEvent(type: type, time: currentEventTime()))
    if let archive {
        made.setParameter(HIObjectEvent.archiveParameter, type: HIObjectEvent.coreFoundationType,
                          bytes: bytes(of: UInt(bitPattern: UnsafeRawPointer(archive))))
    }
    if let isForEditor {
        made.setParameter(HIObjectEvent.editorParameter, type: HIObjectEvent.booleanType, bytes: [isForEditor ? 1 : 0])
    }
    return made
}

/// Asks an object to encode itself. The class its custom data names is the
/// one stored, as an editor holds an object of a class it doesn't have.
private func encode(_ object: HIObjectInstance, for key: String, in archive: Archive, _ reference: OpaquePointer?) throws(ToolboxStatus) {
    guard !object.isArchivingIgnored else { throw ToolboxStatus(ObjectArchiveStatus.objectIgnoresArchiving) }
    let custom = dictionary(UnsafeRawPointer(bitPattern: object.customArchiveData))
    guard let name = custom.flatMap({ string(value($0, "com.apple.classid")) }) ?? object.classIdentifier else {
        throw ToolboxStatus(ObjectArchiveStatus.objectIgnoresArchiving)
    }
    let record = Contents.Record(classIdentifier: name,
                                 superclassIdentifier: custom.flatMap { string(value($0, "com.apple.superclassid")) }
                                     ?? object.objectClass?.type.base?.identifier,
                                 customData: custom == nil ? nil : Held(object.customArchiveData))
    try archive.contents.encodeObject(object.address, as: record, for: key) {
        if case .error(let status) = object.target.send(event(HIObjectEvent.encode, archive: reference)) { return status }
        return noError
    }
}

/// HIArchiveEncodeCFType: an HIObject, which encodes itself, or a copy of
/// anything a property list can hold.
@c(HIArchiveEncodeCFType)
public func hiArchiveEncodeCFType(_ reference: OpaquePointer?, _ key: UnsafeRawPointer?, _ value: UnsafeRawPointer?) -> Int32 {
    with(reference, key) { archive, key throws(ToolboxStatus) in
        guard let value else { throw ToolboxStatus(parameterError) }
        if let object = HIObjectInstance.at(UInt(bitPattern: value)) { return try encode(object, for: key, in: archive, reference) }
        let given = Unmanaged<CFTypeRef>.fromOpaque(value).takeUnretainedValue()
        guard CFPropertyListIsValid(given, .binaryFormat_v1_0),
              let copy = CFPropertyListCreateDeepCopy(nil, given, 0) else { throw ToolboxStatus(parameterError) }
        try archive.contents.encode(Held(owning: copy), for: key)
    }
}

/// The value under a key, if it is of a type.
private func decode(_ archive: Archive, _ key: String, _ wanted: CFTypeID) throws(ToolboxStatus) -> CFTypeRef {
    guard case .value(let held) = try archive.contents.entry(for: key), type(of: held.address) == wanted, let pointer = held.pointer
    else { throw ToolboxStatus(parameterError) }
    return Unmanaged<CFTypeRef>.fromOpaque(pointer).takeUnretainedValue()
}

@c(HIArchiveDecodeBoolean)
public func hiArchiveDecodeBoolean(_ archive: OpaquePointer?, _ key: UnsafeRawPointer?, _ output: UnsafeMutablePointer<UInt8>?) -> Int32 {
    with(archive, key) { archive, key throws(ToolboxStatus) in
        guard let output else { throw ToolboxStatus(parameterError) }
        let found = try decode(archive, key, CFBooleanGetTypeID())
        output.pointee = CFBooleanGetValue(unsafeBitCast(found, to: CFBoolean.self)) ? 1 : 0
    }
}

/// HIArchiveDecodeNumber: the number converted to the type asked for.
@c(HIArchiveDecodeNumber)
public func hiArchiveDecodeNumber(_ archive: OpaquePointer?, _ key: UnsafeRawPointer?, _ type: Int, _ output: UnsafeMutableRawPointer?) -> Int32 {
    with(archive, key) { archive, key throws(ToolboxStatus) in
        guard let output, let type = CFNumberType(rawValue: type) else { throw ToolboxStatus(parameterError) }
        let found = try decode(archive, key, CFNumberGetTypeID())
        // It still gives the nearest number when that isn't exact.
        _ = CFNumberGetValue(unsafeBitCast(found, to: CFNumber.self), type, output)
    }
}

/// Makes an object from its record: of its class or, if the archive's
/// options allow and that isn't registered, of its superclass with the
/// record's custom data attached.
private func make(_ record: Contents.Record, from archive: Archive, _ reference: OpaquePointer?) -> Result<UInt, ToolboxStatus> {
    var name = record.classIdentifier
    if archive.allowsSuperclass, HIObjectClassRegistry.shared[name] == nil, let base = record.superclassIdentifier { name = base }
    guard let identifier = createString(name) else { return .failure(ToolboxStatus(memoryFull)) }
    defer { release(UInt(bitPattern: identifier)) }
    let initialization = event(HIObjectEvent.initialize, archive: reference, isForEditor: archive.isForEditor)
    var made: OpaquePointer?
    let status = createObject(identifier, borrowed(initialization), &made)
    guard status == noError, let made, let object = HIObjectInstance.at(UInt(bitPattern: UnsafeRawPointer(made))) else {
        return .failure(ToolboxStatus(status == noError ? parameterError : status))
    }
    if archive.allowsSuperclass, let custom = record.customData { attach(custom.address, to: object) }
    let created = event(HIObjectEvent.createdFromArchive, archive: nil, isForEditor: archive.isForEditor)
    created.setParameter(HIObjectEvent.instanceParameter, type: HIObjectEvent.objectType, bytes: bytes(of: object.address))
    _ = object.target.send(created, toAllHandlers: true)
    return .success(object.address)
}

/// HIArchiveCopyDecodedCFType: a value, or an object made from what it
/// encoded; an object encoded twice is one object again.
@c(HIArchiveCopyDecodedCFType)
public func hiArchiveCopyDecodedCFType(_ reference: OpaquePointer?, _ key: UnsafeRawPointer?,
                                       _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    output?.pointee = nil
    return with(reference, key) { archive, key throws(ToolboxStatus) in
        guard let output else { throw ToolboxStatus(parameterError) }
        let address: UInt
        switch try archive.contents.entry(for: key) {
        case .value(let held): address = held.address
        case .object(let index):
            address = try archive.contents.object(at: index) { make($0, from: archive, reference) }
        }
        retain(address)
        output.pointee = UnsafeRawPointer(bitPattern: address)
    }
}

// MARK: HIObject

private func object(_ pointer: OpaquePointer?) -> HIObjectInstance? {
    pointer.flatMap { HIObjectInstance.at(UInt(bitPattern: UnsafeRawPointer($0))) }
}

private let releasesCustomData: Void = addToolboxObjectFinalizer { address in
    if let data = customData.removeValue(forKey: address) { release(data) }
}

/// The custom data of the objects that have some, released with them.
nonisolated(unsafe) private var customData: [UInt: UInt] = [:]

private func attach(_ data: UInt, to object: HIObjectInstance) {
    _ = releasesCustomData
    retain(data)
    release(object.customArchiveData)
    object.customArchiveData = data
    customData[object.address] = data == 0 ? nil : data
}

@c(HIObjectSetArchivingIgnored)
public func hiObjectSetArchivingIgnored(_ pointer: OpaquePointer?, _ ignored: UInt8) -> Int32 {
    guard let found = object(pointer) else { return parameterError }
    found.isArchivingIgnored = ignored != 0
    return noError
}

/// HIObjectSetCustomArchiveData: the dictionary archived with the object,
/// or NULL for none.
@c(HIObjectSetCustomArchiveData)
public func hiObjectSetCustomArchiveData(_ pointer: OpaquePointer?, _ data: UnsafeRawPointer?) -> Int32 {
    guard let found = object(pointer), data == nil || dictionary(data) != nil else { return parameterError }
    attach(UInt(bitPattern: data), to: found)
    return noError
}

/// HIObjectCopyCustomArchiveData: the dictionary, or NULL if there is none.
@c(HIObjectCopyCustomArchiveData)
public func hiObjectCopyCustomArchiveData(_ pointer: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = nil
    guard let found = object(pointer) else { return parameterError }
    retain(found.customArchiveData)
    output.pointee = UnsafeRawPointer(bitPattern: found.customArchiveData)
    return noError
}

@c(HIObjectSetAccessibilityIgnored)
public func hiObjectSetAccessibilityIgnored(_ pointer: OpaquePointer?, _ ignored: UInt8) -> Int32 {
    guard let found = object(pointer) else { return parameterError }
    found.isAccessibilityIgnored = ignored != 0
    return noError
}

@c(HIObjectIsAccessibilityIgnored)
public func hiObjectIsAccessibilityIgnored(_ pointer: OpaquePointer?) -> UInt8 {
    object(pointer)?.isAccessibilityIgnored == true ? 1 : 0
}

// MARK: Accessibility a program supplies

/// What a program has said of an object's accessibility: the attributes of its elements, by identifier and name,
/// and the elements it gives in place of its parent, its window and its top-level element. Each is retained
/// until it is replaced or the object goes.
private struct SuppliedAccessibility {
    var attributes: [UInt64: [String: UInt]] = [:]
    var containment: [UInt] = [0, 0, 0]

    var isEmpty: Bool { attributes.isEmpty && containment.allSatisfy { $0 == 0 } }
}

nonisolated(unsafe) private var suppliedAccessibility: [UInt: SuppliedAccessibility] = [:]

private let releasesSuppliedAccessibility: Void = addToolboxObjectFinalizer { address in
    guard let supplied = suppliedAccessibility.removeValue(forKey: address) else { return }
    for named in supplied.attributes.values { named.values.forEach(release) }
    supplied.containment.forEach(release)
}

/// HIObjectSetAuxiliaryAccessibilityAttribute: keeps a value for an attribute of the element an object and an
/// identifier name, in place of any it had; NULL takes the attribute away. paramErr for what isn't an object
/// and for no name. Nothing asks an object here for its attributes, so nothing reads what is kept.
@c(HIObjectSetAuxiliaryAccessibilityAttribute)
public func hiObjectSetAuxiliaryAccessibilityAttribute(_ pointer: OpaquePointer?, _ identifier: UInt64, _ name: UnsafeRawPointer?,
                                                       _ data: UnsafeRawPointer?) -> Int32 {
    guard let pointer, object(pointer) != nil, let name = string(name) else { return parameterError }
    _ = releasesSuppliedAccessibility
    let address = UInt(bitPattern: UnsafeRawPointer(pointer))
    var supplied = suppliedAccessibility[address] ?? SuppliedAccessibility()
    let value = UInt(bitPattern: data)
    retain(value)
    if let previous = supplied.attributes[identifier]?[name] { release(previous) }
    supplied.attributes[identifier, default: [:]][name] = value == 0 ? nil : value
    if supplied.attributes[identifier]?.isEmpty == true { supplied.attributes[identifier] = nil }
    suppliedAccessibility[address] = supplied.isEmpty ? nil : supplied
    return noError
}

/// HIObjectOverrideAccessibilityContainment: keeps the elements an object is to give as its parent, its window
/// and its top-level element, in place of any it had; NULL for one goes back to the object's own. paramErr for
/// what isn't an object. Nothing asks an object here for its attributes, so nothing reads what is kept.
@c(HIObjectOverrideAccessibilityContainment)
public func hiObjectOverrideAccessibilityContainment(_ pointer: OpaquePointer?, _ parent: UnsafeRawPointer?, _ window: UnsafeRawPointer?,
                                                     _ topLevel: UnsafeRawPointer?) -> Int32 {
    guard let pointer, object(pointer) != nil else { return parameterError }
    _ = releasesSuppliedAccessibility
    let address = UInt(bitPattern: UnsafeRawPointer(pointer))
    var supplied = suppliedAccessibility[address] ?? SuppliedAccessibility()
    let wanted = [UInt(bitPattern: parent), UInt(bitPattern: window), UInt(bitPattern: topLevel)]
    wanted.forEach(retain)
    supplied.containment.forEach(release)
    supplied.containment = wanted
    suppliedAccessibility[address] = supplied.isEmpty ? nil : supplied
    return noError
}
#endif
