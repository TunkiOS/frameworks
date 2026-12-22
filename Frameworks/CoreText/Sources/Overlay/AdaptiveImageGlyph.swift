import Foundation
import UniformTypeIdentifiers

/// An image that sits in text as a glyph, scaling with the font: its image
/// data, with the identifier and description its metadata gives.
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
extension AttributedString {
    /// The glyph type attributed strings carry.
    public struct AdaptiveImageGlyph: Codable, Hashable, Equatable, Sendable {
        /// The encoded image.
        public let imageContent: Data
        /// The identifier of the image.
        public let contentIdentifier: String
        /// A text description of the image.
        public let contentDescription: String

        // QUIRK: an image with no identifier makes a glyph with nothing in it, not even the image.
        // Observed on macOS 27.0; checkAdaptiveImageNames pins it.
        /// Makes a glyph of an encoded image, whose metadata has its identifier
        /// and description. All three are empty when it has no identifier.
        public init(imageContent: Data) {
            let names = AdaptiveImageNames(imageContent)
            self.imageContent = names == nil ? Data() : imageContent
            contentIdentifier = names?.identifier ?? ""
            contentDescription = names?.description ?? ""
        }

        /// Adaptive image glyphs are HEIC images.
        public static var contentType: UTType { .heic }
    }
}
