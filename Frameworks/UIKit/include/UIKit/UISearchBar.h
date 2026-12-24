#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIView.h>
#import <UIKit/UIControl.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/UIBarCommon.h>
#import <UIKit/UITextInputTraits.h>

@class UIColor, UIImage, UISearchBar, UITextInputAssistantItem;

NS_ASSUME_NONNULL_BEGIN

/// The icons a search bar shows.
typedef NS_ENUM(NSInteger, UISearchBarIcon) {
    /// The magnifying glass in the field.
    UISearchBarIconSearch,
    /// The button that clears the field.
    UISearchBarIconClear API_UNAVAILABLE(tvos),
    /// The bookmark button.
    UISearchBarIconBookmark API_UNAVAILABLE(tvos),
    /// The results list button.
    UISearchBarIconResultsList API_UNAVAILABLE(tvos),
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UISearchBar.Icon);

/// How a search bar is drawn.
typedef NS_ENUM(NSUInteger, UISearchBarStyle) {
    /// The system's style.
    UISearchBarStyleDefault,
    /// A background behind the field.
    UISearchBarStyleProminent,
    /// No background; only the field.
    UISearchBarStyleMinimal
} API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UISearchBar.Style);

/// Lets another object follow and control a search bar's editing and
/// buttons. Every method is optional.
NS_SWIFT_UI_ACTOR API_UNAVAILABLE(watchos)
@protocol UISearchBarDelegate <UIBarPositioningDelegate>
@optional
/// Asked before editing begins; no refuses it.
- (BOOL)searchBarShouldBeginEditing:(UISearchBar *)searchBar;
/// Called when editing began.
- (void)searchBarTextDidBeginEditing:(UISearchBar *)searchBar;
/// Asked before editing ends; no keeps it going.
- (BOOL)searchBarShouldEndEditing:(UISearchBar *)searchBar;
/// Called when editing ended.
- (void)searchBarTextDidEndEditing:(UISearchBar *)searchBar;
/// Called after the user changed the text.
- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText;
/// Asked before the user replaces text in a range; no refuses it.
- (BOOL)searchBar:(UISearchBar *)searchBar shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text API_DEPRECATED_WITH_REPLACEMENT("-searchBar:shouldChangeTextInRanges:replacementText:", ios(3.0, API_TO_BE_DEPRECATED));
/// Asked before the user replaces text in several ranges; no refuses it.
- (BOOL)searchBar:(UISearchBar *)searchBar shouldChangeTextInRanges:(NSArray<NSValue *> *)ranges replacementText:(NSString *)replacementText API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0), watchos(26.0));
/// Called when the user asked to search.
- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar;
/// Called when the user tapped the bookmark button.
- (void)searchBarBookmarkButtonClicked:(UISearchBar *)searchBar API_UNAVAILABLE(tvos);
/// Called when the user tapped the cancel button.
- (void)searchBarCancelButtonClicked:(UISearchBar *)searchBar API_UNAVAILABLE(tvos);
/// Called when the user tapped the results list button.
- (void)searchBarResultsListButtonClicked:(UISearchBar *)searchBar API_AVAILABLE(ios(3.2)) API_UNAVAILABLE(tvos);
/// Called after the user chose another scope button.
- (void)searchBar:(UISearchBar *)searchBar selectedScopeButtonIndexDidChange:(NSInteger)selectedScope API_AVAILABLE(ios(3.0));
@end

/// A bar with a search field, and optionally a prompt above it, buttons beside
/// it and a row of scope buttons below it.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos)
@interface UISearchBar : UIView <UIBarPositioning, UITextInputTraits>

/// The color of the bar's controls and of the field's text cursor; setting nil returns to the inherited tint.
@property (null_resettable, nonatomic, strong) UIColor *tintColor;
/// The search field's assistant item, which is the bar's too.
@property (nonatomic, readonly, strong) UITextInputAssistantItem *inputAssistantItem API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(tvos, watchos);

/// A search bar of the standard height.
- (instancetype)init API_UNAVAILABLE(tvos);
/// A search bar with a frame.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER API_UNAVAILABLE(tvos);
/// Reading a search bar from an archive is not written yet.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER API_UNAVAILABLE(tvos);

/// The bar's style.
@property (nonatomic) UIBarStyle barStyle API_UNAVAILABLE(tvos);
/// The delegate, which is not retained.
@property (nullable, nonatomic, weak) id<UISearchBarDelegate> delegate;
/// The text in the field; never nil when read.
@property (nullable, nonatomic, copy) NSString *text;
/// A line shown above the field.
@property (nullable, nonatomic, copy) NSString *prompt;
/// What the empty field shows.
@property (nullable, nonatomic, copy) NSString *placeholder;
/// Whether the bookmark button shows.
@property (nonatomic) BOOL showsBookmarkButton API_UNAVAILABLE(tvos);
/// Whether the cancel button shows.
@property (nonatomic) BOOL showsCancelButton API_UNAVAILABLE(tvos);
/// Whether the results list button shows.
@property (nonatomic) BOOL showsSearchResultsButton API_AVAILABLE(ios(3.2)) API_UNAVAILABLE(tvos);
/// Whether the results list button is selected.
@property (nonatomic, getter=isSearchResultsButtonSelected) BOOL searchResultsButtonSelected API_AVAILABLE(ios(3.2)) API_UNAVAILABLE(tvos);
/// Shows or hides the cancel button.
- (void)setShowsCancelButton:(BOOL)showsCancelButton animated:(BOOL)animated API_AVAILABLE(ios(3.0)) API_UNAVAILABLE(tvos);

/// The bar's background color.
@property (nullable, nonatomic, strong) UIColor *barTintColor API_AVAILABLE(ios(7.0));
/// How the bar is drawn.
@property (nonatomic) UISearchBarStyle searchBarStyle API_AVAILABLE(ios(7.0));
/// Whether the background lets some of what is behind through.
@property (nonatomic, assign, getter=isTranslucent) BOOL translucent API_AVAILABLE(ios(3.0));
/// The titles of the scope buttons, nil for none.
@property (nullable, nonatomic, copy) NSArray<NSString *> *scopeButtonTitles API_AVAILABLE(ios(3.0));
/// The selected scope button's position.
@property (nonatomic) NSInteger selectedScopeButtonIndex API_AVAILABLE(ios(3.0));
/// Whether the scope buttons show.
@property (nonatomic) BOOL showsScopeBar API_AVAILABLE(ios(3.0));
/// Shows or hides the scope buttons.
- (void)setShowsScopeBar:(BOOL)show animated:(BOOL)animate NS_SWIFT_NAME(setShowsScopeBar(_:animated:)) API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// A view shown above the keyboard while the field is edited.
@property (nullable, nonatomic, readwrite, strong) UIView *inputAccessoryView API_UNAVAILABLE(visionos);
/// Whether the user can use the bar.
@property (nonatomic, getter=isEnabled) BOOL enabled API_AVAILABLE(ios(16.4), tvos(16.4)) API_UNAVAILABLE(watchos);

/// The image drawn behind the bar.
@property (nullable, nonatomic, strong) UIImage *backgroundImage API_AVAILABLE(ios(5.0));
/// The image drawn behind the scope buttons.
@property (nullable, nonatomic, strong) UIImage *scopeBarBackgroundImage API_AVAILABLE(ios(5.0));
/// Sets the background image for a position and metrics.
- (void)setBackgroundImage:(nullable UIImage *)backgroundImage forBarPosition:(UIBarPosition)barPosition barMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(7.0));
/// The background image for a position and metrics.
- (nullable UIImage *)backgroundImageForBarPosition:(UIBarPosition)barPosition barMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(7.0));
/// Sets the image behind the field for a control state.
- (void)setSearchFieldBackgroundImage:(nullable UIImage *)backgroundImage forState:(UIControlState)state API_AVAILABLE(ios(5.0));
/// The image behind the field for a control state.
- (nullable UIImage *)searchFieldBackgroundImageForState:(UIControlState)state API_AVAILABLE(ios(5.0));
/// Sets an icon's image for a control state.
- (void)setImage:(nullable UIImage *)iconImage forSearchBarIcon:(UISearchBarIcon)icon state:(UIControlState)state API_AVAILABLE(ios(5.0));
/// An icon's image for a control state, nil for the system's.
- (nullable UIImage *)imageForSearchBarIcon:(UISearchBarIcon)icon state:(UIControlState)state API_AVAILABLE(ios(5.0));
/// Sets the image behind the scope buttons for a control state.
- (void)setScopeBarButtonBackgroundImage:(nullable UIImage *)backgroundImage forState:(UIControlState)state API_AVAILABLE(ios(5.0));
/// The image behind the scope buttons for a control state.
- (nullable UIImage *)scopeBarButtonBackgroundImageForState:(UIControlState)state API_AVAILABLE(ios(5.0));
/// Sets the divider between scope buttons in two states.
- (void)setScopeBarButtonDividerImage:(nullable UIImage *)dividerImage forLeftSegmentState:(UIControlState)leftState rightSegmentState:(UIControlState)rightState API_AVAILABLE(ios(5.0));
/// The divider between scope buttons in two states.
- (nullable UIImage *)scopeBarButtonDividerImageForLeftSegmentState:(UIControlState)leftState rightSegmentState:(UIControlState)rightState API_AVAILABLE(ios(5.0));
/// Sets the attributes of the scope buttons' titles for a control state.
- (void)setScopeBarButtonTitleTextAttributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attributes forState:(UIControlState)state API_AVAILABLE(ios(5.0));
/// The attributes of the scope buttons' titles for a control state.
- (nullable NSDictionary<NSAttributedStringKey, id> *)scopeBarButtonTitleTextAttributesForState:(UIControlState)state API_AVAILABLE(ios(5.0));
/// How far the field's background is moved.
@property (nonatomic) UIOffset searchFieldBackgroundPositionAdjustment API_AVAILABLE(ios(5.0));
/// How far the text is moved in the field.
@property (nonatomic) UIOffset searchTextPositionAdjustment API_AVAILABLE(ios(5.0));
/// Sets how far an icon is moved.
- (void)setPositionAdjustment:(UIOffset)adjustment forSearchBarIcon:(UISearchBarIcon)icon API_AVAILABLE(ios(5.0));
/// How far an icon is moved.
- (UIOffset)positionAdjustmentForSearchBarIcon:(UISearchBarIcon)icon API_AVAILABLE(ios(5.0));

@end

NS_ASSUME_NONNULL_END
