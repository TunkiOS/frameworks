#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Whether one of a program's Guided Access restrictions lets the user do
/// what it governs.
typedef NS_ENUM(NSInteger, UIGuidedAccessRestrictionState) {
    /// The user may.
    UIGuidedAccessRestrictionStateAllow,
    /// The user may not.
    UIGuidedAccessRestrictionStateDeny
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIAccessibility.GuidedAccessRestrictionState);

/// Accessibility features a program in Single App Mode can turn on or off.
typedef NS_OPTIONS(NSUInteger, UIGuidedAccessAccessibilityFeature) {
    /// VoiceOver.
    UIGuidedAccessAccessibilityFeatureVoiceOver = 1 << 0,
    /// Zoom.
    UIGuidedAccessAccessibilityFeatureZoom = 1 << 1,
    /// AssistiveTouch.
    UIGuidedAccessAccessibilityFeatureAssistiveTouch = 1 << 2,
    /// Inverted colors.
    UIGuidedAccessAccessibilityFeatureInvertColors = 1 << 3,
    /// A display in grays.
    UIGuidedAccessAccessibilityFeatureGrayscaleDisplay = 1 << 4,
} API_AVAILABLE(ios(12.2)) API_UNAVAILABLE(watchos, tvos);

/// The state of a restriction the program's delegate offers. No Guided
/// Access session runs here, so every restriction allows.
extern UIGuidedAccessRestrictionState UIGuidedAccessRestrictionStateForIdentifier(NSString *restrictionIdentifier) API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UIAccessibility.guidedAccessRestrictionState(forIdentifier:));

/// Turns accessibility features on or off, which only a program locked into
/// Single App Mode may do. It is not here, so the handler hears NO and a
/// permission error, later on the main queue.
extern void UIGuidedAccessConfigureAccessibilityFeatures(UIGuidedAccessAccessibilityFeature features, BOOL enabled, void (^completion)(BOOL success, NSError *_Nullable error)) API_AVAILABLE(ios(12.2)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UIAccessibility.configureForGuidedAccess(features:enabled:completionHandler:));

NS_ASSUME_NONNULL_END
