#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKAnnotationView.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The blue dot where the user is.
API_AVAILABLE(ios(14.0), tvos(14.0), macos(11.0)) API_UNAVAILABLE(watchos)
@interface MKUserLocationView : MKAnnotationView
@end

#ifdef __cplusplus
}
#endif
