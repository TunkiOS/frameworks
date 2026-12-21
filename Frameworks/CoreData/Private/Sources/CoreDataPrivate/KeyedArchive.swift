#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif

// Keyed archives as NSKeyedArchiver lays them out in a property list: a
// dictionary whose "$objects" array holds every archived object, where an
// object is a dictionary of its encoded keys and refers to others (and to
// its class description, under "$class") by UID index into that array, and
// whose "$top" names the root objects. Index 0 is the "$null" placeholder.

/// A keyed archive read from a binary property list.
public struct KeyedArchive: Sendable {
    /// Every archived object, by index.
    public let objects: [PropertyListValue]
    /// The named root objects.
    public let top: PropertyListValue

    /// Why bytes are not a keyed archive.
    public enum ArchiveError: Error, Equatable, Sendable {
        /// The property list is not laid out as a keyed archive.
        case notKeyedArchive
    }

    /// Reads an archive from binary property list bytes.
    public init(bytes: [UInt8]) throws {
        let root = try BinaryPropertyListReader(bytes: bytes).read()
        guard case .array(let objects)? = root["$objects"] else { throw ArchiveError.notKeyedArchive }
        self.objects = objects
        self.top = root["$top"] ?? .dictionary([])
    }

    /// Reads an archive from binary property list data.
    public init(data: Data) throws {
        try self.init(bytes: [UInt8](data))
    }

    /// The object a "$top" key names.
    public func topObject(forKey key: String) -> KeyedObject? {
        guard case .uid(let index)? = top[key] else { return nil }
        return object(at: index)
    }

    /// The object at a UID index; nil for the null placeholder or an index outside the archive.
    public func object(at index: UInt64) -> KeyedObject? {
        guard index > 0, index < UInt64(objects.count) else { return nil }
        return KeyedObject(archive: self, index: Int(index))
    }

    /// Every object whose class is `className`, in archive order.
    public func objects(ofClass className: String) -> [KeyedObject] {
        objects.indices.dropFirst().compactMap { index in
            let object = KeyedObject(archive: self, index: index)
            return object.className == className ? object : nil
        }
    }
}

/// One object of a keyed archive, read key by key as a decoder would.
public struct KeyedObject: Sendable {
    /// The archive the object belongs to.
    public let archive: KeyedArchive
    /// The object's index in the archive.
    public let index: Int

    /// The object's own property list value.
    public var value: PropertyListValue { archive.objects[index] }

    /// The name of the object's class, from its class description.
    public var className: String? {
        guard case .uid(let classIndex)? = value["$class"], classIndex < UInt64(archive.objects.count) else { return nil }
        return archive.objects[Int(classIndex)]["$classname"]?.stringValue
    }

    /// The class names the object's class description lists, most specific first.
    public var classHierarchy: [String] {
        guard case .uid(let classIndex)? = value["$class"], classIndex < UInt64(archive.objects.count),
              case .array(let names)? = archive.objects[Int(classIndex)]["$classes"] else { return [] }
        return names.compactMap(\.stringValue)
    }

    /// Whether a value is encoded under the key.
    public func contains(_ key: String) -> Bool { value[key] != nil }

    /// The raw value under a key, with a UID left unresolved.
    public subscript(key: String) -> PropertyListValue? { value[key] }

    /// The value under a key, following a UID to the object it names; nil for a missing key or null.
    public func resolved(_ key: String) -> PropertyListValue? {
        guard let raw = value[key] else { return nil }
        return archive.resolve(raw)
    }

    /// The object a key refers to.
    public func object(forKey key: String) -> KeyedObject? {
        guard case .uid(let target)? = value[key] else { return nil }
        return archive.object(at: target)
    }

    /// The string a key holds or refers to.
    public func string(forKey key: String) -> String? {
        if let object = object(forKey: key) { return object.stringValue }
        return value[key]?.stringValue
    }

    /// The integer under a key, zero when absent, as a decoder gives it.
    public func integer(forKey key: String) -> Int64 {
        resolved(key)?.integerValue ?? 0
    }

    /// The boolean under a key, false when absent, as a decoder gives it.
    public func bool(forKey key: String) -> Bool {
        resolved(key)?.boolValue ?? false
    }

    /// The object as text: a plain string, or an archived string object.
    public var stringValue: String? {
        if let text = value.stringValue { return text }
        if let text = self["NS.string"]?.stringValue { return text }
        if case .data(let bytes)? = resolved("NS.bytes") { return String(decoding: bytes, as: UTF8.self) }
        return nil
    }

    /// The members of an archived array or set, as objects or plain values.
    public var members: [PropertyListValue] {
        guard case .array(let items)? = value["NS.objects"] else { return [] }
        return items
    }

    /// The entries of an archived dictionary, keys and values as stored (UIDs unresolved).
    public var entries: [(key: PropertyListValue, value: PropertyListValue)] {
        guard case .array(let keys)? = value["NS.keys"], case .array(let values)? = value["NS.objects"] else { return [] }
        return zip(keys, values).map { (key: $0, value: $1) }
    }
}

extension KeyedArchive {
    /// A value with a UID replaced by the plain value it names; archived
    /// objects (dictionaries) are returned as they are stored.
    func resolve(_ value: PropertyListValue) -> PropertyListValue? {
        guard case .uid(let index) = value else { return value }
        guard index > 0, index < UInt64(objects.count) else { return nil }
        return objects[Int(index)]
    }
}
