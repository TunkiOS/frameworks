import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UITableViewHeaderFooterView {
    @nonobjc final let headerFooter = HeaderFooterRecord()

    /// Reads a header or footer view from an archive: its identifier, the archived content view (a new one
    /// when there is none), its labels and its background view, on top of the view's own values.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        headerFooter.reuseIdentifier = coder.decoded("UIReuseIdentifier", as: String.self)
        if let content = coder.decoded("UIContentView", as: UIView.self) {
            // The archived subviews put the content view in place.
            headerFooter.contentView = content
        } else {
            setUpHeaderFooter()
        }
        headerFooter.textLabel = coder.decoded("UILabel", as: UILabel.self)
        headerFooter.detailTextLabel = coder.decoded("UIDetailLabel", as: UILabel.self)
        if let view = coder.decoded("UIBackgroundView", as: UIView.self) { backgroundView = view }
    }

    /// Writes the view's values after the view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeHeaderFooter(to: coder)
    }

    /// Makes an empty view with a content view filling it, to be reused under an identifier.
    @objc(initWithReuseIdentifier:) init(reuseIdentifier: String?) {
        super.init(frame: .zero)
        headerFooter.reuseIdentifier = reuseIdentifier
        setUpHeaderFooter()
    }

    /// Makes a view at a frame with no reuse identifier.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        setUpHeaderFooter()
    }

    /// Makes a view with an empty frame and no reuse identifier.
    @objc override init() {
        super.init(frame: .zero)
        setUpHeaderFooter()
    }

    /// The view the content goes in.
    @objc var contentView: UIView { headerFooter.contentView }

    /// A view behind the content.
    @objc var backgroundView: UIView? {
        get { headerFooter.backgroundView }
        set {
            headerFooter.backgroundView?.removeFromSuperview()
            headerFooter.backgroundView = newValue
            if newValue != nil { setBackground(nil) }
            setNeedsLayout()
        }
    }

    /// The identifier the view is reused under.
    @objc var reuseIdentifier: String? { headerFooter.reuseIdentifier }

    /// Does nothing itself; subclasses override it, calling super, to reset their content.
    @objc func prepareForReuse() {}

    /// Fills the view with the content view, the background behind it.
    @objc open override func layoutSubviews() {
        super.layoutSubviews()
        updateConfigurationIfWaiting()
        headerFooter.contentView.frame = bounds
        layOutLabels()
        if let background = headerFooter.backgroundView {
            background.frame = bounds
            insertSubview(background, belowSubview: headerFooter.contentView)
        }
        layOutBackground()
    }
}

extension UITableViewHeaderFooterView {
    /// Takes away the background view, for a background configuration that takes its place.
    @nonobjc func _dropBackgroundView() {
        headerFooter.backgroundView?.removeFromSuperview()
        headerFooter.backgroundView = nil
    }
}

extension UITableViewHeaderFooterView {
    @nonobjc fileprivate func setUpHeaderFooter() {
        let content = UIView(frame: bounds)
        headerFooter.contentView = content
        addSubview(content)
    }
}

/// The state of a table's header or footer view.
final class HeaderFooterRecord {
    var reuseIdentifier: String?
    var contentView: UIView!
    var backgroundView: UIView?
    let configuration = ConfigurationRecord()
    var textLabel: UILabel?
    var detailTextLabel: UILabel?
}
