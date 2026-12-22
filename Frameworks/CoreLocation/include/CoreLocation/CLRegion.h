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

enum API_AVAILABLE(macos(10.10), ios(7.0)) API_UNAVAILABLE(watchos, tvos, visionos) CLRegionState : NSInteger {
    CLRegionStateUnknown,
    CLRegionStateInside,
    CLRegionStateOutside
};
enum __attribute__((enum_extensibility(open))) CLProximity : NSInteger;
typedef enum CLProximity CLProximity;

enum API_AVAILABLE(ios(7.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos) CLProximity : NSInteger {
    CLProximityUnknown,
    CLProximityImmediate,
    CLProximityNear,
    CLProximityFar
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.7), ios(4.0)) API_UNAVAILABLE(visionos)
@interface CLRegion : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier API_AVAILABLE(ios(4.0), macos(10.7));
@property (assign, atomic) BOOL notifyOnEntry API_AVAILABLE(ios(7.0), macos(10.10));
@property (assign, atomic) BOOL notifyOnExit API_AVAILABLE(ios(7.0), macos(10.10));
@end

// Implemented in Objective-C, so declared apart from what Swift implements.
@interface CLRegion (Circle)
- (nonnull instancetype)initCircularRegionWithCenter:(CLLocationCoordinate2D)center radius:(CLLocationDistance)radius identifier:(nonnull NSString *)identifier API_DEPRECATED("No longer supported.", ios(4.0, 7.0), macos(10.7, 10.10)) API_UNAVAILABLE(tvos, visionos);
@property (readonly, atomic) CLLocationCoordinate2D center API_DEPRECATED("No longer supported.", ios(4.0, 7.0), macos(10.7, 10.10)) API_UNAVAILABLE(tvos, visionos);
@property (readonly, atomic) CLLocationDistance radius API_DEPRECATED("No longer supported.", ios(4.0, 7.0), macos(10.7, 10.10)) API_UNAVAILABLE(tvos, visionos);
- (BOOL)containsCoordinate:(CLLocationCoordinate2D)coordinate API_DEPRECATED("No longer supported.", ios(4.0, 7.0), macos(10.7, 10.10)) API_UNAVAILABLE(tvos, visionos);
@end

#ifdef __cplusplus
}
#endif
