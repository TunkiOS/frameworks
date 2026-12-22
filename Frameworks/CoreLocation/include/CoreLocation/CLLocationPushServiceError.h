#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const NSErrorDomain CLLocationPushServiceErrorDomain API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos, macos, macCatalyst, visionos);
enum CLLocationPushServiceError : NSInteger;
typedef enum CLLocationPushServiceError CLLocationPushServiceError;

enum __attribute__((ns_error_domain(CLLocationPushServiceErrorDomain))) API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos, macos, macCatalyst, visionos) CLLocationPushServiceError : NSInteger {
    CLLocationPushServiceErrorUnknown = 0,
    CLLocationPushServiceErrorMissingPushExtension = 1,
    CLLocationPushServiceErrorMissingPushServerEnvironment = 2,
    CLLocationPushServiceErrorMissingEntitlement = 3,
    CLLocationPushServiceErrorUnsupportedPlatform = 4
};

#ifdef __cplusplus
}
#endif
