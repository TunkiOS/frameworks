#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVMediaFormat.h>
#import <CoreMedia/CMFormatDescription.h>

typedef NSString *AVOutputSettingsPreset __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

extern const AVOutputSettingsPreset AVOutputSettingsPreset640x480 API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVOutputSettingsPreset AVOutputSettingsPreset960x540 API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVOutputSettingsPreset AVOutputSettingsPreset1280x720 API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVOutputSettingsPreset AVOutputSettingsPreset1920x1080 API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVOutputSettingsPreset AVOutputSettingsPreset3840x2160 API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVOutputSettingsPreset AVOutputSettingsPresetHEVC1920x1080 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVOutputSettingsPreset AVOutputSettingsPresetHEVC1920x1080WithAlpha API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVOutputSettingsPreset AVOutputSettingsPresetHEVC3840x2160 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVOutputSettingsPreset AVOutputSettingsPresetHEVC3840x2160WithAlpha API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVOutputSettingsPreset _Nonnull AVOutputSettingsPresetHEVC4320x2160 API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
extern const AVOutputSettingsPreset _Nonnull AVOutputSettingsPresetHEVC7680x4320 API_AVAILABLE(macos(12.1), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
extern const AVOutputSettingsPreset AVOutputSettingsPresetMVHEVC960x960 API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVOutputSettingsPreset AVOutputSettingsPresetMVHEVC1440x1440 API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVOutputSettingsPreset _Nonnull AVOutputSettingsPresetMVHEVC4320x4320 API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
extern const AVOutputSettingsPreset _Nonnull AVOutputSettingsPresetMVHEVC7680x7680 API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
@class AVOutputSettingsAssistantInternal;

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVOutputSettingsAssistant : NSObject {
@private
    AVOutputSettingsAssistantInternal *_internal;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull NSArray<AVOutputSettingsPreset> *)availableOutputSettingsPresets API_AVAILABLE(macos(10.10), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
+ (nullable instancetype)outputSettingsAssistantWithPreset:(nonnull AVOutputSettingsPreset)presetIdentifier;
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,id> *audioSettings;
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,id> *videoSettings;
@property (readonly, nonatomic) AVFileType _Nonnull outputFileType;
@end

API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVOutputSettingsAssistant(AVOutputSettingsAssistant_SourceInformation)
@property (retain, nonatomic, nullable) __attribute__((NSObject)) CMAudioFormatDescriptionRef sourceAudioFormat;
@property (retain, nonatomic, nullable) __attribute__((NSObject)) CMVideoFormatDescriptionRef sourceVideoFormat;
@property (nonatomic) CMTime sourceVideoAverageFrameDuration;
@property (nonatomic) CMTime sourceVideoMinFrameDuration API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
