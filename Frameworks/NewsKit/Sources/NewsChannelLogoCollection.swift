import Foundation

/// The logos of a news channel, one for each background it can be drawn on.
public struct NewsChannelLogoCollection: Codable, Equatable {
    /// The kind of background a logo is drawn for.
    public enum LogoTheme: Hashable {
        /// A single-color image, to be used as a mask.
        case mask
        /// The channel's own background color.
        case themeBackground
        /// A white background.
        case whiteBackground
    }

    /// The scale the logos' images are drawn at.
    public let scale: Double

    /// The image of the logo for `theme`. No logo images are kept here, so
    /// this is always nil.
    public func url(for theme: LogoTheme) -> URL? { nil }
}
