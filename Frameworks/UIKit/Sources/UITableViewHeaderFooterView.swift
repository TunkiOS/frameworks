import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UITableViewHeaderFooterView {
    @nonobjc final let headerFooter = HeaderFooterRecord()

    /// Reading from an archive is not written yet; this stops the program with a message.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        fatalError("UIKit: UITableViewHeaderFooterView initWithCoder: is declared but has no implementation yet")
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
        headerFooter.contentView.frame = bounds
        if let background = headerFooter.backgroundView {
            background.frame = bounds
            insertSubview(background, belowSubview: headerFooter.contentView)
        }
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
}
