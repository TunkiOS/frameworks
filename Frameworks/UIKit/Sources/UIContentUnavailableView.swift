import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UIContentUnavailableView {
    @nonobjc final let unavailable = ContentUnavailableRecord()

    /// Makes a view showing a configuration.
    @objc(initWithConfiguration:) init(__configuration configuration: __UIContentUnavailableConfiguration) {
        requireConfiguration(configuration, of: "UIContentUnavailableView")
        super.init(frame: .zero)
        setUp(configuration)
    }

    /// Makes a view that shows nothing until it is given a configuration.
    /// QUIRK: such a view has no subviews, is as tall as its margins and has no width of its own; observed on Mac Catalyst
    /// 27.0, pinned by runMadeViewTests. The system's then has no configuration, declared as never nil, and cannot be read
    /// back from an archive; here the configuration reads as an empty one.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        unavailable.configured = false
        unavailable.scrollView.isScrollEnabled = false
    }

    /// Reads the view's own values and the configuration shown; an archive with none gives no view.
    /// QUIRK: whether the parts scroll is not archived; observed on Mac Catalyst 27.0, pinned by runMadeViewTests.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        guard let archived = coder.decodeObject(of: __UIContentUnavailableConfiguration.self, forKey: "configuration") else { return nil }
        setUp(archived)
    }

    /// Writes the view's own values and the configuration shown.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        if unavailable.configured { coder.encode(unavailable.configuration, forKey: "configuration") }
    }

    /// A copy of the configuration shown.
    @objc(configuration) var __configuration: __UIContentUnavailableConfiguration {
        get { unavailable.configuration.copy() as! __UIContentUnavailableConfiguration }
        set {
            requireConfiguration(newValue, of: "UIContentUnavailableView")
            apply(newValue.copy() as! __UIContentUnavailableConfiguration)
        }
    }

    /// The getter of `scrollEnabled`.
    @objc(isScrollEnabled) final func scrollEnabledGetter() -> Bool { unavailable.scrollView.isScrollEnabled }
    /// Whether the parts scroll when they do not fit; off at first, as observed on Mac Catalyst 27.0.
    @objc(scrollEnabled) var isScrollEnabled: Bool {
        get { unavailable.scrollView.isScrollEnabled }
        set { unavailable.scrollView.isScrollEnabled = newValue }
    }

    /// The margins and the widest part across, with the stack's height.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize {
        guard unavailable.configured else { return CGSize(width: 0, height: layoutMargins.top + layoutMargins.bottom) }
        let width = size.width > 0 ? size.width : CGFloat.greatestFiniteMagnitude
        return placement(in: CGRect(x: 0, y: 0, width: width, height: 0)).fittingSize
    }

    /// The size the parts need with no limit across.
    @objc public override var intrinsicContentSize: CGSize {
        guard unavailable.configured else {
            return CGSize(width: UIView.noIntrinsicMetric, height: layoutMargins.top + layoutMargins.bottom)
        }
        return placement(in: CGRect(x: 0, y: 0, width: CGFloat.greatestFiniteMagnitude, height: 0)).fittingSize
    }

    /// Fills the view with the scroll view and stacks the parts in it.
    @objc open override func layoutSubviews() {
        super.layoutSubviews()
        guard unavailable.configured else { return }
        let record = unavailable
        record.scrollView.frame = bounds
        record.background.frame = bounds
        let placed = placement(in: CGRect(origin: .zero, size: bounds.size))
        for (part, view) in record.shownViews() {
            view.frame = placed.frames[part] ?? .zero
        }
        record.scrollView.contentSize = CGSize(width: bounds.width, height: max(bounds.height, placed.fittingSize.height))
    }
}

extension UIContentUnavailableView {
    @nonobjc fileprivate func setUp(_ configuration: __UIContentUnavailableConfiguration) {
        let record = unavailable
        record.scrollView.isScrollEnabled = false
        apply(configuration.copy() as! __UIContentUnavailableConfiguration)
    }

    /// Shows a configuration: each part it has is put in the scroll view, the others taken out.
    @nonobjc func apply(_ configuration: __UIContentUnavailableConfiguration) {
        let record = unavailable
        record.configured = true
        if record.scrollView.superview !== self { addSubview(record.scrollView) }
        record.configuration = configuration
        directionalLayoutMargins = configuration.margins
        let centered = configuration.alignmentValue == .center

        // The loading configuration shows a spinning indicator where the image goes.
        let showsIndicator = configuration.style == 1 && configuration.shownImage == nil
        if showsIndicator {
            record.indicator.color = configuration.imageStore.tint
            record.indicator.startAnimating()
        } else {
            record.indicator.stopAnimating()
        }
        record.imageView.image = configuration.shownImage
        record.imageView.tintColor = configuration.imageStore.tint
        record.imageView.layer.cornerRadius = configuration.imageStore.radius
        record.imageView.clipsToBounds = configuration.imageStore.radius > 0

        style(record.textLabel, configuration.textStore, centered: centered)
        if let rich = configuration.richText { record.textLabel.attributedText = rich } else { record.textLabel.text = configuration.plainText }
        style(record.secondaryLabel, configuration.secondaryTextStore, centered: centered)
        if let rich = configuration.richSecondaryText {
            record.secondaryLabel.attributedText = rich
        } else {
            record.secondaryLabel.text = configuration.plainSecondaryText
        }
        record.button = updatedButton(record.button, configuration.buttonStore, configuration.buttonPropertiesStore)
        record.secondaryButton = updatedButton(record.secondaryButton, configuration.secondaryButtonStore,
                                               configuration.secondaryButtonPropertiesStore)
        // QUIRK: a clear background puts no view behind the scroll view, which is then the view's
        // first subview; observed by listing the subviews on Mac Catalyst 27.0, pinned by
        // runContentUnavailableTests.
        let color = configuration.backgroundStore.backgroundColor
        record.background.backgroundColor = color
        if color == nil || color == .clear {
            record.background.removeFromSuperview()
        } else if record.background.superview !== self {
            insertSubview(record.background, at: 0)
        }

        let shown: [(ContentUnavailableLayout.Part, UIView?)] = [
            (.image, showsIndicator ? record.indicator : (configuration.shownImage != nil ? record.imageView : nil)),
            (.text, configuration.text != nil ? record.textLabel : nil),
            (.secondaryText, configuration.secondaryText != nil ? record.secondaryLabel : nil),
            (.button, record.button),
            (.secondaryButton, record.secondaryButton),
        ]
        for view in [record.indicator, record.imageView, record.textLabel, record.secondaryLabel] as [UIView] {
            if !shown.contains(where: { $0.1 === view }) { view.removeFromSuperview() }
        }
        record.shown = shown.compactMap { part, view in view.map { (part, $0) } }
        for (_, view) in record.shown where view.superview !== record.scrollView { record.scrollView.addSubview(view) }
        setNeedsLayout()
    }

    @nonobjc private func style(_ label: UILabel, _ properties: __UIContentUnavailableTextProperties, centered: Bool) {
        label.font = properties.textFont
        label.textColor = properties.textColor
        label.lineBreakMode = properties.breakMode
        label.numberOfLines = properties.lines
        label.adjustsFontSizeToFitWidth = properties.adjustsSize
        label.minimumScaleFactor = properties.scaleFactor
        label.allowsDefaultTighteningForTruncation = properties.tightens
        label.textAlignment = centered ? .center : .natural
    }

    /// A new button for a button configuration in place of the old one, or nil when it has nothing to show.
    @nonobjc private func updatedButton(_ old: UIButton?, _ configuration: __UIButtonConfiguration,
                                        _ properties: __UIContentUnavailableButtonProperties) -> UIButton? {
        let showsSomething = configuration.title != nil || configuration.attributedTitle != nil || configuration.image != nil
            || properties.action != nil || properties.buttonMenu != nil
        old?.removeFromSuperview()
        guard showsSomething else { return nil }
        let button = UIButton(__configuration: configuration, primaryAction: properties.action)
        button.menu = properties.buttonMenu
        button.showsMenuAsPrimaryAction = properties.action == nil && properties.buttonMenu != nil
        button.isEnabled = properties.enabledFlag
        button.role = properties.buttonRole
        return button
    }

    /// Where the parts go in bounds.
    @nonobjc func placement(in bounds: CGRect) -> ContentUnavailableLayout.Placement {
        let configuration = unavailable.configuration
        let margins = configuration.margins
        let innerWidth = max(0, bounds.width - margins.leading - margins.trailing)
        var sizes: [ContentUnavailableLayout.Part: CGSize] = [:]
        for (part, view) in unavailable.shownViews() {
            var size = view.sizeThatFits(CGSize(width: innerWidth, height: .greatestFiniteMagnitude))
            size.width = min(size.width, innerWidth)
            if view is UIActivityIndicatorView {
                // QUIRK: the loading configuration's indicator is 32 points across, larger than a
                // medium indicator on its own; observed on Mac Catalyst 27.0, pinned by
                // runContentUnavailableTests.
                size = CGSize(width: 32, height: 32)
            }
            if part == .image, view is UIImageView {
                let limit = configuration.imageStore.maximum
                if limit.width > 0 { size.width = min(size.width, limit.width) }
                if limit.height > 0 { size.height = min(size.height, limit.height) }
            }
            sizes[part] = size
        }
        return ContentUnavailableLayout.place(sizes, padding: configuration.paddings.layout,
                                              margins: (margins.top, margins.leading, margins.bottom, margins.trailing),
                                              centered: configuration.alignmentValue == .center, in: bounds)
    }
}

/// The scroll view of a content-unavailable view, which the view makes again instead of archiving it.
private final class UnavailableScrollView: UIScrollView, MadeBySuperview {}

/// The view behind it, likewise.
private final class UnavailableBackgroundView: UIView, MadeBySuperview {}

/// What a content-unavailable view keeps: the configuration shown and the views showing it.
final class ContentUnavailableRecord {
    var configuration = __UIContentUnavailableConfiguration(compatStyle: 0)
    /// Whether the view has been given a configuration.
    var configured = true
    let scrollView: UIScrollView = UnavailableScrollView(frame: .zero)
    let background: UIView = UnavailableBackgroundView(frame: .zero)
    let imageView = UIImageView(frame: .zero)
    let indicator = UIActivityIndicatorView(style: .medium)
    let textLabel = UILabel(frame: .zero)
    let secondaryLabel = UILabel(frame: .zero)
    var button: UIButton?
    var secondaryButton: UIButton?
    var shown: [(ContentUnavailableLayout.Part, UIView)] = []

    func shownViews() -> [(ContentUnavailableLayout.Part, UIView)] { shown }
}
