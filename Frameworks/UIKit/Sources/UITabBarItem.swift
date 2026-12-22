import Foundation

// UITabBarItem: a tab's title, images and badge. System items take the
// titles observed on Mac Catalyst 27.0 (TabBarTests); their symbol images
// are not drawn here.

@objc @implementation
extension UITabBarItem {
    @nonobjc final var badgeAttributes: [UInt: [NSAttributedString.Key: Any]] = [:]
    @nonobjc final var standard: UITabBarAppearance?
    @nonobjc final var scrollEdge: UITabBarAppearance?

    /// An item with nothing in it.
    @objc override init() { super.init() }

    /// Reading from an archive is not written yet; this stops the program with a message.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        fatalError("UIKit: UITabBarItem initWithCoder: is declared but has no implementation yet")
    }

    /// An item with a title, an image and a tag.
    @objc(initWithTitle:image:tag:) convenience init(title: String?, image: UIImage?, tag: Int) {
        self.init()
        self.title = title
        self.image = image
        self.tag = tag
    }

    /// An item with a title and an image for each selection state.
    @objc(initWithTitle:image:selectedImage:) convenience init(title: String?, image: UIImage?, selectedImage: UIImage?) {
        self.init()
        self.title = title
        self.image = image
        self.selectedImage = selectedImage
    }

    /// A system item with its title, and a tag.
    @objc(initWithTabBarSystemItem:tag:) convenience init(tabBarSystemItem systemItem: UITabBarItem.SystemItem, tag: Int) {
        self.init()
        let titles = ["More", "Favorites", "Featured", "Top Rated", "Recents", "Contacts", "History", "Bookmarks",
                      "Search", "Downloads", "Most Recent", "Most Viewed"]
        if titles.indices.contains(systemItem.rawValue) { title = titles[systemItem.rawValue] }
        self.tag = tag
    }

    /// The image when selected.
    @objc var selectedImage: UIImage?
    /// The badge's text.
    @objc var badgeValue: String?
    /// How far the title moves.
    @objc var titlePositionAdjustment = UIOffset()
    /// The badge's fill.
    @objc var badgeColor: UIColor?

    /// Keeps the badge's attributes for exactly the state.
    @objc(setBadgeTextAttributes:forState:) func setBadgeTextAttributes(_ textAttributes: [NSAttributedString.Key: Any]?, for state: UIControl.State) {
        badgeAttributes[state.rawValue] = textAttributes
    }

    /// The badge's attributes kept for exactly the state.
    @objc(badgeTextAttributesForState:) func badgeTextAttributes(for state: UIControl.State) -> [NSAttributedString.Key: Any]? {
        badgeAttributes[state.rawValue]
    }

    /// The bar's look while selected; a copy is kept.
    @objc var standardAppearance: UITabBarAppearance? {
        get { standard }
        set { standard = newValue?.copied() }
    }
    /// The scroll edge look while selected.
    @objc var scrollEdgeAppearance: UITabBarAppearance? {
        get { scrollEdge }
        set { scrollEdge = newValue?.copied() }
    }
}
