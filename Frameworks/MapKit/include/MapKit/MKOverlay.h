#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKAnnotation.h>
#import <MapKit/MKTypes.h>
#import <MapKit/MKGeometry.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2), watchos(1.0))
@protocol MKOverlay <MKAnnotation>
@property (readonly, nonatomic) CLLocationCoordinate2D coordinate;
@property (readonly, nonatomic) MKMapRect boundingMapRect;
@optional
- (BOOL)intersectsMapRect:(MKMapRect)mapRect;
- (BOOL)canReplaceMapContent API_AVAILABLE(macos(10.9));
@end

#ifdef __cplusplus
}
#endif
