#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) extern NSErrorDomain _Nonnull const SCStreamErrorDomain;
enum SCStreamErrorCode : NSInteger;
typedef enum SCStreamErrorCode SCStreamErrorCode API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0));

enum __attribute__((ns_error_domain(SCStreamErrorDomain))) SCStreamErrorCode : NSInteger {
    SCStreamErrorUserDeclined API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) = -3801,
    SCStreamErrorFailedToStart API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) = -3802,
    SCStreamErrorMissingEntitlements API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) = -3803,
    SCStreamErrorFailedApplicationConnectionInvalid API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) = -3804,
    SCStreamErrorFailedApplicationConnectionInterrupted API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) = -3805,
    SCStreamErrorFailedNoMatchingApplicationContext API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) = -3806,
    SCStreamErrorAttemptToStartStreamState API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) = -3807,
    SCStreamErrorAttemptToStopStreamState API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) = -3808,
    SCStreamErrorAttemptToUpdateFilterState API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) = -3809,
    SCStreamErrorAttemptToConfigState API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) = -3810,
    SCStreamErrorInternalError API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) = -3811,
    SCStreamErrorInvalidParameter API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) = -3812,
    SCStreamErrorNoWindowList API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) = -3813,
    SCStreamErrorNoDisplayList API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) = -3814,
    SCStreamErrorNoCaptureSource API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) = -3815,
    SCStreamErrorRemovingStream API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) = -3816,
    SCStreamErrorUserStopped API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) = -3817,
    SCStreamErrorFailedToStartAudioCapture API_AVAILABLE(macos(13.0), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) = -3818,
    SCStreamErrorFailedToStopAudioCapture API_AVAILABLE(macos(13.0), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) = -3819,
    SCStreamErrorFailedToStartMicrophoneCapture API_AVAILABLE(macos(15.0), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) = -3820,
    SCStreamErrorSystemStoppedStream API_AVAILABLE(macos(15.0), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) = -3821,
    SCStreamErrorInsufficientStorage API_AVAILABLE(macos(27.0), macCatalyst(27.0), ios(27.0), visionos(27.0), tvos(27.0)) = -3822,
    SCStreamErrorNotSupported API_AVAILABLE(macos(27.0), macCatalyst(27.0), ios(27.0), visionos(27.0), tvos(27.0)) = -3823,
    SCStreamErrorMissingBackgroundMode API_AVAILABLE(ios(27.0), visionos(27.0), tvos(27.0)) = -3824
};

#ifdef __cplusplus
}
#endif
