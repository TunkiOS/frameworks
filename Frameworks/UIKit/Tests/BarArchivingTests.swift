import Foundation
import UIKit

// Navigation bars, tab bars, toolbars and search bars written to and read
// from archives. The keys, which values are written, and what is read back
// were recorded from the system's UIKit on Mac Catalyst 27.0 by archiving
// each class with NSKeyedArchiver and decoding it from a coder that answers
// from a table (ArchiveRecorder and ArchiveTable, in
// ContainerArchivingTests.swift).

private func integer(_ values: [String: Any], _ key: String) -> Int? { (values[key] as? NSNumber)?.intValue }

func runBarArchivingTests() {
    // Navigation bars.
    let plainBar = ArchiveRecorder.written(UINavigationBar())
    check(integer(plainBar, "UIBarPosition") == 2 && plainBar["UIBarStyle"] == nil && plainBar["UIBarTranslucence"] == nil
          && plainBar["UIItems"] == nil && plainBar["UINavigationBarStandardAppearance"] == nil,
          "a plain navigation bar writes only its position \(plainBar.keys.sorted())")
    let bar = UINavigationBar()
    bar.barStyle = .black
    bar.isTranslucent = false
    bar.prefersLargeTitles = true
    bar.barTintColor = .blue
    bar.items = [UINavigationItem(title: "a"), UINavigationItem(title: "b")]
    bar.titleTextAttributes = [.foregroundColor: UIColor.green]
    bar.largeTitleTextAttributes = [.foregroundColor: UIColor.green]
    bar.shadowImage = UIImage()
    bar.backIndicatorImage = UIImage()
    bar.backIndicatorTransitionMaskImage = UIImage()
    bar.standardAppearance = UINavigationBarAppearance()
    bar.compactAppearance = UINavigationBarAppearance()
    bar.scrollEdgeAppearance = UINavigationBarAppearance()
    bar.compactScrollEdgeAppearance = UINavigationBarAppearance()
    let barValues = ArchiveRecorder.written(bar)
    check(integer(barValues, "UIBarStyle") == 1 && integer(barValues, "UIBarTranslucence") == 2 && barValues["UIBarPrefersLargeTitles"] as? Bool == true
          && barValues["UIBarTintColor"] is UIColor, "a navigation bar writes its style, translucence, large titles and tint")
    check((barValues["UIItems"] as? [UINavigationItem])?.count == 2 && barValues["UITitleTextAttributes"] is NSDictionary
          && barValues["UIBarLargeTitleTextAttributes"] is NSDictionary, "its items and title attributes")
    check(barValues["UIShadowImage"] is UIImage && barValues["UIBackIndicatorImage"] is UIImage && barValues["UIBackIndicatorTransitionMask"] is UIImage,
          "its images")
    check(barValues["UINavigationBarStandardAppearance"] is UINavigationBarAppearance && barValues["UINavigationBarCompactAppearance"] is UINavigationBarAppearance
          && barValues["UINavigationBarScrollEdgeAppearance"] is UINavigationBarAppearance
          && barValues["UINavigationBarCompactScrollEdgeAppearance"] is UINavigationBarAppearance, "and its looks")
    if let read = UINavigationBar(coder: ArchiveTable(["UIItems": [UINavigationItem(title: "a")], "UIBarStyle": 1, "UIBarTranslucence": 2,
                                                      "UIBarPrefersLargeTitles": true, "UITitleTextAttributes": [NSAttributedString.Key.kern: 2]])) {
        check(read.items?.count == 1 && read.barStyle == .black && !read.isTranslucent && read.prefersLargeTitles
              && read.titleTextAttributes?[.kern] as? Int == 2, "a navigation bar reads its items and values")
    } else { check(false, "a navigation bar from a table") }
    // QUIRK (BarArchiving.swift): no items read as an empty list.
    let emptyBar = UINavigationBar(coder: ArchiveTable([:]))
    check(emptyBar?.items?.isEmpty == true && emptyBar?.isTranslucent == true && emptyBar?.barStyle == .default,
          "a navigation bar read from an empty archive has no items and is translucent")
    for (value, translucent) in [(0, true), (1, true), (2, false)] {
        check(UINavigationBar(coder: ArchiveTable(["UIBarTranslucence": value]))?.isTranslucent == translucent
              && UITabBar(coder: ArchiveTable(["UIBarTranslucence": value]))?.isTranslucent == translucent
              && UIToolbar(coder: ArchiveTable(["UIBarTranslucence": value]))?.isTranslucent == translucent,
              "translucence \(value) reads as \(translucent)")
    }

    // Tab bars.
    let plainTabBar = ArchiveRecorder.written(UITabBar())
    check(plainTabBar["UIItems"] == nil && plainTabBar["UITabBarItemPositioning"] == nil && plainTabBar["UIBarStyle"] == nil
          && plainTabBar["UITabBarStandardAppearance"] == nil, "a plain tab bar writes none of its own values")
    let tabBar = UITabBar()
    tabBar.barStyle = .black
    tabBar.isTranslucent = false
    tabBar.barTintColor = .blue
    tabBar.unselectedItemTintColor = .red
    let second = UITabBarItem(title: "b", image: nil, tag: 2)
    tabBar.items = [UITabBarItem(title: "a", image: nil, tag: 1), second]
    tabBar.selectedItem = second
    tabBar.itemPositioning = .centered
    tabBar.itemWidth = 30
    tabBar.itemSpacing = 5
    tabBar.backgroundImage = UIImage()
    tabBar.shadowImage = UIImage()
    tabBar.selectionIndicatorImage = UIImage()
    tabBar.standardAppearance = UITabBarAppearance()
    tabBar.scrollEdgeAppearance = UITabBarAppearance()
    let tabValues = ArchiveRecorder.written(tabBar)
    check((tabValues["UIItems"] as? [UITabBarItem])?.count == 2 && tabValues["UISelectedItem"] as AnyObject? === second
          && tabValues["UIBarTintColor"] is UIColor && tabValues["UIBarUnselectedImageTintColor"] is UIColor, "a tab bar writes its items, selection and tints")
    check(integer(tabValues, "UITabBarItemPositioning") == 2 && (tabValues["UITabBarItemWidth"] as? Double) == 30
          && (tabValues["UITabBarItemSpacing"] as? Double) == 5 && integer(tabValues, "UIBarTranslucence") == 2
          && integer(tabValues, "UIBarStyle") == 1, "its layout values, translucence and style")
    check(tabValues["UISelectionIndicatorImage"] is UIImage && tabValues["UIShadowImage"] is UIImage && tabValues["UIBackgroundImage"] is UIImage
          && tabValues["UITabBarStandardAppearance"] is UITabBarAppearance && tabValues["UITabBarScrollEdgeAppearance"] is UITabBarAppearance,
          "its images and looks")
    let first = UITabBarItem(title: "a", image: nil, tag: 0), other = UITabBarItem(title: "b", image: nil, tag: 1)
    if let read = UITabBar(coder: ArchiveTable(["UIItems": [first, other], "UISelectedItem": other, "UIBarStyle": 1,
                                               "UITabBarItemPositioning": 2, "UITabBarItemWidth": 30.0])) {
        check(read.items?.count == 2 && read.selectedItem === other && read.barStyle == .black && read.itemPositioning == .centered
              && read.itemWidth == 30 && read.isTranslucent, "a tab bar reads its items, selection and values")
    } else { check(false, "a tab bar from a table") }

    // Toolbars.
    let plainToolbar = ArchiveRecorder.written(UIToolbar())
    check(integer(plainToolbar, "UIBarPosition") == 1 && plainToolbar["UIAutoHidesToolbarInFullscreen"] as? Bool == false
          && plainToolbar["UIItems"] == nil, "a plain toolbar writes its position and the full-screen flag")
    let toolbar = UIToolbar()
    toolbar.barStyle = .black
    toolbar.isTranslucent = false
    toolbar.barTintColor = .blue
    toolbar.items = [UIBarButtonItem(title: "b", style: .plain, target: nil, action: nil)]
    toolbar.standardAppearance = UIToolbarAppearance()
    toolbar.compactAppearance = UIToolbarAppearance()
    let toolbarValues = ArchiveRecorder.written(toolbar)
    check(integer(toolbarValues, "UIBarStyle") == 1 && integer(toolbarValues, "UIBarTranslucence") == 2 && toolbarValues["UIBarTintColor"] is UIColor
          && (toolbarValues["UIItems"] as? [UIBarButtonItem])?.count == 1, "a toolbar writes its style, translucence, tint and items")
    // QUIRK (BarArchiving.swift): a toolbar's looks are not written.
    check(toolbarValues["UIToolbarStandardAppearance"] == nil && toolbarValues["UIToolbarCompactAppearance"] == nil, "but not its looks")
    if let read = UIToolbar(coder: ArchiveTable(["UIItems": [UIBarButtonItem()], "UIBarStyle": 1, "UIBarTranslucence": 2])) {
        check(read.items?.count == 1 && read.barStyle == .black && !read.isTranslucent, "a toolbar reads its items and values")
    } else { check(false, "a toolbar from a table") }

    // A bar's tint. The bars keep the tint of their items themselves; it is written when the program gave one.
    check(plainBar["UITintColor"] == nil && plainTabBar["UITintColor"] == nil && plainToolbar["UITintColor"] == nil,
          "a bar given no tint writes none")
    let tintedBars: [UIView] = [UINavigationBar(), UITabBar(), UIToolbar()]
    for tinted in tintedBars {
        tinted.tintColor = .red
        check(ArchiveRecorder.written(tinted)["UITintColor"] as? UIColor == .red, "\(type(of: tinted)) writes the tint it was given")
        check(archivedRoundTrip(tinted)?.tintColor == .red, "\(type(of: tinted)) comes back with its tint")
    }
    check(UINavigationBar(coder: ArchiveTable(["UITintColor": UIColor.red]))?.tintColor == .red
          && UITabBar(coder: ArchiveTable(["UITintColor": UIColor.red]))?.tintColor == .red
          && UIToolbar(coder: ArchiveTable(["UITintColor": UIColor.red]))?.tintColor == .red, "the bars read a tint")

    // Search bars.
    let plainSearch = ArchiveRecorder.written(UISearchBar())
    check(plainSearch["UIText"] as? String == "" && integer(plainSearch, "UIAutocapitalizationType") == 2
          && plainSearch["UIShowsCancelButton"] == nil && plainSearch["UISearchBarStyle"] == nil, "a plain search bar writes its empty text")
    let search = UISearchBar()
    search.barStyle = .black
    search.text = "t"
    search.prompt = "p"
    search.placeholder = "ph"
    search.showsBookmarkButton = true
    search.showsCancelButton = true
    search.showsSearchResultsButton = true
    search.isSearchResultsButtonSelected = true
    search.barTintColor = .blue
    search.searchBarStyle = .minimal
    search.isTranslucent = false
    search.scopeButtonTitles = ["a", "b"]
    search.showsScopeBar = true
    search.backgroundImage = UIImage()
    search.scopeBarBackgroundImage = UIImage()
    let searchValues = ArchiveRecorder.written(search)
    check(integer(searchValues, "UIBarStyle") == 1 && searchValues["UIText"] as? String == "t" && searchValues["UIPrompt"] as? String == "p"
          && searchValues["UIPlaceholder"] as? String == "ph", "a search bar writes its style, text, prompt and placeholder")
    check(searchValues["UIShowsCancelButton"] as? Bool == true && searchValues["UIShowsBookmarkButton"] as? Bool == true
          && searchValues["UIShowsScopeBar"] as? Bool == true && searchValues["UIShowSearchResultsButton"] as? Bool == true
          && searchValues["UISearchResultsButtonSelected"] as? Bool == true, "its buttons")
    check(integer(searchValues, "UISearchBarTranslucence") == 2 && (searchValues["UIScopeButtonTitles"] as? [String]) == ["a", "b"]
          && searchValues["UIBarTintColor"] is UIColor && searchValues["UIBackgroundImage"] is UIImage
          && searchValues["UIScopeBarBackgroundImage"] is UIImage && integer(searchValues, "UISearchBarStyle") == 2,
          "its translucence, scopes, tint, images and style")
    if let read = UISearchBar(coder: ArchiveTable(["UIText": "hi", "UIPlaceholder": "p", "UIPrompt": "pr", "UIShowsCancelButton": true,
                                                  "UIScopeButtonTitles": ["a", "b"], "UISearchBarStyle": 2, "UIBarStyle": 1,
                                                  "UISearchBarTranslucence": 2])) {
        check(read.text == "hi" && read.placeholder == "p" && read.prompt == "pr" && read.showsCancelButton
              && read.scopeButtonTitles == ["a", "b"] && read.searchBarStyle == .minimal && read.barStyle == .black,
              "a search bar reads its text, buttons, scopes and styles")
        // QUIRK (BarArchiving.swift): the translucence written is not read back.
        check(read.isTranslucent && !read.showsScopeBar, "and stays translucent")
    } else { check(false, "a search bar from a table") }
    check(UISearchBar(coder: ArchiveTable([:]))?.text == "", "a search bar read from an empty archive has empty text")
}
