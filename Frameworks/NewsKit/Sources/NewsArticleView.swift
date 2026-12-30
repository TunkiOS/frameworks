import UIKit
// The SwiftUI of macOS has no view for a UIKit view controller, and its
// module can't be read with UIKit's: a build for macOS has the controller
// alone.
#if !os(macOS)
import SwiftUI

/// A SwiftUI view that shows news stories, given as stories or by their
/// identifiers. With no news service here it shows an empty view.
public struct NewsArticleView: UIViewControllerRepresentable {
    private let source: NewsArticleViewController.Source

    /// A view of the stories with the given identifiers.
    public init(identifiers: [String]) { source = .identifiers(identifiers) }

    /// A view of the given stories.
    public init(articles: [NewsArticle]) { source = .articles(articles) }

    /// Makes the controller that shows the stories.
    public func makeUIViewController(context: Context) -> NewsArticleViewController {
        NewsArticleViewController(source: source)
    }

    /// Updates the controller for this view; nothing it shows changes.
    public func updateUIViewController(_ controller: NewsArticleViewController, context: Context) {}
}
#endif

/// The view controller behind `NewsArticleView`. It keeps the stories it was
/// made for and shows an empty view, as there are no stories to load here.
public final class NewsArticleViewController: UIViewController {
    enum Source {
        case identifiers([String])
        case articles([NewsArticle])
    }

    private let source: Source

    init(source: Source) {
        self.source = source
        super.init(nibName: nil, bundle: nil)
    }

    /// A controller for the stories with the given identifiers.
    public convenience init(identifiers: [String]) { self.init(source: .identifiers(identifiers)) }

    /// A controller for the given stories.
    public convenience init(articles: [NewsArticle]) { self.init(source: .articles(articles)) }

    /// A controller for no stories.
    public override init(nibName: String?, bundle: Bundle?) {
        source = .identifiers([])
        super.init(nibName: nibName, bundle: bundle)
    }

    /// A controller for no stories, decoded from an archive.
    public required init?(coder: NSCoder) {
        source = .identifiers([])
        super.init(coder: coder)
    }

    /// Makes the controller's view: an empty one with a clear background.
    public override func loadView() {
        let view = UIView()
        view.backgroundColor = .clear
        self.view = view
    }

    /// Sets the view up once it is loaded; there is nothing to add to it.
    public override func viewDidLoad() { super.viewDidLoad() }

    /// Lays the view out; it has no subviews of its own.
    public override func viewDidLayoutSubviews() { super.viewDidLayoutSubviews() }

    /// Shows the story with the given identifier. There is none to show here,
    /// so nothing happens.
    public func showArticle(with identifier: String) {}
}
