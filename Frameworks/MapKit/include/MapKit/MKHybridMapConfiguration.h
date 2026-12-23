#pragma once
#include <os/availability.h>
#import <MapKit/MKMapConfiguration.h>
#import <MapKit/MKPointOfInterestFilter.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A map of photographs with names on it.
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface MKHybridMapConfiguration : MKMapConfiguration
/// Makes a flat one.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes one with or without hills.
- (nonnull instancetype)initWithElevationStyle:(MKMapElevationStyle)elevationStyle;
/// Which points of interest to show or find, or nil for all.
@property (copy, nonatomic, nullable) MKPointOfInterestFilter *pointOfInterestFilter;
/// Whether to show how the traffic is.
@property (nonatomic) BOOL showsTraffic;
@end

#ifdef __cplusplus
}
#endif
