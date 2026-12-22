#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Accessibility/AXFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern BOOL AXPrefersHorizontalTextLayout(void) API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private));
__attribute__((visibility("default"))) extern const NSNotificationName AXPrefersHorizontalTextLayoutDidChangeNotification API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private));
__attribute__((visibility("default"))) extern BOOL AXAnimatedImagesEnabled(void) API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private));
__attribute__((visibility("default"))) extern const NSNotificationName AXAnimatedImagesEnabledDidChangeNotification API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private));
__attribute__((visibility("default"))) extern BOOL AXAssistiveAccessEnabled(void) API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0)) __attribute__((swift_name("getter:AccessibilitySettings.isAssistiveAccessEnabled()")));
__attribute__((visibility("default"))) extern BOOL AXPrefersNonBlinkingTextInsertionIndicator(void) API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0)) __attribute__((swift_private));
__attribute__((visibility("default"))) extern const NSNotificationName AXPrefersNonBlinkingTextInsertionIndicatorDidChangeNotification API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0)) __attribute__((swift_name("AccessibilitySettings.prefersNonBlinkingTextInsertionIndicatorDidChangeNotification")));
__attribute__((visibility("default"))) extern BOOL AXPrefersActionSliderAlternative(void) API_AVAILABLE(ios(26.1), macos(26.1), tvos(26.1), watchos(26.1), visionos(26.1)) __attribute__((swift_private));
__attribute__((visibility("default"))) extern const NSNotificationName AXPrefersActionSliderAlternativeDidChangeNotification API_AVAILABLE(ios(26.1), macos(26.1), tvos(26.1), watchos(26.1), visionos(26.1)) __attribute__((swift_name("AccessibilitySettings.prefersActionSliderAlternativeDidChangeNotification")));
__attribute__((visibility("default"))) extern BOOL AXShowBordersEnabled(void) API_AVAILABLE(ios(26.1), macos(26.1), tvos(26.1), watchos(26.1), visionos(26.1)) __attribute__((swift_private));
__attribute__((visibility("default"))) extern const NSNotificationName AXShowBordersEnabledStatusDidChangeNotification API_AVAILABLE(ios(26.1), macos(26.1), tvos(26.1), watchos(26.1), visionos(26.1)) __attribute__((swift_name("AccessibilitySettings.showBordersEnabledStatusDidChangeNotification")));
__attribute__((visibility("default"))) extern BOOL AXReduceHighlightingEffectsEnabled(void) API_AVAILABLE(ios(26.4), macos(26.4), tvos(26.4), watchos(26.4), visionos(26.4)) __attribute__((swift_name("getter:AccessibilitySettings.isReduceHighlightingEffectsEnabled()")));
__attribute__((visibility("default"))) extern const NSNotificationName AXReduceHighlightingEffectsEnabledDidChangeNotification API_AVAILABLE(ios(26.4), macos(26.4), tvos(26.4), watchos(26.4), visionos(26.4)) __attribute__((swift_name("AccessibilitySettings.reduceHighlightingEffectsEnabledDidChangeNotification")));
__attribute__((visibility("default"))) extern BOOL AXApplicationAccessibilityEnabled(void) API_AVAILABLE(anyappleos(27.0)) __attribute__((swift_name("getter:AccessibilitySettings.isApplicationAccessibilityEnabled()")));
__attribute__((visibility("default"))) extern const NSNotificationName AXApplicationAccessibilityEnabledDidChangeNotification API_AVAILABLE(anyappleos(27.0)) __attribute__((swift_name("AccessibilitySettings.applicationAccessibilityEnabledDidChangeNotification")));
enum __attribute__((enum_extensibility(open))) AXSettingsFeature : NSInteger;
typedef enum AXSettingsFeature AXSettingsFeature;

enum __attribute__((swift_name("AccessibilitySettings.Feature"))) API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0)) AXSettingsFeature : NSInteger {
    AXSettingsFeaturePersonalVoiceAllowAppsToRequestToUse = 1,
    AXSettingsFeatureAllowAppsToAddAudioToCalls API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2)),
    AXSettingsFeatureAssistiveTouch API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0)),
    AXSettingsFeatureAssistiveTouchDevices API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0)),
    AXSettingsFeatureDwellControl API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0)),
    AXSettingsFeatureCaptionStyles API_AVAILABLE(ios(26.4), macos(26.4), tvos(26.4), watchos(26.4), visionos(26.4))
};
__attribute__((visibility("default"))) extern void AXOpenSettingsFeature(AXSettingsFeature feature, void (^ _Nullable completionHandler)(NSError * _Nullable)) API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0)) __attribute__((swift_private));
__attribute__((visibility("default"))) extern Boolean AXOpenSettingsFeatureIsSupported(AXSettingsFeature feature) API_AVAILABLE(ios(26.4), macos(26.4), tvos(26.4), watchos(26.4), visionos(26.4)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
