#pragma once
#include <os/availability.h>
#import <MapKit/MKShape.h>
#import <MapKit/MKOverlay.h>
#import <MapKit/MKGeometry.h>
#import <MapKit/MKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2), watchos(1.0))
@interface MKCircle : MKShape <MKOverlay>
+ (nonnull instancetype)circleWithCenterCoordinate:(CLLocationCoordinate2D)coord radius:(CLLocationDistance)radius;
+ (nonnull instancetype)circleWithMapRect:(MKMapRect)mapRect;
@property (readonly, nonatomic) CLLocationCoordinate2D coordinate;
@property (readonly, nonatomic) CLLocationDistance radius;
@property (readonly, nonatomic) MKMapRect boundingMapRect;
@end

#ifdef __cplusplus
}
#endif
