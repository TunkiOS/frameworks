import CoreMedia
import CoreMediaPrivate
import Foundation

private func text(_ string: CFString?) -> String? { object(string, as: NSString.self) as String? }


private func identifier(_ string: CFString?) throws(MediaError) -> MetadataIdentifier {
    guard let text = text(string) else { throw MediaError(kCMMetadataIdentifierError_RequiredParameterMissing) }
    return try MetadataIdentifier(text)
}

// MARK: - Identifiers

@_cdecl("CMMetadataCreateIdentifierForKeyAndKeySpace") @implementation
public func CMMetadataCreateIdentifierForKeyAndKeySpace(_ allocator: CFAllocator?, _ key: CFTypeRef, _ keySpace: CFString,
                                                        _ identifierOut: UnsafeMutablePointer<CFString?>) -> OSStatus {
    create(identifierOut, missing: MediaError(kCMMetadataIdentifierError_RequiredParameterMissing)) { () throws(MediaError) in
        guard !isMissing(key), let space = text(keySpace) else { throw MediaError(kCMMetadataIdentifierError_RequiredParameterMissing) }
        let form: MetadataIdentifier.Key = switch key {
        case let text as String: .text(text)
        case let number as NSNumber: .number(number.int32Value)
        case let data as Data: .bytes(Array(data))
        default: throw MediaError(kCMMetadataIdentifierError_BadKeyType)
        }
        return try MetadataIdentifier(key: form, space: space).text as NSString
    }
}

@_cdecl("CMMetadataCreateKeyFromIdentifier") @implementation
public func CMMetadataCreateKeyFromIdentifier(_ allocator: CFAllocator?, _ identifierText: CFString,
                                              _ keyOut: UnsafeMutablePointer<CFTypeRef?>) -> OSStatus {
    create(keyOut, missing: MediaError(kCMMetadataIdentifierError_RequiredParameterMissing)) { () throws(MediaError) in
        switch try identifier(identifierText).key {
        case .text(let text): text as NSString
        case .number(let number): number as NSNumber
        case .bytes(let bytes): Data(bytes) as NSData
        }
    }
}

@_cdecl("CMMetadataCreateKeyFromIdentifierAsCFData") @implementation
public func CMMetadataCreateKeyFromIdentifierAsCFData(_ allocator: CFAllocator?, _ identifierText: CFString,
                                                      _ keyOut: UnsafeMutablePointer<CFData?>) -> OSStatus {
    create(keyOut, missing: MediaError(kCMMetadataIdentifierError_RequiredParameterMissing)) { () throws(MediaError) in
        Data(try identifier(identifierText).bytes) as NSData
    }
}

@_cdecl("CMMetadataCreateKeySpaceFromIdentifier") @implementation
public func CMMetadataCreateKeySpaceFromIdentifier(_ allocator: CFAllocator?, _ identifier: CFString,
                                                   _ keySpaceOut: UnsafeMutablePointer<CFString?>) -> OSStatus {
    create(keySpaceOut, missing: MediaError(kCMMetadataIdentifierError_RequiredParameterMissing)) { () throws(MediaError) in
        guard let text = text(identifier) else { throw MediaError(kCMMetadataIdentifierError_RequiredParameterMissing) }
        return try MetadataIdentifier.space(of: text) as NSString
    }
}

// MARK: - Types of values

private let registry = MetadataTypeRegistry()

// Strings and arrays that a program gets without releasing them. The same is given out for the same content.
private let shared = MetadataObjects()

private final class MetadataObjects: @unchecked Sendable {
    private let lock = NSLock()
    private var objects: [NSObject: NSObject] = [:]

    func keep(_ object: NSObject) -> NSObject {
        lock.withLock {
            if let kept = objects[object] { return kept }
            objects[object] = object
            return object
        }
    }
}

private func lasting<Reference: AnyObject>(_ object: NSObject?) -> Unmanaged<Reference>? { object.map { borrowed(shared.keep($0)) } }

/// The same for a function whose header promises an object, which Apple's doesn't always give.
private func promised<Reference: AnyObject>(_ object: NSObject?) -> Unmanaged<Reference> {
    unsafeBitCast(lasting(object) as Unmanaged<Reference>?, to: Unmanaged<Reference>.self)
}

@_cdecl("CMMetadataDataTypeRegistryRegisterDataType") @implementation
public func CMMetadataDataTypeRegistryRegisterDataType(_ dataType: CFString, _ description: CFString, _ conformingDataTypes: CFArray) -> OSStatus {
    guard let name = text(dataType), let parents = object(conformingDataTypes, as: NSArray.self) as? [String] else {
        return kCMMetadataDataTypeRegistryError_RequiredParameterMissing
    }
    return status { () throws(MediaError) in try registry.register(name, description: text(description) ?? "", parents: parents) }
}

@_cdecl("CMMetadataDataTypeRegistryDataTypeIsRegistered") @implementation
public func CMMetadataDataTypeRegistryDataTypeIsRegistered(_ dataType: CFString) -> Bool { text(dataType).map(registry.isRegistered) ?? false }

@_cdecl("CMMetadataDataTypeRegistryGetDataTypeDescription") @implementation
public func CMMetadataDataTypeRegistryGetDataTypeDescription(_ dataType: CFString) -> Unmanaged<CFString> {
    promised(text(dataType).flatMap(registry.description).map { $0 as NSString })
}

@_cdecl("CMMetadataDataTypeRegistryGetConformingDataTypes") @implementation
public func CMMetadataDataTypeRegistryGetConformingDataTypes(_ dataType: CFString) -> Unmanaged<CFArray> {
    promised(text(dataType).flatMap(registry.parents).map { $0 as NSArray })
}

@_cdecl("CMMetadataDataTypeRegistryDataTypeConformsToDataType") @implementation
public func CMMetadataDataTypeRegistryDataTypeConformsToDataType(_ dataType: CFString, _ conformsToDataType: CFString) -> Bool {
    guard let name = text(dataType), let other = text(conformsToDataType) else { return false }
    return registry.conforms(name, to: other)
}

@_cdecl("CMMetadataDataTypeRegistryGetBaseDataTypes") @implementation
public func CMMetadataDataTypeRegistryGetBaseDataTypes() -> Unmanaged<CFArray>? { lasting(registry.baseNames as NSArray) }

@_cdecl("CMMetadataDataTypeRegistryDataTypeIsBaseDataType") @implementation
public func CMMetadataDataTypeRegistryDataTypeIsBaseDataType(_ dataType: CFString) -> Bool { text(dataType).map(registry.isBase) ?? false }

@_cdecl("CMMetadataDataTypeRegistryGetBaseDataTypeForConformingDataType") @implementation
public func CMMetadataDataTypeRegistryGetBaseDataTypeForConformingDataType(_ dataType: CFString) -> Unmanaged<CFString> {
    promised(text(dataType).flatMap(registry.base).map { $0 as NSString })
}

// MARK: - Format descriptions

/// The keys of a metadata format, each with the number that the samples know it by.
private struct KeyTable {
    typealias Entry = [String: NSObject]
    private(set) var entries: [Int: Entry] = [:]

    init() {}

    init(_ reference: AnyObject?) throws(MediaError) {
        guard let format = format(reference), format.mediaType == kCMMediaType_Metadata else { throw .badFormat }
        let table = format.extensions?[kCMFormatDescriptionExtensionKey_MetadataKeyTable] as? [String: Entry] ?? [:]
        for (id, entry) in table { if let id = Int(id) { entries[id] = entry } }
    }

    /// Keys as a program that knows the numbers gives them. Of those with one number, the first counts, and one without is left out.
    init(keys: [Entry]) {
        for key in keys {
            guard let id = (key[kCMMetadataFormatDescriptionKey_LocalID as String] as? NSNumber)?.intValue, entries[id] == nil else { continue }
            entries[id] = key
        }
    }

    /// Adds a key under the next number, unless there is the same already.
    mutating func add(_ entry: Entry) {
        let id = kCMMetadataFormatDescriptionKey_LocalID as String
        var entry = entry
        entry[id] = nil
        for known in entries.values {
            var known = known
            known[id] = nil
            if known == entry { return }
        }
        let next = (entries.keys.max() ?? 0) + 1
        entry[id] = next as NSNumber
        entries[next] = entry
    }

    mutating func add(specifications: CFArray) throws(MediaError) {
        guard let list = object(specifications, as: NSArray.self), list.count > 0 else { throw .badFormat }
        for specification in list { add(try Self.entry(for: specification as? NSDictionary ?? [:])) }
    }

    /// How a file writes a type: the number of a basic one, or the name of another.
    private static func type(_ name: String) throws(MediaError) -> Entry {
        let isBase = registry.isBase(name)
        let code = isBase ? metadataTypeCode(of: name) : nil
        guard registry.isRegistered(name) else { throw .badFormat }
        if isBase, code == nil { throw MediaError(kCMFormatDescriptionError_AllocationFailed) }
        return [
            kCMMetadataFormatDescriptionKey_DataType as String: (code.map { code in withUnsafeBytes(of: code.bigEndian) { Data($0) } }
                                                                 ?? Data(name.utf8)) as NSData,
            kCMMetadataFormatDescriptionKey_DataTypeNamespace as String: NSNumber(value: isBase ? 0 : 1),
        ]
    }

    private static func entry(for specification: NSDictionary) throws(MediaError) -> Entry {
        guard let name = specification[kCMMetadataFormatDescriptionMetadataSpecificationKey_Identifier] as? String,
              let type = specification[kCMMetadataFormatDescriptionMetadataSpecificationKey_DataType] as? String else { throw .badFormat }
        let identifier = try MetadataIdentifier(name)
        let space = identifier.space == "org.id3" ? "id3 " : identifier.space == "icy" ? "icy " : identifier.space
        // A file has four bytes for the space.
        guard space.utf8.count <= 4 else { throw .badFormat }
        var entry = try Self.type(type)
        entry[kCMMetadataFormatDescriptionKey_Namespace as String] = space.utf8.reduce(UInt32(0)) { $0 << 8 | UInt32($1) } as NSNumber
        entry[kCMMetadataFormatDescriptionKey_Value as String] = Data(identifier.bytes) as NSData
        var parents: [Entry] = []
        for parent in registry.parents(of: type) ?? [] { parents.append(try Self.type(parent)) }
        if !parents.isEmpty { entry[kCMMetadataFormatDescriptionKey_ConformingDataTypes as String] = parents as NSArray }
        for (key, own) in [
            (kCMMetadataFormatDescriptionMetadataSpecificationKey_ExtendedLanguageTag, kCMMetadataFormatDescriptionKey_LanguageTag),
            (kCMMetadataFormatDescriptionMetadataSpecificationKey_StructuralDependency, kCMMetadataFormatDescriptionKey_StructuralDependency),
            (kCMMetadataFormatDescriptionMetadataSpecificationKey_SetupData, kCMMetadataFormatDescriptionKey_SetupData),
        ] { if let value = specification[key] as? NSObject { entry[own as String] = value } }
        return entry
    }

    var identifiers: [String] {
        var result: [String] = []
        for (_, entry) in entries.sorted(by: { $0.key < $1.key }) {
            guard let code = (entry[kCMMetadataFormatDescriptionKey_Namespace as String] as? NSNumber)?.uint32Value,
                  let value = entry[kCMMetadataFormatDescriptionKey_Value as String] as? Data else { continue }
            let bytes = withUnsafeBytes(of: code.bigEndian) { Array($0.drop { $0 == 0 }) }
            let space = String(decoding: bytes, as: UTF8.self)
            let name = MetadataIdentifier(uncheckedSpace: space == "id3 " ? "org.id3" : space, bytes: Array(value)).text
            if !result.contains(name) { result.append(name) }
        }
        return result
    }

    var extensions: NSDictionary? {
        if entries.isEmpty { return nil }
        let table = Dictionary(uniqueKeysWithValues: entries.map { (String($0.key), $0.value) })
        return [kCMFormatDescriptionExtensionKey_MetadataKeyTable: table] as NSDictionary
    }
}

private func makeFormat(_ type: CMMetadataFormatType?, _ out: UnsafeMutablePointer<CMMetadataFormatDescription?>,
                        _ body: () throws(MediaError) -> KeyTable) -> OSStatus {
    create(out, missing: .badFormat) { () throws(MediaError) in
        try FormatDescriptionObject(kCMMediaType_Metadata, type ?? kCMMetadataFormatType_Boxed, try body().extensions)
    }
}

@_cdecl("CMMetadataFormatDescriptionCreateWithKeys") @implementation
public func CMMetadataFormatDescriptionCreateWithKeys(_ allocator: CFAllocator?, _ metadataType: CMMetadataFormatType, _ keys: CFArray?,
                                                      _ formatDescriptionOut: UnsafeMutablePointer<CMMetadataFormatDescription?>) -> OSStatus {
    makeFormat(metadataType, formatDescriptionOut) { () throws(MediaError) in
        // Only the format with a table needs keys.
        if metadataType != kCMMetadataFormatType_Boxed { return KeyTable() }
        guard let keys = object(keys, as: NSArray.self) as? [KeyTable.Entry], !keys.isEmpty else { throw .badFormat }
        return KeyTable(keys: keys)
    }
}

@_cdecl("CMMetadataFormatDescriptionCreateWithMetadataSpecifications") @implementation
public func CMMetadataFormatDescriptionCreateWithMetadataSpecifications(
    _ allocator: CFAllocator?, _ metadataType: CMMetadataFormatType, _ metadataSpecifications: CFArray,
    _ formatDescriptionOut: UnsafeMutablePointer<CMMetadataFormatDescription?>) -> OSStatus {
    makeFormat(metadataType, formatDescriptionOut) { () throws(MediaError) in
        var table = KeyTable()
        try table.add(specifications: metadataSpecifications)
        return table
    }
}

@_cdecl("CMMetadataFormatDescriptionCreateWithMetadataFormatDescriptionAndMetadataSpecifications") @implementation
public func CMMetadataFormatDescriptionCreateWithMetadataFormatDescriptionAndMetadataSpecifications(
    _ allocator: CFAllocator?, _ sourceDescription: CMMetadataFormatDescription, _ metadataSpecifications: CFArray,
    _ formatDescriptionOut: UnsafeMutablePointer<CMMetadataFormatDescription?>) -> OSStatus {
    makeFormat(format(sourceDescription)?.subType, formatDescriptionOut) { () throws(MediaError) in
        var table = try KeyTable(sourceDescription)
        try table.add(specifications: metadataSpecifications)
        return table
    }
}

@_cdecl("CMMetadataFormatDescriptionCreateByMergingMetadataFormatDescriptions") @implementation
public func CMMetadataFormatDescriptionCreateByMergingMetadataFormatDescriptions(
    _ allocator: CFAllocator?, _ sourceDescription: CMMetadataFormatDescription, _ otherSourceDescription: CMMetadataFormatDescription,
    _ formatDescriptionOut: UnsafeMutablePointer<CMMetadataFormatDescription?>) -> OSStatus {
    makeFormat(format(sourceDescription)?.subType, formatDescriptionOut) { () throws(MediaError) in
        var table = try KeyTable(sourceDescription)
        for (_, entry) in try KeyTable(otherSourceDescription).entries.sorted(by: { $0.key < $1.key }) { table.add(entry) }
        return table
    }
}

@_cdecl("CMMetadataFormatDescriptionGetKeyWithLocalID") @implementation
public func CMMetadataFormatDescriptionGetKeyWithLocalID(_ desc: CMMetadataFormatDescription, _ localKeyID: OSType) -> Unmanaged<CFDictionary>? {
    let table = format(desc)?.extensions?[kCMFormatDescriptionExtensionKey_MetadataKeyTable] as? NSDictionary
    return (table?[String(localKeyID)] as? NSDictionary).map(borrowed)
}

@_cdecl("CMMetadataFormatDescriptionGetIdentifiers") @implementation
public func CMMetadataFormatDescriptionGetIdentifiers(_ desc: CMMetadataFormatDescription) -> Unmanaged<CFArray>? {
    guard let names = try? KeyTable(desc).identifiers, !names.isEmpty else { return nil }
    return lasting(names as NSArray)
}
