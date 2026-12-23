#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// When a bar shrinks as content scrolls.
typedef NS_ENUM(NSInteger, UIBarMinimizationBehavior) {
    /// The system decides.
    UIBarMinimizationBehaviorAutomatic = 0,
    /// The bar keeps its size.
    UIBarMinimizationBehaviorNever API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos, tvos),
    /// The bar shrinks as content scrolls down.
    UIBarMinimizationBehaviorOnScrollDown API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos, tvos),
    /// The bar shrinks as content scrolls up.
    UIBarMinimizationBehaviorOnScrollUp API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos, tvos),
} API_AVAILABLE(ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);

/// Whether a shrunken bar changes the safe area of the content.
typedef NS_ENUM(NSInteger, UIBarMinimizationSafeAreaAdjustment) {
    /// The system decides.
    UIBarMinimizationSafeAreaAdjustmentAutomatic = 0,
    /// The safe area follows the bar's size.
    UIBarMinimizationSafeAreaAdjustmentEnabled API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos, tvos),
    /// The safe area stays as for the full bar.
    UIBarMinimizationSafeAreaAdjustmentDisabled API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos, tvos),
} API_AVAILABLE(ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);

/// When a shrunken bar grows back.
typedef NS_ENUM(NSInteger, UIBarMinimizationRestorationBehavior) {
    /// The system decides.
    UIBarMinimizationRestorationBehaviorAutomatic = 0,
    /// The bar grows back when content reaches its edge.
    UIBarMinimizationRestorationBehaviorAtScrollEdge API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos, tvos),
} API_AVAILABLE(ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);

/// How a bar shrinks and grows back as content scrolls: three choices, all
/// automatic at first.
NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
API_AVAILABLE(ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos)
@interface UIBarMinimization : NSObject <NSCopying, NSSecureCoding>
/// When the bar shrinks.
@property (nonatomic, assign) UIBarMinimizationBehavior minimizationBehavior;
/// Whether the safe area follows the shrunken bar.
@property (nonatomic, assign) UIBarMinimizationSafeAreaAdjustment safeAreaAdjustment;
/// When the bar grows back.
@property (nonatomic, assign) UIBarMinimizationRestorationBehavior restorationBehavior;
@end

NS_ASSUME_NONNULL_END
