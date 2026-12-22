#pragma once
#include <os/availability.h>
#import <MapKit/MKPolyline.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(1.0))
@interface MKGeodesicPolyline : MKPolyline
+ (nonnull instancetype)polylineWithPoints:(nonnull const MKMapPoint *)points count:(NSUInteger)count;
+ (nonnull instancetype)polylineWithCoordinates:(nonnull const CLLocationCoordinate2D *)coords count:(NSUInteger)count;
@end

#ifdef __cplusplus
}
#endif
