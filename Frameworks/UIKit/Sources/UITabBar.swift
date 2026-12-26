import Foundation
import CoreGraphics
import UIKitPrivate

// UITabBar: the items, the selected one, customizing, the old customization
// values and the appearance objects, with the items drawn where
// UIKitPrivate's TabBarLayout places them. Defaults are those observed on
// Mac Catalyst 27.0, pinned by TabBarTests.

@objc @implementation
extension UITabBar {
    @nonobjc final var list: [UITabBarItem]?
    @nonobjc final var customizingItems: [UITabBarItem]?
    @nonobjc final var standard = UITabBarAppearance()
    /// Whether the standard look was set, so that an archive writes it.
    @nonobjc final var standardSet = false
    @nonobjc final var scrollEdge: UITabBarAppearance?
    @nonobjc final var tint: UIColor?

    /// A bar read from an archive: its items, selection, looks and old customization values, on top of a
    /// view's own (see BarArchiving.swift).
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        decodeTabBar(from: coder)
    }

    /// Writes the items, selection, looks and old customization values after a view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeTabBar(to: coder)
    }

    /// A bar with no frame.
    @objc override init() { super.init(frame: .zero) }

    /// A bar at a frame.
    @objc(initWithFrame:) override init(frame: CGRect) { super.init(frame: frame) }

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
        list = items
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
    @objc var barTintColor: UIColor?
    /// The tint of unselected items.
    @objc var unselectedItemTintColor: UIColor?
    /// The old name of the tint.
    @objc var selectedImageTintColor: UIColor? {
        get { tint }
        set { tint = newValue }
    }
    /// The old background image.
    @objc var backgroundImage: UIImage?
    /// The image behind the selected item.
    @objc var selectionIndicatorImage: UIImage?
    /// The old shadow image.
    @objc var shadowImage: UIImage?
    /// How the items are placed.
    @objc var itemPositioning: UITabBar.ItemPositioning = .automatic
    /// The width of centered items.
    @objc var itemWidth: CGFloat = 0
    /// The space between centered items.
    @objc var itemSpacing: CGFloat = 0
    /// The old look.
    @objc var barStyle: UIBarStyle = .default
    /// Whether the background lets content through.
    @nonobjc final var translucentValue = true
    @objc(translucent) var isTranslucent: Bool {
        @objc(isTranslucent) get { translucentValue }
        set { translucentValue = newValue }
    }

    /// The bar's look; a copy is kept.
    @objc var standardAppearance: UITabBarAppearance {
        get { standard }
        set { standard = newValue.copy(); standardSet = true; setNeedsDisplay() }
    }
    /// The scroll edge look.
    @objc var scrollEdgeAppearance: UITabBarAppearance? {
        get { scrollEdge }
        set { scrollEdge = newValue?.copy() }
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

    /// Selects the item under a lifted touch.
    @objc(touchesEnded:withEvent:) public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let shown = list,
              let index = TabBarLayout.index(at: touch.location(in: self).x, in: itemFrames(standard)),
              shown.indices.contains(index), _compatSelectItem(shown[index]) else { return super.touchesEnded(touches, with: event) }
    }

    /// Draws the background, the shadow and the item titles, the selected one in the tint.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        let selected = selectedItem
        let set = BarAppearanceSet(standard: selected?.standardAppearance ?? standard, scrollEdge: selected?.scrollEdgeAppearance ?? scrollEdge)
        let look = BarAppearanceResolution.choose(bar: set, compact: false, atScrollEdge: false)
        let appearance = look.appearance ?? standard
        drawBackground(appearance, transparent: look.transparentBackground, tint: barTintColor, shadowAtTop: true)
        let shown = list ?? []
        let frames = itemFrames(appearance)
        let layout = appearance.stackedLayoutAppearance
        for (item, frame) in zip(shown, frames) {
            let state = item === selected ? layout.selected : layout.normal
            let color: UIColor = item === selected ? tintColor : (unselectedItemTintColor ?? .gray)
            let attributes = state.titleTextAttributes.merging([.foregroundColor: color]) { _, given in given }
            let title = (item.title ?? "") as NSString
            let size = title.size(withAttributes: attributes)
            title.draw(at: CGPoint(x: frame.midX - size.width / 2, y: frame.maxY - size.height - 8), withAttributes: attributes)
        }
    }
}

extension UITabBar {
    /// Where the items go.
    @nonobjc fileprivate func itemFrames(_ appearance: UITabBarAppearance) -> [CGRect] {
        let positioning = itemPositioning == .automatic ? appearance.stackedItemPositioning : itemPositioning
        let room = boundsBetweenSafeEdges
        return TabBarLayout.frames(count: list?.count ?? 0, width: room.width, height: room.height,
                                   positioning: TabItemPositioning(rawValue: positioning.rawValue) ?? .automatic,
                                   itemWidth: itemWidth > 0 ? itemWidth : appearance.stackedItemWidth,
                                   itemSpacing: itemSpacing > 0 ? itemSpacing : appearance.stackedItemSpacing,
                                   compact: BarSizes.isCompactWidth(bounds.width))
            .map { $0.offsetBy(dx: room.minX, dy: 0) }
    }
}
