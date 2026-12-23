#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIFeedbackGenerator.h>

NS_ASSUME_NONNULL_BEGIN

/// How heavy an impact feels.
typedef NS_ENUM(NSInteger, UIImpactFeedbackStyle) {
    /// A small, light object.
    UIImpactFeedbackStyleLight,
    /// A middling object.
    UIImpactFeedbackStyleMedium,
    /// A large, heavy object.
    UIImpactFeedbackStyleHeavy,
    /// A soft, flexible object.
    UIImpactFeedbackStyleSoft API_AVAILABLE(ios(13.0)),
    /// A hard, stiff object.
    UIImpactFeedbackStyleRigid API_AVAILABLE(ios(13.0)),
} API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(visionos, tvos) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIImpactFeedbackGenerator.FeedbackStyle);

/// Feedback for objects that collide, or for something snapping into place.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(visionos, tvos) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIImpactFeedbackGenerator : UIFeedbackGenerator

/// Makes a generator of a style tied to no view.
- (instancetype)initWithStyle:(UIImpactFeedbackStyle)style API_DEPRECATED_WITH_REPLACEMENT("+feedbackGeneratorWithStyle:forView:", ios(10.0, API_TO_BE_DEPRECATED));

/// Plays an impact at full intensity.
- (void)impactOccurred;
/// Plays an impact at full intensity, at a point in the generator's view.
- (void)impactOccurredAtLocation:(CGPoint)location API_AVAILABLE(ios(17.5)) API_UNAVAILABLE(visionos) NS_SWIFT_NAME(impactOccurred(at:));
/// Plays an impact at an intensity from 0 to 1.
- (void)impactOccurredWithIntensity:(CGFloat)intensity API_AVAILABLE(ios(13.0)) NS_SWIFT_NAME(impactOccurred(intensity:));
/// Plays an impact at an intensity from 0 to 1, at a point in the
/// generator's view.
- (void)impactOccurredWithIntensity:(CGFloat)intensity atLocation:(CGPoint)location API_AVAILABLE(ios(17.5)) API_UNAVAILABLE(visionos) NS_SWIFT_NAME(impactOccurred(intensity:at:));

@end

@interface UIImpactFeedbackGenerator (UIImpactFeedbackGeneratorFactories)
/// Makes a generator of a style for a view, added to it as an interaction.
+ (instancetype)feedbackGeneratorWithStyle:(UIImpactFeedbackStyle)style forView:(UIView *)view API_AVAILABLE(ios(17.5)) API_UNAVAILABLE(visionos) NS_SWIFT_NAME(init(style:view:));
@end

NS_ASSUME_NONNULL_END
