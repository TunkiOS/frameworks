import Foundation
import QTKitPrivate

/// One of the ways to compress what is recorded. `MovieCompressionPreset` says what each is.
@objc @implementation
extension QTCompressionOptions {
    @nonobjc fileprivate final var identifier = ""
    @nonobjc fileprivate final var preset: MovieCompressionPreset? { MovieCompressionPreset.named(identifier) }

    /// The names of the ways there are for a type of media.
    @objc(compressionOptionsIdentifiersForMediaType:)
    class func compressionOptionsIdentifiers(forMediaType mediaType: String) -> [Any] { MovieCompressionPreset.identifiers(for: mediaType) }

    /// The options with a name, or nil if there are none.
    @objc(compressionOptionsWithIdentifier:)
    class func compressionOptions(withIdentifier identifier: String) -> Any? {
        guard MovieCompressionPreset.named(identifier) != nil else { return nil }
        let options = QTCompressionOptions()
        options.identifier = identifier
        return options
    }

    /// The type of media they are for.
    func mediaType() -> String? { preset?.mediaType }

    /// A short name, to show in a list.
    func localizedDisplayName() -> String { preset.map { NSLocalizedString($0.name, comment: "A way to compress what is recorded") } ?? "" }

    /// The codec, and the size or rate, for people to read.
    func localizedCompressionOptionsSummary() -> String? { preset?.summary }

    /// Whether others compress the same way.
    @objc(isEqualToCompressionOptions:)
    func isEqual(to compressionOptions: QTCompressionOptions) -> Bool { identifier == compressionOptions.identifier }
}
