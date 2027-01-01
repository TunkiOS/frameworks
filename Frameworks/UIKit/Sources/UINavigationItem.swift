import Foundation
import UIKitPrivate

// UINavigationItem: what a navigation bar shows for one level. The defaults
// and the way the item lists are kept are those observed on Mac Catalyst
// 27.0, pinned by NavigationItemTests.

@objc @implementation
extension UINavigationItem {
    @nonobjc final var placementItem: UIBarButtonItem?
    /// The `UIBarMinimization` given, and the `UIVerticalBarCompressionBehavior` (see BarBehaviors.swift).
    @nonobjc final var minimizationValue: AnyObject?
    @nonobjc final var compressionValue = 0

    /// An item with no title.
    @objc override init() { super.init() }

    /// An item with a title.
    @objc(initWithTitle:) init(title: String) {
        plainTitle = title
        super.init()
    }

    /// An item read from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        readNavigationArchive(coder)
    }

    // QUIRK: each attributed title stands in for the plain one: setting it
    // sets the plain text, setting the plain text drops its attributes, and
    // it reads as the plain text when none was set; observed on Mac Catalyst
    // 27.0, pinned by runBarOverlayTests.
    @nonobjc final var plainTitle: String?
    @nonobjc final var keptAttributedTitle: NSAttributedString?
    @nonobjc final var plainSubtitle: String?
    @nonobjc final var keptAttributedSubtitle: NSAttributedString?
    @nonobjc final var plainLargeSubtitle: String?
    @nonobjc final var keptLargeAttributedSubtitle: NSAttributedString?

    /// The title.
    @objc var title: String? {
        get { plainTitle }
        set { plainTitle = newValue; keptAttributedTitle = nil; barChanged() }
    }
    /// The title with attributes; the plain title when none was set.
    @objc(attributedTitle) var __attributedTitle: NSAttributedString? {
        get { keptAttributedTitle ?? plainTitle.map { NSAttributedString(string: $0) } }
        set { keptAttributedTitle = newValue?.copy() as? NSAttributedString; plainTitle = newValue?.string; barChanged() }
    }
    /// A view in the title's place.
    @objc var titleView: UIView? {
        didSet { barChanged() }
    }
    /// A line below the title.
    @objc var subtitle: String? {
        get { plainSubtitle }
        set { plainSubtitle = newValue; keptAttributedSubtitle = nil; barChanged() }
    }
    /// The subtitle with attributes; the plain subtitle when none was set.
    @objc(attributedSubtitle) var __attributedSubtitle: NSAttributedString? {
        get { keptAttributedSubtitle ?? plainSubtitle.map { NSAttributedString(string: $0) } }
        set { keptAttributedSubtitle = newValue?.copy() as? NSAttributedString; plainSubtitle = newValue?.string; barChanged() }
    }
    /// A view in the subtitle's place.
    @objc var subtitleView: UIView? {
        didSet { barChanged() }
    }
    /// The title when large.
    @objc var largeTitle: String? {
        didSet { barChanged() }
    }
    /// The subtitle under a large title.
    @objc var largeSubtitle: String? {
        get { plainLargeSubtitle }
        set { plainLargeSubtitle = newValue; keptLargeAttributedSubtitle = nil; barChanged() }
    }
    /// The large subtitle with attributes; the plain one when none was set.
    @objc(largeAttributedSubtitle) var __largeAttributedSubtitle: NSAttributedString? {
        get { keptLargeAttributedSubtitle ?? plainLargeSubtitle.map { NSAttributedString(string: $0) } }
        set { keptLargeAttributedSubtitle = newValue?.copy() as? NSAttributedString; plainLargeSubtitle = newValue?.string; barChanged() }
    }
    /// A view in the large subtitle's place.
    @objc var largeSubtitleView: UIView? {
        didSet { barChanged() }
    }
    /// A line above the bar's row.
    @objc var prompt: String? {
        didSet { barChanged() }
    }
    /// The back button's item for returning here.
    @objc var backBarButtonItem: UIBarButtonItem? {
        didSet { barChanged() }
    }
    /// The back button's title for returning here.
    @objc var backButtonTitle: String? {
        didSet { barChanged() }
    }
    /// Whether the back button is hidden.
    @objc var hidesBackButton = false {
        didSet { barChanged() }
    }

    /// Hides or shows the back button.
    @objc(setHidesBackButton:animated:) func setHidesBackButton(_ hidesBackButton: Bool, animated: Bool) {
        self.hidesBackButton = hidesBackButton
    }

    /// What the back button returning here shows.
    @objc var backButtonDisplayMode: UINavigationItem.BackButtonDisplayMode = .default {
        didSet { barChanged() }
    }
    /// An action the back button performs instead of popping.
    @objc var backAction: UIAction?
    /// Gives the title's menu.
    @objc var titleMenuProvider: (([UIMenuElement]) -> UIMenu?)? {
        didSet { barChanged() }
    }
    /// Takes part in renaming. Not retained.
    @objc(renameDelegate) weak var __renameDelegate: (any __UINavigationItemRenameDelegate)?
    /// The document the item stands for.
    @objc var documentProperties: UIDocumentProperties? {
        didSet { barChanged() }
    }

    /// The leading items; nil and an empty list are kept apart.
    @objc var leftBarButtonItems: [UIBarButtonItem]? {
        didSet { leadingItemsSet(); barChanged() }
    }
    /// The trailing items.
    @objc var rightBarButtonItems: [UIBarButtonItem]? {
        didSet { trailingItemsSet(); barChanged() }
    }

    /// Sets the leading items.
    @objc(setLeftBarButtonItems:animated:) func setLeftBarButtonItems(_ items: [UIBarButtonItem]?, animated: Bool) {
        leftBarButtonItems = items
    }

    /// Sets the trailing items.
    @objc(setRightBarButtonItems:animated:) func setRightBarButtonItems(_ items: [UIBarButtonItem]?, animated: Bool) {
        rightBarButtonItems = items
    }

    /// Whether the leading items go after the back button.
    @objc var leftItemsSupplementBackButton = false {
        didSet { barChanged() }
    }

    /// The first leading item; setting one makes it the only one, nil removes them all.
    @objc var leftBarButtonItem: UIBarButtonItem? {
        get { leftBarButtonItems?.first }
        set { leftBarButtonItems = newValue.map { [$0] } }
    }

    /// The first trailing item; setting one makes it the only one, nil removes them all.
    @objc var rightBarButtonItem: UIBarButtonItem? {
        get { rightBarButtonItems?.first }
        set { rightBarButtonItems = newValue.map { [$0] } }
    }

    /// Sets the leading item.
    @objc(setLeftBarButtonItem:animated:) func setLeftBarButton(_ item: UIBarButtonItem?, animated: Bool) {
        leftBarButtonItem = item
    }

    /// Sets the trailing item.
    @objc(setRightBarButtonItem:animated:) func setRightBarButton(_ item: UIBarButtonItem?, animated: Bool) {
        rightBarButtonItem = item
    }

    /// A name for the user's arrangement.
    @objc var customizationIdentifier: String?
    /// Groups at the leading side.
    @objc var leadingItemGroups: [UIBarButtonItemGroup] = [] {
        didSet { leadingGroupsSet(); barChanged() }
    }
    /// Groups in the middle.
    @objc var centerItemGroups: [UIBarButtonItemGroup] = [] {
        didSet { barChanged() }
    }
    /// Groups at the trailing side.
    @objc var trailingItemGroups: [UIBarButtonItemGroup] = [] {
        didSet { trailingGroupsSet(); barChanged() }
    }
    /// A group kept at the trailing edge.
    @objc var pinnedTrailingGroup: UIBarButtonItemGroup? {
        didSet { barChanged() }
    }
    /// Items added to the overflow button's menu, which make the button appear.
    @objc var additionalOverflowItems: UIDeferredMenuElement? {
        didSet { barChanged() }
    }

    /// Whether the title shows large.
    @objc var largeTitleDisplayMode: UINavigationItem.LargeTitleDisplayMode = .automatic {
        didSet { barChanged() }
    }
    /// What kind of screen the item is for.
    @objc var style: UINavigationItem.ItemStyle = .navigator {
        didSet { barChanged() }
    }
    /// Where the title goes.
    @available(iOS 27.2, macCatalyst 27.2, *)
    @objc var titleAlignment: UINavigationItem.TitleAlignment {
        get { UINavigationItem.TitleAlignment(rawValue: titleAlignmentValue) ?? .automatic }
        set { titleAlignmentValue = newValue.rawValue; barChanged() }
    }
    @nonobjc final var titleAlignmentValue = 0

    /// The search controller whose bar is shown.
    @objc var searchController: UISearchController? {
        didSet { barChanged() }
    }
    /// Whether the search bar hides when scrolling.
    @objc var hidesSearchBarWhenScrolling = true {
        didSet { barChanged() }
    }
    /// Where the search bar is wanted.
    @objc var preferredSearchBarPlacement: UINavigationItem.SearchBarPlacement = .automatic {
        didSet { barChanged() }
    }
    /// Where the search bar is: where the navigation bar on screen put it, and stacked until one did.
    @objc var searchBarPlacement: UINavigationItem.SearchBarPlacement {
        UINavigationItem.SearchBarPlacement(rawValue: placedSearchBar.rawValue) ?? .stacked
    }
    /// Where a navigation controller's bar put the search bar.
    @nonobjc final var placedSearchBar = NavigationSearchPlacement.stacked
    /// The bar that has the item, which follows its changes.
    @nonobjc final weak var bar: UINavigationBar?

    /// An item standing for the search bar, made once.
    @objc var searchBarPlacementBarButtonItem: UIBarButtonItem {
        if let placementItem { return placementItem }
        let item = UIBarButtonItem(barButtonSystemItem: .search, target: nil, action: nil)
        placementItem = item
        return item
    }

    /// Whether the search bar may move into a toolbar.
    @objc var searchBarPlacementAllowsToolbarIntegration = true { didSet { barChanged() } }
    /// Whether the search bar may move elsewhere.
    @objc var searchBarPlacementAllowsExternalIntegration = false

    /// The look while on top; a copy is kept.
    @objc var standardAppearance: UINavigationBarAppearance? {
        get { appearances.standard }
        set { appearances.standard = newValue?.copied(); barChanged() }
    }
    /// The look when compact.
    @objc var compactAppearance: UINavigationBarAppearance? {
        get { appearances.compact }
        set { appearances.compact = newValue?.copied(); barChanged() }
    }
    /// The look at the scroll edge.
    @objc var scrollEdgeAppearance: UINavigationBarAppearance? {
        get { appearances.scrollEdge }
        set { appearances.scrollEdge = newValue?.copied(); barChanged() }
    }
    /// The look at the scroll edge when compact.
    @objc var compactScrollEdgeAppearance: UINavigationBarAppearance? {
        get { appearances.compactScrollEdge }
        set { appearances.compactScrollEdge = newValue?.copied(); barChanged() }
    }

    @nonobjc final var appearances = NavigationItemAppearances()
}

extension UINavigationItem {
    /// Lets the bar that has the item show what it holds now.
    @nonobjc fileprivate func barChanged() { bar?.contentsChanged() }
}

/// A navigation item's appearances.
struct NavigationItemAppearances {
    var standard: UINavigationBarAppearance?
    var compact: UINavigationBarAppearance?
    var scrollEdge: UINavigationBarAppearance?
    var compactScrollEdge: UINavigationBarAppearance?
}
