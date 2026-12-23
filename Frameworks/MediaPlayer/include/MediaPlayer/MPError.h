#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of this framework's errors.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPErrorDomain API_AVAILABLE(ios(9.3), tvos(9.0), watchos(5.0), macos(10.12.2));
enum __attribute__((enum_extensibility(open))) MPErrorCode : NSInteger;
typedef enum MPErrorCode MPErrorCode;

/// What went wrong.
enum API_AVAILABLE(ios(9.3), tvos(9.0), watchos(5.0), macos(10.14.2)) __attribute__((visibility("default"))) MPErrorCode : NSInteger {
    /// It isn't known.
    MPErrorUnknown = 0,
    /// The user doesn't let the program use the library.
    MPErrorPermissionDenied = 1,
    /// The user can't use Apple Music.
    MPErrorCloudServiceCapabilityMissing = 2,
    /// The network can't be reached.
    MPErrorNetworkConnectionFailed = 3,
    /// There is no such thing.
    MPErrorNotFound = 4,
    /// This can't be done.
    MPErrorNotSupported = 5,
    /// It was cancelled.
    MPErrorCancelled API_AVAILABLE(ios(10.1), tvos(10.1), watchos(5.0), macos(10.14.2)) __attribute__((visibility("default"))) = 6,
    /// It took too long.
    MPErrorRequestTimedOut API_AVAILABLE(ios(10.3), tvos(10.3), watchos(5.0), macos(10.14.2)) __attribute__((visibility("default"))) = 7
};

#ifdef __cplusplus
}
#endif
