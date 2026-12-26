#import <Foundation/Foundation.h>
#import <UIKit/UIView.h>
#import <UIKit/UIBarItem.h>
#import <UIKit/UIViewController.h>
#import <UIKit/UIPresentationController.h>

NS_ASSUME_NONNULL_BEGIN

@class UITraitCollection;

/// Marks a property's setter as one an appearance proxy may record.
#define UI_APPEARANCE_SELECTOR __attribute__((annotate("ui_appearance_selector")))

/// An object that appearance proxies can name as the container of the
/// objects they style.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIAppearanceContainer <NSObject> @end

/// A class whose instances take values recorded on its appearance proxies.
/// A proxy keeps the setters sent to it and sends them again to each
/// instance that matches, when a view enters a window, except for the
/// properties the program set on that instance itself.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIAppearance <NSObject>
/// The proxy for every instance of the class and its subclasses; the same
/// object each time.
+ (instancetype)appearance;
/// The proxy for instances inside containers of the given classes, listed
/// from the innermost out and ended by nil.
+ (instancetype)appearanceWhenContainedIn:(nullable Class <UIAppearanceContainer>)ContainerClass, ... NS_REQUIRES_NIL_TERMINATION API_DEPRECATED_WITH_REPLACEMENT("appearanceWhenContainedInInstancesOfClasses:", ios(5.0, 9.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// The proxy for instances inside containers of the given classes, listed
/// from the innermost out.
+ (instancetype)appearanceWhenContainedInInstancesOfClasses:(NSArray<Class <UIAppearanceContainer>> *)containerTypes NS_SWIFT_NAME(appearance(whenContainedInInstancesOf:)) API_AVAILABLE(ios(9.0));
/// The proxy for instances whose traits include the given ones.
+ (instancetype)appearanceForTraitCollection:(UITraitCollection *)trait NS_SWIFT_NAME(appearance(for:)) API_AVAILABLE(ios(8.0));
/// The proxy for instances with the traits, inside containers listed from
/// the innermost out and ended by nil.
+ (instancetype)appearanceForTraitCollection:(UITraitCollection *)trait whenContainedIn:(nullable Class <UIAppearanceContainer>)ContainerClass, ... NS_REQUIRES_NIL_TERMINATION API_DEPRECATED_WITH_REPLACEMENT("appearanceForTraitCollection:whenContainedInInstancesOfClasses:", ios(8.0, 9.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// The proxy for instances with the traits, inside containers listed from
/// the innermost out.
+ (instancetype)appearanceForTraitCollection:(UITraitCollection *)trait whenContainedInInstancesOfClasses:(NSArray<Class <UIAppearanceContainer>> *)containerTypes NS_SWIFT_NAME(appearance(for:whenContainedInInstancesOf:)) API_AVAILABLE(ios(9.0));
@end

/// Views take appearances and contain other views.
@interface UIView (UIAppearanceAdoption) <UIAppearance, UIAppearanceContainer>
@end

/// Bar items take appearances when the bar that shows them enters a window.
@interface UIBarItem (UIAppearanceAdoption) <UIAppearance>
@end

/// View controllers contain the views they show.
@interface UIViewController (UIAppearanceAdoption) <UIAppearanceContainer>
@end

/// Presentation controllers contain the views they present.
@interface UIPresentationController (UIAppearanceAdoption) <UIAppearanceContainer>
@end

/// Sends an object the values its matching appearance proxies recorded,
/// leaving out properties the program set on it; for a bar, its items get
/// theirs too. Views get them as they enter a window. For the framework's
/// own use.
@interface NSObject (UIAppearanceApplication)
- (void)_compatApplyAppearance;
@end

/// Styles the items a bar in a window was given since it was styled last,
/// leaving alone those it had. For the framework's own use.
@interface UIView (UIAppearanceApplication)
- (void)_compatStyleBarItems;
@end

NS_ASSUME_NONNULL_END
