#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <BackgroundAssets/BackgroundAssets.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const BAErrorDomain API_AVAILABLE(macos(14.0), ios(17.0), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos);
enum __attribute__((enum_extensibility(open))) BAErrorCode : NSInteger;
typedef enum BAErrorCode BAErrorCode;

enum API_AVAILABLE(macos(14.0), ios(17.0), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos) BAErrorCode : NSInteger {
    BAErrorCodeDownloadInvalid = 0,
    BAErrorCodeCallFromExtensionNotAllowed = 50,
    BAErrorCodeCallFromInactiveProcessNotAllowed = 51,
    BAErrorCodeCallerConnectionNotAccepted = 55,
    BAErrorCodeCallerConnectionInvalid = 56,
    BAErrorCodeDownloadAlreadyScheduled = 100,
    BAErrorCodeDownloadNotScheduled = 101,
    BAErrorCodeDownloadFailedToStart = 102,
    BAErrorCodeDownloadAlreadyFailed = 103,
    BAErrorCodeDownloadEssentialDownloadNotPermitted = 109,
    BAErrorCodeDownloadBackgroundActivityProhibited = 111,
    BAErrorCodeDownloadWouldExceedAllowance = 112,
    BAErrorCodeDownloadDoesNotExist = 113,
    BAErrorCodeSessionDownloadDisallowedByDomain = 202,
    BAErrorCodeSessionDownloadDisallowedByAllowance = 203,
    BAErrorCodeSessionDownloadAllowanceExceeded = 204,
    BAErrorCodeSessionDownloadNotPermittedBeforeAppLaunch = 206
};

#ifdef __cplusplus
}
#endif
