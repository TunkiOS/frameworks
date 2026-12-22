#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <BackgroundAssets/BackgroundAssets.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of the errors of downloads.
__attribute__((visibility("default"))) extern NSString *const BAErrorDomain API_AVAILABLE(macos(14.0), ios(17.0), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos);
enum __attribute__((enum_extensibility(open))) BAErrorCode : NSInteger;
typedef enum BAErrorCode BAErrorCode;

/// What is wrong with a download.
enum API_AVAILABLE(macos(14.0), ios(17.0), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos) BAErrorCode : NSInteger {
    /// It isn't one that can be used.
    BAErrorCodeDownloadInvalid = 0,
    /// Only the program can do this, not its extension.
    BAErrorCodeCallFromExtensionNotAllowed = 50,
    /// Only a program that is in use can do this.
    BAErrorCodeCallFromInactiveProcessNotAllowed = 51,
    /// The system doesn't talk to this program.
    BAErrorCodeCallerConnectionNotAccepted = 55,
    /// The connection to the system has ended.
    BAErrorCodeCallerConnectionInvalid = 56,
    /// It is scheduled already.
    BAErrorCodeDownloadAlreadyScheduled = 100,
    /// It isn't scheduled.
    BAErrorCodeDownloadNotScheduled = 101,
    /// It couldn't be started.
    BAErrorCodeDownloadFailedToStart = 102,
    /// It failed before.
    BAErrorCodeDownloadAlreadyFailed = 103,
    /// It can't be essential at this time.
    BAErrorCodeDownloadEssentialDownloadNotPermitted = 109,
    /// The user doesn't let the program download in the background.
    BAErrorCodeDownloadBackgroundActivityProhibited = 111,
    /// It is larger than what may still be downloaded.
    BAErrorCodeDownloadWouldExceedAllowance = 112,
    /// There is no such download.
    BAErrorCodeDownloadDoesNotExist = 113,
    /// Its server isn't one that the program listed.
    BAErrorCodeSessionDownloadDisallowedByDomain = 202,
    /// The program didn't list how much it downloads.
    BAErrorCodeSessionDownloadDisallowedByAllowance = 203,
    /// More came than the program listed.
    BAErrorCodeSessionDownloadAllowanceExceeded = 204,
    /// It has to wait until the program is opened for the first time.
    BAErrorCodeSessionDownloadNotPermittedBeforeAppLaunch = 206
};

#ifdef __cplusplus
}
#endif
