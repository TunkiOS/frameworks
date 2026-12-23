#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIImage, UIColor, UIView;

/// How big a calendar day's decoration is.
typedef NS_ENUM(NSInteger, UICalendarViewDecorationSize) {
    /// A small mark.
    UICalendarViewDecorationSizeSmall   = 0,
    /// A medium mark.
    UICalendarViewDecorationSizeMedium  = 1,
    /// A large mark.
    UICalendarViewDecorationSizeLarge   = 2,
} API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_NAME(UICalendarView.DecorationSize);

/// A mark drawn under a day of a calendar view: a dot, an image, or a view of the app's own.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UICalendarView.Decoration)
@interface UICalendarViewDecoration : NSObject

/// A medium dot in the default color.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// An image, or a dot when there is none, in a color and size.
- (instancetype)initWithImage:(nullable UIImage *)image color:(nullable UIColor *)color size:(UICalendarViewDecorationSize)size NS_DESIGNATED_INITIALIZER NS_REFINED_FOR_SWIFT;
/// A view made by a block when the day is shown.
- (instancetype)initWithCustomViewProvider:(UIView *(^)(void))customViewProvider NS_DESIGNATED_INITIALIZER NS_REFINED_FOR_SWIFT;

@end

@interface UICalendarViewDecoration (UICalendarViewDecorationFactories)
/// A dot in a color and size.
+ (instancetype)decorationWithColor:(nullable UIColor *)color size:(UICalendarViewDecorationSize)size NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(16.0), macCatalyst(16.0));
/// An image in the default color, medium.
+ (instancetype)decorationWithImage:(nullable UIImage *)image NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(16.0), macCatalyst(16.0));
/// An image in a color and size.
+ (instancetype)decorationWithImage:(nullable UIImage *)image color:(nullable UIColor *)color size:(UICalendarViewDecorationSize)size NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(16.0), macCatalyst(16.0));
/// A view made by a block when the day is shown.
+ (instancetype)decorationWithCustomViewProvider:(UIView *(^)(void))customViewProvider NS_SWIFT_NAME(customView(_:)) API_AVAILABLE(ios(16.0), macCatalyst(16.0));
@end

NS_ASSUME_NONNULL_END
