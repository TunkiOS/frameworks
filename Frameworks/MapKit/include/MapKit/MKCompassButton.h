#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKTypes.h>
#import <AppKit/AppKit.h>

@class MKMapView;

#ifdef __cplusplus
extern "C" {
#endif

/// Shows where north is.
API_AVAILABLE(ios(11), macos(11.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos, tvos)
@interface MKCompassButton : NSView
/// Makes one for a map.
+ (nonnull instancetype)compassButtonWithMapView:(nullable MKMapView *)mapView;
/// The map.
@property (nonatomic, weak, nullable) MKMapView *mapView;
/// When it can be seen.
@property (assign, nonatomic) MKFeatureVisibility compassVisibility;
@end

#ifdef __cplusplus
}
#endif
