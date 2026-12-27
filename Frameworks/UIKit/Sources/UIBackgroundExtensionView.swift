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

    /// Reads the view's own values, its content view and whether it places it. The system's class stops the program
    /// here, on Mac Catalyst 27.0, so nothing depends on how this one writes them.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        content = coder.decoded("contentView")
        placesContent = coder.decodedBool("automaticallyPlacesContentView", default: true)
    }

    /// Writes the view's own values, the content view among its subviews, and which of them is the content.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encodeIfPresent(content, forKey: "contentView")
        coder.encode(placesContent, forKey: "automaticallyPlacesContentView")
    }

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
