#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <AppKit/AppKit.h>

@class MKMapView;

#ifdef __cplusplus
extern "C" {
#endif

/// Zooms a map.
API_AVAILABLE(macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(ios, watchos, tvos)
@interface MKZoomControl : NSView
/// Makes one for a map.
+ (nonnull instancetype)zoomControlWithMapView:(nullable MKMapView *)mapView;
/// The map.
@property (nonatomic, weak, nullable) MKMapView *mapView;
@end

#ifdef __cplusplus
}
#endif
