#import <Foundation/Foundation.h>
#import <UIKit/UIBarButtonItem.h>
#import <UIKit/UIBarMinimization.h>
#import <UIKit/UIBehavioralStyle.h>
#import <UIKit/UINavigationBar.h>
#import <UIKit/UINavigationController.h>
#import <UIKit/UINavigationItem.h>
#import <UIKit/UITab.h>
#import <UIKit/UITabBar.h>
#import <UIKit/UITabBarItem.h>

NS_ASSUME_NONNULL_BEGIN

/// Which way round a bar button item goes in a bar that stands on its side.
typedef NS_ENUM(NSInteger, UIBarButtonItemAxisBehavior) {
    /// The system decides.
    UIBarButtonItemAxisBehaviorAutomatic = 0,
    /// The item is only for bars that lie flat.
    UIBarButtonItemAxisBehaviorHorizontalOnly API_AVAILABLE(ios(27.1)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos, tvos) = 1,
    /// The item goes along an upright bar where there is one.
    UIBarButtonItemAxisBehaviorVerticalPreferred API_AVAILABLE(ios(27.1)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos, tvos) = 2,
} API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIBarButtonItem.AxisBehavior);

/// What an upright bar gives up first when it is short of room.
typedef NS_ENUM(NSInteger, UIVerticalBarCompressionBehavior) {
    /// The system decides.
    UIVerticalBarCompressionBehaviorAutomatic = 0,
    /// The bar's items keep their room.
    UIVerticalBarCompressionBehaviorPrefersBarItems API_AVAILABLE(ios(27.1)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos, tvos) = 1,
    /// The tab bar keeps its room.
    UIVerticalBarCompressionBehaviorPrefersTabBar API_AVAILABLE(ios(27.1)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos, tvos) = 2,
} API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos);

/// Where a navigation controller's bars go when it is inside another container.
typedef NS_ENUM(NSInteger, UIBarContainerBehavior) {
    /// The system decides.
    UIBarContainerBehaviorAutomatic,
    /// The bars stay in the navigation controller's own view.
    UIBarContainerBehaviorLocal API_AVAILABLE(ios(27.3)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos, tvos),
} API_AVAILABLE(ios(27.3), tvos(27.3), visionos(27.3)) API_UNAVAILABLE(watchos);

/// How an item behaves in its bar, besides what it shows and does.
@interface UIBarButtonItem (UIBarBehaviors)
/// Which way round the item goes in an upright bar. No bar here stands upright; the value is kept.
@property (nonatomic, readwrite, assign) UIBarButtonItemAxisBehavior axisBehavior API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos);
/// Whether the item goes without the room around its content.
@property (nonatomic, readwrite, getter=isPaddingRemoved, setter=setPaddingRemoved:) BOOL paddingRemoved API_AVAILABLE(ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
/// Whether a drag held over the item does what a tap does; not at first.
@property (nonatomic, assign, getter=isSpringLoaded) BOOL springLoaded API_AVAILABLE(ios(11.0));
@end

/// A tab under a drag.
@interface UITab (UIBarBehaviors)
/// Whether a drag held over the tab selects it; it does at first.
@property (nonatomic, assign, getter=isSpringLoaded) BOOL springLoaded;
@end

/// A tab bar under a drag.
@interface UITabBar (UIBarBehaviors)
/// Whether drags held over the bar's items select them. Setting it sets the value of every item.
@property (nonatomic, assign, getter=isSpringLoaded) BOOL springLoaded API_AVAILABLE(ios(11.0));
@end

/// A tab bar's item under a drag.
@interface UITabBarItem (UIBarBehaviors)
/// Whether a drag held over the item selects it; not at first.
@property (nonatomic, assign, getter=isSpringLoaded) BOOL springLoaded API_AVAILABLE(ios(11.0));
@end

/// Which device's look a navigation bar has.
@interface UINavigationBar (UIBarBehaviors)
/// The style the bar has: that of an iPad.
@property (nonatomic, readonly, assign) UIBehavioralStyle behavioralStyle API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// The style the program would like; automatic at first.
@property (nonatomic, readwrite, assign) UIBehavioralStyle preferredBehavioralStyle API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
@end

/// Where a navigation controller's bars go.
@interface UINavigationController (UIBarBehaviors)
/// Whether an outer container may show the bars. None does here; the value is kept.
@property (nonatomic) UIBarContainerBehavior barContainerBehavior API_AVAILABLE(ios(27.3), tvos(27.3), visionos(27.3)) API_UNAVAILABLE(watchos);
@end

/// How the bars around a navigation item shrink.
@interface UINavigationItem (UIBarBehaviors)
/// How the navigation bar shrinks as content scrolls; three automatic choices at first.
@property (nonatomic, readwrite, copy) UIBarMinimization *navigationBarMinimization NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
/// What a popover can point at for the items behind the overflow button; nil while the bar shows no such button.
@property (nonatomic, readonly, strong, nullable) id<UIPopoverPresentationControllerSourceItem> overflowPresentationSource API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// What an upright bar gives up first. No bar here stands upright; the value is kept.
@property (nonatomic, readwrite, assign) UIVerticalBarCompressionBehavior verticalBarCompressionBehavior API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos);
@end

NS_ASSUME_NONNULL_END
