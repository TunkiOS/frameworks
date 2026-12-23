#import <Foundation/Foundation.h>
#import <UIKit/UIViewController.h>
#import <UIKit/UINavigationItem.h>
#import <UIKit/UISearchBar.h>

@class UISearchController;
@protocol UISearchSuggestion;

NS_ASSUME_NONNULL_BEGIN

/// When a search controller shows its search bar's scope buttons.
typedef NS_ENUM(NSInteger, UISearchControllerScopeBarActivation) {
    /// The system decides.
    UISearchControllerScopeBarActivationAutomatic,
    /// Only when the program shows them.
    UISearchControllerScopeBarActivationManual,
    /// Once the user types.
    UISearchControllerScopeBarActivationOnTextEntry,
    /// As soon as the search starts.
    UISearchControllerScopeBarActivationOnSearchActivation,
} API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UISearchController.ScopeBarActivation);

/// Lets another object follow a search controller as it is presented and
/// dismissed. Every method is optional.
NS_SWIFT_UI_ACTOR API_UNAVAILABLE(watchos)
@protocol UISearchControllerDelegate <NSObject>
@optional
/// Called before the search controller is presented.
- (void)willPresentSearchController:(UISearchController *)searchController NS_SWIFT_NAME(willPresentSearchController(_:));
/// Called after the search controller was presented.
- (void)didPresentSearchController:(UISearchController *)searchController NS_SWIFT_NAME(didPresentSearchController(_:));
/// Called before the search controller is dismissed.
- (void)willDismissSearchController:(UISearchController *)searchController NS_SWIFT_NAME(willDismissSearchController(_:));
/// Called after the search controller was dismissed.
- (void)didDismissSearchController:(UISearchController *)searchController NS_SWIFT_NAME(didDismissSearchController(_:));
/// Presents the search controller in the delegate's own way.
- (void)presentSearchController:(UISearchController *)searchController NS_SWIFT_NAME(presentSearchController(_:));
/// Called before the search bar moves to another placement.
- (void)searchController:(UISearchController *)searchController willChangeToSearchBarPlacement:(UINavigationItemSearchBarPlacement)newPlacement NS_SWIFT_NAME(searchController(_:willChangeTo:)) API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// Called after the search bar moved to another placement.
- (void)searchController:(UISearchController *)searchController didChangeFromSearchBarPlacement:(UINavigationItemSearchBarPlacement)previousPlacement NS_SWIFT_NAME(searchController(_:didChangeFrom:)) API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
@end

/// The object a search controller tells when what is searched for changes.
NS_SWIFT_UI_ACTOR API_UNAVAILABLE(watchos)
@protocol UISearchResultsUpdating <NSObject>
@required
/// Called when the search bar's text or scope changed, or the search started or ended.
- (void)updateSearchResultsForSearchController:(UISearchController *)searchController;
@optional
/// Called when the user chose a search suggestion.
- (void)updateSearchResultsForSearchController:(UISearchController *)searchController selectingSearchSuggestion:(id<UISearchSuggestion>)searchSuggestion NS_SWIFT_NAME(updateSearchResults(for:selecting:)) API_AVAILABLE(tvos(14.0), ios(16.0)) API_UNAVAILABLE(watchos);
@end

/// A controller that owns a search bar and tells an updater what to show as
/// the user searches.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos)
@interface UISearchController : UIViewController

/// A search controller showing its results in a controller, or in the
/// presenting controller when nil.
- (instancetype)initWithSearchResultsController:(nullable UIViewController *)searchResultsController NS_DESIGNATED_INITIALIZER;
/// A search controller with no results controller.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// A search controller with no results controller; the nib is not read.
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_DESIGNATED_INITIALIZER;
/// Reading a search controller from an archive is not written yet.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The object told about changes, which is not retained.
@property (nullable, nonatomic, weak) id<UISearchResultsUpdating> searchResultsUpdater;
/// Whether the search is in progress.
@property (nonatomic, assign, getter=isActive) BOOL active;
/// The delegate, which is not retained.
@property (nullable, nonatomic, weak) id<UISearchControllerDelegate> delegate;
/// The old name of the obscuring property.
@property (nonatomic, assign) BOOL dimsBackgroundDuringPresentation API_DEPRECATED_WITH_REPLACEMENT("obscuresBackgroundDuringPresentation", ios(8.0, 12.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// Whether what is behind is dimmed during the search.
@property (nonatomic, assign) BOOL obscuresBackgroundDuringPresentation API_AVAILABLE(ios(9.1));
/// Whether the navigation bar hides during the search.
@property (nonatomic, assign) BOOL hidesNavigationBarDuringPresentation;
/// The controller showing the results, if any.
@property (nullable, nonatomic, strong, readonly) UIViewController *searchResultsController;
/// The search bar, made on first use.
@property (nonatomic, strong, readonly) UISearchBar *searchBar;
/// Where the search bar sits in a navigation bar.
@property (nonatomic, readonly) UINavigationItemSearchBarPlacement searchBarPlacement API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether the results controller shows by itself once there is text.
@property (nonatomic) BOOL automaticallyShowsSearchResultsController API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos);
/// Whether the results controller shows.
@property (nonatomic) BOOL showsSearchResultsController API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos);
/// Whether the cancel button shows by itself during the search.
@property (nonatomic) BOOL automaticallyShowsCancelButton API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// Whether the scope buttons show by itself during the search.
@property (nonatomic) BOOL automaticallyShowsScopeBar API_AVAILABLE(tvos(13.0)) API_DEPRECATED("Use scopeBarActivation instead", ios(13.0, API_TO_BE_DEPRECATED), visionos(1.0, API_TO_BE_DEPRECATED)) API_UNAVAILABLE(watchos);
/// When the scope buttons show.
@property (nonatomic) UISearchControllerScopeBarActivation scopeBarActivation API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// The suggestions offered under the search bar.
@property (nonatomic, copy, nullable) NSArray<id<UISearchSuggestion>> *searchSuggestions API_AVAILABLE(tvos(14.0), ios(16.0)) API_UNAVAILABLE(watchos);
/// Whether suggestions are left out when the search bar is stacked.
@property (nonatomic) BOOL ignoresSearchSuggestionsForSearchBarPlacementStacked API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);

@end

@protocol UIViewControllerContextTransitioning;

/// The search controller as the animator of its own presentation.
@interface UISearchController (UIKitSearchTransition)
/// How long its own transition takes: no time.
- (NSTimeInterval)transitionDuration:(nullable id<UIViewControllerContextTransitioning>)transitionContext;
/// Puts the destination's view in place at once and ends the transition.
- (void)animateTransition:(id<UIViewControllerContextTransitioning>)transitionContext;
@end

NS_ASSUME_NONNULL_END
