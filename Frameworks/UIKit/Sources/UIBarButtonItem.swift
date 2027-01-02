import Foundation
import CoreGraphics

// UIBarButtonItem, UIBarButtonItemGroup and __UIBarButtonItemBadge. The
// defaults and the way values are kept (per state and metrics, with no
// fallback) are those observed on Mac Catalyst 27.0, pinned by BarItemTests.

/// Where a bar button item's per-state customizations are kept.
struct BarButtonLook: Hashable {
    var state: UInt
    var style: Int
    var metrics: Int
}

@objc @implementation
extension UIBarButtonItem {
    @nonobjc final var systemItem: Int?
    /// What the item was told of drags held over it, of upright bars and of the room around it (see BarBehaviors.swift).
    @nonobjc final var springLoadedValue = false
    @nonobjc final var axisValue = 0
    @nonobjc final var paddingRemovedValue = false
    @nonobjc final weak var group: UIBarButtonItemGroup?
    /// The group this item can be shown in place of.
    @nonobjc final weak var represents: UIBarButtonItemGroup?
    /// Who the commands of the menu go to, if not the bar.
    @nonobjc final weak var menuResponder: UIResponder?
    /// The menu the item opens: its own, or as the representative of a group with nothing of its own to do, the group's items.
    @nonobjc final var shownMenu: UIMenu? {
        if let menu { return menu }
        guard primaryAction == nil, action == nil, let group = represents else { return nil }
        return plainMenu(of: group.barButtonItems.filter { !$0.isHidden }.map(\.overflowElement))
    }

    /// The group the item is in, held weakly; read through buttonGroup
    /// (UnretainedReferences.m).
    @objc(_compatButtonGroup) private var compatButtonGroup: UIBarButtonItemGroup? { group }
    /// The badge, kept untyped as its class is newer than the oldest system the library runs on.
    @nonobjc final var badgeValue: NSObject?
    @nonobjc final var backgrounds: [BarButtonLook: UIImage] = [:]
    @nonobjc final var backBackgrounds: [BarButtonLook: UIImage] = [:]
    @nonobjc final var backgroundOffsets: [Int: CGFloat] = [:]
    @nonobjc final var backBackgroundOffsets: [Int: CGFloat] = [:]
    @nonobjc final var titleOffsets: [Int: UIOffset] = [:]
    @nonobjc final var backTitleOffsets: [Int: UIOffset] = [:]

    /// A plain item with nothing in it.
    @objc override init() { super.init() }

    /// An item read from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        readButtonArchive(coder)
    }

    /// An item showing an image.
    @objc(initWithImage:style:target:action:) convenience init(image: UIImage?, style: UIBarButtonItem.Style, target: Any?, action: Selector?) {
        self.init(title: nil, image: image, target: target, action: action, menu: nil)
        self.style = style
    }

    /// An item showing an image, with another for compact bars.
    @objc(initWithImage:landscapeImagePhone:style:target:action:) convenience init(image: UIImage?, landscapeImagePhone: UIImage?, style: UIBarButtonItem.Style, target: Any?, action: Selector?) {
        self.init(image: image, style: style, target: target, action: action)
        self.landscapeImagePhone = landscapeImagePhone
    }

    /// An item showing a title.
    @objc(initWithTitle:style:target:action:) convenience init(title: String?, style: UIBarButtonItem.Style, target: Any?, action: Selector?) {
        self.init(title: title, image: nil, target: target, action: action, menu: nil)
        self.style = style
    }

    /// A system item; Done and Save are prominent.
    @objc(initWithBarButtonSystemItem:target:action:) convenience init(barButtonSystemItem systemItem: UIBarButtonItem.SystemItem, target: Any?, action: Selector?) {
        self.init(title: nil, image: nil, target: target, action: action, menu: nil)
        self.systemItem = systemItem.rawValue
        if systemItem == .done || systemItem == .save { style = UIBarButtonItem.Style(rawValue: 2)! }
        // QUIRK: spaces hide the shared background; observed on Mac Catalyst
        // 27.0, pinned by `testBarItemArchiving`.
        if #available(iOS 26.0, macCatalyst 26.0, *), systemItem == .fixedSpace || systemItem == .flexibleSpace {
            hidesSharedBackground = true
        }
    }

    /// An item showing a view of the program's.
    @objc(initWithCustomView:) convenience init(customView: UIView) {
        self.init()
        self.customView = customView
    }

    /// A system item performing an action.
    @objc(initWithBarButtonSystemItem:primaryAction:) convenience init(barButtonSystemItem systemItem: UIBarButtonItem.SystemItem, primaryAction: UIAction?) {
        self.init(barButtonSystemItem: systemItem, target: nil, action: nil)
        self.primaryAction = primaryAction
    }

    /// An item performing an action, with its title and image.
    @objc(initWithPrimaryAction:) convenience init(primaryAction: UIAction?) {
        self.init()
        self.primaryAction = primaryAction
        // The property's observer does not run from an initializer of the class.
        title = primaryAction?.title
        image = primaryAction?.image
    }

    /// A system item showing a menu.
    @objc(initWithBarButtonSystemItem:menu:) convenience init(barButtonSystemItem systemItem: UIBarButtonItem.SystemItem, menu: UIMenu?) {
        self.init(barButtonSystemItem: systemItem, target: nil, action: nil)
        self.menu = menu
    }

    /// A titled item showing a menu.
    @objc(initWithTitle:menu:) convenience init(title: String?, menu: UIMenu?) {
        self.init(title: title, image: nil, target: nil, action: nil, menu: menu)
    }

    /// An item with an image showing a menu.
    @objc(initWithImage:menu:) convenience init(image: UIImage?, menu: UIMenu?) {
        self.init(title: nil, image: image, target: nil, action: nil, menu: menu)
    }

    /// An item with an action and a menu.
    @objc(initWithPrimaryAction:menu:) convenience init(primaryAction: UIAction?, menu: UIMenu?) {
        self.init(primaryAction: primaryAction)
        self.menu = menu
    }

    /// A system item with an action and a menu.
    @objc(initWithBarButtonSystemItem:primaryAction:menu:) convenience init(barButtonSystemItem systemItem: UIBarButtonItem.SystemItem, primaryAction: UIAction?, menu: UIMenu?) {
        self.init(barButtonSystemItem: systemItem, primaryAction: primaryAction)
        self.menu = menu
    }

    /// An item with every part given.
    @objc(initWithTitle:image:target:action:menu:) convenience init(title: String?, image: UIImage?, target: Any?, action: Selector?, menu: UIMenu?) {
        self.init()
        self.title = title
        self.image = image
        self.target = target as AnyObject?
        self.action = action
        self.menu = menu
    }

    /// Empty room of a width.
    @objc(fixedSpaceItemOfWidth:) class func fixedSpace(_ width: CGFloat) -> Self {
        let item = self.init(barButtonSystemItem: .fixedSpace, target: nil, action: nil)
        item.width = width
        return item
    }

    /// Empty room that stretches.
    @objc(flexibleSpaceItem) class func flexibleSpace() -> Self { self.init(barButtonSystemItem: .flexibleSpace, target: nil, action: nil) }

    /// Empty room of no width.
    @objc(fixedSpaceItem) class func fixedSpace() -> Self { fixedSpace(0) }

    /// The style.
    @objc var style: UIBarButtonItem.Style = .plain {
        didSet { itemChanged() }
    }
    /// The width, zero for the item's own.
    @objc var width: CGFloat = 0 {
        didSet { itemChanged() }
    }
    /// Titles the item may show.
    ///
    /// QUIRK: only kept: they do not change the item's width; observed in a navigation bar and a toolbar on Mac Catalyst
    /// 27.0, pinned by runBarBehaviorTests.
    @objc var possibleTitles: Set<String>?
    /// The program's view shown in the item's place.
    @objc var customView: UIView? {
        didSet { itemChanged() }
    }
    /// The message sent when the item is used.
    @objc var action: Selector?
    /// What receives the action. Not retained.
    @objc weak var target: AnyObject?
    /// The action performed when the item is used; it gives the item its title and image, and the
    /// target-action pair is dropped.
    ///
    /// QUIRK: while there is one, a menu that changes the selection neither titles the item nor keeps one element on;
    /// it does from when the action is set to nil. Observed on Mac Catalyst 27.0 by reading the title and the states,
    /// pinned by runMenuPresentationTests.
    @objc var primaryAction: UIAction? {
        didSet {
            popUpMenuChanged()
            guard let primaryAction else { return }
            title = primaryAction.title
            image = primaryAction.image
            action = nil
        }
    }
    @nonobjc final var menuValue: UIMenu?
    /// The menu the item shows, a copy of the one it is given.
    @objc var menu: UIMenu? {
        get { menuValue }
        set {
            menuValue = newValue?.copy() as? UIMenu
            popUpMenuChanged()
        }
    }
    /// The order of the menu's elements.
    @objc var preferredMenuElementOrder = UIContextMenuConfiguration.ElementOrder.automatic
    /// Whether the menu keeps one of its elements on, which gives the item its title.
    @objc var changesSelectionAsPrimaryAction = false {
        didSet { popUpMenuChanged() }
    }
    /// The menu whose element that is on titles the item.
    @nonobjc final var popUpMenu: UIMenu?
    /// Whether the item shows as selected.
    @nonobjc final var selectedValue = false {
        didSet { itemChanged() }
    }
    @objc(selected) var isSelected: Bool {
        @objc(isSelected) get { selectedValue }
        set { selectedValue = newValue }
    }
    /// Whether the bar leaves the item out.
    @nonobjc final var hiddenValue = false {
        didSet { itemChanged() }
    }
    @objc(hidden) var isHidden: Bool {
        @objc(isHidden) get { hiddenValue }
        set { hiddenValue = newValue; itemChanged() }
    }
    /// Whether symbol images animate.
    @nonobjc final var symbolAnimationEnabledValue = false
    @objc(symbolAnimationEnabled) var isSymbolAnimationEnabled: Bool {
        @objc(isSymbolAnimationEnabled) get { symbolAnimationEnabledValue }
        set { symbolAnimationEnabledValue = newValue }
    }
    /// How the item stands in for itself in an overflow menu.
    @objc var menuRepresentation: UIMenuElement?
    /// Whether the item leaves out a shared background.
    @objc var hidesSharedBackground = false
    /// Whether the item shares a background.
    @objc var sharesBackground = true
    /// A name for the item.
    @objc var identifier: String?
    /// The item's own tint.
    @objc var tintColor: UIColor? {
        didSet { itemChanged() }
    }

    /// A group of this item alone, kept in place.
    @objc func creatingFixedGroup() -> UIBarButtonItemGroup {
        UIBarButtonItemGroup.fixedGroup(withRepresentativeItem: nil, items: [self])
    }

    /// A group of this item alone, which the user may move.
    @objc(creatingMovableGroupWithCustomizationIdentifier:) func creatingMovableGroup(customizationIdentifier: String) -> UIBarButtonItemGroup {
        UIBarButtonItemGroup.movableGroup(withCustomizationIdentifier: customizationIdentifier, representativeItem: nil, items: [self])
    }

    /// A group of this item alone, which the user may add or remove.
    @objc(creatingOptionalGroupWithCustomizationIdentifier:inDefaultCustomization:) func creatingOptionalGroup(withCustomizationIdentifier customizationIdentifier: String, inDefaultCustomization isInDefaultCustomization: Bool) -> UIBarButtonItemGroup {
        UIBarButtonItemGroup.optionalGroup(withCustomizationIdentifier: customizationIdentifier, inDefaultCustomization: isInDefaultCustomization,
                                           representativeItem: nil, items: [self])
    }

    /// Keeps a background for the state and metrics, as a plain item's.
    @objc(setBackgroundImage:forState:barMetrics:) func setBackgroundImage(_ backgroundImage: UIImage?, for state: UIControl.State, barMetrics: UIBarMetrics) {
        setBackgroundImage(backgroundImage, for: state, style: .plain, barMetrics: barMetrics)
    }

    /// The background kept for the state and metrics of a plain item.
    @objc(backgroundImageForState:barMetrics:) func backgroundImage(for state: UIControl.State, barMetrics: UIBarMetrics) -> UIImage? {
        backgroundImage(for: state, style: .plain, barMetrics: barMetrics)
    }

    /// Keeps a background for the state, style and metrics.
    @objc(setBackgroundImage:forState:style:barMetrics:) func setBackgroundImage(_ backgroundImage: UIImage?, for state: UIControl.State, style: UIBarButtonItem.Style, barMetrics: UIBarMetrics) {
        backgrounds[BarButtonLook(state: state.rawValue, style: style.rawValue, metrics: barMetrics.rawValue)] = backgroundImage
        itemChanged()
    }

    /// The background kept for exactly the state, style and metrics.
    @objc(backgroundImageForState:style:barMetrics:) func backgroundImage(for state: UIControl.State, style: UIBarButtonItem.Style, barMetrics: UIBarMetrics) -> UIImage? {
        backgrounds[BarButtonLook(state: state.rawValue, style: style.rawValue, metrics: barMetrics.rawValue)]
    }

    /// Keeps the background's vertical adjustment for the metrics.
    @objc(setBackgroundVerticalPositionAdjustment:forBarMetrics:) func setBackgroundVerticalPositionAdjustment(_ adjustment: CGFloat, for barMetrics: UIBarMetrics) {
        backgroundOffsets[barMetrics.rawValue] = adjustment
    }

    /// The background's vertical adjustment for the metrics.
    @objc(backgroundVerticalPositionAdjustmentForBarMetrics:) func backgroundVerticalPositionAdjustment(for barMetrics: UIBarMetrics) -> CGFloat {
        backgroundOffsets[barMetrics.rawValue] ?? 0
    }

    /// Keeps the title's adjustment for the metrics.
    @objc(setTitlePositionAdjustment:forBarMetrics:) func setTitlePositionAdjustment(_ adjustment: UIOffset, for barMetrics: UIBarMetrics) {
        titleOffsets[barMetrics.rawValue] = adjustment
        itemChanged()
    }

    /// The title's adjustment for the metrics.
    @objc(titlePositionAdjustmentForBarMetrics:) func titlePositionAdjustment(for barMetrics: UIBarMetrics) -> UIOffset {
        titleOffsets[barMetrics.rawValue] ?? UIOffset()
    }

    /// Keeps the back button's background for the state and metrics.
    @objc(setBackButtonBackgroundImage:forState:barMetrics:) func setBackButtonBackgroundImage(_ backgroundImage: UIImage?, for state: UIControl.State, barMetrics: UIBarMetrics) {
        backBackgrounds[BarButtonLook(state: state.rawValue, style: 0, metrics: barMetrics.rawValue)] = backgroundImage
    }

    /// The back button's background for exactly the state and metrics.
    @objc(backButtonBackgroundImageForState:barMetrics:) func backButtonBackgroundImage(for state: UIControl.State, barMetrics: UIBarMetrics) -> UIImage? {
        backBackgrounds[BarButtonLook(state: state.rawValue, style: 0, metrics: barMetrics.rawValue)]
    }

    /// Keeps the back button title's adjustment for the metrics.
    @objc(setBackButtonTitlePositionAdjustment:forBarMetrics:) func setBackButtonTitlePositionAdjustment(_ adjustment: UIOffset, for barMetrics: UIBarMetrics) {
        backTitleOffsets[barMetrics.rawValue] = adjustment
    }

    /// The back button title's adjustment for the metrics.
    @objc(backButtonTitlePositionAdjustmentForBarMetrics:) func backButtonTitlePositionAdjustment(for barMetrics: UIBarMetrics) -> UIOffset {
        backTitleOffsets[barMetrics.rawValue] ?? UIOffset()
    }

    /// Keeps the back button background's vertical adjustment for the metrics.
    @objc(setBackButtonBackgroundVerticalPositionAdjustment:forBarMetrics:) func setBackButtonBackgroundVerticalPositionAdjustment(_ adjustment: CGFloat, for barMetrics: UIBarMetrics) {
        backBackgroundOffsets[barMetrics.rawValue] = adjustment
    }

    /// The back button background's vertical adjustment for the metrics.
    @objc(backButtonBackgroundVerticalPositionAdjustmentForBarMetrics:) func backButtonBackgroundVerticalPositionAdjustment(for barMetrics: UIBarMetrics) -> CGFloat {
        backBackgroundOffsets[barMetrics.rawValue] ?? 0
    }

    /// Shows the item's menu beside a rectangle of a view, where a bar draws the item. Nothing is shown for a disabled
    /// item, one without a menu, or a view in no window.
    @objc(_compatShowMenuFromView:rect:) func _compatShowMenu(from view: UIView, rect: CGRect) -> Bool { presentMenu(from: view, rect: rect) != nil }

    /// Shows the item's menu beside a rectangle of a view, and gives the menu on screen.
    @nonobjc final func presentMenu(from view: UIView, rect: CGRect) -> MenuPresentation? {
        guard isEnabled, let menu = shownMenu, let window = view.window else { return nil }
        let setting = MenuPresentation.Setting(source: view.convert(rect, to: nil), startsAtSource: preferredMenuElementOrder != .fixed)
        let presentation = MenuPresentation(menu: menu, setting: setting, responder: menuResponder ?? view, sender: self)
        guard !presentation.list.isEmpty else { return nil }
        presentation.dismiss = { [weak presentation] in presentation?.hide(animator: ContextMenuAnimator(previewViewController: nil)) }
        presentation.show(in: window, animator: nil)
        return presentation
    }

    /// Performs the primary action, shows the menu of an item without an action, or sends the action to the target, or to the first responder from
    /// the sender up that answers it. Nothing happens for a disabled item.
    @objc(_compatPerformFromSender:) func _compatPerformFromSender(_ sender: Any?) -> Bool {
        guard isEnabled else { return false }
        if let primaryAction {
            primaryAction.perform(sender: sender)
            return true
        }
        // An item with nothing but a menu shows it, from the view that stands for the item.
        guard let action else { return (sender as? UIView).map { _compatShowMenu(from: $0, rect: $0.bounds) } ?? false }
        if let target {
            _ = target.perform(action, with: self)
            return true
        }
        guard let responder = sender as? UIResponder, let found = responder.target(forAction: action, withSender: self) else { return false }
        _ = (found as AnyObject).perform(action, with: self)
        return true
    }
}

@objc(Badging) @implementation
extension UIBarButtonItem {
    /// The badge on the item.
    @available(iOS 26.0, macCatalyst 26.0, *)
    @objc(badge) var __badge: __UIBarButtonItemBadge? {
        get { badgeValue as? __UIBarButtonItemBadge }
        set { badgeValue = newValue; itemChanged() }
    }
}

/// What a user may do with a group of bar button items: nothing, move it, or move it and take it away, from a bar that has it at
/// first or not. The numbers are those of an archive.
enum BarGroupCustomization: Int { case fixed, movable, optional, leftOut }

@objc @implementation
extension UIBarButtonItemGroup {
    @nonobjc final var items: [UIBarButtonItem] = []
    @nonobjc final var customizationIdentifier: String?
    @nonobjc final var customization = BarGroupCustomization.fixed
    /// The navigation bar that shows the group, which may have no item yet.
    @nonobjc final weak var holder: UINavigationBar?

    /// A group with no items.
    @objc override init() {
        super.init()
    }

    /// A group of the items, each taken from the group it was in.
    @objc(initWithBarButtonItems:representativeItem:) init(barButtonItems: [UIBarButtonItem], representativeItem: UIBarButtonItem?) {
        super.init()
        self.barButtonItems = barButtonItems
        self.representativeItem = representativeItem
        // A property's observer does not run in an initializer.
        representativeItem?.represents = self
    }

    /// A group read from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        readGroupArchive(coder)
        representativeItem?.represents = self
    }

    /// A group kept in place.
    @objc(fixedGroupWithRepresentativeItem:items:) class func fixedGroup(withRepresentativeItem representativeItem: UIBarButtonItem?, items: [UIBarButtonItem]) -> UIBarButtonItemGroup {
        UIBarButtonItemGroup(barButtonItems: items, representativeItem: representativeItem)
    }

    /// A group the user may move.
    @objc(movableGroupWithCustomizationIdentifier:representativeItem:items:) class func movableGroup(withCustomizationIdentifier customizationIdentifier: String, representativeItem: UIBarButtonItem?, items: [UIBarButtonItem]) -> UIBarButtonItemGroup {
        let group = UIBarButtonItemGroup(barButtonItems: items, representativeItem: representativeItem)
        group.customizationIdentifier = customizationIdentifier
        group.customization = .movable
        return group
    }

    /// A group the user may add or take away.
    @objc(optionalGroupWithCustomizationIdentifier:inDefaultCustomization:representativeItem:items:) class func optionalGroup(withCustomizationIdentifier customizationIdentifier: String, inDefaultCustomization isInDefaultCustomization: Bool, representativeItem: UIBarButtonItem?, items: [UIBarButtonItem]) -> UIBarButtonItemGroup {
        let group = movableGroup(withCustomizationIdentifier: customizationIdentifier, representativeItem: representativeItem, items: items)
        group.customization = isInDefaultCustomization ? .optional : .leftOut
        return group
    }

    /// A group of one fixed space.
    @objc(groupWithFixedSpace) class func fixedSpace() -> UIBarButtonItemGroup {
        UIBarButtonItemGroup(barButtonItems: [UIBarButtonItem.fixedSpace(0)], representativeItem: nil)
    }

    /// The items; each one set leaves the group it was in.
    @objc var barButtonItems: [UIBarButtonItem] {
        get { items }
        set {
            for item in items where !newValue.contains(where: { $0 === item }) { item.group = nil }
            for item in newValue {
                if let old = item.group, old !== self {
                    old.items.removeAll { $0 === item }
                    old.holder?.contentsChanged()
                }
                item.group = self
            }
            items = newValue
            holder?.contentsChanged()
        }
    }

    /// The item shown in the group's place when room is short; one with neither an action nor a menu opens a menu of the
    /// group's items.
    @objc var representativeItem: UIBarButtonItem? {
        didSet {
            oldValue?.represents = nil
            representativeItem?.represents = self
            holder?.contentsChanged()
        }
    }
    /// Whether a bar shows that item in the group's place now.
    @nonobjc final var showsRepresentative = false
    @objc(displayingRepresentativeItem) var isDisplayingRepresentativeItem: Bool { @objc(isDisplayingRepresentativeItem) get { showsRepresentative } }
    /// Whether the group stays when room is short.
    @objc var alwaysAvailable = false {
        didSet { holder?.contentsChanged() }
    }
    /// How the group stands in for itself in an overflow menu.
    @objc var menuRepresentation: UIMenuElement?
    /// Whether the bar leaves the group out.
    @nonobjc final var hiddenValue = false
    @objc(hidden) var isHidden: Bool {
        @objc(isHidden) get { hiddenValue }
        set { hiddenValue = newValue; holder?.contentsChanged() }
    }
}

@available(iOS 26.0, macCatalyst 26.0, *)
@objc @implementation
extension __UIBarButtonItemBadge {
    @nonobjc final var text: String?
    @nonobjc final var count: Int?

    /// A dot.
    @objc override init() { super.init() }

    /// A badge showing a number, which may be negative, written for the current locale.
    /// QUIRK: the count is a signed number, so the largest unsigned one is shown as -1, and its text has the locale's grouping (`1,000` in en_US); observed through `badgeWithCount:` and `stringValue` on Mac Catalyst 27.0, pinned by BadgeCountTests.
    @objc(_compatBadgeWithSignedCount:) class func _compatBadge(signedCount count: Int) -> Self {
        let badge = __UIBarButtonItemBadge()
        badge.text = NumberFormatter.localizedString(from: NSNumber(value: count), number: .decimal)
        badge.count = count
        return badge as! Self
    }

    /// A badge showing a text.
    @objc(badgeWithString:) class func badgeWithString(_ stringValue: String) -> Self {
        let badge = __UIBarButtonItemBadge()
        badge.text = stringValue
        return badge as! Self
    }

    /// A dot.
    @objc(indicatorBadge) class func indicator() -> Self { __UIBarButtonItemBadge() as! Self }

    /// The text shown, nil for a dot.
    @objc var stringValue: String? { text }
    /// The fill.
    @objc var backgroundColor: UIColor?
    /// The text's color.
    @objc var foregroundColor: UIColor?
    /// The text's font.
    @objc var font: UIFont?

    /// A badge with the same text, colors and font.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let other = __UIBarButtonItemBadge()
        other.text = text
        other.count = count
        other.backgroundColor = backgroundColor
        other.foregroundColor = foregroundColor
        other.font = font
        return other
    }
}
