import Foundation

/// Where news stories come from. There is no news service behind it here:
/// it has no storefront and finds no stories.
public final class NewsService: @unchecked Sendable {
    /// The one service of the process.
    public static let shared = NewsService()

    private init() {}

    /// The storefront that stories are chosen for, always empty here.
    public var storeFrontID: String { "" }

    /// The stories with the given identifiers. Asking for none gives none,
    /// without going to the network; any identifier fails with
    /// `NSURLErrorResourceUnavailable`, because there is no service to ask.
    public func fetchArticles(for identifiers: [String]) async throws -> [NewsArticle] {
        if identifiers.isEmpty { return [] }
        throw NSError(domain: NSURLErrorDomain, code: NSURLErrorResourceUnavailable)
    }
}
