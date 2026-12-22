#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <AppKit/AppKit.h>

@class MKMapView;

#ifdef __cplusplus
extern "C" {
#endif

/// Tilts a map.
API_AVAILABLE(macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(ios, watchos, tvos)
@interface MKPitchControl : NSView
/// Makes one for a map.
+ (nonnull instancetype)pitchControlWithMapView:(nullable MKMapView *)mapView;
/// The map.
@property (nonatomic, weak, nullable) MKMapView *mapView;
@end

#ifdef __cplusplus
}
#endif
