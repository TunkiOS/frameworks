#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <NearbyInteraction/NIExport.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), watchos(7.3)) API_UNAVAILABLE(macos, tvos) __attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull NIErrorDomain;
enum NIErrorCode : NSInteger;
typedef enum NIErrorCode NIErrorCode API_AVAILABLE(ios(14.0), watchos(7.3)) API_UNAVAILABLE(macos, tvos);

enum __attribute__((ns_error_domain(NIErrorDomain))) NIErrorCode : NSInteger {
    NIErrorCodeUnsupportedPlatform = -5889,
    NIErrorCodeInvalidConfiguration = -5888,
    NIErrorCodeSessionFailed = -5887,
    NIErrorCodeResourceUsageTimeout = -5886,
    NIErrorCodeActiveSessionsLimitExceeded = -5885,
    NIErrorCodeUserDidNotAllow = -5884,
    NIErrorCodeInvalidARConfiguration API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos, macos) = -5883,
    NIErrorCodeAccessoryPeerDeviceUnavailable API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos, macos) = -5882,
    NIErrorCodeIncompatiblePeerDevice API_AVAILABLE(ios(17.0), watchos(10.0), macos(14.0), tvos(17.0)) = -5881,
    NIErrorCodeActiveExtendedDistanceSessionsLimitExceeded API_AVAILABLE(ios(17.0), watchos(10.0), macos(14.0), tvos(17.0)) = -5880
};

#ifdef __cplusplus
}
#endif
