import Foundation

// UIBarItem: what the items of every bar share. Text attributes are kept per
// control state with no fallback from one state to another, as observed on
// Mac Catalyst 27.0 (BarItemTests).

@objc @implementation
extension UIBarItem {
    @nonobjc final var titleAttributes: [UInt: [NSAttributedString.Key: Any]] = [:]

    /// An enabled item with nothing in it.
    @objc override init() { super.init() }

    /// Reading from an archive is not written yet; this stops the program with a message.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        fatalError("UIKit: UIBarItem initWithCoder: is declared but has no implementation yet")
    }

    /// Whether the item can be used.
    @nonobjc final var enabledValue = true
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { enabledValue }
        set { enabledValue = newValue }
    }
    /// The title shown.
    @objc var title: String?
    /// The image shown.
    @objc var image: UIImage?
    /// The image for compact bars.
    @objc var landscapeImagePhone: UIImage?
    /// The image for the large content viewer.
    @objc var largeContentSizeImage: UIImage?
    /// Insets for the image.
    @objc var imageInsets = UIEdgeInsets()
    /// Insets for the compact image.
    @objc var landscapeImagePhoneInsets = UIEdgeInsets()
    /// Insets for the large content image.
    @objc var largeContentSizeImageInsets = UIEdgeInsets()
    /// A number for the program's use.
    @objc var tag = 0

    /// Keeps the attributes for exactly this state; nil removes them.
    @objc(setTitleTextAttributes:forState:) func setTitleTextAttributes(_ attributes: [NSAttributedString.Key: Any]?, for state: UIControl.State) {
        titleAttributes[state.rawValue] = attributes
    }

    /// The attributes kept for exactly this state.
    @objc(titleTextAttributesForState:) func titleTextAttributes(for state: UIControl.State) -> [NSAttributedString.Key: Any]? {
        titleAttributes[state.rawValue]
    }
}
