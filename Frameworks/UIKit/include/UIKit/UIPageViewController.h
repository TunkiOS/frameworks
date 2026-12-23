#import <Foundation/Foundation.h>
#import <UIKit/UIViewController.h>

@class UIGestureRecognizer, UIPageViewController;
@protocol UIPageViewControllerDelegate, UIPageViewControllerDataSource;

NS_ASSUME_NONNULL_BEGIN

/// Whether pages turn sideways or up and down.
typedef NS_ENUM(NSInteger, UIPageViewControllerNavigationOrientation) {
    /// Sideways.
    UIPageViewControllerNavigationOrientationHorizontal = 0,
    /// Up and down.
    UIPageViewControllerNavigationOrientationVertical = 1
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIPageViewController.NavigationOrientation);

/// Where the spine of curling pages is.
typedef NS_ENUM(NSInteger, UIPageViewControllerSpineLocation) {
    /// No spine: pages scroll.
    UIPageViewControllerSpineLocationNone = 0,
    /// At the leading or top edge, one page showing.
    UIPageViewControllerSpineLocationMin = 1,
    /// In the middle, two pages showing.
    UIPageViewControllerSpineLocationMid = 2,
    /// At the trailing or bottom edge, one page showing.
    UIPageViewControllerSpineLocationMax = 3
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIPageViewController.SpineLocation);

/// Which way a page change goes.
typedef NS_ENUM(NSInteger, UIPageViewControllerNavigationDirection) {
    /// To the next page.
    UIPageViewControllerNavigationDirectionForward,
    /// To the previous page.
    UIPageViewControllerNavigationDirectionReverse
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIPageViewController.NavigationDirection);

/// How pages change.
typedef NS_ENUM(NSInteger, UIPageViewControllerTransitionStyle) {
    /// Pages curl like paper.
    UIPageViewControllerTransitionStylePageCurl = 0,
    /// Pages scroll.
    UIPageViewControllerTransitionStyleScroll = 1
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIPageViewController.TransitionStyle);

/// The name of an option a page view controller is made with.
typedef NSString *UIPageViewControllerOptionsKey NS_TYPED_ENUM API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIPageViewController.OptionsKey);

/// A container that shows one or two child controllers as pages, asking its data source for the pages around
/// them as the user turns them.
API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIPageViewController : UIViewController
/// A page view controller of a style and orientation; the options give the spine location and page spacing.
- (instancetype)initWithTransitionStyle:(UIPageViewControllerTransitionStyle)style navigationOrientation:(UIPageViewControllerNavigationOrientation)navigationOrientation options:(nullable NSDictionary<UIPageViewControllerOptionsKey, id> *)options NS_DESIGNATED_INITIALIZER;
/// A page view controller read from an archive: scrolling sideways.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The object told as the user turns pages.
@property (nullable, nonatomic, weak) id <UIPageViewControllerDelegate> delegate;
/// The object asked for the pages before and after the shown ones.
@property (nullable, nonatomic, weak) id <UIPageViewControllerDataSource> dataSource;
/// How pages change.
@property (nonatomic, readonly) UIPageViewControllerTransitionStyle transitionStyle;
/// Whether pages turn sideways or up and down.
@property (nonatomic, readonly) UIPageViewControllerNavigationOrientation navigationOrientation;
/// Where the spine is: none for scrolling, the leading edge for curling unless the options say otherwise.
@property (nonatomic, readonly) UIPageViewControllerSpineLocation spineLocation;
/// Whether curling pages have content on both sides; YES with the spine in the middle.
@property (nonatomic, getter=isDoubleSided) BOOL doubleSided;
/// The recognizers that turn curling pages, a pan and a tap; none for scrolling pages.
@property (nonatomic, readonly) NSArray<__kindof UIGestureRecognizer *> *gestureRecognizers;
/// The controllers of the shown pages.
@property (nullable, nonatomic, readonly) NSArray<__kindof UIViewController *> *viewControllers;
/// Shows pages; the number must be what the style and spine need, or NSInvalidArgumentException is raised.
- (void)setViewControllers:(nullable NSArray<UIViewController *> *)viewControllers direction:(UIPageViewControllerNavigationDirection)direction animated:(BOOL)animated completion:(void (^ __nullable)(BOOL finished))completion NS_SWIFT_DISABLE_ASYNC;
@end

/// An object told as the user turns pages.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIPageViewControllerDelegate <NSObject>
@optional
/// Pages are about to be turned to.
- (void)pageViewController:(UIPageViewController *)pageViewController willTransitionToViewControllers:(NSArray<UIViewController *> *)pendingViewControllers API_AVAILABLE(ios(6.0));
/// A turn of the pages ended.
- (void)pageViewController:(UIPageViewController *)pageViewController didFinishAnimating:(BOOL)finished previousViewControllers:(NSArray<UIViewController *> *)previousViewControllers transitionCompleted:(BOOL)completed;
/// The spine location for an orientation.
- (UIPageViewControllerSpineLocation)pageViewController:(UIPageViewController *)pageViewController spineLocationForInterfaceOrientation:(UIInterfaceOrientation)orientation API_UNAVAILABLE(tvos);
/// The orientations the page view controller supports.
- (UIInterfaceOrientationMask)pageViewControllerSupportedInterfaceOrientations:(UIPageViewController *)pageViewController API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(tvos);
/// The orientation the page view controller prefers when presented.
- (UIInterfaceOrientation)pageViewControllerPreferredInterfaceOrientationForPresentation:(UIPageViewController *)pageViewController API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(tvos);
@end

/// An object that gives a page view controller the pages before and after a page.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIPageViewControllerDataSource <NSObject>
@required
/// The page before a page, or nil at the first.
- (nullable UIViewController *)pageViewController:(UIPageViewController *)pageViewController viewControllerBeforeViewController:(UIViewController *)viewController;
/// The page after a page, or nil at the last.
- (nullable UIViewController *)pageViewController:(UIPageViewController *)pageViewController viewControllerAfterViewController:(UIViewController *)viewController;
@optional
/// How many dots a page indicator shows.
- (NSInteger)presentationCountForPageViewController:(UIPageViewController *)pageViewController API_AVAILABLE(ios(6.0));
/// Which dot a page indicator marks.
- (NSInteger)presentationIndexForPageViewController:(UIPageViewController *)pageViewController API_AVAILABLE(ios(6.0));
@end

NS_ASSUME_NONNULL_END
