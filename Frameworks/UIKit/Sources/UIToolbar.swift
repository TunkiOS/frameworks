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
    /// The custom views of the items in the bar.
    @nonobjc final var customViews: [UIView] = []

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
        didSet { itemsChanged() }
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

    /// Puts the items' custom views in place.
    @objc public override func layoutSubviews() {
        super.layoutSubviews()
        BarMenuRecognizer.watch(self)
        placeCustomViews()
    }

    /// What the bar shows moves with the sides of its safe area.
    @objc public override func safeAreaInsetsDidChange() {
        super.safeAreaInsetsDidChange()
        setNeedsLayout()
        setNeedsDisplay()
    }

    /// Does what the item under a lifted touch does.
    @objc(touchesEnded:withEvent:) public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let item = drawnItem(at: touch.location(in: self))?.item, item._compatPerformFromSender(self) else {
            return super.touchesEnded(touches, with: event)
        }
    }

    /// Draws the background, the shadow and the titles of the items where ToolbarLayout puts them.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        let set = BarAppearanceSet(standard: standard, compact: compact, scrollEdge: scrollEdge, compactScrollEdge: compactScrollEdge)
        let look = BarAppearanceResolution.choose(bar: set, compact: false, atScrollEdge: false)
        let appearance = look.appearance ?? standard
        drawBackground(appearance, transparent: look.transparentBackground, tint: barTintColor, shadowAtTop: true)
        let attributes = buttonAttributes(appearance)
        for (item, frame) in contentFrames(attributes) where item.customView == nil {
            ((item.title ?? "") as NSString).draw(at: CGPoint(x: frame.minX, y: frame.midY - 10), withAttributes: attributes)
        }
    }
}

extension UIToolbar {
    /// Shows new items: they are drawn, styled by their appearance proxies in a window, and their views placed.
    @nonobjc fileprivate func itemsChanged() {
        setNeedsDisplay()
        setNeedsLayout()
        if window != nil { _compatStyleBarItems() }
    }

    @nonobjc fileprivate func buttonAttributes(_ appearance: UIToolbarAppearance) -> [NSAttributedString.Key: Any] {
        appearance.buttonAppearance.normal.titleTextAttributes.merging([.foregroundColor: tintColor as Any]) { $1 }
    }

    /// The items that show something, spaces left out, and where each goes.
    @nonobjc fileprivate func contentFrames(_ attributes: [NSAttributedString.Key: Any]) -> [(item: UIBarButtonItem, frame: CGRect)] {
        let shown = (items ?? []).filter { !$0.isHidden }
        let room = boundsBetweenSafeEdges
        let frames = ToolbarLayout.frames(for: shown.map { $0.toolbarLayoutItem(attributes) }, width: room.width, height: room.height)
            .map { $0.offsetBy(dx: room.minX, dy: 0) }
        return zip(shown, frames).filter {
            $0.0.systemItem != UIBarButtonItem.SystemItem.flexibleSpace.rawValue && $0.0.systemItem != UIBarButtonItem.SystemItem.fixedSpace.rawValue
        }
    }

    /// Puts the custom views of the items in the bar, each in the middle of its item's place, and takes out those of
    /// items it no longer has.
    @nonobjc fileprivate func placeCustomViews() {
        let placed = contentFrames(buttonAttributes(standard)).compactMap { entry in entry.item.customView.map { ($0, entry.frame) } }
        for view in customViews where view.superview === self && !placed.contains(where: { $0.0 === view }) { view.removeFromSuperview() }
        customViews = placed.map(\.0)
        for (view, frame) in placed {
            if view.superview !== self { addSubview(view) }
            view.center = CGPoint(x: frame.midX, y: frame.midY)
        }
    }
}

extension UIToolbar: MenuShowingBar {
    /// The item drawn at a point, and where; one with a view of its own is not drawn.
    @nonobjc func drawnItem(at point: CGPoint) -> (item: UIBarButtonItem, frame: CGRect)? {
        contentFrames(buttonAttributes(standard)).first { $0.item.customView == nil && $0.frame.contains(point) }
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
