#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKGeometry.h>
#import <AppKit/AppKit.h>

#ifdef __cplusplus
extern "C" {
#endif

/// An image of a map.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(1.0))
@interface MKMapSnapshot : NSObject
/// The image.
@property (readonly, nonatomic) NSImage * _Nonnull image;
/// Whether it is light or dark.
@property (readonly, nonatomic) NSAppearance *appearance API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, tvos, watchos);
/// Where a place is in the image.
- (NSPoint)pointForCoordinate:(CLLocationCoordinate2D)coordinate;
@end

#ifdef __cplusplus
}
#endif
