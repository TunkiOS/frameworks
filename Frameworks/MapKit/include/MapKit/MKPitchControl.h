#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

@class MKMapView;

#ifdef __cplusplus
extern "C" {
#endif

#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
/// Tilts a map.
API_AVAILABLE(macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(ios, watchos, tvos)
@interface MKPitchControl : _MKView
/// Makes one for a map.
+ (nonnull instancetype)pitchControlWithMapView:(nullable MKMapView *)mapView;
/// The map.
@property (nonatomic, weak, nullable) MKMapView *mapView;
@end
#endif

#ifdef __cplusplus
}
#endif
