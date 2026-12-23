#pragma once
#include <os/availability.h>
#import <CoreLocation/CLAvailability.h>
#import <CoreLocation/CLLocation.h>
#import <Foundation/Foundation.h>

/// How strong the magnetic field is along an axis, in microteslas.
typedef double CLHeadingComponentValue;

#ifdef __cplusplus
extern "C" {
#endif

/// Stands for telling of every change.
__attribute__((visibility("default"))) extern const CLLocationDegrees kCLHeadingFilterNone;

/// Which way the device points.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.7), ios(3.0), watchos(2.0)) API_UNAVAILABLE(tvos, visionos)
@interface CLHeading : NSObject <NSCopying, NSSecureCoding> {
@private
    id _internal;
}
/// Degrees from magnetic north.
@property (readonly, nonatomic) CLLocationDirection magneticHeading;
/// Degrees from north, or a negative number if that isn't known.
@property (readonly, nonatomic) CLLocationDirection trueHeading;
/// How far off it can be, in degrees, or a negative number if it isn't valid.
@property (readonly, nonatomic) CLLocationDirection headingAccuracy;
/// The magnetic field along the x axis.
@property (readonly, nonatomic) CLHeadingComponentValue x;
/// The magnetic field along the y axis.
@property (readonly, nonatomic) CLHeadingComponentValue y;
/// The magnetic field along the z axis.
@property (readonly, nonatomic) CLHeadingComponentValue z;
/// When it was found.
@property (readonly, copy, nonatomic) NSDate * _Nonnull timestamp;
@end

#ifdef __cplusplus
}
#endif
