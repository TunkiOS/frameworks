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
        decodeContent(from: coder)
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
    @objc(initWithFrame:) override convenience init(frame: CGRect) {
        self.init(reuseIdentifier: nil)
        self.frame = frame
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
        let margins = headerFooter.contentMargins
        headerFooter.contentView.frame = CGRect(x: bounds.minX + margins.left, y: bounds.minY,
                                                width: max(0, bounds.width - margins.left - margins.right), height: bounds.height)
        layOutLabels()
        if let background = headerFooter.backgroundView {
            background.frame = bounds
            insertSubview(background, belowSubview: headerFooter.contentView)
        }
        layOutBackground()
    }

    /// The size the view needs at a width: as tall as its content configuration or its content view's constraints
    /// ask for.
    @objc(systemLayoutSizeFittingSize:withHorizontalFittingPriority:verticalFittingPriority:)
    open override func systemLayoutSizeFitting(_ targetSize: CGSize, withHorizontalFittingPriority horizontalFittingPriority: UILayoutPriority,
                                               verticalFittingPriority: UILayoutPriority) -> CGSize {
        let content = headerFooter.contentView!
        guard horizontalFittingPriority == .required, targetSize.width > 0, showsContentConfiguration || content.hasConstrainedContent else {
            return super.systemLayoutSizeFitting(targetSize, withHorizontalFittingPriority: horizontalFittingPriority,
                                                 verticalFittingPriority: verticalFittingPriority)
        }
        updateConfigurationIfWaiting()
        let width = max(0, targetSize.width - headerFooter.contentMargins.left - headerFooter.contentMargins.right)
        // The content's margins are those of this view it overlaps, so both take the size first.
        if bounds.width != targetSize.width { bounds.size.width = targetSize.width }
        content.frame = CGRect(x: bounds.minX + headerFooter.contentMargins.left, y: content.frame.minY, width: width, height: content.frame.height)
        return CGSize(width: targetSize.width, height: headerFooter.contentView.fittingHeight(width: width))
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
        // As a cell's do.
        layoutRecord.preservedMarginEdges = [.left, .right]
        content.layoutRecord.preservedMarginEdges = [.left, .right]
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
    /// What the table showing the view says of it; the starting values are those of a view outside a table.
    var tableStyle = -1
    var isHeader = false
    var section = 0
    /// Whether the table runs from right to left.
    var tableIsMirrored = false
    var floating = false
    var textAlignment = -1
    /// How far the content view is in from the sides, for the rows of an inset grouped table or the safe area.
    var contentMargins = TableLayout.RowMargins()
    /// The side margins of the title the table had the view show, in an inset grouped table.
    var titleMargins: TableLayout.RowMargins?
    /// The side margins of a table that is not inset grouped, beside its safe area.
    var tableMargins: (left: CGFloat, right: CGFloat) = (0, 0)
    /// The side margin of the table's rows.
    var rowSideMargin: CGFloat = 16
    /// The margins an inset grouped table gave the view.
    var givenMargins: UIEdgeInsets?
    /// Whether the table made the view for a title.
    var isMadeByTable = false
}
