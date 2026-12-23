#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLLocation.h>
#import <CoreLocation/CLCondition.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Is met in a circle.
__attribute__((swift_private)) __attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(watchos, tvos, visionos)
@interface CLCircularGeographicCondition : CLCondition <NSSecureCoding>
/// The middle.
@property (readonly) CLLocationCoordinate2D center;
/// The radius in meters.
@property (readonly) CLLocationDistance radius;
/// Makes one from its middle and its radius in meters.
- (nonnull instancetype)initWithCenter:(CLLocationCoordinate2D)center radius:(CLLocationDistance)radius;
@end

#ifdef __cplusplus
}
#endif
