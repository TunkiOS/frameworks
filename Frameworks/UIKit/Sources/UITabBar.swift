import Foundation
import CoreGraphics
import UIKitPrivate

// UITabBar: the items, the selected one, customizing, the old customization
// values and the appearance objects, with the items drawn where
// UIKitPrivate's TabBarLayout places them (see BarItemDrawing.swift for the
// drawing). Defaults are those observed on
// Mac Catalyst 27.0, pinned by TabBarTests.

@objc @implementation
extension UITabBar {
    @nonobjc final var list: [UITabBarItem]?
    @nonobjc final var customizingItems: [UITabBarItem]?
    @nonobjc final var standard = UITabBarAppearance()
    /// Whether the standard look was set, so that an archive writes it.
    @nonobjc final var standardSet = false
    /// Whether a program read the standard appearance, which the bar then describes.
    @nonobjc final var standardAsked = false
    @nonobjc final var scrollEdge: UITabBarAppearance?
    @nonobjc final var tint: UIColor?
    /// The item on its own at the trailing end of a compact bar.
    @nonobjc final weak var prominentItem: UITabBarItem? {
        didSet { setNeedsDisplay() }
    }
    /// Whether the bar is shrunken to its selected item, and what a touch on that item does then.
    @nonobjc final var isMinimized = false {
        didSet { if isMinimized != oldValue { setNeedsDisplay() } }
    }
    @nonobjc final var restore: (() -> Void)?
    @nonobjc final var springLoadedValue = false
    @nonobjc final var barSpring: BarSpringLoading?

    /// A bar read from an archive: its items, selection, looks and old customization values, on top of a
    /// view's own (see BarArchiving.swift). The limits of its text sizes are not archived.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUpBarSizing(from: coder)
        limitTextSizes()
        decodeTabBar(from: coder)
    }

    /// Writes the items, selection, looks and old customization values after a view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeTabBar(to: coder)
    }

    /// A bar at a frame.
    ///
    /// QUIRK: its text takes sizes from large to extra extra large only; observed on Mac Catalyst 27.0, pinned by
    /// runBarDefaultTests and runBarDecodingDefaultTests.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        setUpBarSizing()
        limitTextSizes()
    }

    /// Gives the bar the text sizes it starts with.
    @nonobjc private final func limitTextSizes() {
        minimumContentSizeCategory = .large
        maximumContentSizeCategory = .extraExtraLarge
    }

    /// The bar's own height and no width of its own, for Auto Layout.
    @objc public override var intrinsicContentSize: CGSize { barIntrinsicSize }

    /// Hears about selection and customizing. Not retained.
    @objc weak var delegate: (any UITabBarDelegate)?

    /// The items; the selected item is cleared when it is not among them.
    @objc var items: [UITabBarItem]? {
        get { list }
        set { setItems(newValue, animated: false) }
    }

    /// The selected item. Not retained.
    @objc weak var selectedItem: UITabBarItem? {
        didSet { setNeedsDisplay() }
    }

    /// Sets the items.
    @objc(setItems:animated:) func setItems(_ items: [UITabBarItem]?, animated: Bool) {
        for item in list ?? [] where item.holder === self && !(items ?? []).contains(where: { $0 === item }) { item.holder = nil }
        list = items
        for item in items ?? [] { item.holder = self; if springLoadedValue { item.springLoadedValue = true } }
        if let selected = selectedItem, !(items ?? []).contains(where: { $0 === selected }) { selectedItem = nil }
        setNeedsDisplay()
        if window != nil { _compatStyleBarItems() }
    }

    /// Starts customizing with the items offered; the delegate hears it will begin. That it did begin
    /// is told only once a sheet is on screen, which is never here.
    @objc(beginCustomizingItems:) func beginCustomizingItems(_ items: [UITabBarItem]) {
        delegate?.tabBar?(self, willBeginCustomizing: items)
        customizingItems = items
    }

    /// Ends customizing, telling the delegate the items did not change; returns whether it was customizing.
    @objc(endCustomizingAnimated:) func endCustomizing(animated: Bool) -> Bool {
        guard customizingItems != nil else { return false }
        let shown = list ?? []
        delegate?.tabBar?(self, willEndCustomizing: shown, changed: false)
        customizingItems = nil
        delegate?.tabBar?(self, didEndCustomizing: shown, changed: false)
        return true
    }

    /// Whether customizing is under way.
    @objc(customizing) var isCustomizing: Bool { @objc(isCustomizing) get { customizingItems != nil } }

    /// The tint of the selected item.
    @objc public override var tintColor: UIColor! {
        get { tint ?? .systemBlue }
        set { tint = newValue; setNeedsDisplay() }
    }
    /// The old background tint.
    @objc var barTintColor: UIColor? {
        didSet { setNeedsDisplay() }
    }
    /// The tint of unselected items.
    @objc var unselectedItemTintColor: UIColor? {
        didSet { setNeedsDisplay() }
    }
    /// The old name of the tint.
    @objc var selectedImageTintColor: UIColor? {
        get { tint }
        set { tint = newValue; setNeedsDisplay() }
    }
    /// The old background image.
    @objc var backgroundImage: UIImage? {
        didSet { setNeedsDisplay() }
    }
    /// The image behind the selected item.
    @objc var selectionIndicatorImage: UIImage? {
        didSet { setNeedsDisplay() }
    }
    /// The old shadow image.
    @objc var shadowImage: UIImage? {
        didSet { setNeedsDisplay() }
    }
    /// How the items are placed.
    @objc var itemPositioning: UITabBar.ItemPositioning = .automatic {
        didSet { setNeedsDisplay() }
    }
    /// The width of centered items.
    @objc var itemWidth: CGFloat = 0 {
        didSet { setNeedsDisplay() }
    }
    /// The space between centered items.
    @objc var itemSpacing: CGFloat = 0 {
        didSet { setNeedsDisplay() }
    }
    /// The old look.
    @objc var barStyle: UIBarStyle = .default {
        didSet { setNeedsDisplay() }
    }
    /// Whether the background lets content through.
    @nonobjc final var translucentValue = true
    @objc(translucent) var isTranslucent: Bool {
        @objc(isTranslucent) get { translucentValue }
        set { translucentValue = newValue; setNeedsDisplay() }
    }

    /// The bar's look; a copy is kept.
    @objc var standardAppearance: UITabBarAppearance {
        get { standardAsked = true; return standard }
        set { standard = newValue.copy(); standardSet = true; setNeedsDisplay() }
    }
    /// The scroll edge look.
    @objc var scrollEdgeAppearance: UITabBarAppearance? {
        get { scrollEdge }
        set { scrollEdge = newValue?.copy(); setNeedsDisplay() }
    }

    /// Selects one of the bar's items and tells the delegate.
    @objc(_compatSelectItem:) func _compatSelectItem(_ item: UITabBarItem) -> Bool {
        guard (list ?? []).contains(where: { $0 === item }), item.isEnabled else { return false }
        selectedItem = item
        delegate?.tabBar?(self, didSelect: item)
        return true
    }

    /// The bar's width at a tab bar's height.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize {
        CGSize(width: size.width, height: BarSizes.tabBar)
    }

    /// What the bar shows moves with the sides of its safe area.
    @objc public override func safeAreaInsetsDidChange() {
        super.safeAreaInsetsDidChange()
        setNeedsLayout()
        setNeedsDisplay()
    }

    /// Whether the bar is left out; a tab bar controller's content then reaches under it.
    @objc(hidden) public override var isHidden: Bool {
        get { super.isHidden }
        set {
            guard super.isHidden != newValue else { return }
            super.isHidden = newValue
            superview?.setNeedsLayout()
        }
    }

    /// A shrunken bar is only where its items are.
    @objc(pointInside:withEvent:) public override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        super.point(inside: point, with: event) && (!isMinimized || itemFrames(standard).contains { $0.contains(point) })
    }

    /// Selects the item under a lifted touch; the item left in a shrunken bar brings the others back.
    @objc(touchesEnded:withEvent:) public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let item = item(at: touch.location(in: self)) else { return super.touchesEnded(touches, with: event) }
        if isMinimized, item !== prominentItem, let restore { return restore() }
        if !_compatSelectItem(item) { super.touchesEnded(touches, with: event) }
    }

    /// Draws the background, the shadow and the items, the selected one in the tint.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        let selected = selectedItem
        let set = BarAppearanceSet(standard: selected?.shownStandardAppearance ?? standard, scrollEdge: selected?.shownScrollEdgeAppearance ?? scrollEdge)
        let look = BarAppearanceResolution.choose(bar: set, compact: false, atScrollEdge: false)
        let appearance = look.appearance ?? standard
        if !isMinimized {
            let old = LegacyBarLook(background: backgroundImage, shadow: shadowImage, style: barStyle, opaque: !isTranslucent)
            drawBackground(appearance, transparent: look.transparentBackground, tint: barTintColor, shadowAtTop: true, old: standardSet ? nil : old)
        }
        let layout = appearance.stackedLayoutAppearance, rightToLeft = effectiveUserInterfaceLayoutDirection == .rightToLeft
        for (item, frame) in zip(list ?? [], itemFrames(appearance)) where !frame.isEmpty {
            if item === selected, let image = appearance.selectionIndicatorImage ?? selectionIndicatorImage {
                let place = CGRect(x: frame.midX - image.size.width / 2, y: frame.midY - image.size.height / 2, width: image.size.width, height: image.size.height)
                if let tint = appearance.selectionIndicatorTintColor { image.drawInBar(place, color: tint) } else { image.draw(in: place) }
            }
            item.draw(in: frame, selected: item === selected, look: layout, tint: tintColor, unselected: unselectedItemTintColor ?? .gray, rightToLeft: rightToLeft)
        }
    }
}

extension UITabBar {
    /// Where the items go, nothing for one a shrunken bar leaves out.
    @nonobjc func itemFrames(_ appearance: UITabBarAppearance) -> [CGRect] {
        let positioning = itemPositioning == .automatic ? appearance.stackedItemPositioning : itemPositioning
        let room = boundsBetweenSafeEdges, compact = BarSizes.isCompactWidth(bounds.width), shown = list ?? []
        let prominent = compact ? prominentItem.flatMap { item in shown.firstIndex { $0 === item } } : nil
        let frames: [CGRect]
        if isMinimized {
            let selected = selectedItem.flatMap { item in shown.firstIndex { $0 === item } } ?? 0
            frames = TabBarLayout.minimizedFrames(count: shown.count, selected: selected, prominent: prominent, width: room.width, height: room.height)
        } else if let prominent {
            frames = TabBarLayout.frames(count: shown.count, prominent: prominent, width: room.width, height: room.height)
        } else {
            frames = TabBarLayout.frames(count: shown.count, width: room.width, height: room.height,
                                         positioning: TabItemPositioning(rawValue: positioning.rawValue) ?? .automatic,
                                         itemWidth: itemWidth > 0 ? itemWidth : appearance.stackedItemWidth,
                                         itemSpacing: itemSpacing > 0 ? itemSpacing : appearance.stackedItemSpacing, compact: compact)
        }
        return frames.map { $0.isEmpty ? .zero : $0.offsetBy(dx: room.minX, dy: 0) }
    }

    /// The item at a point.
    @nonobjc func item(at point: CGPoint) -> UITabBarItem? {
        guard let shown = list, let index = TabBarLayout.index(at: point.x, in: itemFrames(standard)), shown.indices.contains(index) else { return nil }
        return shown[index]
    }
}
