import Foundation

// UTType: the Swift value type wrapping the SDK's Objective-C type class,
// which Swift imports as UTTypeReference.

@available(macOS 11.0, macCatalyst 14.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *)
/// A uniform type identifier and what the system knows about it.
public struct UTType: Sendable {
    let reference: UTTypeReference

    init(reference: UTTypeReference) {
        self.reference = reference
    }

    /// A built-in type by identifier; if the system has no declaration for
    /// it, a type imported under that identifier instead.
    init(system identifier: String) {
        reference = UTTypeReference(identifier) ?? UTTypeReference(importedAs: identifier)
    }
}

@available(macOS 11.0, macCatalyst 14.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *)
extension UTType {
    /// Looks up the type with this identifier; nil if none is declared.
    public init?(_ identifier: String) {
        guard let reference = UTTypeReference(identifier) else { return nil }
        self.reference = reference
    }

    /// Finds a type for a filename extension that conforms to `supertype`.
    public init?(filenameExtension: String, conformingTo supertype: UTType = .data) {
        guard let reference = UTTypeReference(filenameExtension: filenameExtension, conformingTo: supertype) else { return nil }
        self.reference = reference
    }

    /// Finds a type for a MIME type that conforms to `supertype`.
    public init?(mimeType: String, conformingTo supertype: UTType = .data) {
        guard let reference = UTTypeReference(mimeType: mimeType, conformingTo: supertype) else { return nil }
        self.reference = reference
    }

    /// The type's identifier string.
    public var identifier: String { reference.identifier }
    /// The filename extension the type prefers, if it has one.
    public var preferredFilenameExtension: String? { reference.preferredFilenameExtension }
    /// The MIME type the type prefers, if it has one.
    public var preferredMIMEType: String? { reference.preferredMIMEType }
    /// A human-readable name for the type, if one is available.
    public var localizedDescription: String? { reference.localizedDescription }
    /// The declared version number of the type, if any.
    public var version: Int? { reference.version?.intValue }
    /// A web page documenting the type, if one is declared.
    public var referenceURL: URL? { reference.referenceURL }
    /// Whether the type was made up on demand rather than declared.
    public var isDynamic: Bool { reference.isDynamic }
    /// Whether some bundle declares the type.
    public var isDeclared: Bool { reference.isDeclared }
    /// Whether the type is one of the system's public types.
    public var isPublic: Bool { reference.isPublic }
}

@available(macOS 11.0, macCatalyst 14.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *)
extension UTType {
    /// Whether this type is the same as, or descends from, `type`.
    public func conforms(to type: UTType) -> Bool { reference.conforms(to: type) }
    /// Whether this type is a strict ancestor of `type` in the hierarchy.
    public func isSupertype(of type: UTType) -> Bool { reference.isSupertype(of: type) }
    /// Whether this type is a strict descendant of `type` in the hierarchy.
    public func isSubtype(of type: UTType) -> Bool { reference.isSubtype(of: type) }

    /// Every type this one conforms to, directly or indirectly, excluding itself.
    public var supertypes: Set<UTType> {
        reference.supertypes
    }
}

@available(macOS 11.0, macCatalyst 14.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *)
extension UTType {
    /// Finds a type for a tag of the given class, optionally conforming to `supertype`.
    public init?(tag: String, tagClass: UTTagClass, conformingTo supertype: UTType?) {
        guard let reference = UTTypeReference(tag: tag, tagClass: tagClass.rawValue, conformingTo: supertype) else {
            return nil
        }
        self.reference = reference
    }

    /// All types that match a tag of the given class, optionally conforming to `supertype`.
    public static func types(tag: String, tagClass: UTTagClass, conformingTo supertype: UTType?) -> [UTType] {
        UTTypeReference.types(tag: tag, tagClass: tagClass.rawValue, conformingTo: supertype)
    }

    /// The tags the type declares, grouped by tag class.
    public var tags: [UTTagClass: [String]] {
        var result: [UTTagClass: [String]] = [:]
        for (key, value) in reference.tags { result[UTTagClass(rawValue: key)] = value }
        return result
    }
}

@available(macOS 11.0, macCatalyst 14.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *)
extension UTType {
    /// A type this app exports, with the given identifier and optional parent.
    public init(exportedAs identifier: String, conformingTo parentType: UTType? = nil) {
        if let parentType {
            reference = UTTypeReference(exportedAs: identifier, conformingTo: parentType)
        } else {
            reference = UTTypeReference(exportedAs: identifier)
        }
    }

    /// A type this app imports, with the given identifier and optional parent.
    public init(importedAs identifier: String, conformingTo parentType: UTType? = nil) {
        if let parentType {
            reference = UTTypeReference(importedAs: identifier, conformingTo: parentType)
        } else {
            reference = UTTypeReference(importedAs: identifier)
        }
    }
}

@available(macOS 11.0, macCatalyst 14.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *)
extension UTType: Equatable, Hashable {
    /// Whether two types are the same type.
    public static func == (lhs: UTType, rhs: UTType) -> Bool { lhs.reference.isEqual(rhs.reference) }

    /// Hashes the type's identifier, ignoring case.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(reference.identifier.lowercased())
    }
}

@available(macOS 11.0, macCatalyst 14.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *)
extension UTType: CustomStringConvertible, CustomDebugStringConvertible {
    /// The type's textual description.
    public var description: String { reference.description }
    /// The type's debugging description.
    public var debugDescription: String { reference.debugDescription }
}

@available(macOS 11.0, macCatalyst 14.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *)
extension UTType: ReferenceConvertible {
    /// The Objective-C class this value bridges to.
    public typealias ReferenceType = UTTypeReference
    /// The Objective-C class this value bridges to.
    public typealias _ObjectiveCType = UTTypeReference

    /// Bridges the value to its Objective-C object.
    public func _bridgeToObjectiveC() -> UTTypeReference { reference }

    /// Bridges from an Objective-C object, which always succeeds.
    public static func _forceBridgeFromObjectiveC(_ source: UTTypeReference, result: inout UTType?) {
        result = UTType(reference: source)
    }

    /// Bridges from an Objective-C object, which always succeeds.
    public static func _conditionallyBridgeFromObjectiveC(_ source: UTTypeReference, result: inout UTType?) -> Bool {
        result = UTType(reference: source)
        return true
    }

    /// Bridges from an Objective-C object that must not be nil.
    public static func _unconditionallyBridgeFromObjectiveC(_ source: UTTypeReference?) -> UTType {
        UTType(reference: source!)
    }
}

@available(macOS 11.0, macCatalyst 14.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *)
extension UTType: Codable {
    /// Writes the type's identifier as a single value.
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(identifier)
    }

    /// Reads a type from its identifier; fails if no such type exists.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let identifier = try container.decode(String.self)
        guard let reference = UTTypeReference(identifier) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "No type has the identifier \(identifier).")
        }
        self.reference = reference
    }
}

@available(macOS 11.0, macCatalyst 14.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *)
extension URL {
    /// The URL with a path component of `partialName`, and the type's
    /// preferred extension if the name does not have one of the type's.
    public func appendingPathComponent(_ partialName: String, conformingTo contentType: UTType) -> URL {
        var name = partialName
        let present = (partialName as NSString).pathExtension
        let fits = !present.isEmpty && (UTType(filenameExtension: present)?.conforms(to: contentType) ?? false)
        if !fits, let preferred = contentType.preferredFilenameExtension {
            name = (partialName as NSString).appendingPathExtension(preferred) ?? partialName
        }
        return appendingPathComponent(name, isDirectory: contentType.conforms(to: .directory))
    }

    /// Appends a name to this URL, adding the type's extension when needed.
    public mutating func appendPathComponent(_ partialName: String, conformingTo contentType: UTType) {
        self = appendingPathComponent(partialName, conformingTo: contentType)
    }

    /// The URL with the type's preferred extension, unless it already has a fitting one.
    public func appendingPathExtension(for contentType: UTType) -> URL {
        let present = pathExtension
        if !present.isEmpty, UTType(filenameExtension: present)?.conforms(to: contentType) ?? false { return self }
        guard let preferred = contentType.preferredFilenameExtension else { return self }
        return appendingPathExtension(preferred)
    }

    /// Adds the type's preferred extension in place, unless a fitting one is present.
    public mutating func appendPathExtension(for contentType: UTType) {
        self = appendingPathExtension(for: contentType)
    }
}

@available(macOS 11.0, macCatalyst 14.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *)
extension URLResourceValues {
    /// The resource's type: the content type key's value, or the type of
    /// the type identifier key's when only that one was read.
    public var contentType: UTType? {
        if let reference = allValues[.contentTypeKey] as? UTTypeReference {
            return UTType(reference: reference)
        }
        guard let identifier = allValues[.typeIdentifierKey] as? String else { return nil }
        return UTType(identifier) ?? UTType(importedAs: identifier)
    }
}
