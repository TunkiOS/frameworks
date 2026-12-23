#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVMediaFormat.h>
#import <CoreMedia/CMFormatDescription.h>

/// The name of settings that fit together.
typedef NSString *AVOutputSettingsPreset __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

/// Settings for pictures of at most 640x480.
extern const AVOutputSettingsPreset _Nonnull AVOutputSettingsPreset640x480 API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Settings for pictures of at most 960x540.
extern const AVOutputSettingsPreset _Nonnull AVOutputSettingsPreset960x540 API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Settings for pictures of at most 1280x720.
extern const AVOutputSettingsPreset _Nonnull AVOutputSettingsPreset1280x720 API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Settings for pictures of at most 1920x1080.
extern const AVOutputSettingsPreset _Nonnull AVOutputSettingsPreset1920x1080 API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Settings for pictures of at most 3840x2160.
extern const AVOutputSettingsPreset _Nonnull AVOutputSettingsPreset3840x2160 API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Settings for pictures of at most 1920x1080.
extern const AVOutputSettingsPreset _Nonnull AVOutputSettingsPresetHEVC1920x1080 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Settings for pictures of at most 1920x1080.
extern const AVOutputSettingsPreset _Nonnull AVOutputSettingsPresetHEVC1920x1080WithAlpha API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Settings for pictures of at most 3840x2160.
extern const AVOutputSettingsPreset _Nonnull AVOutputSettingsPresetHEVC3840x2160 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Settings for pictures of at most 3840x2160.
extern const AVOutputSettingsPreset _Nonnull AVOutputSettingsPresetHEVC3840x2160WithAlpha API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Settings for pictures of at most 4320x2160.
extern const AVOutputSettingsPreset _Nonnull AVOutputSettingsPresetHEVC4320x2160 API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
/// Settings for pictures of at most 7680x4320.
extern const AVOutputSettingsPreset _Nonnull AVOutputSettingsPresetHEVC7680x4320 API_AVAILABLE(macos(12.1), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
/// Settings for pictures of at most 960x960.
extern const AVOutputSettingsPreset _Nonnull AVOutputSettingsPresetMVHEVC960x960 API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Settings for pictures of at most 1440x1440.
extern const AVOutputSettingsPreset _Nonnull AVOutputSettingsPresetMVHEVC1440x1440 API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Settings for pictures of at most 4320x4320.
extern const AVOutputSettingsPreset _Nonnull AVOutputSettingsPresetMVHEVC4320x4320 API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
/// Settings for pictures of at most 7680x7680.
extern const AVOutputSettingsPreset _Nonnull AVOutputSettingsPresetMVHEVC7680x7680 API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
@class AVOutputSettingsAssistantInternal;

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVOutputSettingsAssistant : NSObject {
@private
    AVOutputSettingsAssistantInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull NSArray<AVOutputSettingsPreset> *)availableOutputSettingsPresets API_AVAILABLE(macos(10.10), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
+ (nullable instancetype)outputSettingsAssistantWithPreset:(nonnull AVOutputSettingsPreset)presetIdentifier;
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,id> *audioSettings;
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,id> *videoSettings;
/// What kind of file is written.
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
