#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKAnnotation.h>
#import <MapKit/MKTypes.h>
#import <MapKit/MKGeometry.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A shape on the map.
API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2), watchos(1.0))
@protocol MKOverlay <MKAnnotation>
/// Its middle.
@property (readonly, nonatomic) CLLocationCoordinate2D coordinate;
/// The rectangle around it.
@property (readonly, nonatomic) MKMapRect boundingMapRect;
@optional
/// Whether some of it is in a rectangle.
- (BOOL)intersectsMapRect:(MKMapRect)mapRect;
/// Whether nothing of the map below it can be seen.
- (BOOL)canReplaceMapContent API_AVAILABLE(ios(7.0), macos(10.9));
@end

#ifdef __cplusplus
}
#endif
