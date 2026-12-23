import Foundation

/// A news story: where to read it, its picture, when it came out and which
/// channel published it.
public struct NewsArticle: Codable, Equatable, Identifiable {
    /// The story's identifier.
    public let id: String
    /// The headline.
    public var title: String
    /// Where the story can be read.
    public var url: URL
    /// A picture for the story, if it has one.
    public var thumbnailURL: URL?
    /// When the story was published.
    public let publishDate: Date
    /// Who wrote the story.
    public var authors: [String]
    /// The channel that published the story.
    public var channel: NewsChannel
}
