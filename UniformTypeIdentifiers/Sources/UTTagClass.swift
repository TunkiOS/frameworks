import Foundation

/// A class of tags a type has: filename extensions or MIME types.
@available(macOS 11.0, macCatalyst 14.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *)
public struct UTTagClass: RawRepresentable {
    /// The tag class's identifier string.
    public let rawValue: String

    /// Creates a tag class from its identifier string.
    public init(rawValue: String) {
        self.rawValue = rawValue
    }
}

@available(macOS 11.0, macCatalyst 14.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *)
extension UTTagClass {
    /// Tags that are filename extensions.
    public static var filenameExtension: UTTagClass { UTTagClass(rawValue: "public.filename-extension") }
    /// Tags that are MIME types.
    public static var mimeType: UTTagClass { UTTagClass(rawValue: "public.mime-type") }
}

@available(macOS 11.0, macCatalyst 14.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *)
extension UTTagClass: Equatable, Hashable {
    /// Whether two tag classes have the same identifier.
    public static func == (lhs: UTTagClass, rhs: UTTagClass) -> Bool { lhs.rawValue == rhs.rawValue }

    /// Hashes the identifier string.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(rawValue)
    }
}

@available(macOS 11.0, macCatalyst 14.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *)
extension UTTagClass: CustomStringConvertible, CustomDebugStringConvertible {
    /// The identifier string.
    public var description: String { rawValue }
    /// The identifier string.
    public var debugDescription: String { rawValue }
}

@available(macOS 11.0, macCatalyst 14.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *)
extension UTTagClass: Codable {
    /// Writes the identifier string as a single value.
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }

    /// Reads a tag class from a single string value.
    public init(from decoder: any Decoder) throws {
        rawValue = try decoder.singleValueContainer().decode(String.self)
    }
}
