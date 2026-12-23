#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

/// What settings for captions can have.
typedef NSString *AVCaptionSettingsKey __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos);

#ifdef __cplusplus
extern "C" {
#endif

/// The type of the track.
extern const AVCaptionSettingsKey _Nonnull AVCaptionMediaTypeKey API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos);
/// The format of the captions.
extern const AVCaptionSettingsKey _Nonnull AVCaptionMediaSubTypeKey API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos);
/// How long a frame of the time code is.
extern const AVCaptionSettingsKey _Nonnull AVCaptionTimeCodeFrameDurationKey API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos);
/// Whether the time code leaves out numbers to stay with the clock.
extern const AVCaptionSettingsKey _Nonnull AVCaptionUseDropFrameTimeCodeKey API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos);

#ifdef __cplusplus
}
#endif
