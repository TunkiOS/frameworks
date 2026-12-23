#import <UIKit/UIBlurEffect.h>

NS_ASSUME_NONNULL_BEGIN

/// An effect that lets the color behind a blur show through the content view.
API_AVAILABLE(ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIVibrancyEffect : UIVisualEffect
/// Sets the blur and vibrancy styles, for the factories.
- (void)_compatSetBlurEffect:(UIBlurEffect *)blurEffect vibrancyStyle:(NSInteger)style;
@end

@interface UIVibrancyEffect (UIVibrancyEffectFactories)
/// Vibrancy for the blur, in the label style.
+ (UIVibrancyEffect *)effectForBlurEffect:(UIBlurEffect *)blurEffect NS_SWIFT_NAME(init(blurEffect:)) API_AVAILABLE(ios(8.0), macCatalyst(13.1));
@end

/// What content a vibrancy effect is for.
typedef NS_ENUM(NSInteger, UIVibrancyEffectStyle) {
    /// Primary text.
    UIVibrancyEffectStyleLabel,
    /// Secondary text.
    UIVibrancyEffectStyleSecondaryLabel,
    /// Tertiary text.
    UIVibrancyEffectStyleTertiaryLabel,
    /// The faintest text.
    UIVibrancyEffectStyleQuaternaryLabel,
    /// Filled shapes.
    UIVibrancyEffectStyleFill,
    /// Lighter filled shapes.
    UIVibrancyEffectStyleSecondaryFill,
    /// The lightest filled shapes.
    UIVibrancyEffectStyleTertiaryFill,
    /// Separator lines.
    UIVibrancyEffectStyleSeparator,
} API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos);

@interface UIVibrancyEffect (AdditionalStyles)
/// Vibrancy for the blur, in a style.
+ (UIVibrancyEffect *)effectForBlurEffect:(UIBlurEffect *)blurEffect style:(UIVibrancyEffectStyle)style NS_SWIFT_NAME(init(blurEffect:style:)) API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos);
@end

NS_ASSUME_NONNULL_END
