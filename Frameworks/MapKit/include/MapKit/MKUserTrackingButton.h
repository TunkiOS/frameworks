#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

#if !TARGET_OS_OSX

@class MKMapView;

#ifdef __cplusplus
extern "C" {
#endif

/// A button that makes a map follow the person.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, macos, watchos)
@interface MKUserTrackingButton : UIView
/// Makes the button of a map.
+ (nonnull instancetype)userTrackingButtonWithMapView:(nullable MKMapView *)mapView;
/// The map that follows.
@property (nonatomic, weak, nullable) MKMapView *mapView;
@end

#ifdef __cplusplus
}
#endif
#endif
