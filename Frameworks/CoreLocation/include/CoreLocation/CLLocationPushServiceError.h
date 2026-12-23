#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of errors of pushes that ask for the location.
__attribute__((visibility("default"))) extern const NSErrorDomain CLLocationPushServiceErrorDomain API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos, macos, macCatalyst, visionos);
enum CLLocationPushServiceError : NSInteger;
typedef enum CLLocationPushServiceError CLLocationPushServiceError;

/// Why a server can't ask for the location.
enum __attribute__((ns_error_domain(CLLocationPushServiceErrorDomain))) API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos, macos, macCatalyst, visionos) CLLocationPushServiceError : NSInteger {
    /// It isn't known.
    CLLocationPushServiceErrorUnknown = 0,
    /// The program has no extension for it.
    CLLocationPushServiceErrorMissingPushExtension = 1,
    /// The program doesn't say which server it uses.
    CLLocationPushServiceErrorMissingPushServerEnvironment = 2,
    /// The program lacks an entitlement.
    CLLocationPushServiceErrorMissingEntitlement = 3,
    /// This device can't do it.
    CLLocationPushServiceErrorUnsupportedPlatform = 4
};

#ifdef __cplusplus
}
#endif
