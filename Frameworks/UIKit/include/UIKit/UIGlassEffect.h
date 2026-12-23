#import <UIKit/UIVisualEffect.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// The kinds of glass.
typedef NS_ENUM(NSInteger, UIGlassEffectStyle) {
    /// The standard glass.
    UIGlassEffectStyleRegular,
    /// A clearer glass, for content over rich backgrounds.
    UIGlassEffectStyleClear
} API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(visionos, watchos) NS_SWIFT_NAME(UIGlassEffect.Style);

/// An effect of glass over what is behind the effect view.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(visionos, watchos)
@interface UIGlassEffect : UIVisualEffect
/// Whether the glass reacts to touches; NO at first.
@property (nonatomic, getter=isInteractive) BOOL interactive;
/// The color the glass is tinted with; nil at first.
@property (nonatomic, copy, nullable) UIColor *tintColor;
/// Sets the style, for the factory.
- (void)_compatSetGlassStyle:(UIGlassEffectStyle)style;
@end

@interface UIGlassEffect (UIGlassEffectFactories)
/// Glass of the style.
+ (UIGlassEffect *)effectWithStyle:(UIGlassEffectStyle)style NS_SWIFT_NAME(init(style:)) API_AVAILABLE(ios(26.0), macCatalyst(26.0));
@end

/// An effect that joins the glass of the effect views inside it.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(visionos, watchos)
@interface UIGlassContainerEffect : UIVisualEffect
/// How near two glass views must come to merge; 0 at first.
@property (nonatomic) CGFloat spacing;
@end

NS_ASSUME_NONNULL_END
