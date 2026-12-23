#pragma once
#include <os/availability.h>
#import <MapKit/MKMultiPoint.h>
#import <MapKit/MKOverlay.h>
#import <MapKit/MKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A line on the map.
API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2), watchos(1.0))
@interface MKPolyline : MKMultiPoint <MKOverlay>
/// Makes one through points of the map.
+ (nonnull instancetype)polylineWithPoints:(nonnull const MKMapPoint *)points count:(NSUInteger)count;
/// Makes one through places.
+ (nonnull instancetype)polylineWithCoordinates:(nonnull const CLLocationCoordinate2D *)coords count:(NSUInteger)count;
@end

#ifdef __cplusplus
}
#endif
