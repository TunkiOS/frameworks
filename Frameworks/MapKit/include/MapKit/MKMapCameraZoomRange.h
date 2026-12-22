#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <CoreLocation/CoreLocation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const CLLocationDistance MKMapCameraZoomDefault API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos);

API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos)
@interface MKMapCameraZoomRange : NSObject <NSSecureCoding, NSCopying>
- (nullable instancetype)initWithMinCenterCoordinateDistance:(CLLocationDistance)minDistance maxCenterCoordinateDistance:(CLLocationDistance)maxDistance __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithMinCenterCoordinateDistance:(CLLocationDistance)minDistance;
- (nullable instancetype)initWithMaxCenterCoordinateDistance:(CLLocationDistance)maxDistance;
@property (readonly, nonatomic) CLLocationDistance minCenterCoordinateDistance;
@property (readonly, nonatomic) CLLocationDistance maxCenterCoordinateDistance;
@end

#ifdef __cplusplus
}
#endif
