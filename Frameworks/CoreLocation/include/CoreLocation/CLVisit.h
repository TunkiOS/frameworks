#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLLocation.h>
#import <CoreLocation/CLAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A place where the user has stayed for a while.
__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos)
@interface CLVisit : NSObject <NSSecureCoding, NSCopying>
/// When they came, or the distant past if that isn't known.
@property (readonly, copy, nonatomic) NSDate * _Nonnull arrivalDate;
/// When they left, or the distant future if they are still there.
@property (readonly, copy, nonatomic) NSDate * _Nonnull departureDate;
/// Where it is.
@property (readonly, nonatomic) CLLocationCoordinate2D coordinate;
/// How far off that can be, in meters.
@property (readonly, nonatomic) CLLocationAccuracy horizontalAccuracy;
@end

#ifdef __cplusplus
}
#endif
