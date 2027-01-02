import UIKitPrivate
import Foundation
import CoreGraphics

@objc(UIButtonContent) @implementation
extension UIButton {
    /// Whether the pointer is over the button.
    @objc(hovered) var isHovered: Bool { @objc(isHovered) get { false } }

    /// Whether a touch is holding the button down inside it.
    @objc(held) var isHeld: Bool { @objc(isHeld) get { isTracking && isTouchInside } }

    /// Sets a state's symbol configuration.
    @objc(setPreferredSymbolConfiguration:forImageInState:) func setPreferredSymbolConfiguration(_ configuration: UIImage.SymbolConfiguration?, forImageIn state: UIControl.State) {
        buttonRecord.content.symbolConfigurations.set(configuration, for: state.rawValue)
        contentChanged()
        setNeedsLayout()
    }

    /// A state's symbol configuration.
    /// QUIRK: a button with none set answers an unspecified configuration, not nil, in every state;
    /// observed on Mac Catalyst 27.0, pinned by runButtonContentTests.
    @objc(preferredSymbolConfigurationForImageInState:) func preferredSymbolConfigurationForImage(in state: UIControl.State) -> UIImage.SymbolConfiguration? {
        buttonRecord.content.symbolConfigurations.value(for: state.rawValue) ?? UIImage.SymbolConfiguration.unspecified
    }

    /// The current state's symbol configuration.
    @objc var currentPreferredSymbolConfiguration: UIImage.SymbolConfiguration? { preferredSymbolConfigurationForImage(in: state) }

    /// The title's label.
    /// QUIRK: every button has one, hidden while there is no title, in the title font; observed on
    /// Mac Catalyst 27.0, pinned by runButtonContentTests.
    @objc var titleLabel: UILabel? {
        if let label = buttonRecord.content.titleLabel { return label }
        let label = UILabel(frame: .zero)
        label.font = buttonRecord.titleFont
        label.lineBreakMode = buttonRecord.lineBreakMode
        label.isHidden = true
        buttonRecord.content.titleLabel = label
        addSubview(label)
        updateContentViews()
        // The view shows from now on what the button drew itself.
        setNeedsDisplay()
        return label
    }

    /// The image's view.
    @objc var imageView: UIImageView? {
        if let view = buttonRecord.content.imageView { return view }
        let view = UIImageView(frame: .zero)
        view.clipsToBounds = true
        view.isHidden = true
        buttonRecord.content.imageView = view
        addSubview(view)
        updateContentViews()
        // The view shows from now on what the button drew itself.
        setNeedsDisplay()
        return view
    }

    /// The subtitle's label, for a button with a configuration.
    /// QUIRK: a button with a configuration has one even when the configuration has no subtitle, and
    /// one without a configuration has none; observed on Mac Catalyst 27.0, pinned by runButtonContentTests.
    @objc var subtitleLabel: UILabel? {
        guard buttonRecord.configuration != nil else { return nil }
        if let label = buttonRecord.content.subtitleLabel { return label }
        let label = UILabel(frame: .zero)
        label.isHidden = true
        buttonRecord.content.subtitleLabel = label
        addSubview(label)
        updateContentViews()
        // The view shows from now on what the button drew itself.
        setNeedsDisplay()
        return label
    }
}

extension UIButton {
    /// Brings the title label, subtitle label and image view, when they were made, up to date with
    /// what the button shows; the views then draw it in place of the button.
    @nonobjc func updateContentViews() {
        let content = buttonRecord.content
        guard content.titleLabel != nil || content.imageView != nil || content.subtitleLabel != nil else { return }
        let contentRect = contentRect(forBounds: bounds)
        let titleRect = titleRect(forContentRect: contentRect)
        if let label = content.titleLabel {
            let configuration = buttonRecord.configuration
            if configuration != nil {
                show(buttonRecord.text(of: self), in: label)
            } else if let attributed = currentAttributedTitle {
                label.attributedText = attributed
            } else {
                label.text = currentTitle
                label.textColor = currentTitleColor
            }
            label.shadowColor = currentTitleShadowColor
            label.shadowOffset = buttonRecord.reversedShadowOffset(of: self)
            label.frame = buttonRecord.stackedRects(in: titleRect, of: self).title
            label.isHidden = (label.text ?? "").isEmpty
            label.alpha = buttonRecord.pressedAlpha(of: self)
        }
        if let label = content.subtitleLabel, buttonRecord.configuration != nil {
            show(buttonRecord.subtitleText(of: self), in: label)
            label.frame = buttonRecord.stackedRects(in: titleRect, of: self).subtitle
            label.isHidden = buttonRecord.subtitleSize(of: self) == .zero
        }
        if let view = content.imageView {
            view.prefersTemplate = buttonRecord.prefersTemplate
            view.image = buttonRecord.shownImage(of: self)
            view.darkensImage = buttonRecord.darkens(buttonRecord.images, of: self)
            // QUIRK: a tint the program gave the view stays until the button's state asks for another one, and is not put back
            // after it; observed on Mac Catalyst 27.0, pinned by runButtonImageColorTests.
            let tint = buttonRecord.imageTint(of: self)
            if tint != content.imageTint {
                view.tintColor = tint
                content.imageTint = tint
            }
            view.frame = imageRect(forContentRect: contentRect)
            // The activity indicator takes the image's place.
            view.isHidden = view.image == nil || buttonRecord.configuration?.showsActivityIndicator == true
            view.alpha = buttonRecord.imageAlpha(of: self)
        }
    }

    /// Shows a configuration's background in views when it has more than a color, and then the content in views over it;
    /// a color alone is drawn by the button.
    @nonobjc func updateBackgroundViews() {
        let content = buttonRecord.content
        guard var configuration = buttonRecord.configuration, configuration.background.needsViews else {
            guard content.background != nil else { return }
            content.background?.removeFromSuperview()
            content.background = nil
            content.marks?.removeFromSuperview()
            content.marks = nil
            setNeedsDisplay()
            return
        }
        if buttonRecord.automaticallyUpdates { configuration = configuration.updatedConfiguration(for: self) }
        _ = imageView
        if content.background == nil { setNeedsDisplay() }
        let view = content.background ?? BackgroundView(frame: .zero)
        content.background = view
        if subviews.first !== view { insertSubview(view, at: 0) }
        let background = configuration.background
        view.show(background, in: self, radius: configuration.cornerStyle == .capsule ? bounds.height / 2 : background.cornerRadius)
        let marks = content.marks ?? ButtonMarksView(self)
        content.marks = marks
        if marks.superview !== self { insertSubview(marks, aboveSubview: view) }
        marks.frame = bounds
        marks.setNeedsDisplay()
    }

    /// Puts a configuration's styled text in a label, which takes its font and color from its start.
    @nonobjc private func show(_ text: NSAttributedString?, in label: UILabel) {
        if label.numberOfLines != 0 { label.numberOfLines = 0 }
        label.attributedText = text.flatMap { $0.length > 0 ? $0 : nil }
    }
}

/// Draws a button's activity indicator and pop-up mark over a background shown in views.
final class ButtonMarksView: UIView {
    private weak var button: UIButton?

    init(_ button: UIButton) {
        self.button = button
        super.init(frame: .zero)
        isOpaque = false
        isUserInteractionEnabled = false
    }

    required init?(coder: NSCoder) { nil }

    override func draw(_ rect: CGRect) {
        guard let button, let ctx = UIGraphicsGetCurrentContext() else { return }
        button.buttonRecord.drawMarks(button, in: ctx)
    }
}

/// The views a button shows its content in, made when first asked for, and its symbol configurations.
final class ButtonContentRecord {
    var titleLabel: UILabel?
    var imageView: UIImageView?
    /// The tint the button gave its image view, where that is not to take the button's own.
    var imageTint: UIColor?
    var subtitleLabel: UILabel?
    /// The background of a configuration that has more than a color, and what the button would draw over it.
    var background: BackgroundView?
    var marks: ButtonMarksView?
    var symbolConfigurations = StateValueTable<UIImage.SymbolConfiguration>(fallback: .button)

    /// The space between a configuration's title and subtitle.
    static let subtitleGap: CGFloat = 1
    /// The width of a configuration's activity indicator.
    static let activityIndicatorSide: CGFloat = 20
    /// The width a pop-up indicator adds after the title.
    static let menuIndicatorWidth: CGFloat = 16

    /// Whether a configuration's size, as its raw value, is one of the two small ones (small is 1, mini 2).
    static func isSmall(_ size: Int) -> Bool { size == 1 || size == 2 }

    /// A configuration's title font for its size: 15 points for mini and small, 17 for medium and large.
    /// QUIRK: observed through titleLabel on Mac Catalyst 27.0, pinned by runButtonContentTests.
    static func titleFont(size: Int) -> UIFont { UIFont.systemFont(ofSize: isSmall(size) ? 15 : 17) }

    /// A configuration's subtitle font for its size: 12 points for mini and small, 13 for medium and large.
    /// QUIRK: observed through subtitleLabel on Mac Catalyst 27.0, pinned by runButtonContentTests.
    static func subtitleFont(size: Int) -> UIFont { UIFont.systemFont(ofSize: isSmall(size) ? 12 : 13) }
}
