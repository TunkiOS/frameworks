#import <UIKit/UIVisualEffect.h>

NS_ASSUME_NONNULL_BEGIN

/// The looks of a blur.
typedef NS_ENUM(NSInteger, UIBlurEffectStyle) {
    /// A blur lighter than what is behind it.
    UIBlurEffectStyleExtraLight,
    /// A light blur.
    UIBlurEffectStyleLight,
    /// A dark blur.
    UIBlurEffectStyleDark,
    /// A darker blur, on tvOS only.
    UIBlurEffectStyleExtraDark API_AVAILABLE(tvos(10.0)) API_UNAVAILABLE(ios) API_UNAVAILABLE(watchos),
    /// Light or dark as the interface style is.
    UIBlurEffectStyleRegular API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos),
    /// Extra light or dark as the interface style is.
    UIBlurEffectStyleProminent API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos),
    /// The thinnest material, following the interface style.
    UIBlurEffectStyleSystemUltraThinMaterial API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos),
    /// A thin material, following the interface style.
    UIBlurEffectStyleSystemThinMaterial API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos),
    /// The standard material, following the interface style.
    UIBlurEffectStyleSystemMaterial API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos),
    /// A thick material, following the interface style.
    UIBlurEffectStyleSystemThickMaterial API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos),
    /// The material of bars, following the interface style.
    UIBlurEffectStyleSystemChromeMaterial API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos),
    /// The thinnest material, always light.
    UIBlurEffectStyleSystemUltraThinMaterialLight API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos),
    /// A thin material, always light.
    UIBlurEffectStyleSystemThinMaterialLight API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos),
    /// The standard material, always light.
    UIBlurEffectStyleSystemMaterialLight API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos),
    /// A thick material, always light.
    UIBlurEffectStyleSystemThickMaterialLight API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos),
    /// The material of bars, always light.
    UIBlurEffectStyleSystemChromeMaterialLight API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos),
    /// The thinnest material, always dark.
    UIBlurEffectStyleSystemUltraThinMaterialDark API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos),
    /// A thin material, always dark.
    UIBlurEffectStyleSystemThinMaterialDark API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos),
    /// The standard material, always dark.
    UIBlurEffectStyleSystemMaterialDark API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos),
    /// A thick material, always dark.
    UIBlurEffectStyleSystemThickMaterialDark API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos),
    /// The material of bars, always dark.
    UIBlurEffectStyleSystemChromeMaterialDark API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos)
} API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIBlurEffect.Style);

/// An effect that blurs what is behind the effect view.
API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIBlurEffect : UIVisualEffect
/// Sets the style, for the factory.
- (void)_compatSetBlurStyle:(UIBlurEffectStyle)style;
@end

@interface UIBlurEffect (UIBlurEffectFactories)
/// A blur of the style; effects of one style are equal.
+ (UIBlurEffect *)effectWithStyle:(UIBlurEffectStyle)style API_AVAILABLE(ios(8.0), macCatalyst(13.1));
@end

NS_ASSUME_NONNULL_END
