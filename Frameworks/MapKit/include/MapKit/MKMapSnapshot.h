#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKGeometry.h>

#ifdef __cplusplus
extern "C" {
#endif

/// An image of a map.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(1.0))
@interface MKMapSnapshot : NSObject
/// The image.
@property (readonly, nonatomic) _MKImage * _Nonnull image;
#if TARGET_OS_OSX
/// Whether it is light or dark.
@property (readonly, nonatomic) NSAppearance *appearance API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, tvos, watchos);
#else
/// The traits that the picture was made with.
@property (readonly, nonatomic) UITraitCollection *traitCollection API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(macos, watchos);
#endif
/// Where a place is in the image.
- (CGPoint)pointForCoordinate:(CLLocationCoordinate2D)coordinate;
@end

#ifdef __cplusplus
}
#endif
