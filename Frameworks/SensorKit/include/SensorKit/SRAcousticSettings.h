#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SensorKit/SRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SRAcousticSettingsSampleLifetime : NSInteger;
typedef enum SRAcousticSettingsSampleLifetime SRAcousticSettingsSampleLifetime;

enum API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos) SRAcousticSettingsSampleLifetime : NSInteger {
    SRAcousticSettingsSampleLifetimeEightDays = 1,
    SRAcousticSettingsSampleLifetimeUntilUserDeletes
};
enum __attribute__((enum_extensibility(open))) SRAcousticSettingsAccessibilityBackgroundSoundsName : NSInteger;
typedef enum SRAcousticSettingsAccessibilityBackgroundSoundsName SRAcousticSettingsAccessibilityBackgroundSoundsName;

enum API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos) SRAcousticSettingsAccessibilityBackgroundSoundsName : NSInteger {
    SRAcousticSettingsAccessibilityBackgroundSoundsNameBalancedNoise = 1,
    SRAcousticSettingsAccessibilityBackgroundSoundsNameBrightNoise,
    SRAcousticSettingsAccessibilityBackgroundSoundsNameDarkNoise,
    SRAcousticSettingsAccessibilityBackgroundSoundsNameOcean,
    SRAcousticSettingsAccessibilityBackgroundSoundsNameRain,
    SRAcousticSettingsAccessibilityBackgroundSoundsNameStream,
    SRAcousticSettingsAccessibilityBackgroundSoundsNameNight,
    SRAcousticSettingsAccessibilityBackgroundSoundsNameFire,
    SRAcousticSettingsAccessibilityBackgroundSoundsNameBabble,
    SRAcousticSettingsAccessibilityBackgroundSoundsNameSteam,
    SRAcousticSettingsAccessibilityBackgroundSoundsNameAirplane,
    SRAcousticSettingsAccessibilityBackgroundSoundsNameBoat,
    SRAcousticSettingsAccessibilityBackgroundSoundsNameBus,
    SRAcousticSettingsAccessibilityBackgroundSoundsNameTrain,
    SRAcousticSettingsAccessibilityBackgroundSoundsNameRainOnRoof,
    SRAcousticSettingsAccessibilityBackgroundSoundsNameQuietNight
};
enum __attribute__((enum_extensibility(open))) SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceTuning : NSInteger;
typedef enum SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceTuning SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceTuning;

enum API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos) SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceTuning : NSInteger {
    SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceTuningNone API_AVAILABLE(ios(26.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos) = 0,
    SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceTuningBalancedTone,
    SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceTuningVocalRange,
    SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceTuningBrightness
};
enum __attribute__((enum_extensibility(open))) SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceBoosting : NSInteger;
typedef enum SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceBoosting SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceBoosting;

enum API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos) SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceBoosting : NSInteger {
    SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceBoostingNone API_AVAILABLE(ios(26.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos) = 0,
    SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceBoostingSlight,
    SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceBoostingModerate,
    SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceBoostingStrong
};
enum __attribute__((enum_extensibility(open))) SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceApplication : NSInteger;
typedef enum SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceApplication SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceApplication;

enum API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos) SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceApplication : NSInteger {
    SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceApplicationNone = 1,
    SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceApplicationPhone,
    SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceApplicationMedia,
    SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceApplicationPhoneAndMedia
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRAcousticSettingsMusicEQ : NSObject <NSSecureCoding, NSCopying>
@property (readonly, getter=isSoundCheckEnabled, assign, nonatomic) BOOL soundCheckEnabled;
@property (readonly, getter=isLateNightModeEnabled, assign, nonatomic) BOOL lateNightModeEnabled;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRAcousticSettingsAccessibilityBackgroundSounds : NSObject <NSSecureCoding, NSCopying>
@property (readonly, getter=isEnabled, assign, nonatomic) BOOL enabled;
@property (readonly, assign, nonatomic) SRAcousticSettingsAccessibilityBackgroundSoundsName soundName;
@property (readonly, assign, nonatomic) double relativeVolume;
@property (readonly, getter=isPlayWithMediaEnabled, assign, nonatomic) BOOL playWithMediaEnabled;
@property (readonly, assign, nonatomic) double relativeVolumeWithMedia;
@property (readonly, getter=isStopOnLockEnabled, assign, nonatomic) BOOL stopOnLockEnabled;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRAcousticSettingsAccessibilityHeadphoneAccommodations : NSObject <NSSecureCoding, NSCopying>
@property (readonly, getter=isEnabled, assign, nonatomic) BOOL enabled;
@property (readonly, assign, nonatomic) SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceTuning mediaEnhanceTuning;
@property (readonly, assign, nonatomic) SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceBoosting mediaEnhanceBoosting;
@property (readonly, assign, nonatomic) SRAcousticSettingsAccessibilityHeadphoneAccommodationsMediaEnhanceApplication mediaEnhanceApplication;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRAcousticSettingsAccessibility : NSObject <NSSecureCoding, NSCopying>
@property (readonly, assign, nonatomic) double leftRightBalance;
@property (readonly, getter=isMonoAudioEnabled, assign, nonatomic) BOOL monoAudioEnabled;
@property (readonly, nonatomic, strong) SRAcousticSettingsAccessibilityBackgroundSounds * _Nonnull backgroundSounds;
@property (readonly, nonatomic, strong) SRAcousticSettingsAccessibilityHeadphoneAccommodations * _Nonnull headphoneAccommodations;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRAcousticSettings : NSObject <NSSecureCoding, NSCopying>
@property (readonly, getter=isEnvironmentalSoundMeasurementsEnabled, assign, nonatomic) BOOL environmentalSoundMeasurementsEnabled;
@property (readonly, assign, nonatomic) SRAcousticSettingsSampleLifetime audioExposureSampleLifetime;
@property (readonly, nonatomic, strong, nullable) NSNumber *headphoneSafetyAudioLevel;
@property (readonly, nonatomic, strong) SRAcousticSettingsMusicEQ * _Nonnull musicEQSettings;
@property (readonly, nonatomic, strong) SRAcousticSettingsAccessibility * _Nonnull accessibilitySettings;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
