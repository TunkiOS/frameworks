import Foundation

@objc @implementation
extension UISearchTab {
    /// The identifier every search tab has.
    @objc class var identifier: String { "com.apple.UIKit.Search" }

    /// Whether selecting the tab starts the search; false at first.
    @objc var automaticallyActivatesSearch = false

    /// A search tab with no identifier, title or image, and no placement of its own.
    @objc override init() {
        super.init()
    }

    /// A search tab with the system's title, image and identifier, pinned to
    /// the trailing end of the tab bar, whose controller the block makes on
    /// first use.
    ///
    /// QUIRK: the title is "Search", the image the `magnifyingglass` symbol,
    /// the identifier `com.apple.UIKit.Search` and the placement pinned;
    /// observed by reading a new search tab on Mac Catalyst 27.0, pinned by
    /// `testSearchTab`.
    @objc(initWithViewControllerProvider:)
    init(viewControllerProvider: ((UITab) -> UIViewController)?) {
        super.init(title: "Search", image: UIImage(systemName: "magnifyingglass"),
                   identifier: "com.apple.UIKit.Search", viewControllerProvider: viewControllerProvider)
        preferredPlacement = .pinned
    }

    @objc(initWithTitle:image:identifier:viewControllerProvider:)
    override init(title: String, image: UIImage?, identifier: String, viewControllerProvider: ((UITab) -> UIViewController)?) {
        super.init(title: title, image: image, identifier: identifier, viewControllerProvider: viewControllerProvider)
    }
}
