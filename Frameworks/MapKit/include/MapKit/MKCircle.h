#pragma once
#include <os/availability.h>
#import <MapKit/MKShape.h>
#import <MapKit/MKOverlay.h>
#import <MapKit/MKGeometry.h>
#import <MapKit/MKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A circle on the earth.
API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2), watchos(1.0))
@interface MKCircle : MKShape <MKOverlay>
/// Makes a circle from its middle and its radius in meters.
+ (nonnull instancetype)circleWithCenterCoordinate:(CLLocationCoordinate2D)coord radius:(CLLocationDistance)radius;
/// Makes the circle in a rectangle.
+ (nonnull instancetype)circleWithMapRect:(MKMapRect)mapRect;
/// Its middle.
@property (readonly, nonatomic) CLLocationCoordinate2D coordinate;
/// Its radius in meters.
@property (readonly, nonatomic) CLLocationDistance radius;
/// The rectangle around it.
@property (readonly, nonatomic) MKMapRect boundingMapRect;
@end

#ifdef __cplusplus
}
#endif
