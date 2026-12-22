#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The look of a bar from before appearance objects: the default light one,
/// or black. The translucent black style is the black one with translucency.
typedef NS_ENUM(NSInteger, UIBarStyle) {
    /// The default look.
    UIBarStyleDefault = 0,
    /// A dark look.
    UIBarStyleBlack = 1,
    /// The old name of the black style.
    UIBarStyleBlackOpaque API_DEPRECATED("Use UIBarStyleBlack instead.", ios(2.0, 13.0)) API_UNAVAILABLE(tvos, visionos) API_UNAVAILABLE(watchos) = 1,
    /// The old name of the black style with translucency.
    UIBarStyleBlackTranslucent API_DEPRECATED("Use UIBarStyleBlack and set the translucent property to YES instead.", ios(2.0, 13.0)) API_UNAVAILABLE(tvos, visionos) API_UNAVAILABLE(watchos) = 2,
} API_UNAVAILABLE(tvos, watchos);

/// Which bar size a customization applies to: the regular one or the
/// compact one (a phone in landscape), each with or without a prompt.
typedef NS_ENUM(NSInteger, UIBarMetrics) {
    /// The regular height.
    UIBarMetricsDefault,
    /// The compact height.
    UIBarMetricsCompact,
    /// The regular height with a prompt.
    UIBarMetricsDefaultPrompt = 101,
    /// The compact height with a prompt.
    UIBarMetricsCompactPrompt,
    /// The old name of the compact metrics.
    UIBarMetricsLandscapePhone API_DEPRECATED_WITH_REPLACEMENT("UIBarMetricsCompact", ios(5.0, 8.0)) API_UNAVAILABLE(visionos, watchos) = UIBarMetricsCompact,
    /// The old name of the compact metrics with a prompt.
    UIBarMetricsLandscapePhonePrompt API_DEPRECATED_WITH_REPLACEMENT("UIBarMetricsCompactPrompt", ios(7.0, 8.0)) API_UNAVAILABLE(visionos, watchos) = UIBarMetricsCompactPrompt,
} API_UNAVAILABLE(watchos);

/// Where a bar sits in its view, which decides the side its shadow and
/// background extend to.
typedef NS_ENUM(NSInteger, UIBarPosition) {
    /// Not specified; a customization for any position.
    UIBarPositionAny = 0,
    /// At the bottom of its view.
    UIBarPositionBottom = 1,
    /// At the top of its view.
    UIBarPositionTop = 2,
    /// At the top of the screen, its background reaching under the status bar.
    UIBarPositionTopAttached = 3,
} API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos);

#define UIToolbarPosition UIBarPosition
#define UIToolbarPositionAny UIBarPositionAny
#define UIToolbarPositionBottom UIBarPositionBottom
#define UIToolbarPositionTop UIBarPositionTop

/// A bar that knows where it sits.
NS_SWIFT_UI_ACTOR API_UNAVAILABLE(watchos)
@protocol UIBarPositioning <NSObject>
/// Where the bar sits.
@property (nonatomic, readonly) UIBarPosition barPosition;
@end

/// A bar's delegate that may tell the bar where it sits.
NS_SWIFT_UI_ACTOR API_UNAVAILABLE(watchos)
@protocol UIBarPositioningDelegate <NSObject>
@optional
/// The position for a bar, when the bar asks.
- (UIBarPosition)positionForBar:(id <UIBarPositioning>)bar;
@end

NS_ASSUME_NONNULL_END
