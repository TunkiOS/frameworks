#pragma once
#include <os/availability.h>
#include <MediaAccessibility/MADefinitions.h>
#include <AvailabilityMacros.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreFoundation/CFBase.h>
#include <CoreText/CoreText.h>
#include <CoreGraphics/CoreGraphics.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kMACaptionAppearanceSettingsChangedNotification;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) MACaptionAppearanceDomain : CFIndex;
typedef enum MACaptionAppearanceDomain MACaptionAppearanceDomain;

enum API_AVAILABLE(macos(10.9)) MACaptionAppearanceDomain : CFIndex {
    kMACaptionAppearanceDomainDefault = 0,
    kMACaptionAppearanceDomainUser = 1,
    kMACaptionAppearanceDomainVideoConferencing API_AVAILABLE(macos(27.0), ios(27.0)) = 2
};
#else
typedef CFIndex MACaptionAppearanceDomain;

enum API_AVAILABLE(macos(10.9)) {
    kMACaptionAppearanceDomainDefault = 0,
    kMACaptionAppearanceDomainUser = 1,
    kMACaptionAppearanceDomainVideoConferencing API_AVAILABLE(macos(27.0), ios(27.0)) = 2
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) MACaptionAppearanceDisplayType : CFIndex;
typedef enum MACaptionAppearanceDisplayType MACaptionAppearanceDisplayType;

enum API_AVAILABLE(macos(10.9)) MACaptionAppearanceDisplayType : CFIndex {
    kMACaptionAppearanceDisplayTypeForcedOnly = 0,
    kMACaptionAppearanceDisplayTypeAutomatic = 1,
    kMACaptionAppearanceDisplayTypeAlwaysOn = 2
};
#else
typedef CFIndex MACaptionAppearanceDisplayType;

enum API_AVAILABLE(macos(10.9)) {
    kMACaptionAppearanceDisplayTypeForcedOnly = 0,
    kMACaptionAppearanceDisplayTypeAutomatic = 1,
    kMACaptionAppearanceDisplayTypeAlwaysOn = 2
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) MACaptionAppearanceBehavior : CFIndex;
typedef enum MACaptionAppearanceBehavior MACaptionAppearanceBehavior;

enum API_AVAILABLE(macos(10.9)) MACaptionAppearanceBehavior : CFIndex {
    kMACaptionAppearanceBehaviorUseValue = 0,
    kMACaptionAppearanceBehaviorUseContentIfAvailable = 1
};
#else
typedef CFIndex MACaptionAppearanceBehavior;

enum API_AVAILABLE(macos(10.9)) {
    kMACaptionAppearanceBehaviorUseValue = 0,
    kMACaptionAppearanceBehaviorUseContentIfAvailable = 1
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) MACaptionAppearanceFontStyle : CFIndex;
typedef enum MACaptionAppearanceFontStyle MACaptionAppearanceFontStyle;

enum API_AVAILABLE(macos(10.9)) MACaptionAppearanceFontStyle : CFIndex {
    kMACaptionAppearanceFontStyleDefault = 0,
    kMACaptionAppearanceFontStyleMonospacedWithSerif = 1,
    kMACaptionAppearanceFontStyleProportionalWithSerif = 2,
    kMACaptionAppearanceFontStyleMonospacedWithoutSerif = 3,
    kMACaptionAppearanceFontStyleProportionalWithoutSerif = 4,
    kMACaptionAppearanceFontStyleCasual = 5,
    kMACaptionAppearanceFontStyleCursive = 6,
    kMACaptionAppearanceFontStyleSmallCapital = 7
};
#else
typedef CFIndex MACaptionAppearanceFontStyle;

enum API_AVAILABLE(macos(10.9)) {
    kMACaptionAppearanceFontStyleDefault = 0,
    kMACaptionAppearanceFontStyleMonospacedWithSerif = 1,
    kMACaptionAppearanceFontStyleProportionalWithSerif = 2,
    kMACaptionAppearanceFontStyleMonospacedWithoutSerif = 3,
    kMACaptionAppearanceFontStyleProportionalWithoutSerif = 4,
    kMACaptionAppearanceFontStyleCasual = 5,
    kMACaptionAppearanceFontStyleCursive = 6,
    kMACaptionAppearanceFontStyleSmallCapital = 7
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) MACaptionAppearanceTextEdgeStyle : CFIndex;
typedef enum MACaptionAppearanceTextEdgeStyle MACaptionAppearanceTextEdgeStyle;

enum API_AVAILABLE(macos(10.9)) MACaptionAppearanceTextEdgeStyle : CFIndex {
    kMACaptionAppearanceTextEdgeStyleUndefined = 0,
    kMACaptionAppearanceTextEdgeStyleNone = 1,
    kMACaptionAppearanceTextEdgeStyleRaised = 2,
    kMACaptionAppearanceTextEdgeStyleDepressed = 3,
    kMACaptionAppearanceTextEdgeStyleUniform = 4,
    kMACaptionAppearanceTextEdgeStyleDropShadow = 5
};
#else
typedef CFIndex MACaptionAppearanceTextEdgeStyle;

enum API_AVAILABLE(macos(10.9)) {
    kMACaptionAppearanceTextEdgeStyleUndefined = 0,
    kMACaptionAppearanceTextEdgeStyleNone = 1,
    kMACaptionAppearanceTextEdgeStyleRaised = 2,
    kMACaptionAppearanceTextEdgeStyleDepressed = 3,
    kMACaptionAppearanceTextEdgeStyleUniform = 4,
    kMACaptionAppearanceTextEdgeStyleDropShadow = 5
};
#endif
__attribute__((visibility("default"))) extern const CFStringRef MAMediaCharacteristicDescribesMusicAndSoundForAccessibility API_AVAILABLE(macos(10.9));
__attribute__((visibility("default"))) extern const CFStringRef MAMediaCharacteristicTranscribesSpokenDialogForAccessibility API_AVAILABLE(macos(10.9));
void MACaptionAppearanceDidDisplayCaptions(CFArrayRef _Nonnull strings);
__attribute__((visibility("default"))) extern bool MACaptionAppearanceAddSelectedLanguage(MACaptionAppearanceDomain domain, CFStringRef _Nonnull language) API_AVAILABLE(macos(10.9));
__attribute__((visibility("default"))) extern CFArrayRef _Nonnull MACaptionAppearanceCopySelectedLanguages(MACaptionAppearanceDomain domain) API_AVAILABLE(macos(10.9));
__attribute__((visibility("default"))) extern MACaptionAppearanceDisplayType MACaptionAppearanceGetDisplayType(MACaptionAppearanceDomain domain) API_AVAILABLE(macos(10.9));
__attribute__((visibility("default"))) extern void MACaptionAppearanceSetDisplayType(MACaptionAppearanceDomain domain, MACaptionAppearanceDisplayType displayType) API_AVAILABLE(macos(10.9));
__attribute__((visibility("default"))) extern CFArrayRef _Nonnull MACaptionAppearanceCopyPreferredCaptioningMediaCharacteristics(MACaptionAppearanceDomain domain) API_AVAILABLE(macos(10.9));
__attribute__((visibility("default"))) extern bool MACaptionAppearanceIsCustomized(MACaptionAppearanceDomain domain) API_AVAILABLE(macos(15.0));
__attribute__((visibility("default"))) extern CGColorRef _Nonnull MACaptionAppearanceCopyForegroundColor(MACaptionAppearanceDomain domain, MACaptionAppearanceBehavior * _Nullable behavior) API_AVAILABLE(macos(10.9));
__attribute__((visibility("default"))) extern CGColorRef _Nonnull MACaptionAppearanceCopyBackgroundColor(MACaptionAppearanceDomain domain, MACaptionAppearanceBehavior * _Nullable behavior) API_AVAILABLE(macos(10.9));
__attribute__((visibility("default"))) extern CGColorRef _Nonnull MACaptionAppearanceCopyWindowColor(MACaptionAppearanceDomain domain, MACaptionAppearanceBehavior * _Nullable behavior) API_AVAILABLE(macos(10.9));
__attribute__((visibility("default"))) extern CGFloat MACaptionAppearanceGetForegroundOpacity(MACaptionAppearanceDomain domain, MACaptionAppearanceBehavior * _Nullable behavior) API_AVAILABLE(macos(10.9));
__attribute__((visibility("default"))) extern CGFloat MACaptionAppearanceGetBackgroundOpacity(MACaptionAppearanceDomain domain, MACaptionAppearanceBehavior * _Nullable behavior) API_AVAILABLE(macos(10.9));
__attribute__((visibility("default"))) extern CGFloat MACaptionAppearanceGetWindowOpacity(MACaptionAppearanceDomain domain, MACaptionAppearanceBehavior * _Nullable behavior) API_AVAILABLE(macos(10.9));
__attribute__((visibility("default"))) extern CGFloat MACaptionAppearanceGetWindowRoundedCornerRadius(MACaptionAppearanceDomain domain, MACaptionAppearanceBehavior * _Nullable behavior) API_AVAILABLE(macos(10.9));
__attribute__((visibility("default"))) extern CTFontDescriptorRef _Nonnull MACaptionAppearanceCopyFontDescriptorForStyle(MACaptionAppearanceDomain domain, MACaptionAppearanceBehavior * _Nullable behavior, MACaptionAppearanceFontStyle fontStyle) API_AVAILABLE(macos(10.9));
__attribute__((visibility("default"))) extern CGFloat MACaptionAppearanceGetRelativeCharacterSize(MACaptionAppearanceDomain domain, MACaptionAppearanceBehavior * _Nullable behavior) API_AVAILABLE(macos(10.9));
__attribute__((visibility("default"))) extern MACaptionAppearanceTextEdgeStyle MACaptionAppearanceGetTextEdgeStyle(MACaptionAppearanceDomain domain, MACaptionAppearanceBehavior * _Nullable behavior) API_AVAILABLE(macos(10.9));
__attribute__((visibility("default"))) extern CFArrayRef _Nonnull MACaptionAppearanceCopyProfileIDs(void) API_AVAILABLE(macos(26.0)) __attribute__((cf_returns_retained));
__attribute__((visibility("default"))) extern void MACaptionAppearanceSetActiveProfileID(CFStringRef _Nonnull profileID) API_AVAILABLE(macos(26.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull MACaptionAppearanceCopyActiveProfileID(void) API_AVAILABLE(macos(26.0)) __attribute__((cf_returns_retained));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull MACaptionAppearanceCopyProfileName(CFStringRef _Nonnull profileID) API_AVAILABLE(macos(26.0)) __attribute__((cf_returns_retained));
__attribute__((visibility("default"))) extern void MACaptionAppearanceExecuteBlockForProfileID(CFStringRef _Nonnull profileID, void (^ _Nonnull aBlock)(void)) API_AVAILABLE(macos(26.0));

#ifdef __cplusplus
}
#endif
