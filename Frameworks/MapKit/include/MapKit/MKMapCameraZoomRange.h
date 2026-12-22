#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <CoreLocation/CoreLocation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Stands for no limit.
__attribute__((visibility("default"))) extern const CLLocationDistance MKMapCameraZoomDefault API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos);

/// How near and far the camera can be.
API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos)
@interface MKMapCameraZoomRange : NSObject <NSSecureCoding, NSCopying>
/// Not nearer and not farther than some meters, or nil if that makes no sense.
- (nullable instancetype)initWithMinCenterCoordinateDistance:(CLLocationDistance)minDistance maxCenterCoordinateDistance:(CLLocationDistance)maxDistance __attribute__((objc_designated_initializer));
/// Not nearer than some meters.
- (nullable instancetype)initWithMinCenterCoordinateDistance:(CLLocationDistance)minDistance;
/// Not farther than some meters.
- (nullable instancetype)initWithMaxCenterCoordinateDistance:(CLLocationDistance)maxDistance;
/// The nearest, in meters.
@property (readonly, nonatomic) CLLocationDistance minCenterCoordinateDistance;
/// The farthest, in meters.
@property (readonly, nonatomic) CLLocationDistance maxCenterCoordinateDistance;
@end

#ifdef __cplusplus
}
#endif
