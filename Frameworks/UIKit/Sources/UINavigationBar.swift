import Foundation
import CoreGraphics
import UIKitPrivate

// UINavigationBar: a stack of navigation items, the delegate's say over
// pushes and pops, the old customization values, the appearance objects, and
// a drawing of the top item's title, back button and button titles laid out
// by UIKitPrivate's NavigationBarLayout. Defaults are those observed on Mac
// Catalyst 27.0, pinned by NavigationBarTests.

/// Where a bar's background images are kept.
struct BarImageKey: Hashable {
    var position: Int
    var metrics: Int
}

@objc @implementation
extension UINavigationBar {
    @nonobjc final var stack: [UINavigationItem] = []
    @nonobjc final var backgrounds: [BarImageKey: UIImage] = [:]
    @nonobjc final var titleOffsets: [Int: CGFloat] = [:]
    @nonobjc final var standard = UINavigationBarAppearance()
    /// Whether the standard look was set, so that an archive writes it.
    @nonobjc final var standardSet = false
    @nonobjc final var compact: UINavigationBarAppearance?
    @nonobjc final var scrollEdge: UINavigationBarAppearance?
    @nonobjc final var compactScrollEdge: UINavigationBarAppearance?

    /// A bar read from an archive: its items, looks and old customization values, on top of a view's own
    /// (see BarArchiving.swift).
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        decodeNavigationBar(from: coder)
    }

    /// Writes the items, looks and old customization values after a view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeNavigationBar(to: coder)
    }

    /// A bar with no frame.
    @objc override init() { super.init(frame: .zero) }

    /// A bar at a frame.
    @objc(initWithFrame:) override init(frame: CGRect) { super.init(frame: frame) }

    /// The old look.
    @objc var barStyle: UIBarStyle = .default
    /// Approves pushes and pops. Not retained.
    @objc weak var delegate: (any UINavigationBarDelegate)?
    /// Whether the background lets content through.
    @nonobjc final var translucentValue = true
    @objc(translucent) var isTranslucent: Bool {
        @objc(isTranslucent) get { translucentValue }
        set { translucentValue = newValue }
    }

    /// Pushes the item if the delegate agrees. An item already in the bar raises an exception.
    @objc(pushNavigationItem:animated:) func pushItem(_ item: UINavigationItem, animated: Bool) {
        if stack.contains(where: { $0 === item }) {
            NSException(name: .invalidArgumentException, reason: "The navigation item is already in the navigation bar", userInfo: nil).raise()
        }
        guard delegate?.navigationBar?(self, shouldPush: item) ?? true else { return }
        stack.append(item)
        setNeedsDisplay()
        delegate?.navigationBar?(self, didPush: item)
    }

    /// Pops the top item if the delegate agrees, and returns it.
    @objc(popNavigationItemAnimated:) func popItem(animated: Bool) -> UINavigationItem? {
        guard let top = stack.last else { return nil }
        // QUIRK: when the delegate refuses the pop, the top item is still returned and the items stay
        // as they were; observed by a black-box program on Mac Catalyst 27.0, pinned by
        // NavigationBarTests' refused pop.
        guard delegate?.navigationBar?(self, shouldPop: top) ?? true else { return top }
        guard stack.last === top else { return top }
        stack.removeLast()
        setNeedsDisplay()
        delegate?.navigationBar?(self, didPop: top)
        return top
    }

    /// The top item.
    @objc var topItem: UINavigationItem? { stack.last }
    /// The item under the top one.
    @objc var backItem: UINavigationItem? { NavigationItems.backItem(of: stack) }

    /// The items, bottom first.
    @objc var items: [UINavigationItem]? {
        get { stack }
        set { setItems(newValue, animated: false) }
    }

    /// Replaces the items without asking the delegate.
    @objc(setItems:animated:) func setItems(_ items: [UINavigationItem]?, animated: Bool) {
        var kept: [UINavigationItem] = []
        for item in items ?? [] where !kept.contains(where: { $0 === item }) { kept.append(item) }
        stack = kept
        setNeedsDisplay()
    }

    /// Whether titles show large.
    @objc var prefersLargeTitles = false

    /// The delegate's toolbar section.
    @objc var currentNSToolbarSection: UINavigationBar.NSToolbarSection {
        delegate?.navigationBarNSToolbarSection?(self) ?? .none
    }

    /// Where the bar sits: what the delegate says, else at the top.
    @objc var barPosition: UIBarPosition { delegate?.position?(forBar: self) ?? .top }

    /// The tint of the items.
    @objc public override var tintColor: UIColor! {
        get { tint ?? .systemBlue }
        set { tint = newValue; setNeedsDisplay() }
    }
    @nonobjc final var tint: UIColor?
    /// The old background tint.
    @objc var barTintColor: UIColor?

    /// Keeps a background image for exactly the position and metrics.
    @objc(setBackgroundImage:forBarPosition:barMetrics:) func setBackgroundImage(_ backgroundImage: UIImage?, for barPosition: UIBarPosition, barMetrics: UIBarMetrics) {
        backgrounds[BarImageKey(position: barPosition.rawValue, metrics: barMetrics.rawValue)] = backgroundImage
    }

    /// The background image kept for exactly the position and metrics.
    @objc(backgroundImageForBarPosition:barMetrics:) func backgroundImage(for barPosition: UIBarPosition, barMetrics: UIBarMetrics) -> UIImage? {
        backgrounds[BarImageKey(position: barPosition.rawValue, metrics: barMetrics.rawValue)]
    }

    /// Keeps a background image for any position.
    @objc(setBackgroundImage:forBarMetrics:) func setBackgroundImage(_ backgroundImage: UIImage?, for barMetrics: UIBarMetrics) {
        setBackgroundImage(backgroundImage, for: .any, barMetrics: barMetrics)
    }

    /// The background image for any position.
    @objc(backgroundImageForBarMetrics:) func backgroundImage(for barMetrics: UIBarMetrics) -> UIImage? {
        backgroundImage(for: .any, barMetrics: barMetrics)
    }

    /// The old shadow image.
    @objc var shadowImage: UIImage?
    /// The old title attributes.
    @objc var titleTextAttributes: [NSAttributedString.Key: Any]?
    /// The old large title attributes.
    @objc var largeTitleTextAttributes: [NSAttributedString.Key: Any]?

    /// Keeps the title's vertical adjustment for the metrics.
    @objc(setTitleVerticalPositionAdjustment:forBarMetrics:) func setTitleVerticalPositionAdjustment(_ adjustment: CGFloat, for barMetrics: UIBarMetrics) {
        titleOffsets[barMetrics.rawValue] = adjustment
    }

    /// The title's vertical adjustment for the metrics.
    @objc(titleVerticalPositionAdjustmentForBarMetrics:) func titleVerticalPositionAdjustment(for barMetrics: UIBarMetrics) -> CGFloat {
        titleOffsets[barMetrics.rawValue] ?? 0
    }

    /// The old back chevron.
    @objc var backIndicatorImage: UIImage?
    /// The old back chevron's mask.
    @objc var backIndicatorTransitionMaskImage: UIImage?

    /// The bar's look; a copy is kept.
    @objc var standardAppearance: UINavigationBarAppearance {
        get { standard }
        set { standard = newValue.copied(); standardSet = true; setNeedsDisplay() }
    }
    /// The compact look.
    @objc var compactAppearance: UINavigationBarAppearance? {
        get { compact }
        set { compact = newValue?.copied(); setNeedsDisplay() }
    }
    /// The scroll edge look.
    @objc var scrollEdgeAppearance: UINavigationBarAppearance? {
        get { scrollEdge }
        set { scrollEdge = newValue?.copied(); setNeedsDisplay() }
    }
    /// The compact scroll edge look.
    @objc var compactScrollEdgeAppearance: UINavigationBarAppearance? {
        get { compactScrollEdge }
        set { compactScrollEdge = newValue?.copied(); setNeedsDisplay() }
    }

    /// Performs the top item's back action, or pops the top item if there is one under it and the
    /// delegate agrees.
    @objc func _compatTapBackButton() -> Bool {
        guard let top = stack.last else { return false }
        if let backAction = top.backAction {
            backAction.perform(sender: self)
            return true
        }
        guard stack.count > 1, !top.hidesBackButton else { return false }
        let before = stack.count
        _ = popItem(animated: false)
        return stack.count < before || stack.last !== top
    }

    /// The bar's width, and the height of a navigation bar with a prompt row if the top item has a prompt.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize {
        CGSize(width: size.width, height: BarSizes.navigationBar + (topItem?.prompt == nil ? 0 : BarSizes.prompt))
    }

    /// Draws the background, the shadow, the back button's title, the item titles and the title.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        let look = currentAppearance()
        let appearance = look.appearance ?? standard
        drawBackground(appearance, transparent: look.transparentBackground, tint: barTintColor)
        guard let top = stack.last else { return }
        let row = CGRect(x: 0, y: bounds.height - BarSizes.navigationBar, width: bounds.width, height: BarSizes.navigationBar)
        let titleAttributes = titleTextAttributes ?? appearance.titleTextAttributes
        let buttonAttributes = appearance.buttonAppearance.normal.titleTextAttributes.merging([.foregroundColor: tintColor as Any]) { $1 }
        let measure: (String) -> CGFloat = { ($0 as NSString).size(withAttributes: buttonAttributes).width }
        let width: (UIBarButtonItem) -> CGFloat = { item in
            if item.width > 0 { return item.width }
            if let view = item.customView { return view.bounds.width }
            return measure(item.title ?? "") + (item.image == nil ? 0 : BarSizes.navigationBar / 2)
        }
        let back = backItem
        let leading = top.leftBarButtonItems?.filter { !$0.isHidden } ?? []
        let trailing = top.rightBarButtonItems?.filter { !$0.isHidden } ?? []
        let showsBack = NavigationBarLayout.showsBackButton(hasBackItem: back != nil, hidesBackButton: top.hidesBackButton,
                                                            hasLeadingItems: !leading.isEmpty,
                                                            leadingItemsSupplementBackButton: top.leftItemsSupplementBackButton)
        let backTitles = showsBack ? back.map {
            BackButtonTitle.candidates(customItemTitle: $0.backBarButtonItem?.title, backButtonTitle: $0.backButtonTitle,
                                       title: $0.title, mode: BackButtonDisplayMode(rawValue: $0.backButtonDisplayMode.rawValue) ?? .default)
        } : nil
        let title = (top.title ?? "") as NSString
        let layout = NavigationBarLayout.layout(width: row.width, height: row.height, backTitles: backTitles,
                                                leadingWidths: leading.map(width), trailingWidths: trailing.map(width),
                                                titleSize: title.size(withAttributes: titleAttributes), measure: measure)
        let shift = CGPoint(x: row.minX, y: row.minY)
        if let (text, frame) = layout.back {
            (("‹ " + text) as NSString).draw(at: CGPoint(x: frame.minX + shift.x, y: frame.midY + shift.y - 10), withAttributes: buttonAttributes)
        }
        for (item, frame) in Array(zip(leading, layout.leading)) + Array(zip(trailing, layout.trailing)) {
            ((item.title ?? "") as NSString).draw(at: CGPoint(x: frame.minX + shift.x, y: frame.midY + shift.y - 10), withAttributes: buttonAttributes)
        }
        if top.titleView == nil {
            title.draw(in: layout.title.offsetBy(dx: shift.x, dy: shift.y + titleVerticalPositionAdjustment(for: .default)), withAttributes: titleAttributes)
        }
    }
}

extension UINavigationBar {
    /// The appearance chosen for the top item, at the scroll edge never, as nothing tracks scrolling yet.
    @nonobjc fileprivate func currentAppearance() -> BarAppearanceResolution.Choice<UINavigationBarAppearance> {
        let set = BarAppearanceSet(standard: standard, compact: compact, scrollEdge: scrollEdge, compactScrollEdge: compactScrollEdge)
        let top = stack.last
        let item = BarAppearanceSet<UINavigationBarAppearance>(standard: top?.standardAppearance, compact: top?.compactAppearance,
                                                               scrollEdge: top?.scrollEdgeAppearance,
                                                               compactScrollEdge: top?.compactScrollEdgeAppearance)
        return BarAppearanceResolution.choose(bar: set, item: item, compact: false, atScrollEdge: false)
    }
}

extension UIView {
    /// Fills a bar's background from its appearance, or the old bar tint, and draws its shadow line.
    @nonobjc func drawBackground(_ appearance: UIBarAppearance, transparent: Bool, tint: UIColor? = nil, shadowAtTop: Bool = false) {
        guard !transparent, let ctx = UIGraphicsGetCurrentContext() else { return }
        if let color = tint ?? appearance.backgroundColor {
            ctx.setFillColor(color.cgColor)
            ctx.fill(bounds)
        }
        appearance.backgroundImage?.draw(in: bounds)
        if let shadow = appearance.shadowColor {
            ctx.setFillColor(shadow.cgColor)
            ctx.fill(CGRect(x: 0, y: shadowAtTop ? 0 : bounds.height - 1, width: bounds.width, height: 1))
        }
    }
}
