// NewsKit with no news service behind it: no storefront, no stories, and
// value types that round-trip through Codable.
import Foundation
import SwiftUI
import UIKit
import NewsKit

let service = NewsService.shared
precondition(service === NewsService.shared)
precondition(service.storeFrontID.isEmpty)

// No identifiers: no stories, and no error.
let none = try await service.fetchArticles(for: [])
precondition(none.isEmpty)

// Any identifier: the resource is unavailable.
for identifiers in [["A1"], ["", "B2"]] {
    do {
        _ = try await service.fetchArticles(for: identifiers)
        preconditionFailure("\(identifiers) gave stories")
    } catch let error as NSError {
        precondition(error.domain == NSURLErrorDomain)
        precondition(error.code == NSURLErrorResourceUnavailable)
    }
}

let json = """
{"id": "A1", "title": "Storm", "url": "https://example.com/a1", "publishDate": 0,
 "authors": ["Ann"], "channel": {"id": "C1", "name": "Channel", "logo": {"scale": 2}}}
"""
var article = try JSONDecoder().decode(NewsArticle.self, from: Data(json.utf8))
precondition(article.id == "A1" && article.title == "Storm" && article.authors == ["Ann"])
precondition(article.url == URL(string: "https://example.com/a1")!)
precondition(article.thumbnailURL == nil)
precondition(article.publishDate == Date(timeIntervalSinceReferenceDate: 0))
precondition(article.channel.id == "C1" && article.channel.name == "Channel")
precondition(article.channel.logo.scale == 2)
for theme in [NewsChannelLogoCollection.LogoTheme.mask, .themeBackground, .whiteBackground] {
    precondition(article.channel.logo.url(for: theme) == nil)
}
precondition(Set([NewsChannelLogoCollection.LogoTheme.mask, .mask, .whiteBackground]).count == 2)

let copy = try JSONDecoder().decode(NewsArticle.self, from: JSONEncoder().encode(article))
precondition(copy == article)
article.title = "Flood"
precondition(copy != article)

// The view and its controller show nothing.
@MainActor func checkViews() {
    _ = AnyView(NewsArticleView(identifiers: ["A1"]))
    _ = AnyView(NewsArticleView(articles: [article]))
    for controller in [NewsArticleViewController(identifiers: ["A1"]), NewsArticleViewController(articles: [article]),
                       NewsArticleViewController(nibName: nil, bundle: nil)] {
        controller.showArticle(with: "A1")
        precondition(controller.view.subviews.isEmpty)
        controller.view.layoutIfNeeded()
    }
}
await MainActor.run { checkViews() }
print("NewsKit: all tests passed")
