#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLLocation.h>
#import <CoreLocation/CLAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(closed))) CLRegionState : NSInteger;
typedef enum CLRegionState CLRegionState;

/// Whether the device is in a region.
enum API_AVAILABLE(macos(10.10), ios(7.0)) API_UNAVAILABLE(watchos, tvos, visionos) CLRegionState : NSInteger {
    /// It isn't known.
    CLRegionStateUnknown,
    /// It is.
    CLRegionStateInside,
    /// It isn't.
    CLRegionStateOutside
};
enum __attribute__((enum_extensibility(open))) CLProximity : NSInteger;
typedef enum CLProximity CLProximity;

/// How far away a beacon is.
enum API_AVAILABLE(ios(7.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos) CLProximity : NSInteger {
    /// It isn't known.
    CLProximityUnknown,
    /// Right here.
    CLProximityImmediate,
    /// A few meters.
    CLProximityNear,
    /// Farther.
    CLProximityFar
};

/// A part of the earth. The subclasses are the kinds.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.7), ios(4.0)) API_UNAVAILABLE(visionos)
@interface CLRegion : NSObject <NSCopying, NSSecureCoding>
/// What tells it from others.
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier API_AVAILABLE(ios(4.0), macos(10.7));
/// Whether to tell when the device comes into it.
@property (assign, atomic) BOOL notifyOnEntry API_AVAILABLE(ios(7.0), macos(10.10));
/// Whether to tell when the device leaves it.
@property (assign, atomic) BOOL notifyOnExit API_AVAILABLE(ios(7.0), macos(10.10));
@end

// Implemented in Objective-C, so declared apart from what Swift implements.
/// Circles, the older way.
@interface CLRegion (Circle)
/// Makes a circle from its middle and its radius in meters.
- (nonnull instancetype)initCircularRegionWithCenter:(CLLocationCoordinate2D)center radius:(CLLocationDistance)radius identifier:(nonnull NSString *)identifier API_DEPRECATED("No longer supported.", ios(4.0, 7.0), macos(10.7, 10.10)) API_UNAVAILABLE(tvos, visionos);
/// The middle.
@property (readonly, atomic) CLLocationCoordinate2D center API_DEPRECATED("No longer supported.", ios(4.0, 7.0), macos(10.7, 10.10)) API_UNAVAILABLE(tvos, visionos);
/// The radius in meters.
@property (readonly, atomic) CLLocationDistance radius API_DEPRECATED("No longer supported.", ios(4.0, 7.0), macos(10.7, 10.10)) API_UNAVAILABLE(tvos, visionos);
/// Whether a place is in it.
- (BOOL)containsCoordinate:(CLLocationCoordinate2D)coordinate API_DEPRECATED("No longer supported.", ios(4.0, 7.0), macos(10.7, 10.10)) API_UNAVAILABLE(tvos, visionos);
@end

#ifdef __cplusplus
}
#endif
