#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Accessibility/AXFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Whether text runs across where it would run down: false.
__attribute__((visibility("default"))) extern BOOL AXPrefersHorizontalTextLayout(void) API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private));
/// Posted when the setting changes, which none does.
__attribute__((visibility("default"))) extern const NSNotificationName AXPrefersHorizontalTextLayoutDidChangeNotification API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private));
/// Whether pictures move by themselves: true.
__attribute__((visibility("default"))) extern BOOL AXAnimatedImagesEnabled(void) API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private));
/// Posted when the setting changes, which none does.
__attribute__((visibility("default"))) extern const NSNotificationName AXAnimatedImagesEnabledDidChangeNotification API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private));
/// Whether the simpler interface is on: false.
__attribute__((visibility("default"))) extern BOOL AXAssistiveAccessEnabled(void) API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0)) __attribute__((swift_name("getter:AccessibilitySettings.isAssistiveAccessEnabled()")));
/// Whether the text cursor shouldn't blink: false.
__attribute__((visibility("default"))) extern BOOL AXPrefersNonBlinkingTextInsertionIndicator(void) API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0)) __attribute__((swift_private));
/// Posted when the setting changes, which none does.
__attribute__((visibility("default"))) extern const NSNotificationName AXPrefersNonBlinkingTextInsertionIndicatorDidChangeNotification API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0)) __attribute__((swift_name("AccessibilitySettings.prefersNonBlinkingTextInsertionIndicatorDidChangeNotification")));
/// Whether a button should be there in place of a slider: false.
__attribute__((visibility("default"))) extern BOOL AXPrefersActionSliderAlternative(void) API_AVAILABLE(ios(26.1), macos(26.1), tvos(26.1), watchos(26.1), visionos(26.1)) __attribute__((swift_private));
/// Posted when the setting changes, which none does.
__attribute__((visibility("default"))) extern const NSNotificationName AXPrefersActionSliderAlternativeDidChangeNotification API_AVAILABLE(ios(26.1), macos(26.1), tvos(26.1), watchos(26.1), visionos(26.1)) __attribute__((swift_name("AccessibilitySettings.prefersActionSliderAlternativeDidChangeNotification")));
/// Whether buttons have borders: false.
__attribute__((visibility("default"))) extern BOOL AXShowBordersEnabled(void) API_AVAILABLE(ios(26.1), macos(26.1), tvos(26.1), watchos(26.1), visionos(26.1)) __attribute__((swift_private));
/// Posted when the setting changes, which none does.
__attribute__((visibility("default"))) extern const NSNotificationName AXShowBordersEnabledStatusDidChangeNotification API_AVAILABLE(ios(26.1), macos(26.1), tvos(26.1), watchos(26.1), visionos(26.1)) __attribute__((swift_name("AccessibilitySettings.showBordersEnabledStatusDidChangeNotification")));
/// Whether highlights are weaker: false.
__attribute__((visibility("default"))) extern BOOL AXReduceHighlightingEffectsEnabled(void) API_AVAILABLE(ios(26.4), macos(26.4), tvos(26.4), watchos(26.4), visionos(26.4)) __attribute__((swift_name("getter:AccessibilitySettings.isReduceHighlightingEffectsEnabled()")));
/// Posted when the setting changes, which none does.
__attribute__((visibility("default"))) extern const NSNotificationName AXReduceHighlightingEffectsEnabledDidChangeNotification API_AVAILABLE(ios(26.4), macos(26.4), tvos(26.4), watchos(26.4), visionos(26.4)) __attribute__((swift_name("AccessibilitySettings.reduceHighlightingEffectsEnabledDidChangeNotification")));
/// Whether an assistive technology uses the program: false.
__attribute__((visibility("default"))) extern BOOL AXApplicationAccessibilityEnabled(void) API_AVAILABLE(anyappleos(27.0)) __attribute__((swift_name("getter:AccessibilitySettings.isApplicationAccessibilityEnabled()")));
/// Posted when the setting changes, which none does.
__attribute__((visibility("default"))) extern const NSNotificationName AXApplicationAccessibilityEnabledDidChangeNotification API_AVAILABLE(anyappleos(27.0)) __attribute__((swift_name("AccessibilitySettings.applicationAccessibilityEnabledDidChangeNotification")));
enum __attribute__((enum_extensibility(open))) AXSettingsFeature : NSInteger;
typedef enum AXSettingsFeature AXSettingsFeature;

/// A part of the system's settings.
enum __attribute__((swift_name("AccessibilitySettings.Feature"))) API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0)) AXSettingsFeature : NSInteger {
    AXSettingsFeaturePersonalVoiceAllowAppsToRequestToUse = 1,
    AXSettingsFeatureAllowAppsToAddAudioToCalls API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2), visionos(2.2)),
    AXSettingsFeatureAssistiveTouch API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0)),
    AXSettingsFeatureAssistiveTouchDevices API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0)),
    AXSettingsFeatureDwellControl API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0)),
    AXSettingsFeatureCaptionStyles API_AVAILABLE(ios(26.4), macos(26.4), tvos(26.4), watchos(26.4), visionos(26.4))
};
/// Calls the block with an error on the main queue, because there are no settings to open.
__attribute__((visibility("default"))) extern void AXOpenSettingsFeature(AXSettingsFeature feature, void (^ _Nullable completionHandler)(NSError * _Nullable)) API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0)) __attribute__((swift_private));
/// Whether a part of the settings can be opened: none can.
__attribute__((visibility("default"))) extern Boolean AXOpenSettingsFeatureIsSupported(AXSettingsFeature feature) API_AVAILABLE(ios(26.4), macos(26.4), tvos(26.4), watchos(26.4), visionos(26.4)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
