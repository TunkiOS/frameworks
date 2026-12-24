// The caption of a picture: a line of text kept in the picture file's own metadata, for people who can't see it.

/// Where a picture's caption is kept, and what is said when it can't be read or written.
public enum ImageCaption {
    /// The path of the XMP tag that holds the caption: the description of the artwork, of the IPTC extension schema.
    public static let tagPath = "Iptc4xmpExt:ArtworkContentDescription"

    /// The domain of the errors.
    public static let errorDomain = "com.apple.media.accessibility"

    /// The key of an error's description.
    public static let descriptionKey = "NSDescription"

    /// Why a caption couldn't be read or written.
    public enum Failure: Sendable, Equatable {
        /// Nothing can be read at the address, given as text.
        case unreadable(address: String)
        /// The file can't be written again with other metadata.
        case unwritable

        /// The number of the error; the system has only the one.
        public var code: Int { 0 }

        /// What the error says.
        public var description: String {
            switch self {
            case .unreadable(let address): "Invalid url: \(address)"
            case .unwritable: "Could not create image destination"
            }
        }
    }
}
