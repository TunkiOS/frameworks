import Foundation

/// A publisher of news stories.
public struct NewsChannel: Codable, Equatable, Identifiable {
    /// The channel's identifier.
    public let id: String
    /// The channel's name, as readers see it.
    public let name: String
    /// The channel's logos.
    public let logo: NewsChannelLogoCollection
}
