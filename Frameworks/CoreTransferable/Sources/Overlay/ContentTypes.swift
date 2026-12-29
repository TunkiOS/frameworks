import Foundation
import UniformTypeIdentifiers

// Who a representation is offered to, and the content types a transferable
// type goes out as and is read from: those of the data representations its
// representation is made of, in the order it lists them.

/// Who may see a representation of a transferable item.
@available(iOS 16.0, macOS 13.0, tvOS 16.0, watchOS 9.0, *)
public struct TransferRepresentationVisibility: Sendable, Equatable {
    /// How far the representation is seen: the higher, the farther.
    let reach: Int

    /// Every app and process.
    public static let all = TransferRepresentationVisibility(reach: 3)
    /// The apps of the same developer team.
    @available(macOS, unavailable)
    public static let team = TransferRepresentationVisibility(reach: 2)
    /// The apps of the same app group.
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    @available(watchOS, unavailable)
    public static let group = TransferRepresentationVisibility(reach: 1)
    /// The app's own process.
    public static let ownProcess = TransferRepresentationVisibility(reach: 0)

    public static func == (a: TransferRepresentationVisibility, b: TransferRepresentationVisibility) -> Bool { a.reach == b.reach }
}

/// A representation that names content types itself.
protocol ContentTypeListing {
    /// The types it writes.
    var exportedTypes: [UTType] { get }
    /// The types it reads.
    var importedTypes: [UTType] { get }
}

extension DataRepresentation: ContentTypeListing {
    var exportedTypes: [UTType] { exporting == nil ? [] : [contentType] }
    var importedTypes: [UTType] { importing == nil ? [] : [contentType] }
}

extension TupleTransferRepresentation: ContentTypeListing {
    var exportedTypes: [UTType] { Mirror(reflecting: value).children.flatMap { contentTypes(of: $0.value).exported } }
    var importedTypes: [UTType] { Mirror(reflecting: value).children.flatMap { contentTypes(of: $0.value).imported } }
}

/// The types of a representation: its own, or those of its body.
private func contentTypes<R: TransferRepresentation>(in representation: R) -> (exported: [UTType], imported: [UTType]) {
    if let listing = representation as? any ContentTypeListing { return (listing.exportedTypes, listing.importedTypes) }
    if R.Body.self == Never.self { return ([], []) }
    return contentTypes(in: representation.body)
}

/// The types of a value that may be a representation.
private func contentTypes(of value: Any) -> (exported: [UTType], imported: [UTType]) {
    guard let representation = value as? any TransferRepresentation else { return ([], []) }
    return contentTypes(in: representation)
}

/// Each type once, the first place it has kept.
private func unique(_ types: [UTType]) -> [UTType] {
    var seen = Set<UTType>()
    return types.filter { seen.insert($0).inserted }
}

@available(iOS 18.2, macOS 15.2, tvOS 18.2, watchOS 11.2, visionOS 2.2, *)
extension Transferable {
    /// The content types values of the type can be written as. Every representation here is seen by all.
    public static func exportedContentTypes(visibility: TransferRepresentationVisibility = .all) -> [UTType] {
        unique(contentTypes(in: transferRepresentation).exported)
    }

    /// The content types values of the type can be read from.
    public static func importedContentTypes() -> [UTType] {
        unique(contentTypes(in: transferRepresentation).imported)
    }

    /// The content types this value can be written as.
    public func exportedContentTypes(_ visibility: TransferRepresentationVisibility = .all) -> [UTType] {
        Self.exportedContentTypes(visibility: visibility)
    }

    /// The content types this value's type can be read from.
    public func importedContentTypes() -> [UTType] {
        Self.importedContentTypes()
    }
}
