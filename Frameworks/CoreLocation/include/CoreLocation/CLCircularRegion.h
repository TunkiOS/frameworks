#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLRegion.h>
#import <CoreLocation/CLLocation.h>
#import <CoreLocation/CLAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A circle on the earth.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.10, 100000), ios(7.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000)) API_UNAVAILABLE(visionos)
@interface CLCircularRegion : CLRegion
/// Makes one from its middle and its radius in meters.
- (nonnull instancetype)initWithCenter:(CLLocationCoordinate2D)center radius:(CLLocationDistance)radius identifier:(nonnull NSString *)identifier;
@end

// Implemented in Objective-C, so declared apart from what Swift implements.
/// What is in the circle.
@interface CLCircularRegion (Circle)
/// The middle.
@property (readonly, atomic) CLLocationCoordinate2D center;
/// The radius in meters.
@property (readonly, atomic) CLLocationDistance radius;
/// Whether a place is in it.
- (BOOL)containsCoordinate:(CLLocationCoordinate2D)coordinate;
@end

#ifdef __cplusplus
}
#endif
