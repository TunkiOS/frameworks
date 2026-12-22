import Foundation
import QTKitPrivate

/// One of the ways to export a movie. `MovieExportPreset` says what each is.
@objc @implementation
extension QTExportOptions {
    @nonobjc final var preset: MovieExportPreset? { MovieExportPreset.named(identifier) }
    @nonobjc fileprivate final var identifier = ""

    /// The names of all the ways there are.
    class func allExportOptionsIdentifiers() -> [Any] { MovieExportPreset.all.map(\.identifier) }

    /// The names of those that export something of a movie.
    @objc(exportOptionsIdentifiersCompatibleWithMovie:)
    class func exportOptionsIdentifiers(compatibleWith movie: QTMovie) -> [Any] {
        MovieExportPreset.all.filter { $0.fits(movie.model) }.map(\.identifier)
    }

    /// A name to show people.
    @objc(localizedNameForExportOptionsIdentifier:)
    class func localizedName(forExportOptionsIdentifier identifier: String) -> String? {
        MovieExportPreset.named(identifier).map { NSLocalizedString($0.name, comment: "A way to export a movie") }
    }

    /// The options with a name, or nil if there are none.
    @objc(exportOptionsWithIdentifier:)
    class func exportOptions(withIdentifier identifier: String) -> Any? {
        guard MovieExportPreset.named(identifier) != nil else { return nil }
        let options = QTExportOptions()
        options.identifier = identifier
        return options
    }

    /// The largest size, and the codecs and rates, for people to read.
    func localizedExportOptionsSummary() -> String? { preset?.summary }

    /// The uniform type identifiers a file may have, the best first.
    func recommendedFileTypesForExportedFile() -> [Any] { preset?.fileTypes ?? [] }

    /// Itself, as options never change.
    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any { self }
}
