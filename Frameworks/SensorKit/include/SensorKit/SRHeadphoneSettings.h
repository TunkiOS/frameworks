#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SensorKit/SRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SRHeadphoneSettingsSettingEnablement : NSInteger;
typedef enum SRHeadphoneSettingsSettingEnablement SRHeadphoneSettingsSettingEnablement;

enum API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos) SRHeadphoneSettingsSettingEnablement : NSInteger {
    SRHeadphoneSettingsSettingEnablementUnsupported = 0,
    SRHeadphoneSettingsSettingEnablementEnabled,
    SRHeadphoneSettingsSettingEnablementDisabled
};
enum __attribute__((enum_extensibility(open))) SRHeadphoneSettingsListeningMode : NSInteger;
typedef enum SRHeadphoneSettingsListeningMode SRHeadphoneSettingsListeningMode;

enum API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos) SRHeadphoneSettingsListeningMode : NSInteger {
    SRHeadphoneSettingsListeningModeNormal = 1,
    SRHeadphoneSettingsListeningModeActiveNoiseCancelling,
    SRHeadphoneSettingsListeningModeTransparency,
    SRHeadphoneSettingsListeningModeAutoActiveNoiseCancelling
};
enum __attribute__((enum_extensibility(open))) SRHeadphoneSettingsAdaptiveAudioStrength : uint32_t;
typedef enum SRHeadphoneSettingsAdaptiveAudioStrength SRHeadphoneSettingsAdaptiveAudioStrength;

enum API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos) SRHeadphoneSettingsAdaptiveAudioStrength : uint32_t {
    SRHeadphoneSettingsAdaptiveAudioStrengthLow = 1,
    SRHeadphoneSettingsAdaptiveAudioStrengthMedium,
    SRHeadphoneSettingsAdaptiveAudioStrengthHigh
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRHeadphoneSettingsHearingAssistance : NSObject <NSSecureCoding, NSCopying>
@property (readonly, assign, nonatomic) SRHeadphoneSettingsSettingEnablement hearingAidEnabled;
@property (readonly, assign, nonatomic) SRHeadphoneSettingsSettingEnablement mediaAssistEnabled;
@property (readonly, assign, nonatomic) SRHeadphoneSettingsSettingEnablement adjustMediaEnabled;
@property (readonly, assign, nonatomic) SRHeadphoneSettingsSettingEnablement adjustVoiceEnabled;
@property (readonly, assign, nonatomic) SRHeadphoneSettingsSettingEnablement hearingProtectionEnabled;
@property (readonly, assign, nonatomic) SRHeadphoneSettingsSettingEnablement conversationBoostEnabled;
@property (readonly, assign, nonatomic) double hearingAidAmplification;
@property (readonly, assign, nonatomic) double hearingAidBalance;
@property (readonly, assign, nonatomic) double hearingAidTone;
@property (readonly, assign, nonatomic) double ambientNoiseReduction;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRHeadphoneSettings : NSObject <NSSecureCoding, NSCopying>
@property (readonly, assign, nonatomic) SRHeadphoneSettingsAdaptiveAudioStrength adaptiveAudioStrength;
@property (readonly, assign, nonatomic) SRHeadphoneSettingsListeningMode listeningMode;
@property (readonly, assign, nonatomic) SRHeadphoneSettingsSettingEnablement personalizedVolumeEnabled;
@property (readonly, assign, nonatomic) SRHeadphoneSettingsSettingEnablement conversationAwarenessEnabled;
@property (readonly, assign, nonatomic) SRHeadphoneSettingsSettingEnablement spatialAudioEnabled;
@property (readonly, assign, nonatomic) SRHeadphoneSettingsSettingEnablement personalizedSpatialAudioEnabled;
@property (readonly, nonatomic, strong, nullable) SRHeadphoneSettingsHearingAssistance *hearingAssistance;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
