import Foundation

// UITabBarItem: a tab's title, images and badge. System items take the
// titles observed on Mac Catalyst 27.0 (TabBarTests); they have no symbol
// image here.

@objc @implementation
extension UITabBarItem {
    @nonobjc final var badgeAttributes: [UInt: [NSAttributedString.Key: Any]] = [:]
    @nonobjc final var standard: UITabBarAppearance?
    @nonobjc final var scrollEdge: UITabBarAppearance?

    /// An item with nothing in it.
    @objc override init() { super.init() }

    /// An item read from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        readTabArchive(coder)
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
    @objc var selectedImage: UIImage? {
        didSet { itemChanged() }
    }
    /// The tab the item shows, when a tab bar controller made it for one.
    @nonobjc final weak var tab: UITab?
    @nonobjc final var springLoadedValue = false
    /// The badge's text.
    @objc var badgeValue: String? {
        didSet { itemChanged() }
    }
    /// How far the title moves.
    @objc var titlePositionAdjustment = UIOffset() {
        didSet { itemChanged() }
    }
    /// The badge's fill.
    @objc var badgeColor: UIColor? {
        didSet { itemChanged() }
    }

    /// Keeps the badge's attributes for exactly the state.
    @objc(setBadgeTextAttributes:forState:) func setBadgeTextAttributes(_ textAttributes: [NSAttributedString.Key: Any]?, for state: UIControl.State) {
        badgeAttributes[state.rawValue] = textAttributes
        itemChanged()
    }

    /// The badge's attributes kept for exactly the state.
    @objc(badgeTextAttributesForState:) func badgeTextAttributes(for state: UIControl.State) -> [NSAttributedString.Key: Any]? {
        badgeAttributes[state.rawValue]
    }

    /// The bar's look while selected; a copy is kept.
    @objc var standardAppearance: UITabBarAppearance? {
        get { standard }
        set { standard = newValue?.copied(); itemChanged() }
    }
    /// The scroll edge look while selected.
    @objc var scrollEdgeAppearance: UITabBarAppearance? {
        get { scrollEdge }
        set { scrollEdge = newValue?.copied(); itemChanged() }
    }
}
