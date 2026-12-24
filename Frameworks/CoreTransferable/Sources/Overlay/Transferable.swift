import Foundation
import UniformTypeIdentifiers

// Protocol requirements follow the SDK ABI. In particular, neither associated
// representation has an extra same-type constraint on its Item.
/// Describes one way a transferable value converts to and from bytes or another type.
public protocol TransferRepresentation<Item>: Sendable {
    /// The transferable type this representation converts.
    associatedtype Item: Transferable
    /// The representation type produced by `body`.
    associatedtype Body: TransferRepresentation
    /// A representation composed from other representations.
    @TransferRepresentationBuilder<Item> var body: Body { get }
}

/// A type whose values can be converted for sharing, drag and drop, or copy and paste.
public protocol Transferable: Sendable {
    /// The representation type returned by `transferRepresentation`.
    associatedtype Representation: TransferRepresentation
    /// The ways this type converts to and from transferable content.
    @TransferRepresentationBuilder<Self> static var transferRepresentation: Representation { get }
}

/// Builds a transfer representation from the single expression of a body.
@resultBuilder
public struct TransferRepresentationBuilder<Item: Transferable> {
    /// Passes a lone representation expression through unchanged.
    public static func buildExpression<R: TransferRepresentation>(_ content: R) -> R where R.Item == Item {
        content
    }

    /// Passes a lone representation through as the block's result.
    public static func buildBlock<R: TransferRepresentation>(_ content: R) -> R where R.Item == Item {
        content
    }
}

extension Never: Transferable, TransferRepresentation {
    /// `Never` is its own item type.
    public typealias Item = Never
    /// `Never` is its own body type.
    public typealias Body = Never
    /// `Never` is its own representation type.
    public typealias Representation = Never

    /// Unreachable: there are no values of type `Never`.
    public var body: Never { fatalError("Never has no representation body") }
    /// Unreachable: there are no values of type `Never`.
    public static var transferRepresentation: Never {
        fatalError("Never has no transferable values")
    }
}

/// A representation that converts an item to and from the bytes of a content type.
public struct DataRepresentation<Item: Transferable>: TransferRepresentation {
    /// A data representation is a primitive and has no body of its own.
    public typealias Body = Never
    let contentType: UTType
    let exporting: (@Sendable (Item) async throws -> Data)?
    let importing: (@Sendable (Data) async throws -> Item)?

    /// Creates a representation that both exports and imports `contentType`.
    public init(contentType: UTType,
                exporting: @escaping @Sendable (Item) async throws -> Data,
                importing: @escaping @Sendable (Data) async throws -> Item) {
        self.contentType = contentType
        self.exporting = exporting
        self.importing = importing
    }

    /// Creates an export-only representation for `exportedContentType`.
    public init(exportedContentType: UTType,
                exporting: @escaping @Sendable (Item) async throws -> Data) {
        contentType = exportedContentType
        self.exporting = exporting
        importing = nil
    }

    /// Creates an import-only representation for `importedContentType`.
    public init(importedContentType: UTType,
                importing: @escaping @Sendable (Data) async throws -> Item) {
        contentType = importedContentType
        exporting = nil
        self.importing = importing
    }

    /// Unreachable by design: a transport reads the stored closures instead of evaluating the body.
    public var body: Never { return fatalError("DataRepresentation is a primitive representation") }
}

/// A URL travels as the UTF-8 bytes of its absolute string.
extension URL: Transferable {
    /// Exports the absolute string; import fails with a corrupt-file error unless the bytes are a valid UTF-8 URL string.
    public static var transferRepresentation: some TransferRepresentation {
        DataRepresentation<URL>(contentType: .url) { url in
            Data(url.absoluteString.utf8)
        } importing: { data in
            guard let string = String(data: data, encoding: .utf8), let url = URL(string: string) else {
                throw CocoaError(.fileReadCorruptFile)
            }
            return url
        }
    }
}
