#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

/// How good the media of a session should be.
typedef NSString *AVCaptureSessionPreset __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);

#ifdef __cplusplus
extern "C" {
#endif

/// As good as a photo.
extern const AVCaptureSessionPreset _Nonnull AVCaptureSessionPresetPhoto API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// The best for movies.
extern const AVCaptureSessionPreset _Nonnull AVCaptureSessionPresetHigh API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// Good enough for a wireless network.
extern const AVCaptureSessionPreset _Nonnull AVCaptureSessionPresetMedium API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// Good enough for a mobile network.
extern const AVCaptureSessionPreset _Nonnull AVCaptureSessionPresetLow API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// Pictures of 320x240.
extern const AVCaptureSessionPreset _Nonnull AVCaptureSessionPreset320x240 API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, macCatalyst, watchos, tvos, visionos);
/// Pictures of 352x288.
extern const AVCaptureSessionPreset _Nonnull AVCaptureSessionPreset352x288 API_AVAILABLE(macos(10.7), ios(5.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// Pictures of 640x480.
extern const AVCaptureSessionPreset _Nonnull AVCaptureSessionPreset640x480 API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// Pictures of 960x540.
extern const AVCaptureSessionPreset _Nonnull AVCaptureSessionPreset960x540 API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, macCatalyst, watchos, tvos, visionos);
/// Pictures of 1280x720.
extern const AVCaptureSessionPreset _Nonnull AVCaptureSessionPreset1280x720 API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// Pictures of 1920x1080.
extern const AVCaptureSessionPreset _Nonnull AVCaptureSessionPreset1920x1080 API_AVAILABLE(macos(10.15), ios(5.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// Pictures of 3840x2160.
extern const AVCaptureSessionPreset _Nonnull AVCaptureSessionPreset3840x2160 API_AVAILABLE(macos(10.15), ios(9.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// Pictures of 960x540.
extern const AVCaptureSessionPreset _Nonnull AVCaptureSessionPresetiFrame960x540 API_AVAILABLE(macos(10.9), ios(5.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// Pictures of 1280x720.
extern const AVCaptureSessionPreset _Nonnull AVCaptureSessionPresetiFrame1280x720 API_AVAILABLE(macos(10.9), ios(5.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// What the device is set to.
extern const AVCaptureSessionPreset _Nonnull AVCaptureSessionPresetInputPriority API_AVAILABLE(ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);

#ifdef __cplusplus
}
#endif
