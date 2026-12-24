import Foundation
import CoreGraphics
import UIKitPrivate

// UIToolbar: a row of bar button items spaced by UIKitPrivate's
// ToolbarLayout, with the old customization values and the appearance
// objects. Defaults are those observed on Mac Catalyst 27.0, pinned by
// ToolbarTests.

@objc @implementation
extension UIToolbar {
    @nonobjc final var backgrounds: [BarImageKey: UIImage] = [:]
    @nonobjc final var shadows: [Int: UIImage] = [:]
    @nonobjc final var standard = UIToolbarAppearance()
    @nonobjc final var compact: UIToolbarAppearance?
    @nonobjc final var scrollEdge: UIToolbarAppearance?
    @nonobjc final var compactScrollEdge: UIToolbarAppearance?
    @nonobjc final var tint: UIColor?

    /// A toolbar read from an archive: its items, look and old customization values, on top of a view's
    /// own (see BarArchiving.swift).
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        decodeToolbar(from: coder)
    }

    /// Writes the items and old customization values after a view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeToolbar(to: coder)
    }

    /// A bar with no frame.
    @objc override init() { super.init(frame: .zero) }

    /// A bar at a frame.
    @objc(initWithFrame:) override init(frame: CGRect) { super.init(frame: frame) }

    /// The old look.
    @objc var barStyle: UIBarStyle = .default
    /// The items, nil at first.
    @objc var items: [UIBarButtonItem]? {
        didSet { setNeedsDisplay() }
    }
    /// Whether the background lets content through.
    @nonobjc final var translucentValue = true
    @objc(translucent) var isTranslucent: Bool {
        @objc(isTranslucent) get { translucentValue }
        set { translucentValue = newValue }
    }

    /// Sets the items.
    @objc(setItems:animated:) func setItems(_ items: [UIBarButtonItem]?, animated: Bool) { self.items = items }

    /// The tint of the items.
    @objc public override var tintColor: UIColor! {
        get { tint ?? .systemBlue }
        set { tint = newValue; setNeedsDisplay() }
    }
    /// The old background tint.
    @objc var barTintColor: UIColor?

    /// Keeps a background image for the position and metrics.
    @objc(setBackgroundImage:forToolbarPosition:barMetrics:) func setBackgroundImage(_ backgroundImage: UIImage?, forToolbarPosition topOrBottom: UIBarPosition, barMetrics: UIBarMetrics) {
        backgrounds[BarImageKey(position: topOrBottom.rawValue, metrics: barMetrics.rawValue)] = backgroundImage
    }

    /// The background image for the position and metrics, or the one kept for any position.
    @objc(backgroundImageForToolbarPosition:barMetrics:) func backgroundImage(forToolbarPosition topOrBottom: UIBarPosition, barMetrics: UIBarMetrics) -> UIImage? {
        backgrounds[BarImageKey(position: topOrBottom.rawValue, metrics: barMetrics.rawValue)]
            ?? backgrounds[BarImageKey(position: UIBarPosition.any.rawValue, metrics: barMetrics.rawValue)]
    }

    /// Keeps a shadow image for the position.
    @objc(setShadowImage:forToolbarPosition:) func setShadowImage(_ shadowImage: UIImage?, forToolbarPosition topOrBottom: UIBarPosition) {
        shadows[topOrBottom.rawValue] = shadowImage
    }

    /// The shadow image for the position, or the one kept for any position (as observed on Mac
    /// Catalyst 27.0).
    @objc(shadowImageForToolbarPosition:) func shadowImage(forToolbarPosition topOrBottom: UIBarPosition) -> UIImage? {
        shadows[topOrBottom.rawValue] ?? shadows[UIBarPosition.any.rawValue]
    }

    /// The bar's look; a copy is kept.
    @objc var standardAppearance: UIToolbarAppearance {
        get { standard }
        set { standard = newValue.copied(); setNeedsDisplay() }
    }
    /// The compact look.
    @objc var compactAppearance: UIToolbarAppearance? {
        get { compact }
        set { compact = newValue?.copied() }
    }
    /// The scroll edge look.
    @objc var scrollEdgeAppearance: UIToolbarAppearance? {
        get { scrollEdge }
        set { scrollEdge = newValue?.copied() }
    }
    /// The compact scroll edge look.
    @objc var compactScrollEdgeAppearance: UIToolbarAppearance? {
        get { compactScrollEdge }
        set { compactScrollEdge = newValue?.copied() }
    }

    /// May tell the bar where it sits. Not retained.
    @objc weak var delegate: (any UIToolbarDelegate)?

    /// Where the bar sits: what the delegate says, else at the bottom.
    @objc var barPosition: UIBarPosition { delegate?.position?(forBar: self) ?? .bottom }

    /// The bar's width at a toolbar's height.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize {
        CGSize(width: size.width, height: BarSizes.toolbar)
    }

    /// Draws the background, the shadow and the titles of the items where ToolbarLayout puts them.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        let set = BarAppearanceSet(standard: standard, compact: compact, scrollEdge: scrollEdge, compactScrollEdge: compactScrollEdge)
        let look = BarAppearanceResolution.choose(bar: set, compact: false, atScrollEdge: false)
        let appearance = look.appearance ?? standard
        drawBackground(appearance, transparent: look.transparentBackground, tint: barTintColor, shadowAtTop: true)
        let shown = (items ?? []).filter { !$0.isHidden }
        let attributes = appearance.buttonAppearance.normal.titleTextAttributes.merging([.foregroundColor: tintColor as Any]) { $1 }
        let frames = ToolbarLayout.frames(for: shown.map { $0.toolbarLayoutItem(attributes) }, width: bounds.width, height: bounds.height)
        for (item, frame) in zip(shown, frames) where item.systemItem != UIBarButtonItem.SystemItem.flexibleSpace.rawValue
            && item.systemItem != UIBarButtonItem.SystemItem.fixedSpace.rawValue {
            ((item.title ?? "") as NSString).draw(at: CGPoint(x: frame.minX, y: frame.midY - 10), withAttributes: attributes)
        }
    }
}

extension UIBarButtonItem {
    /// What the item is to ToolbarLayout: a space, or content as wide as its width, view or title.
    @nonobjc func toolbarLayoutItem(_ attributes: [NSAttributedString.Key: Any]) -> ToolbarLayout.Item {
        switch systemItem {
        case UIBarButtonItem.SystemItem.flexibleSpace.rawValue: return .flexibleSpace
        case UIBarButtonItem.SystemItem.fixedSpace.rawValue: return .fixedSpace(width)
        default:
            if width > 0 { return .content(width) }
            if let customView { return .content(customView.bounds.width) }
            let text = ((title ?? "") as NSString).size(withAttributes: attributes).width
            return .content(text + (image == nil ? 0 : BarSizes.toolbar / 2))
        }
    }
}
