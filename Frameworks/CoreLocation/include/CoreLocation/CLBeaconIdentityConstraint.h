#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLAvailability.h>
#import <CoreLocation/CLCondition.h>
#import <CoreLocation/CLBeaconIdentityCondition.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Says which beacons are meant.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.15, 100000), ios(13.0, 100000)) API_UNAVAILABLE(watchos, tvos, visionos)
@interface CLBeaconIdentityConstraint : CLBeaconIdentityCondition <NSCopying, NSSecureCoding>
@end

#ifdef __cplusplus
}
#endif
