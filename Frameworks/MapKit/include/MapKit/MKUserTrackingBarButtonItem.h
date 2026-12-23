#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

#if !TARGET_OS_OSX

@class MKMapView;

#ifdef __cplusplus
extern "C" {
#endif

/// A button for a bar that makes a map follow the person.
__attribute__((visibility("default"))) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(tvos, watchos)
@interface MKUserTrackingBarButtonItem : UIBarButtonItem
/// Makes the button of a map.
- (nonnull instancetype)initWithMapView:(nullable MKMapView *)mapView __attribute__((objc_designated_initializer));
/// The map that follows.
@property (nonatomic, strong, nullable) MKMapView *mapView;
@end

#ifdef __cplusplus
}
#endif
#endif
