import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UIListContentView {
    @nonobjc final let listContent = ListContentRecord()

    /// Makes a view showing a configuration.
    @objc(initWithConfiguration:) init(__configuration configuration: __UIListContentConfiguration) {
        requireConfiguration(configuration, of: "UIListContentView")
        super.init(frame: .zero)
        apply(configuration.swiftValue)
    }

    /// Makes a view that shows nothing until it is given a configuration.
    /// QUIRK: such a view has no subviews, is as tall as its margins and has no width of its own; observed on Mac Catalyst
    /// 27.0, pinned by runMadeViewTests. The system's then has no configuration, declared as never nil, and cannot be read
    /// back from an archive; here the configuration reads as an empty cell's.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        listContent.configured = false
    }

    /// Makes a view showing the archived content; an archive with none gives no view.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        guard coder.containsValue(forKey: "configuration") else { return nil }
        // The views that show the content are made again.
        for view in subviews { view.removeFromSuperview() }
        apply(coder.decoded("configuration", as: __UIListContentConfiguration.self)?.swiftValue ?? .cell())
    }

    /// Writes the content after the view's own values.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        if listContent.configured { coder.encode(__UIListContentConfiguration.make(listContent.value), forKey: "configuration") }
    }

    /// The content shown. Something else, which a caller that has the view only as a `UIContentView` can give, is ignored.
    @objc(configuration) var __configuration: __UIListContentConfiguration {
        get { __UIListContentConfiguration.make(listContent.value) }
        set {
            requireConfiguration(newValue, of: "UIListContentView")
            guard (newValue as NSObject).isKind(of: __UIListContentConfiguration.self) else { return }
            apply(newValue.swiftValue)
        }
    }

    /// A guide over the text while it is shown.
    @objc var textLayoutGuide: UILayoutGuide? { listContent.textGuide }

    /// A guide over the secondary text while it is shown.
    @objc var secondaryTextLayoutGuide: UILayoutGuide? { listContent.secondaryGuide }

    /// A guide over the image while it is shown.
    @objc var imageLayoutGuide: UILayoutGuide? { listContent.imageGuide }

    /// The margins and the larger of the image and the texts.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize {
        guard listContent.configured else { return CGSize(width: 0, height: ownMargins.top + ownMargins.bottom) }
        let width = size.width > 0 ? size.width : CGFloat.greatestFiniteMagnitude
        return atLeast(placement(in: CGRect(x: 0, y: 0, width: width, height: 0)).fittingSize)
    }

    /// The size the content needs in the width constraints gave the view, and on one unbounded line without one.
    @objc public override var intrinsicContentSize: CGSize {
        guard listContent.configured else {
            return CGSize(width: UIView.noIntrinsicMetric, height: ownMargins.top + ownMargins.bottom)
        }
        return atLeast(placement(in: CGRect(x: 0, y: 0, width: wrapWidth ?? CGFloat.greatestFiniteMagnitude, height: 0)).fittingSize)
    }

    /// Places the image and labels by the configuration.
    @objc open override func layoutSubviews() {
        super.layoutSubviews()
        guard listContent.configured else { return }
        var frames = placement(in: bounds)
        let record = listContent
        if runsRightToLeft {
            frames.image = frames.image?.mirrored(in: bounds)
            frames.text = frames.text?.mirrored(in: bounds)
            frames.secondaryText = frames.secondaryText?.mirrored(in: bounds)
        }
        record.imageView.frame = frames.image ?? .zero
        record.textLabel.frame = frames.text ?? .zero
        record.secondaryLabel.frame = frames.secondaryText ?? .zero
        if let frame = frames.image { record.imageGuide?._compatSetLayoutFrame(frame) }
        if let frame = frames.text { record.textGuide?._compatSetLayoutFrame(frame) }
        if let frame = frames.secondaryText { record.secondaryGuide?._compatSetLayoutFrame(frame) }
    }
}

extension UIListContentView {
    /// A size no lower than the content's least height.
    ///
    /// QUIRK: it has that height whatever its text and margins, in a cell or a header and on its own; observed on Mac Catalyst
    /// 27.0, pinned by runListCellHeightTests.
    @nonobjc func atLeast(_ size: CGSize) -> CGSize {
        CGSize(width: size.width, height: max(size.height, listContent.value._minimumHeight(for: traitCollection)))
    }

    /// Whether a configuration is list content, the only kind the view shows.
    @objc(supportsConfiguration:) func __supportsConfiguration(_ configuration: any __UIContentConfiguration) -> Bool {
        configuration is __UIListContentConfiguration
    }

    /// Shows a configuration: its texts and image in the labels and image view, each in the view only
    /// while it has something to show, as observed on Mac Catalyst 27.0.
    @nonobjc func apply(_ value: UIListContentConfiguration) {
        let record = listContent
        record.value = value
        record.configured = true
        directionalLayoutMargins = value.directionalLayoutMargins
        var preserved: UIRectEdge = []
        if value.axesPreservingSuperviewLayoutMargins.contains(.horizontal) { preserved.formUnion([.left, .right]) }
        if value.axesPreservingSuperviewLayoutMargins.contains(.vertical) { preserved.formUnion([.top, .bottom]) }
        layoutRecord.preservedMarginEdges = preserved
        alpha = value._alpha
        configure(record.textLabel, text: value.text, attributed: value.attributedText, properties: value.textProperties)
        configure(record.secondaryLabel, text: value.secondaryText, attributed: value.secondaryAttributedText,
                  properties: value.secondaryTextProperties)
        record.imageView.image = value.image
        record.imageView.tintColor = value.imageProperties.tintColor.map { value.imageProperties.resolvedTintColor(for: $0) }
        record.imageView.layer.cornerRadius = value.imageProperties.cornerRadius
        record.imageView.clipsToBounds = value.imageProperties.cornerRadius > 0
        show(record.imageView, value.image != nil, guide: &record.imageGuide)
        show(record.textLabel, record.textLabel.text?.isEmpty == false, guide: &record.textGuide)
        show(record.secondaryLabel, record.secondaryLabel.text?.isEmpty == false, guide: &record.secondaryGuide)
        invalidateIntrinsicContentSize()
        setNeedsLayout()
    }

    @nonobjc private func configure(_ label: UILabel, text: String?, attributed: NSAttributedString?,
                                    properties: UIListContentConfiguration.TextProperties) {
        label.font = properties.font
        label.textColor = properties.resolvedColor()
        label.numberOfLines = properties.numberOfLines
        label.lineBreakMode = properties.lineBreakMode
        label.adjustsFontSizeToFitWidth = properties.adjustsFontSizeToFitWidth
        label.minimumScaleFactor = properties.minimumScaleFactor
        label.allowsDefaultTighteningForTruncation = properties.allowsDefaultTighteningForTruncation
        switch properties.alignment {
        case .natural: label.textAlignment = .natural
        case .center: label.textAlignment = .center
        case .justified: label.textAlignment = .justified
        }
        if let attributed {
            label.attributedText = attributed
        } else {
            switch properties.transform {
            case .none: label.text = text
            case .uppercase: label.text = text?.uppercased()
            case .lowercase: label.text = text?.lowercased()
            case .capitalized: label.text = text?.capitalized
            }
        }
    }

    @nonobjc private func show(_ part: UIView, _ shown: Bool, guide: inout UILayoutGuide?) {
        if shown {
            if part.superview !== self { addSubview(part) }
            if guide == nil {
                let made = UILayoutGuide()
                addLayoutGuide(made)
                guide = made
            }
        } else {
            part.removeFromSuperview()
            if let made = guide { removeLayoutGuide(made) }
            guide = nil
        }
    }

    /// Where the shown parts go in a rectangle, by UIKitPrivate's list content rules.
    /// The margins around the content: the configuration's, or those of the view it is in on the axes that keep them, where
    /// they are larger.
    @nonobjc private var shownMargins: (top: CGFloat, leading: CGFloat, bottom: CGFloat, trailing: CGFloat) {
        var margins = effectiveMargins
        if insetsLayoutMarginsFromSafeArea {
            margins.top -= safeAreaInsets.top; margins.bottom -= safeAreaInsets.bottom
            margins.left -= safeAreaInsets.left; margins.right -= safeAreaInsets.right
        }
        if let header = superview as? UITableViewHeaderFooterView, header.superview == nil, layoutRecord.preservedMarginEdges.contains(.left) {
            // A header is measured before it is in the table whose margins it will keep.
            margins.left = max(margins.left, header.headerFooter.tableMargins.left)
            margins.right = max(margins.right, header.headerFooter.tableMargins.right)
        }
        return runsRightToLeft ? (margins.top, margins.right, margins.bottom, margins.left) : (margins.top, margins.left, margins.bottom, margins.right)
    }

    @nonobjc func placement(in rect: CGRect) -> ListContentLayout.Frames {
        let record = listContent
        let value = record.value
        var imageSize: CGSize?
        if record.imageView.superview === self, let image = record.imageView.image {
            var size = image.size
            let limit = value.imageProperties.maximumSize
            if limit.width > 0 && size.width > limit.width { size = CGSize(width: limit.width, height: size.height * limit.width / size.width) }
            if limit.height > 0 && size.height > limit.height { size = CGSize(width: size.width * limit.height / size.height, height: limit.height) }
            imageSize = size
        }
        let reserved = value.imageProperties.reservedLayoutSize
        let content = ListContentLayout.Content(
            margins: shownMargins,
            imageSize: imageSize,
            reservedImageSize: CGSize(width: max(0, reserved.width), height: max(0, reserved.height)),
            imageToTextPadding: value.imageToTextPadding, horizontalPadding: value.textToSecondaryTextHorizontalPadding,
            verticalPadding: value.textToSecondaryTextVerticalPadding, prefersSideBySide: value.prefersSideBySideTextAndSecondaryText)
        return ListContentLayout.frames(content, in: rect) { secondary, width in
            let label = secondary ? record.secondaryLabel : record.textLabel
            guard label.superview === self else { return nil }
            return label.sizeThatFits(CGSize(width: width, height: CGFloat.greatestFiniteMagnitude))
        }
    }
}

/// The state of a list content view.
final class ListContentRecord {
    var value = UIListContentConfiguration.cell()
    /// Whether the view has been given a configuration.
    var configured = true
    let imageView = UIImageView(frame: .zero)
    let textLabel = UILabel(frame: .zero)
    let secondaryLabel = UILabel(frame: .zero)
    var textGuide: UILayoutGuide?
    var secondaryGuide: UILayoutGuide?
    var imageGuide: UILayoutGuide?
}
