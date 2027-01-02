import Foundation

// UIBarItem: what the items of every bar share. Text attributes are kept per
// control state with no fallback from one state to another, as observed on
// Mac Catalyst 27.0 (BarItemTests).

@objc @implementation
extension UIBarItem {
    @nonobjc final var titleAttributes: [UInt: [NSAttributedString.Key: Any]] = [:]

    /// What the item's appearance proxies gave it (BarItemProxyLooks.swift).
    @nonobjc final var proxied: UIBarItem?

    /// An enabled item with nothing in it.
    @objc override init() { super.init() }

    /// An item read from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        readBarItemArchive(coder)
    }

    /// Whether the item can be used.
    @nonobjc final var enabledValue = true
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { enabledValue }
        set { enabledValue = newValue; itemChanged() }
    }
    /// The bar that shows the item, which follows its changes.
    @nonobjc final weak var holder: UIView?
    /// The title shown.
    @objc var title: String? {
        didSet { itemChanged() }
    }
    /// The image shown.
    @objc var image: UIImage? {
        didSet { itemChanged() }
    }
    /// The image for compact bars.
    @objc var landscapeImagePhone: UIImage?
    /// The image for the large content viewer.
    @objc var largeContentSizeImage: UIImage?
    /// Insets for the image.
    @objc var imageInsets = UIEdgeInsets() {
        didSet { itemChanged() }
    }
    /// Insets for the compact image.
    @objc var landscapeImagePhoneInsets = UIEdgeInsets()
    /// Insets for the large content image.
    @objc var largeContentSizeImageInsets = UIEdgeInsets()
    /// A number for the program's use.
    @objc var tag = 0

    /// Keeps the attributes for exactly this state; nil removes them.
    @objc(setTitleTextAttributes:forState:) func setTitleTextAttributes(_ attributes: [NSAttributedString.Key: Any]?, for state: UIControl.State) {
        titleAttributes[state.rawValue] = attributes
        itemChanged()
    }

    /// The attributes kept for exactly this state.
    @objc(titleTextAttributesForState:) func titleTextAttributes(for state: UIControl.State) -> [NSAttributedString.Key: Any]? {
        titleAttributes[state.rawValue]
    }
}
