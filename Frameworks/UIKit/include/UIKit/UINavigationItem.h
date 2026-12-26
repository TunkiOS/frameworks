#import <Foundation/Foundation.h>
#import <UIKit/UIBarButtonItem.h>
#import <UIKit/UIBarAppearance.h>

@class UIView, UISearchController, UIDocumentProperties, UIDeferredMenuElement, UIAction, UIMenu, UIMenuElement;
@class UINavigationItem;

NS_ASSUME_NONNULL_BEGIN

/// Whether a navigation item's title shows large.
typedef NS_ENUM(NSInteger, UINavigationItemLargeTitleDisplayMode) {
    /// As the item before it does.
    UINavigationItemLargeTitleDisplayModeAutomatic,
    /// Always large, when the bar prefers large titles.
    UINavigationItemLargeTitleDisplayModeAlways,
    /// Never large.
    UINavigationItemLargeTitleDisplayModeNever,
    /// Large, in line with the bar's items.
    UINavigationItemLargeTitleDisplayModeInline API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(tvos, watchos),
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UINavigationItem.LargeTitleDisplayMode);

/// What the back button returning to an item shows.
typedef NS_ENUM(NSInteger, UINavigationItemBackButtonDisplayMode) {
    /// The item's title, or a generic word, or the chevron, as room allows.
    UINavigationItemBackButtonDisplayModeDefault = 0,
    /// A generic word, or the chevron.
    UINavigationItemBackButtonDisplayModeGeneric = 1,
    /// The chevron alone.
    UINavigationItemBackButtonDisplayModeMinimal = 2,
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UINavigationItem.BackButtonDisplayMode);

/// Where a navigation item's search bar goes.
typedef NS_ENUM(NSInteger, UINavigationItemSearchBarPlacement) {
    /// Where the system decides.
    UINavigationItemSearchBarPlacementAutomatic,
    /// In the bar's row.
    UINavigationItemSearchBarPlacementIntegrated API_AVAILABLE(ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos),
    /// Below the bar's row.
    UINavigationItemSearchBarPlacementStacked,
    /// In the middle of the bar's row.
    UINavigationItemSearchBarPlacementIntegratedCentered API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, watchos, visionos),
    /// As a button in the bar's row.
    UINavigationItemSearchBarPlacementIntegratedButton API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, watchos, visionos),
    /// The old name of the integrated placement.
    UINavigationItemSearchBarPlacementInline API_DEPRECATED_WITH_REPLACEMENT("UINavigationItemSearchBarPlacementIntegrated", ios(16.0, 26.0)) API_UNAVAILABLE(tvos, watchos) = UINavigationItemSearchBarPlacementIntegrated,
} API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UINavigationItem.SearchBarPlacement);

/// What kind of screen an item is for, which decides where its items go.
typedef NS_ENUM(NSInteger, UINavigationItemStyle) {
    /// A screen in a hierarchy.
    UINavigationItemStyleNavigator,
    /// A screen of a browser.
    UINavigationItemStyleBrowser,
    /// A screen of an editor of documents.
    UINavigationItemStyleEditor,
} API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UINavigationItem.ItemStyle);

/// Where an item's title is placed along the bar.
typedef NS_ENUM(NSInteger, UINavigationItemTitleAlignment) {
    /// Where the system decides.
    UINavigationItemTitleAlignmentAutomatic = 0,
    /// At the leading side.
    UINavigationItemTitleAlignmentLeading = 1,
    /// In the middle.
    UINavigationItemTitleAlignmentCenter = 2,
} API_AVAILABLE(ios(27.2), tvos(27.2), visionos(27.2)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UINavigationItem.TitleAlignment);

/// Takes part in renaming a document from its navigation item's title. Swift
/// uses the overlay's protocol of the same name in its place.
NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos)
@protocol UINavigationItemRenameDelegate <NSObject>
/// Called with the new title once renaming ends.
- (void)navigationItem:(UINavigationItem *)navigationItem didEndRenamingWithTitle:(NSString *)title;
@optional
/// Whether renaming may begin.
- (BOOL)navigationItemShouldBeginRenaming:(UINavigationItem *)navigationItem;
/// The text to start renaming from, and the part of it to select.
- (NSString *)navigationItem:(UINavigationItem *)navigationItem willBeginRenamingWithSuggestedTitle:(NSString *)title selectedRange:(inout NSRange *)selectedRange;
/// Whether renaming may end with this title.
- (BOOL)navigationItem:(UINavigationItem *)navigationItem shouldEndRenamingWithTitle:(NSString *)title;
@end

/// What a navigation bar shows while a view controller is on top: a title or
/// title view, a prompt, items at either side, the back button's settings
/// for returning here, and a search controller.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos)
@interface UINavigationItem : NSObject

/// An item with no title.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// An item with a title.
- (instancetype)initWithTitle:(NSString *)title NS_DESIGNATED_INITIALIZER;
/// Reading an item from an archive is not written yet; this stops the program.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The title.
@property (nonatomic, readwrite, copy, nullable) NSString *title;
/// The title with attributes.
@property (nonatomic, copy, nullable) NSAttributedString *attributedTitle NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, watchos) API_UNAVAILABLE(visionos);
/// A view shown in the title's place.
@property (nonatomic, readwrite, strong, nullable) UIView *titleView;
/// A line below the title.
@property (nonatomic, copy, nullable) NSString *subtitle API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, watchos) API_UNAVAILABLE(visionos);
/// The subtitle with attributes.
@property (nonatomic, copy, nullable) NSAttributedString *attributedSubtitle NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, watchos) API_UNAVAILABLE(visionos);
/// A view shown in the subtitle's place.
@property (nonatomic, copy, nullable) UIView *subtitleView API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, watchos) API_UNAVAILABLE(visionos);
/// The title shown when it is large, nil for the title.
@property (nonatomic, copy, nullable) NSString *largeTitle API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, watchos) API_UNAVAILABLE(visionos);
/// The subtitle shown under a large title.
@property (nonatomic, copy, nullable) NSString *largeSubtitle API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, watchos) API_UNAVAILABLE(visionos);
/// The large subtitle with attributes.
@property (nonatomic, copy, nullable) NSAttributedString *largeAttributedSubtitle NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, watchos) API_UNAVAILABLE(visionos);
/// A view shown in the large subtitle's place.
@property (nonatomic, strong, nullable) UIView *largeSubtitleView API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, watchos) API_UNAVAILABLE(visionos);
/// A line of text above the bar's row.
@property (nonatomic, readwrite, copy, nullable) NSString *prompt API_UNAVAILABLE(tvos);
/// The item the back button shows when this item is the one returned to.
@property (nonatomic, readwrite, strong, nullable) UIBarButtonItem *backBarButtonItem API_UNAVAILABLE(tvos);
/// The back button's title when this item is the one returned to.
@property (nonatomic, readwrite, copy, nullable) NSString *backButtonTitle API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos);
/// Whether the back button is hidden while this item is on top.
@property (nonatomic, readwrite, assign) BOOL hidesBackButton API_UNAVAILABLE(tvos);
/// Hides or shows the back button; nothing animates.
- (void)setHidesBackButton:(BOOL)hidesBackButton animated:(BOOL)animated API_UNAVAILABLE(tvos);
/// What the back button returning here shows.
@property (nonatomic, readwrite, assign) UINavigationItemBackButtonDisplayMode backButtonDisplayMode API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos);
/// An action the back button performs in place of popping.
@property (nonatomic, readwrite, copy, nullable) UIAction *backAction API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// Gives the menu shown from the title.
@property (nonatomic, readwrite, copy, nullable) UIMenu *_Nullable (^titleMenuProvider)(NSArray<UIMenuElement *> *suggestedActions) API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// Takes part in renaming from the title. Not retained. Swift uses the
/// overlay's property of the same name in its place.
@property (nonatomic, readwrite, weak) id<UINavigationItemRenameDelegate> renameDelegate NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// The document the item stands for.
@property (nonatomic, readwrite, strong, nullable) UIDocumentProperties *documentProperties API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);

/// The items at the leading side; nil and an empty list are kept apart.
@property (nonatomic, readwrite, copy, nullable) NSArray<UIBarButtonItem *> *leftBarButtonItems API_AVAILABLE(ios(5.0));
/// The items at the trailing side, from the edge inwards.
@property (nonatomic, readwrite, copy, nullable) NSArray<UIBarButtonItem *> *rightBarButtonItems API_AVAILABLE(ios(5.0));
/// Sets the leading items; nothing animates.
- (void)setLeftBarButtonItems:(nullable NSArray<UIBarButtonItem *> *)items animated:(BOOL)animated API_AVAILABLE(ios(5.0));
/// Sets the trailing items; nothing animates.
- (void)setRightBarButtonItems:(nullable NSArray<UIBarButtonItem *> *)items animated:(BOOL)animated API_AVAILABLE(ios(5.0));
/// Whether the leading items go after the back button rather than in its place.
@property (nonatomic, readwrite, assign) BOOL leftItemsSupplementBackButton API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(tvos);
/// The first leading item; setting it makes it the only one.
@property (nonatomic, readwrite, strong, nullable) UIBarButtonItem *leftBarButtonItem;
/// The first trailing item; setting it makes it the only one.
@property (nonatomic, readwrite, strong, nullable) UIBarButtonItem *rightBarButtonItem;
/// Sets the leading item; nothing animates.
- (void)setLeftBarButtonItem:(nullable UIBarButtonItem *)item animated:(BOOL)animated;
/// Sets the trailing item; nothing animates.
- (void)setRightBarButtonItem:(nullable UIBarButtonItem *)item animated:(BOOL)animated;

/// A name under which the user's arrangement of the groups is kept.
@property (nonatomic, readwrite, copy, nullable) NSString *customizationIdentifier API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// Groups at the leading side, kept apart from the leading items.
@property (nonatomic, readwrite, copy) NSArray<UIBarButtonItemGroup *> *leadingItemGroups API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// Groups in the middle, for editor and browser items.
@property (nonatomic, readwrite, copy) NSArray<UIBarButtonItemGroup *> *centerItemGroups API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// Groups at the trailing side, kept apart from the trailing items.
@property (nonatomic, readwrite, copy) NSArray<UIBarButtonItemGroup *> *trailingItemGroups API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// A group kept at the trailing edge, past the overflow.
@property (nonatomic, readwrite, strong, nullable) UIBarButtonItemGroup *pinnedTrailingGroup API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// Items added to the overflow menu.
@property (nonatomic, readwrite, strong, nullable) UIDeferredMenuElement *additionalOverflowItems API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);

/// Whether the title shows large.
@property (nonatomic, readwrite, assign) UINavigationItemLargeTitleDisplayMode largeTitleDisplayMode API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos);
/// What kind of screen the item is for.
@property (nonatomic, readwrite, assign) UINavigationItemStyle style API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// Where the title is placed.
@property (nonatomic, readwrite, assign) UINavigationItemTitleAlignment titleAlignment API_AVAILABLE(ios(27.2)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(tvos, watchos);

/// The search controller whose bar the navigation bar shows.
@property (nonatomic, readwrite, strong, nullable) UISearchController *searchController API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos);
/// Whether the search bar hides as the content scrolls; it does at first.
@property (nonatomic, readwrite, assign) BOOL hidesSearchBarWhenScrolling API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos);
/// Where the search bar is wanted.
@property (nonatomic, readwrite, assign) UINavigationItemSearchBarPlacement preferredSearchBarPlacement API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// Where the search bar is in its navigation bar; below the row (stacked) until
/// one placed it.
@property (nonatomic, readonly, assign) UINavigationItemSearchBarPlacement searchBarPlacement API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// An item that stands for the search bar elsewhere, made on first use.
@property (nonatomic, readonly, strong) UIBarButtonItem *searchBarPlacementBarButtonItem API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, watchos, visionos);
/// Whether the search bar may move into a toolbar; it may at first.
@property (nonatomic) BOOL searchBarPlacementAllowsToolbarIntegration API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, watchos, visionos);
/// Whether the search bar may move elsewhere outside the bar.
@property (nonatomic) BOOL searchBarPlacementAllowsExternalIntegration API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, watchos, visionos);

/// The bar's look while this item is on top, over the bar's own; kept as a copy.
@property (nonatomic, readwrite, copy, nullable) UINavigationBarAppearance *standardAppearance API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);
/// The look in a compact bar.
@property (nonatomic, readwrite, copy, nullable) UINavigationBarAppearance *compactAppearance API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The look at the scroll edge.
@property (nonatomic, readwrite, copy, nullable) UINavigationBarAppearance *scrollEdgeAppearance API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The look at the scroll edge in a compact bar.
@property (nonatomic, readwrite, copy, nullable) UINavigationBarAppearance *compactScrollEdgeAppearance API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos);

@end

NS_ASSUME_NONNULL_END
