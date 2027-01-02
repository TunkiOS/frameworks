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
    /// Whether a program read the standard appearance, which the bar then describes.
    @nonobjc final var standardAsked = false
    @nonobjc final var compact: UINavigationBarAppearance?
    @nonobjc final var scrollEdge: UINavigationBarAppearance?
    @nonobjc final var compactScrollEdge: UINavigationBarAppearance?
    /// What the navigation controller the bar belongs to shows in it, nil for a bar of its own.
    @nonobjc final var shown: NavigationBarExpansion.Shown?
    /// Whether the content under the bar is at its top.
    @nonobjc final var atScrollEdge = false
    /// The views the bar shows: the search bar, title views and custom views of items (see NavigationBarContents.swift).
    @nonobjc final var hosted = NavigationBarViews()
    /// The `UIBehavioralStyle` the program would like.
    @nonobjc final var preferredStyle: UInt = 0

    /// A bar read from an archive: its items, looks and old customization values, on top of a view's own
    /// (see BarArchiving.swift).
    ///
    /// QUIRK: its margins and its priorities for its height are those of a new bar, whatever the archive has; observed on
    /// Mac Catalyst 27.0, pinned by runBarDecodingDefaultTests.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUpNavigationBarSizing()
        setContentCompressionResistancePriority(.defaultHigh, for: .vertical)
        decodeNavigationBar(from: coder)
    }

    /// Writes the items, looks and old customization values after a view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeNavigationBar(to: coder)
    }

    /// A bar at a frame.
    ///
    /// QUIRK: it is not opaque, and has no margins of its own but keeps its superview's; observed on Mac Catalyst 27.0,
    /// pinned by runBarDefaultTests.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        setUpNavigationBarSizing()
        isOpaque = false
    }

    /// Has the bar hug its height and keep its superview's margins.
    @nonobjc private final func setUpNavigationBarSizing() {
        setUpBarSizing()
        layoutMargins = .zero
        preservesSuperviewLayoutMargins = true
    }

    /// The old look.
    @objc var barStyle: UIBarStyle = .default {
        didSet { setNeedsDisplay() }
    }
    /// Approves pushes and pops. Not retained.
    @objc weak var delegate: (any UINavigationBarDelegate)?
    /// Whether the background lets content through.
    @nonobjc final var translucentValue = true
    @objc(translucent) var isTranslucent: Bool {
        @objc(isTranslucent) get { translucentValue }
        set { translucentValue = newValue; setNeedsDisplay() }
    }

    /// Pushes the item if the delegate agrees. An item already in the bar raises an exception.
    @objc(pushNavigationItem:animated:) func pushItem(_ item: UINavigationItem, animated: Bool) {
        if stack.contains(where: { $0 === item }) {
            NSException(name: .invalidArgumentException, reason: "The navigation item is already in the navigation bar", userInfo: nil).raise()
        }
        guard delegate?.navigationBar?(self, shouldPush: item) ?? true else { return }
        stack.append(item)
        item.bar = self
        contentsChanged()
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
        top.bar = nil
        contentsChanged()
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
        for item in stack where item.bar === self && !kept.contains(where: { $0 === item }) { item.bar = nil }
        stack = kept
        for item in kept { item.bar = self }
        guard animated, window != nil else { return contentsChanged() }
        UIView.transition(with: self, duration: NavigationSlide.duration, options: [.transitionCrossDissolve, .allowUserInteraction], animations: {
            // The navigation controller moves the bar to its new height itself.
            UIView.performWithoutAnimation { self.contentsChanged() }
            self.layoutIfNeeded()
        }, completion: nil)
    }

    /// Whether titles show large.
    @objc var prefersLargeTitles = false {
        didSet { contentsChanged() }
    }

    /// The delegate's toolbar section.
    @objc var currentNSToolbarSection: UINavigationBar.NSToolbarSection {
        delegate?.navigationBarNSToolbarSection?(self) ?? .none
    }

    /// Where the bar sits: what the delegate says, else at the top.
    @objc var barPosition: UIBarPosition { delegate?.position?(forBar: self) ?? .top }

    /// The tint of the items.
    @objc public override var tintColor: UIColor! {
        get { tint ?? .systemBlue }
        set { tint = newValue; setNeedsDisplay(); setNeedsLayout() }
    }
    @nonobjc final var tint: UIColor?
    /// The old background tint.
    @objc var barTintColor: UIColor? {
        didSet { setNeedsDisplay(); setNeedsLayout() }
    }

    /// Keeps a background image for exactly the position and metrics.
    @objc(setBackgroundImage:forBarPosition:barMetrics:) func setBackgroundImage(_ backgroundImage: UIImage?, for barPosition: UIBarPosition, barMetrics: UIBarMetrics) {
        backgrounds[BarImageKey(position: barPosition.rawValue, metrics: barMetrics.rawValue)] = backgroundImage
        setNeedsDisplay()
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
    @objc var shadowImage: UIImage? {
        didSet { setNeedsDisplay() }
    }
    /// The old title attributes.
    @objc var titleTextAttributes: [NSAttributedString.Key: Any]? {
        didSet { setNeedsDisplay() }
    }
    /// The old large title attributes.
    @objc var largeTitleTextAttributes: [NSAttributedString.Key: Any]? {
        didSet { contentsChanged() }
    }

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
        get { standardAsked = true; return standard }
        set { standard = newValue.copied(); standardSet = true; contentsChanged() }
    }
    /// The compact look.
    @objc var compactAppearance: UINavigationBarAppearance? {
        get { compact }
        set { compact = newValue?.copied(); contentsChanged() }
    }
    /// The scroll edge look.
    @objc var scrollEdgeAppearance: UINavigationBarAppearance? {
        get { scrollEdge }
        set { scrollEdge = newValue?.copied(); contentsChanged() }
    }
    /// The compact scroll edge look.
    @objc var compactScrollEdgeAppearance: UINavigationBarAppearance? {
        get { compactScrollEdge }
        set { compactScrollEdge = newValue?.copied(); contentsChanged() }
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
        // A navigation controller's stack changes at once, and the bar with the animation.
        func shown() -> UIViewController? {
            let last = (delegate as? UINavigationController)?.topViewController
            return (last as? UINavigationController)?.topViewController ?? last
        }
        let before = stack.count, controller = shown()
        _ = popItem(animated: false)
        return stack.count < before || stack.last !== top || shown() !== controller
    }

    /// The bar's width, and the height of what it shows in a navigation controller; else that of a row, with a
    /// prompt over it if the top item has one.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize {
        CGSize(width: size.width, height: shown?.height ?? BarSizes.navigationBar + (topItem?.prompt == nil ? 0 : BarSizes.prompt))
    }

    /// The bar's own height and no width of its own, for Auto Layout.
    @objc public override var intrinsicContentSize: CGSize { barIntrinsicSize }

    /// The bar is not looked through for what can have the focus.
    ///
    /// QUIRK: other bars are; observed on Mac Catalyst 27.0, pinned by runBarDefaultTests.
    @objc public override var isTransparentFocusItem: Bool { false }

    /// Puts the search bar and the items' own views in place.
    @objc public override func layoutSubviews() {
        super.layoutSubviews()
        BarMenuRecognizer.watch(self)
        placeViews()
    }

    /// What the bar shows moves with the sides of its safe area.
    @objc public override func safeAreaInsetsDidChange() {
        super.safeAreaInsetsDidChange()
        setNeedsLayout()
        setNeedsDisplay()
    }

    /// Does what the back button or the item under a lifted touch does.
    @objc(touchesEnded:withEvent:) public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, tapped(at: touch.location(in: self)) else { return super.touchesEnded(touches, with: event) }
    }

    /// Draws the background, the shadow, the back button's title, the item titles and the title.
    @objc(drawRect:) public override func draw(_ rect: CGRect) { drawContents() }
}

extension UINavigationBar {
    /// The appearance chosen for the top item, for what is scrolled under the bar.
    @nonobjc func currentAppearance() -> BarAppearanceResolution.Choice<UINavigationBarAppearance> {
        let set = BarAppearanceSet(standard: standard, compact: compact, scrollEdge: scrollEdge, compactScrollEdge: compactScrollEdge)
        let top = stack.last
        let item = BarAppearanceSet<UINavigationBarAppearance>(standard: top?.standardAppearance, compact: top?.compactAppearance,
                                                               scrollEdge: top?.scrollEdgeAppearance,
                                                               compactScrollEdge: top?.compactScrollEdgeAppearance)
        return BarAppearanceResolution.choose(bar: set, item: item, compact: false, atScrollEdge: atScrollEdge)
    }
}

extension UIView {
    /// Has Auto Layout keep a bar at its own height.
    ///
    /// QUIRK: a bar hugs its height at 750, where other views do at 250; observed on Mac Catalyst 27.0, pinned by
    /// runBarDefaultTests.
    @nonobjc func setUpBarSizing() { setContentHuggingPriority(startingHeightHugging, for: .vertical) }

    /// The same for a bar read from an archive, unless that has the bar's priorities.
    @nonobjc func setUpBarSizing(from coder: NSCoder) {
        if !coder.containsValue(forKey: ViewArchiveKey.hugging) { setUpBarSizing() }
    }

    /// How strongly a new view of this class hugs its height.
    @nonobjc var startingHeightHugging: UILayoutPriority {
        self is UINavigationBar || self is UIToolbar || self is UITabBar || self is UISearchBar ? .defaultHigh : .defaultLow
    }

    /// No width, and the height the bar gives itself when asked what fits.
    @nonobjc var barIntrinsicSize: CGSize { CGSize(width: UIView.noIntrinsicMetric, height: sizeThatFits(.zero).height) }

    /// The view's bounds without what its safe area leaves out at the left and the right.
    @nonobjc var boundsBetweenSafeEdges: CGRect {
        let insets = safeAreaInsets
        return CGRect(x: bounds.minX + insets.left, y: bounds.minY, width: max(0, bounds.width - insets.left - insets.right), height: bounds.height)
    }

    /// Fills a bar's background from its appearance, or the old bar tint, and draws its shadow line. The old background
    /// values count while the program gave the bar no look of its own.
    @nonobjc func drawBackground(_ appearance: UIBarAppearance, transparent: Bool, tint: UIColor? = nil, shadowAtTop: Bool = false, old: LegacyBarLook? = nil) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        if let background = old?.background {
            background.draw(in: bounds)
            // The old shadow image counts only beside an old background image, as documented.
            guard let shadow = old?.shadow else { return }
            return shadow.draw(in: CGRect(x: 0, y: shadowAtTop ? 0 : bounds.height - shadow.size.height, width: bounds.width, height: shadow.size.height))
        }
        guard !transparent || old?.color != nil else { return }
        if let color = tint ?? old?.color ?? appearance.backgroundColor {
            ctx.setFillColor(color.cgColor)
            ctx.fill(bounds)
        }
        appearance.backgroundImage?.draw(in: bounds)
        // The untouched look of a bar has the hairline of its blur, which is not drawn, and so nothing for it to end.
        let untouched = old != nil && appearance.backgroundEffect != nil && appearance.shadowColor === UIBarAppearance.chromeShadow
        if let shadow = appearance.shadowColor, !untouched {
            ctx.setFillColor(shadow.cgColor)
            ctx.fill(CGRect(x: 0, y: shadowAtTop ? 0 : bounds.height - 1, width: bounds.width, height: 1))
        }
    }
}

/// What a bar's old customization values say of its background.
struct LegacyBarLook {
    var background: UIImage?
    var shadow: UIImage?
    var style: UIBarStyle
    var opaque: Bool

    /// The color of the style: black for the black style, and for an opaque bar of the default one the system's
    /// background.
    var color: UIColor? {
        style != .default ? .black : opaque ? .systemBackground : nil
    }
}
