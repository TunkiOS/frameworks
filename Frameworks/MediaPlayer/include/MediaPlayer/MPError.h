#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const _Nonnull MPErrorDomain API_AVAILABLE(ios(9.3), tvos(9.0), watchos(5.0), macos(10.12.2));
enum __attribute__((enum_extensibility(open))) MPErrorCode : NSInteger;
typedef enum MPErrorCode MPErrorCode;

enum API_AVAILABLE(ios(9.3), tvos(9.0), watchos(5.0), macos(10.14.2)) __attribute__((visibility("default"))) MPErrorCode : NSInteger {
    MPErrorUnknown = 0,
    MPErrorPermissionDenied = 1,
    MPErrorCloudServiceCapabilityMissing = 2,
    MPErrorNetworkConnectionFailed = 3,
    MPErrorNotFound = 4,
    MPErrorNotSupported = 5,
    MPErrorCancelled API_AVAILABLE(ios(10.1), tvos(10.1), watchos(5.0), macos(10.14.2)) __attribute__((visibility("default"))) = 6,
    MPErrorRequestTimedOut API_AVAILABLE(ios(10.3), tvos(10.3), watchos(5.0), macos(10.14.2)) __attribute__((visibility("default"))) = 7
};

#ifdef __cplusplus
}
#endif
