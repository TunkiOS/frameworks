import Foundation
import CoreGraphics
import UIKitPrivate

// Archiving bar items, groups, badges, navigation items and bar appearances,
// with the keys and the rule for which values are written that were
// observed on Mac Catalyst 27.0 (BarItemArchive). Colors, images and views
// are written by their own classes.

private typealias Keys = BarItemArchive

private func insetsDiffer(_ a: UIEdgeInsets, _ b: UIEdgeInsets) -> Bool {
    a.top != b.top || a.left != b.left || a.bottom != b.bottom || a.right != b.right
}

private func offsetsDiffer(_ a: UIOffset, _ b: UIOffset) -> Bool {
    a.horizontal != b.horizontal || a.vertical != b.vertical
}

@objc(UIBarItemCoding) @implementation
extension UIBarItem {
    /// Writes the values that differ from a new item's.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(isEnabled, forKey: Keys.enabled)
        let tab = self as? UITabBarItem
        if let title, title != tab?.systemTitle { coder.encode(title, forKey: Keys.title) }
        if tag != 0 { coder.encode(tag, forKey: Keys.tag) }
        if insetsDiffer(imageInsets, .zero) { coder.encode(imageInsets, forKey: Keys.imageInsets) }
        if insetsDiffer(landscapeImagePhoneInsets, .zero) {
            coder.encode(landscapeImagePhoneInsets, forKey: Keys.landscapeImagePhoneInsets)
        }
        if let button = self as? UIBarButtonItem { button.encodeButton(with: coder) }
        tab?.encodeTab(with: coder)
    }
}

extension UIBarItem {
    /// Takes the values every bar item writes.
    @nonobjc final func readBarItemArchive(_ coder: NSCoder) {
        if coder.containsValue(forKey: Keys.enabled) { isEnabled = coder.decodeBool(forKey: Keys.enabled) }
        title = coder.decodeObject(of: NSString.self, forKey: Keys.title) as String?
        tag = coder.decodeInteger(forKey: Keys.tag)
        imageInsets = coder.decodeUIEdgeInsets(forKey: Keys.imageInsets)
        landscapeImagePhoneInsets = coder.decodeUIEdgeInsets(forKey: Keys.landscapeImagePhoneInsets)
    }
}

extension UIBarButtonItem {
    @nonobjc final func encodeButton(with coder: NSCoder) {
        if style != .plain { coder.encode(style.rawValue, forKey: Keys.style) }
        if width != 0 { coder.encode(Double(width), forKey: Keys.width) }
        if let action { coder.encode(NSStringFromSelector(action), forKey: Keys.action) }
        if let tintColor { coder.encode(tintColor, forKey: Keys.tintColor) }
        if let customView { coder.encode(customView, forKey: Keys.customView) }
        if let menu { coder.encode(menu, forKey: Keys.menu) }
        if isHidden { coder.encode(true, forKey: Keys.hidden) }
        if changesSelectionAsPrimaryAction { coder.encode(true, forKey: Keys.selectionAsPrimary) }
        if #available(iOS 26.0, macCatalyst 26.0, *) {
            if hidesSharedBackground { coder.encode(true, forKey: Keys.hidesSharedBackground) }
            if !sharesBackground { coder.encode(false, forKey: Keys.sharesBackground) }
            if let identifier { coder.encode(identifier, forKey: Keys.identifier) }
        }
        if let systemItem {
            coder.encode(true, forKey: Keys.isSystemItem)
            coder.encode(systemItem, forKey: Keys.systemItem)
        }
    }

    /// Takes the values a bar button item writes.
    @nonobjc final func readButtonArchive(_ coder: NSCoder) {
        style = UIBarButtonItem.Style(rawValue: coder.decodeInteger(forKey: Keys.style)) ?? .plain
        width = CGFloat(coder.decodeDouble(forKey: Keys.width))
        action = (coder.decodeObject(of: NSString.self, forKey: Keys.action) as String?).map(NSSelectorFromString)
        tintColor = coder.decodeObject(of: UIColor.self, forKey: Keys.tintColor)
        customView = coder.decodeObject(of: UIView.self, forKey: Keys.customView)
        menu = coder.decodeObject(of: UIMenu.self, forKey: Keys.menu)
        isHidden = coder.decodeBool(forKey: Keys.hidden)
        changesSelectionAsPrimaryAction = coder.decodeBool(forKey: Keys.selectionAsPrimary)
        if #available(iOS 26.0, macCatalyst 26.0, *) {
            if coder.containsValue(forKey: Keys.hidesSharedBackground) {
                hidesSharedBackground = coder.decodeBool(forKey: Keys.hidesSharedBackground)
            }
            if coder.containsValue(forKey: Keys.sharesBackground) { sharesBackground = coder.decodeBool(forKey: Keys.sharesBackground) }
            identifier = coder.decodeObject(of: NSString.self, forKey: Keys.identifier) as String?
        }
        if coder.decodeBool(forKey: Keys.isSystemItem) { systemItem = coder.decodeInteger(forKey: Keys.systemItem) }
    }
}

extension UITabBarItem {
    /// The title of the system item it is.
    @nonobjc final var systemTitle: String? {
        let titles = ["More", "Favorites", "Featured", "Top Rated", "Recents", "Contacts", "History", "Bookmarks",
                      "Search", "Downloads", "Most Recent", "Most Viewed"]
        return systemNumber.flatMap { titles.indices.contains($0) ? titles[$0] : nil }
    }

    /// QUIRK: a system item writes its number in place of its title; observed on Mac Catalyst 27.0, pinned by
    /// runGroupCustomizationTests.
    @nonobjc final func encodeTab(with coder: NSCoder) {
        if let systemNumber { coder.encode(systemNumber, forKey: Keys.systemItem) }
        if let badgeValue { coder.encode(badgeValue, forKey: Keys.badgeValue) }
        if offsetsDiffer(titlePositionAdjustment, UIOffset()) {
            coder.encode(titlePositionAdjustment, forKey: Keys.titlePositionAdjustment)
        }
    }

    /// Takes the values a tab bar item writes.
    @nonobjc final func readTabArchive(_ coder: NSCoder) {
        if coder.containsValue(forKey: Keys.systemItem) {
            systemNumber = coder.decodeInteger(forKey: Keys.systemItem)
            title = title ?? systemTitle
        }
        badgeValue = coder.decodeObject(of: NSString.self, forKey: Keys.badgeValue) as String?
        titlePositionAdjustment = coder.decodeUIOffset(forKey: Keys.titlePositionAdjustment)
    }
}

@objc(UIBarItemCoding) @implementation
extension UIBarButtonItemGroup {
    /// Writes the items, the representative item and the customization.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(barButtonItems as NSArray, forKey: Keys.groupItems)
        if let representativeItem { coder.encode(representativeItem, forKey: Keys.representativeItem) }
        if isHidden { coder.encode(true, forKey: Keys.groupHidden) }
        if let customizationIdentifier {
            coder.encode(customizationIdentifier, forKey: Keys.customizationIdentifier)
        }
        // QUIRK: a movable group writes 1, an optional one 2, and 3 where it is not there by default; observed on Mac
        // Catalyst 27.0, pinned by `testBarItemArchiving` and runGroupCustomizationTests.
        if customization != .fixed { coder.encode(customization.rawValue, forKey: Keys.customizationDisposition) }
        if alwaysAvailable { coder.encode(true, forKey: Keys.showsInOverflow) }
    }
}

extension UIBarButtonItemGroup {
    /// Takes the values a group writes.
    @nonobjc final func readGroupArchive(_ coder: NSCoder) {
        let items = (coder.decodeObject(of: [NSArray.self, UIBarButtonItem.self], forKey: Keys.groupItems) as? [UIBarButtonItem]) ?? []
        barButtonItems = items
        representativeItem = coder.decodeObject(of: UIBarButtonItem.self, forKey: Keys.representativeItem)
        isHidden = coder.decodeBool(forKey: Keys.groupHidden)
        customizationIdentifier = coder.decodeObject(of: NSString.self, forKey: Keys.customizationIdentifier) as String?
        customization = BarGroupCustomization(rawValue: coder.decodeInteger(forKey: Keys.customizationDisposition)) ?? .fixed
        alwaysAvailable = coder.decodeBool(forKey: Keys.showsInOverflow)
    }
}

@available(iOS 26.0, macCatalyst 26.0, *)
@objc(UIBarItemCoding) @implementation
extension __UIBarButtonItemBadge {
    /// Badges can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// Writes the count or the text, the colors and the font.
    ///
    /// The system writes a count as a number that differs from one process
    /// to the next (observed on Mac Catalyst 27.0), so its archives cannot
    /// be matched; the count itself is written here.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        if let count { coder.encode(count, forKey: Keys.badgeCount) }
        else if let text { coder.encode(text, forKey: Keys.badgeString) }
        if let font { coder.encode(font, forKey: Keys.badgeFont) }
        if let foregroundColor { coder.encode(foregroundColor, forKey: Keys.badgeForegroundColor) }
        if let backgroundColor { coder.encode(backgroundColor, forKey: Keys.badgeBackgroundColor) }
    }

    /// Takes the values of an archive.
    @objc(_compatReadFromCoder:) func _compatRead(from coder: NSCoder) {
        if coder.containsValue(forKey: Keys.badgeCount) {
            let read = coder.decodeInteger(forKey: Keys.badgeCount)
            count = read
            text = NumberFormatter.localizedString(from: NSNumber(value: read), number: .decimal)
        } else {
            text = coder.decodeObject(of: NSString.self, forKey: Keys.badgeString) as String?
        }
        font = coder.decodeObject(of: UIFont.self, forKey: Keys.badgeFont)
        foregroundColor = coder.decodeObject(of: UIColor.self, forKey: Keys.badgeForegroundColor)
        backgroundColor = coder.decodeObject(of: UIColor.self, forKey: Keys.badgeBackgroundColor)
    }
}

@objc(UIBarItemCoding) @implementation
extension UINavigationItem {
    /// Writes the titles, the items and the display modes.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        if let title { coder.encode(title, forKey: Keys.title) }
        if let prompt { coder.encode(prompt, forKey: Keys.prompt) }
        if let backButtonTitle { coder.encode(backButtonTitle, forKey: Keys.backButtonTitle) }
        if let backBarButtonItem { coder.encode(backBarButtonItem, forKey: Keys.backBarButtonItem) }
        if let items = leftBarButtonItems, let first = items.first {
            coder.encode(first, forKey: Keys.leftBarButtonItem)
            coder.encode(items as NSArray, forKey: Keys.leftBarButtonItems)
        }
        if let items = rightBarButtonItems, let first = items.first {
            coder.encode(first, forKey: Keys.rightBarButtonItem)
            coder.encode(items as NSArray, forKey: Keys.rightBarButtonItems)
        }
        if leftItemsSupplementBackButton { coder.encode(true, forKey: Keys.leftItemsSupplementBackButton) }
        if backButtonDisplayMode != .default { coder.encode(backButtonDisplayMode.rawValue, forKey: Keys.backButtonDisplayMode) }
        coder.encode(largeTitleDisplayMode.rawValue, forKey: Keys.largeTitleDisplayMode)
        if style != .navigator { coder.encode(style.rawValue, forKey: Keys.navigationStyle) }
        if let titleView { coder.encode(titleView, forKey: Keys.titleView) }
    }
}

extension UINavigationItem {
    /// Takes the values a navigation item writes.
    @nonobjc final func readNavigationArchive(_ coder: NSCoder) {
        title = coder.decodeObject(of: NSString.self, forKey: Keys.title) as String?
        prompt = coder.decodeObject(of: NSString.self, forKey: Keys.prompt) as String?
        backButtonTitle = coder.decodeObject(of: NSString.self, forKey: Keys.backButtonTitle) as String?
        backBarButtonItem = coder.decodeObject(of: UIBarButtonItem.self, forKey: Keys.backBarButtonItem)
        leftBarButtonItems = (coder.decodeObject(of: [NSArray.self, UIBarButtonItem.self], forKey: Keys.leftBarButtonItems) as? [UIBarButtonItem])
        rightBarButtonItems = (coder.decodeObject(of: [NSArray.self, UIBarButtonItem.self], forKey: Keys.rightBarButtonItems) as? [UIBarButtonItem])
        leftItemsSupplementBackButton = coder.decodeBool(forKey: Keys.leftItemsSupplementBackButton)
        backButtonDisplayMode = UINavigationItem.BackButtonDisplayMode(rawValue: coder.decodeInteger(forKey: Keys.backButtonDisplayMode)) ?? .default
        largeTitleDisplayMode = UINavigationItem.LargeTitleDisplayMode(rawValue: coder.decodeInteger(forKey: Keys.largeTitleDisplayMode)) ?? .automatic
        style = UINavigationItem.ItemStyle(rawValue: coder.decodeInteger(forKey: Keys.navigationStyle)) ?? .navigator
        titleView = coder.decodeObject(of: UIView.self, forKey: Keys.titleView)
    }
}

/// Whether two attribute dictionaries are not equal.
private func attributesDiffer(_ a: [NSAttributedString.Key: Any], _ b: [NSAttributedString.Key: Any]) -> Bool {
    !(a as NSDictionary).isEqual(to: b)
}

private func encodeAttributes(_ attributes: [NSAttributedString.Key: Any], _ coder: NSCoder, _ key: String) {
    coder.encode(NSAttributedString(string: ItemAppearanceArchive.attributeCarrier, attributes: attributes), forKey: key)
}

private func decodeAttributes(_ coder: NSCoder, _ key: String) -> [NSAttributedString.Key: Any]? {
    guard let carrier = coder.decodeObject(of: NSAttributedString.self, forKey: key), carrier.length > 0 else { return nil }
    return carrier.attributes(at: 0, effectiveRange: nil)
}

@objc(UIBarAppearanceCoding) @implementation
extension UIBarAppearance {
    /// Appearances can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// Writes the idiom, the background and the subclass's values: the style
    /// of a background as it was configured, else each value it has.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(idiom.rawValue, forKey: Keys.idiom)
        if #available(iOS 27.0, macCatalyst 27.0, *) { coder.encode(overrideUserInterfaceStyle.rawValue, forKey: Keys.overrideStyle) }
        if let untouchedBackground {
            coder.encode(Keys.style(of: untouchedBackground), forKey: Keys.backgroundStyle)
        } else {
            if backgroundVisibility != 0 { coder.encode(backgroundVisibility, forKey: Keys.backgroundVisibility) }
            if let backgroundColor { coder.encode(backgroundColor, forKey: Keys.backgroundColor) }
            if let backgroundEffect { coder.encode(backgroundEffect, forKey: Keys.backgroundEffect) }
            if let backgroundImage { coder.encode(backgroundImage, forKey: Keys.backgroundImage) }
            if backgroundImageContentMode != .scaleToFill { coder.encode(backgroundImageContentMode.rawValue, forKey: Keys.backgroundContentMode) }
            if let shadowColor { coder.encode(shadowColor, forKey: Keys.shadowColor) }
            if let shadowImage { coder.encode(shadowImage, forKey: Keys.shadowImage) }
        }

        let fresh = BarAppearanceExtras()
        if let navigation = self as? UINavigationBarAppearance {
            coder.encode(navigation.buttonAppearance, forKey: Keys.plainButtons)
            coder.encode(navigation.doneButtonAppearance, forKey: Keys.doneButtons)
            coder.encode(navigation.backButtonAppearance, forKey: Keys.backButtons)
            if attributesDiffer(extras.titleAttributes, fresh.titleAttributes) { encodeAttributes(extras.titleAttributes, coder, Keys.inlineTitle) }
            if attributesDiffer(extras.largeTitleAttributes, fresh.largeTitleAttributes) { encodeAttributes(extras.largeTitleAttributes, coder, Keys.largeTitle) }
            if attributesDiffer(extras.subtitleAttributes, fresh.subtitleAttributes) { encodeAttributes(extras.subtitleAttributes, coder, Keys.inlineSubtitle) }
            if attributesDiffer(extras.largeSubtitleAttributes, fresh.largeSubtitleAttributes) { encodeAttributes(extras.largeSubtitleAttributes, coder, Keys.largeSubtitle) }
            if offsetsDiffer(extras.titleOffset, UIOffset()) { coder.encode(extras.titleOffset, forKey: Keys.titleOffset) }
        } else if let toolbar = self as? UIToolbarAppearance {
            coder.encode(toolbar.buttonAppearance, forKey: Keys.plainButtons)
            coder.encode(toolbar.doneButtonAppearance, forKey: Keys.doneButtons)
        } else if let tabBar = self as? UITabBarAppearance {
            coder.encode(tabBar.stackedLayoutAppearance, forKey: Keys.stacked)
            coder.encode(tabBar.inlineLayoutAppearance, forKey: Keys.inline)
            coder.encode(tabBar.compactInlineLayoutAppearance, forKey: Keys.compactInline)
            if tabBar.stackedItemPositioning != .automatic { coder.encode(tabBar.stackedItemPositioning.rawValue, forKey: Keys.positioning) }
            if tabBar.stackedItemSpacing != 0 { coder.encode(Double(tabBar.stackedItemSpacing), forKey: Keys.itemSpacing) }
            if tabBar.stackedItemWidth != 0 { coder.encode(Double(tabBar.stackedItemWidth), forKey: Keys.itemWidth) }
            if let tint = tabBar.selectionIndicatorTintColor { coder.encode(tint, forKey: Keys.selectionTint) }
        }
    }
}

extension UIBarAppearance {
    /// Takes the values an appearance writes. With a style the background's values are not read; without one, those
    /// missing are nil.
    @nonobjc final func readAppearanceArchive(_ coder: NSCoder) {
        if #available(iOS 27.0, macCatalyst 27.0, *) { overrideUserInterfaceStyle = UIUserInterfaceStyle(rawValue: coder.decodeInteger(forKey: Keys.overrideStyle)) ?? .unspecified }
        if coder.containsValue(forKey: Keys.backgroundStyle) {
            if let background = Keys.background(ofStyle: coder.decodeInteger(forKey: Keys.backgroundStyle)) { apply(background) } else { applyStart() }
        } else {
            backgroundVisibility = coder.decodeInteger(forKey: Keys.backgroundVisibility)
            backgroundColor = coder.decodeObject(of: UIColor.self, forKey: Keys.backgroundColor)
            backgroundEffect = coder.decodeObject(of: UIBlurEffect.self, forKey: Keys.backgroundEffect)
            backgroundImage = coder.decodeObject(of: UIImage.self, forKey: Keys.backgroundImage)
            backgroundImageContentMode = UIView.ContentMode(rawValue: coder.decodeInteger(forKey: Keys.backgroundContentMode)) ?? .scaleToFill
            shadowColor = coder.decodeObject(of: UIColor.self, forKey: Keys.shadowColor)
            shadowImage = coder.decodeObject(of: UIImage.self, forKey: Keys.shadowImage)
        }

        let button = coder.decodeObject(of: UIBarButtonItemAppearance.self, forKey: Keys.plainButtons)
        let done = coder.decodeObject(of: UIBarButtonItemAppearance.self, forKey: Keys.doneButtons)
        if let button { extras.button = button }
        if let done { extras.prominent = done }
        if let back = coder.decodeObject(of: UIBarButtonItemAppearance.self, forKey: Keys.backButtons) { extras.back = back }
        if let attributes = decodeAttributes(coder, Keys.inlineTitle) { extras.titleAttributes = attributes }
        if let attributes = decodeAttributes(coder, Keys.largeTitle) { extras.largeTitleAttributes = attributes }
        if let attributes = decodeAttributes(coder, Keys.inlineSubtitle) { extras.subtitleAttributes = attributes }
        if let attributes = decodeAttributes(coder, Keys.largeSubtitle) { extras.largeSubtitleAttributes = attributes }
        extras.titleOffset = coder.decodeUIOffset(forKey: Keys.titleOffset)
        if let stacked = coder.decodeObject(of: UITabBarItemAppearance.self, forKey: Keys.stacked) { extras.stacked = stacked }
        if let inline = coder.decodeObject(of: UITabBarItemAppearance.self, forKey: Keys.inline) { extras.inline = inline }
        if let compact = coder.decodeObject(of: UITabBarItemAppearance.self, forKey: Keys.compactInline) { extras.compactInline = compact }
        extras.positioning = UITabBar.ItemPositioning(rawValue: coder.decodeInteger(forKey: Keys.positioning)) ?? .automatic
        extras.itemSpacing = CGFloat(coder.decodeDouble(forKey: Keys.itemSpacing))
        extras.itemWidth = CGFloat(coder.decodeDouble(forKey: Keys.itemWidth))
        extras.selectionTint = coder.decodeObject(of: UIColor.self, forKey: Keys.selectionTint)
    }
}
