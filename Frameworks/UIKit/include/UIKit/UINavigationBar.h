#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIView.h>
#import <UIKit/UIBarCommon.h>
#import <UIKit/UINavigationItem.h>
#import <UIKit/UIBarAppearance.h>

@class UIColor, UIImage, UINavigationBar;

NS_ASSUME_NONNULL_BEGIN

/// The section of a Mac window's toolbar a navigation bar's items go to.
typedef NS_ENUM(NSInteger, UINavigationBarNSToolbarSection) {
    /// None; the items stay in the bar.
    UINavigationBarNSToolbarSectionNone,
    /// Over the sidebar.
    UINavigationBarNSToolbarSectionSidebar,
    /// Over the supplementary column.
    UINavigationBarNSToolbarSectionSupplementary,
    /// Over the content.
    UINavigationBarNSToolbarSectionContent,
} API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UINavigationBar.NSToolbarSection);

/// Approves and hears about a navigation bar's pushes and pops.
NS_SWIFT_UI_ACTOR API_UNAVAILABLE(watchos)
@protocol UINavigationBarDelegate <UIBarPositioningDelegate>
@optional
/// Whether an item may be pushed.
- (BOOL)navigationBar:(UINavigationBar *)navigationBar shouldPushItem:(UINavigationItem *)item;
/// Called once an item is pushed.
- (void)navigationBar:(UINavigationBar *)navigationBar didPushItem:(UINavigationItem *)item;
/// Whether the top item may be popped.
- (BOOL)navigationBar:(UINavigationBar *)navigationBar shouldPopItem:(UINavigationItem *)item;
/// Called once an item is popped.
- (void)navigationBar:(UINavigationBar *)navigationBar didPopItem:(UINavigationItem *)item;
/// The toolbar section the bar's items go to.
- (UINavigationBarNSToolbarSection)navigationBarNSToolbarSection:(UINavigationBar *)navigationBar API_UNAVAILABLE(watchos);
@end

/// A bar at the top of a screen showing a stack of navigation items: the
/// top item's title and buttons, and a back button for the item below it.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos)
@interface UINavigationBar : UIView <UIBarPositioning>
/// A bar with no frame.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// A bar at a frame.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// Reading a bar from an archive is not written yet; this stops the program.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The look from before appearance objects.
@property (nonatomic, assign) UIBarStyle barStyle API_UNAVAILABLE(tvos);
/// Approves pushes and pops. Not retained.
@property (nullable, nonatomic, weak) id<UINavigationBarDelegate> delegate;
/// Whether the background lets content show through; it does at first.
@property (nonatomic, assign, getter=isTranslucent) BOOL translucent API_AVAILABLE(ios(3.0));

/// Puts an item on top, if the delegate agrees; an item already in the bar
/// raises an exception.
- (void)pushNavigationItem:(UINavigationItem *)item animated:(BOOL)animated NS_SWIFT_NAME(pushItem(_:animated:));
/// Takes the top item off, if the delegate agrees, and returns it.
- (nullable UINavigationItem *)popNavigationItemAnimated:(BOOL)animated NS_SWIFT_NAME(popItem(animated:));
/// The item on top.
@property (nullable, nonatomic, readonly, strong) UINavigationItem *topItem;
/// The item under the top one, which the back button returns to.
@property (nullable, nonatomic, readonly, strong) UINavigationItem *backItem;
/// The items, bottom first; an empty list at first.
@property (nullable, nonatomic, copy) NSArray<UINavigationItem *> *items;
/// Replaces the items without asking the delegate; nothing animates.
- (void)setItems:(nullable NSArray<UINavigationItem *> *)items animated:(BOOL)animated;

/// Whether titles show large where items allow.
@property (nonatomic, readwrite, assign) BOOL prefersLargeTitles API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos);
/// The toolbar section the delegate gives, none without one.
@property (nonatomic, readonly, assign) UINavigationBarNSToolbarSection currentNSToolbarSection API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);

/// The tint of the items.
@property (null_resettable, nonatomic, strong) UIColor *tintColor;
/// The background's tint, from before appearance objects.
@property (nullable, nonatomic, strong) UIColor *barTintColor API_AVAILABLE(ios(7.0));
/// Sets a background image for a position and metrics.
- (void)setBackgroundImage:(nullable UIImage *)backgroundImage forBarPosition:(UIBarPosition)barPosition barMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(7.0));
/// The background image set for exactly this position and metrics.
- (nullable UIImage *)backgroundImageForBarPosition:(UIBarPosition)barPosition barMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(7.0));
/// Sets a background image for any position.
- (void)setBackgroundImage:(nullable UIImage *)backgroundImage forBarMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0));
/// The background image for any position.
- (nullable UIImage *)backgroundImageForBarMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0));
/// The shadow image, from before appearance objects.
@property (nullable, nonatomic, strong) UIImage *shadowImage API_AVAILABLE(ios(6.0));
/// The title's attributes, from before appearance objects.
@property (nullable, nonatomic, copy) NSDictionary<NSAttributedStringKey, id> *titleTextAttributes API_AVAILABLE(ios(5.0));
/// The large title's attributes, from before appearance objects.
@property (nullable, nonatomic, copy) NSDictionary<NSAttributedStringKey, id> *largeTitleTextAttributes API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos);
/// Moves the title up or down for some metrics.
- (void)setTitleVerticalPositionAdjustment:(CGFloat)adjustment forBarMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0));
/// The title's vertical adjustment for the metrics; zero if none was set.
- (CGFloat)titleVerticalPositionAdjustmentForBarMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0));
/// The back chevron, from before appearance objects.
@property (nullable, nonatomic, strong) UIImage *backIndicatorImage API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(tvos);
/// The back chevron's mask, from before appearance objects.
@property (nullable, nonatomic, strong) UIImage *backIndicatorTransitionMaskImage API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(tvos);

/// The bar's look; kept as a copy.
@property (nonatomic, readwrite, copy) UINavigationBarAppearance *standardAppearance API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);
/// The look when compact; nil for the standard one.
@property (nonatomic, readwrite, copy, nullable) UINavigationBarAppearance *compactAppearance API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The look at the scroll edge; nil for the standard one with a transparent background.
@property (nonatomic, readwrite, copy, nullable) UINavigationBarAppearance *scrollEdgeAppearance API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The look at the scroll edge when compact; nil for the scroll edge one.
@property (nonatomic, readwrite, copy, nullable) UINavigationBarAppearance *compactScrollEdgeAppearance API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos);

/// Code that stands in for the user tapping the back button: pops the top
/// item if the delegate agrees, or performs the back item's back action.
/// Returns whether something happened.
- (BOOL)_compatTapBackButton;

@end

NS_ASSUME_NONNULL_END
