import Foundation
import CoreGraphics

// A view that holds one content view and, unless told otherwise, lays it
// over its whole bounds.

@available(iOS 26.0, macCatalyst 26.0, *)
@objc @implementation
extension UIBackgroundExtensionView {
    @nonobjc final var content: UIView?
    @nonobjc final var placesContent: Bool = true

    @objc(initWithFrame:) public override init(frame: CGRect) { super.init(frame: frame) }

    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(frame: .zero) }

    /// The view shown; setting one puts it in this view in place of the last.
    @objc var contentView: UIView? {
        get { content }
        set {
            guard newValue !== content else { return }
            if content?.superview === self { content?.removeFromSuperview() }
            content = newValue
            if let newValue { addSubview(newValue) }
            setNeedsLayout()
        }
    }

    /// Whether layout gives the content view this view's bounds.
    @objc var automaticallyPlacesContentView: Bool {
        get { placesContent }
        set {
            placesContent = newValue
            setNeedsLayout()
        }
    }

    @objc public override func layoutSubviews() {
        super.layoutSubviews()
        if placesContent, let content { content.frame = bounds }
    }
}
