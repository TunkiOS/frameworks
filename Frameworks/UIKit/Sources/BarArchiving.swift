import Foundation
import UIKitPrivate
import CoreGraphics

// Navigation bars, tab bars, toolbars and search bars in an archive, on top
// of a view's own values. The keys, which values are written and when, and
// which are read, were recorded from the system's UIKit on Mac Catalyst 27.0:
// archiving each class with NSKeyedArchiver, decoding it from a coder that
// logs what it is asked for, and reading storyboards compiled by ibtool.
// Tests/BarArchivingTests.swift pins them.

/// How a bar's translucence is kept in an archive.
enum BarTranslucence {
    static let key = "UIBarTranslucence"
    /// The value written for an opaque bar; nothing is written for a translucent one, except by a search bar told so.
    static let opaque = 2
    /// The value a search bar writes that was told to be translucent.
    static let translucent = 1

    /// Whether a bar read from an archive is translucent: only the opaque value turns it off.
    static func isTranslucent(_ coder: NSCoder, key: String = key) -> Bool {
        coder.decodeInteger(forKey: key) != opaque
    }
}

/// A bar's own tint in an archive: written only when the program gave one, under a view's key for it.
enum BarItemTint {
    static let key = "UITintColor"
}

extension NSCoder {
    /// The text attributes of a key, when there are some.
    @nonobjc func decodedAttributes(_ key: String) -> [NSAttributedString.Key: Any]? {
        guard let dictionary = decodeObject(forKey: key) as? NSDictionary else { return nil }
        var attributes: [NSAttributedString.Key: Any] = [:]
        for case let (name as String, value) in dictionary { attributes[NSAttributedString.Key(name)] = value }
        return attributes
    }

    /// The tint a bar was given, when there is one. A bar keeps its tint itself, apart from a view's.
    @nonobjc func decodedBarItemTint() -> UIColor? { decoded(BarItemTint.key) }

    /// The bar style of a key, the default one when it is missing or unknown.
    @nonobjc func decodedBarStyle() -> UIBarStyle {
        UIBarStyle(rawValue: decodeInteger(forKey: "UIBarStyle")) ?? .default
    }
}

// MARK: UINavigationBar

extension UINavigationBar {
    /// Reads the items, the looks and the old customization values.
    @nonobjc func decodeNavigationBar(from coder: NSCoder) {
        barStyle = coder.decodedBarStyle()
        tint = coder.decodedBarItemTint()
        prefersLargeTitles = coder.decodeBool(forKey: "UIBarPrefersLargeTitles")
        largeTitleTextAttributes = coder.decodedAttributes("UIBarLargeTitleTextAttributes")
        barTintColor = coder.decoded("UIBarTintColor")
        if let delegate = coder.decodeObject(forKey: "UIDelegate") as? UINavigationBarDelegate { self.delegate = delegate }
        shadowImage = coder.decoded("UIShadowImage")
        titleTextAttributes = coder.decodedAttributes("UITitleTextAttributes")
        translucentValue = BarTranslucence.isTranslucent(coder)
        backIndicatorImage = coder.decoded("UIBackIndicatorImage")
        backIndicatorTransitionMaskImage = coder.decoded("UIBackIndicatorTransitionMask")
        if let look = coder.decoded("UINavigationBarStandardAppearance", as: UINavigationBarAppearance.self) { standardAppearance = look }
        compactAppearance = coder.decoded("UINavigationBarCompactAppearance")
        scrollEdgeAppearance = coder.decoded("UINavigationBarScrollEdgeAppearance")
        compactScrollEdgeAppearance = coder.decoded("UINavigationBarCompactScrollEdgeAppearance")
        // QUIRK: a bar read with no items has an empty list, not nil; observed by decoding navigation bars on
        // Mac Catalyst 27.0, pinned by runBarArchivingTests.
        setItems(coder.decoded("UIItems", as: [UINavigationItem].self) ?? [], animated: false)
    }

    /// Writes the values that differ from their defaults, and the bar's position.
    @nonobjc func encodeNavigationBar(to coder: NSCoder) {
        coder.encodeIfPresent(tint, forKey: BarItemTint.key)
        if barStyle != .default { coder.encode(barStyle.rawValue, forKey: "UIBarStyle") }
        coder.encodeFlag(prefersLargeTitles, forKey: "UIBarPrefersLargeTitles")
        coder.encodeIfPresent(largeTitleTextAttributes.map(NSDictionary.init(dictionary:)), forKey: "UIBarLargeTitleTextAttributes")
        coder.encodeIfPresent(barTintColor, forKey: "UIBarTintColor")
        if !stack.isEmpty { coder.encode(stack, forKey: "UIItems") }
        coder.encodeIfPresent(shadowImage, forKey: "UIShadowImage")
        coder.encodeIfPresent(titleTextAttributes.map(NSDictionary.init(dictionary:)), forKey: "UITitleTextAttributes")
        coder.encode(barPosition.rawValue, forKey: "UIBarPosition")
        if !translucentValue { coder.encode(BarTranslucence.opaque, forKey: BarTranslucence.key) }
        coder.encodeIfPresent(backIndicatorImage, forKey: "UIBackIndicatorImage")
        coder.encodeIfPresent(backIndicatorTransitionMaskImage, forKey: "UIBackIndicatorTransitionMask")
        if standardSet { coder.encode(standard, forKey: "UINavigationBarStandardAppearance") }
        coder.encodeIfPresent(compact, forKey: "UINavigationBarCompactAppearance")
        coder.encodeIfPresent(scrollEdge, forKey: "UINavigationBarScrollEdgeAppearance")
        coder.encodeIfPresent(compactScrollEdge, forKey: "UINavigationBarCompactScrollEdgeAppearance")
    }
}

// MARK: UITabBar

extension UITabBar {
    /// Reads the items and the selection, the looks and the old customization values.
    @nonobjc func decodeTabBar(from coder: NSCoder) {
        if let delegate = coder.decodeObject(forKey: "UIDelegate") as? UITabBarDelegate { self.delegate = delegate }
        selectionIndicatorImage = coder.decoded("UISelectionIndicatorImage")
        list = coder.decoded("UIItems", as: [UITabBarItem].self)
        if let selected = coder.decoded("UISelectedItem", as: UITabBarItem.self), (list ?? []).contains(where: { $0 === selected }) {
            selectedItem = selected
        }
        barTintColor = coder.decoded("UIBarTintColor")
        unselectedItemTintColor = coder.decoded("UIBarUnselectedImageTintColor")
        if let color = coder.decoded("UISelectedImageTintColor", as: UIColor.self) { selectedImageTintColor = color }
        shadowImage = coder.decoded("UIShadowImage")
        backgroundImage = coder.decoded("UIBackgroundImage")
        if let look = coder.decoded("UITabBarStandardAppearance", as: UITabBarAppearance.self) { standardAppearance = look }
        scrollEdgeAppearance = coder.decoded("UITabBarScrollEdgeAppearance")
        itemPositioning = UITabBar.ItemPositioning(rawValue: coder.decodeInteger(forKey: "UITabBarItemPositioning")) ?? .automatic
        itemWidth = CGFloat(coder.decodeDouble(forKey: "UITabBarItemWidth"))
        itemSpacing = CGFloat(coder.decodeDouble(forKey: "UITabBarItemSpacing"))
        translucentValue = BarTranslucence.isTranslucent(coder)
        barStyle = coder.decodedBarStyle()
        tint = coder.decodedBarItemTint()
    }

    /// Writes the values that differ from their defaults.
    @nonobjc func encodeTabBar(to coder: NSCoder) {
        coder.encodeIfPresent(tint, forKey: BarItemTint.key)
        if let list { coder.encode(list, forKey: "UIItems") }
        coder.encodeIfPresent(selectedItem, forKey: "UISelectedItem")
        coder.encodeIfPresent(barTintColor, forKey: "UIBarTintColor")
        coder.encodeIfPresent(unselectedItemTintColor, forKey: "UIBarUnselectedImageTintColor")
        coder.encodeIfPresent(selectionIndicatorImage, forKey: "UISelectionIndicatorImage")
        coder.encodeIfPresent(shadowImage, forKey: "UIShadowImage")
        coder.encodeIfPresent(backgroundImage, forKey: "UIBackgroundImage")
        if itemPositioning != .automatic { coder.encode(itemPositioning.rawValue, forKey: "UITabBarItemPositioning") }
        if itemWidth != 0 { coder.encode(Double(itemWidth), forKey: "UITabBarItemWidth") }
        if itemSpacing != 0 { coder.encode(Double(itemSpacing), forKey: "UITabBarItemSpacing") }
        if !translucentValue { coder.encode(BarTranslucence.opaque, forKey: BarTranslucence.key) }
        if barStyle != .default { coder.encode(barStyle.rawValue, forKey: "UIBarStyle") }
        if standardSet { coder.encode(standard, forKey: "UITabBarStandardAppearance") }
        coder.encodeIfPresent(scrollEdge, forKey: "UITabBarScrollEdgeAppearance")
    }
}

// MARK: UIToolbar

extension UIToolbar {
    /// Reads the items, the look and the old customization values.
    @nonobjc func decodeToolbar(from coder: NSCoder) {
        barStyle = coder.decodedBarStyle()
        tint = coder.decodedBarItemTint()
        if let delegate = coder.decodeObject(forKey: "UIDelegate") as? UIToolbarDelegate { self.delegate = delegate }
        barTintColor = coder.decoded("UIBarTintColor")
        translucentValue = BarTranslucence.isTranslucent(coder)
        if let look = coder.decoded("UIToolbarStandardAppearance", as: UIToolbarAppearance.self) { standardAppearance = look }
        items = coder.decoded("UIItems", as: [UIBarButtonItem].self)
    }

    /// Writes the values that differ from their defaults, and the bar's position.
    /// QUIRK: a toolbar's looks are not written; observed by archiving toolbars on Mac Catalyst 27.0, pinned
    /// by runBarArchivingTests.
    @nonobjc func encodeToolbar(to coder: NSCoder) {
        coder.encodeIfPresent(tint, forKey: BarItemTint.key)
        if barStyle != .default { coder.encode(barStyle.rawValue, forKey: "UIBarStyle") }
        coder.encodeIfPresent(barTintColor, forKey: "UIBarTintColor")
        coder.encodeIfPresent(items, forKey: "UIItems")
        coder.encode(barPosition.rawValue, forKey: "UIBarPosition")
        if !translucentValue { coder.encode(BarTranslucence.opaque, forKey: BarTranslucence.key) }
        coder.encode(false, forKey: "UIAutoHidesToolbarInFullscreen")
    }
}

// MARK: UISearchBar

/// The values a search bar keeps from its archive and writes again, which no property of the bar shows.
/// QUIRK: reading and writing them, and the older keys two of them have, were recorded by decoding search bars and
/// archiving them again on Mac Catalyst 27.0; none changes the size the bar asks for. Pinned by
/// runSearchBarArchiveKeyTests.
struct SearchBarArchivedValues {
    static let translucenceKey = "UISearchBarTranslucence"
    static let isTranslucentKey = "UISearchBarIsTranslucent"
    static let inlineScopeKey = "UIAllowsInlineScopeBar"
    static let combinesKey = "UICombinesLandscapeBars"
    static let autoDisablesCancelKey = "UIAutoDisableCancelButton"
    static let disabledKey = "UISearchBarDisabled"
    static let textAdjustmentKey = "UISearchTextPositionAdjustment"
    static let backgroundAdjustmentKey = "UISearchFieldBackgroundPositionAdjustment"
    static let flagKeys = ["UIHidesBackground", "UIUsesEmbeddedAppearance", "UIShowsSeparator"]

    /// 0 when nobody said, else a value of BarTranslucence.
    var translucence = 0
    var allowsInlineScopeBar = false
    /// Whether the cancel button is off while the field is not edited, which is the default.
    var autoDisablesCancel = true
    /// The flags of `flagKeys` that are on.
    var flags: Set<String> = []

    /// Reads the values; an archive that says only that the bar is translucent counts as one that was told so.
    mutating func decode(from coder: NSCoder) {
        translucence = coder.decodeInteger(forKey: Self.translucenceKey)
        if translucence == 0, coder.decodeBool(forKey: Self.isTranslucentKey) { translucence = BarTranslucence.translucent }
        allowsInlineScopeBar = coder.decodeBool(forKey: Self.inlineScopeKey) || coder.decodeBool(forKey: Self.combinesKey)
        autoDisablesCancel = !coder.containsValue(forKey: Self.autoDisablesCancelKey) || coder.decodeBool(forKey: Self.autoDisablesCancelKey)
        flags = Set(Self.flagKeys.filter { coder.decodeBool(forKey: $0) })
    }

    /// Writes the values that differ from a new bar's.
    func encode(to coder: NSCoder) {
        if translucence != 0 { coder.encode(translucence, forKey: Self.translucenceKey) }
        coder.encodeFlag(allowsInlineScopeBar, forKey: Self.inlineScopeKey)
        if !autoDisablesCancel { coder.encode(false, forKey: Self.autoDisablesCancelKey) }
        for key in Self.flagKeys { coder.encodeFlag(flags.contains(key), forKey: key) }
    }
}

extension UISearchBar {
    /// Reads the text, the buttons and scopes, the looks and the field's input traits. A trait the archive
    /// leaves out keeps a new bar's value (InputTraitValues.searchBarDefaults), as observed on Mac Catalyst
    /// 27.0 and pinned by runSearchArchivingTests.
    /// QUIRK: the translucence written for an opaque bar is not read back; observed by decoding search bars on
    /// Mac Catalyst 27.0, pinned by runBarArchivingTests.
    @nonobjc func decodeSearchBar(from coder: NSCoder) {
        if let delegate = coder.decodeObject(forKey: "UIDelegate") as? UISearchBarDelegate { self.delegate = delegate }
        prompt = coder.decoded("UIPrompt")
        searchField.text = coder.decoded("UIText", as: String.self) ?? ""
        placeholder = coder.decoded("UIPlaceholder")
        barTintColor = coder.decoded("UIBarTintColor")
        barStyle = coder.decodedBarStyle()
        backgroundImage = coder.decoded("UIBackgroundImage")
        showsScopeBar = coder.decodeBool(forKey: "UIShowsScopeBar")
        scopeButtonTitles = coder.decoded("UIScopeButtonTitles")
        scopeBarBackgroundImage = coder.decoded("UIScopeBarBackgroundImage")
        showsCancelButton = coder.decodeBool(forKey: "UIShowsCancelButton")
        showsBookmarkButton = coder.decodeBool(forKey: "UIShowsBookmarkButton")
        showsSearchResultsButton = coder.decodeBool(forKey: "UIShowSearchResultsButton")
        resultsSelectedValue = coder.decodeBool(forKey: "UISearchResultsButtonSelected")
        searchBarStyle = UISearchBar.Style(rawValue: UInt(truncatingIfNeeded: coder.decodeInteger(forKey: "UISearchBarStyle"))) ?? .default
        searchField.input.traits.decode(from: coder, defaults: searchField.input.traits)
        archived.decode(from: coder)
        if let offset = coder.decodeObject(forKey: SearchBarArchivedValues.textAdjustmentKey) as? NSValue { searchTextPositionAdjustment = offset.uiOffsetValue }
        if let offset = coder.decodeObject(forKey: SearchBarArchivedValues.backgroundAdjustmentKey) as? NSValue {
            searchFieldBackgroundPositionAdjustment = offset.uiOffsetValue
        }
        if coder.decodeBool(forKey: SearchBarArchivedValues.disabledKey) { isEnabled = false }
        updateParts()
        // QUIRK: a bar in an archive that gives it no width is as wide as the screen, and any is as high as its parts need
        // without the prompt; observed on Mac Catalyst 27.0 with no window shown, pinned by runSearchBarDecodedSizeTests.
        let size = CGSize(width: bounds.width > 0 ? bounds.width : UIScreen.main.bounds.width,
                          height: SearchBarLayout.height(prompt: false, scopeBar: showsScopeBar))
        frame = CGRect(origin: frame.origin, size: size)
    }

    /// Writes the values that differ from their defaults, the text, and the field's input traits.
    @nonobjc func encodeSearchBar(to coder: NSCoder) {
        if barStyle != .default { coder.encode(barStyle.rawValue, forKey: "UIBarStyle") }
        coder.encodeFlag(showsCancelButton, forKey: "UIShowsCancelButton")
        coder.encodeFlag(showsBookmarkButton, forKey: "UIShowsBookmarkButton")
        coder.encodeFlag(showsScopeBar, forKey: "UIShowsScopeBar")
        coder.encodeFlag(showsSearchResultsButton, forKey: "UIShowSearchResultsButton")
        coder.encodeFlag(resultsSelectedValue, forKey: "UISearchResultsButtonSelected")
        archived.encode(to: coder)
        coder.encodeFlag(!enabledValue, forKey: SearchBarArchivedValues.disabledKey)
        func moves(_ offset: UIOffset) -> Bool { offset.horizontal != 0 || offset.vertical != 0 }
        if moves(searchTextPositionAdjustment) {
            coder.encode(NSValue(uiOffset: searchTextPositionAdjustment), forKey: SearchBarArchivedValues.textAdjustmentKey)
        }
        if moves(searchFieldBackgroundPositionAdjustment) {
            coder.encode(NSValue(uiOffset: searchFieldBackgroundPositionAdjustment), forKey: SearchBarArchivedValues.backgroundAdjustmentKey)
        }
        coder.encodeIfPresent(scopeButtonTitles, forKey: "UIScopeButtonTitles")
        coder.encodeIfPresent(prompt, forKey: "UIPrompt")
        coder.encode(text ?? "", forKey: "UIText")
        coder.encodeIfPresent(placeholder, forKey: "UIPlaceholder")
        coder.encodeIfPresent(barTintColor, forKey: "UIBarTintColor")
        searchField.input.traits.encodeForSearchBar(to: coder)
        coder.encodeIfPresent(backgroundImage, forKey: "UIBackgroundImage")
        coder.encodeIfPresent(scopeBarBackgroundImage, forKey: "UIScopeBarBackgroundImage")
        if searchBarStyle != .default { coder.encode(Int(searchBarStyle.rawValue), forKey: "UISearchBarStyle") }
    }
}
