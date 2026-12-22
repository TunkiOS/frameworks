#pragma once
#include <os/availability.h>
#import <MapKit/MKMapConfiguration.h>
#import <MapKit/MKPointOfInterestFilter.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface MKHybridMapConfiguration : MKMapConfiguration
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithElevationStyle:(MKMapElevationStyle)elevationStyle;
@property (copy, nonatomic, nullable) MKPointOfInterestFilter *pointOfInterestFilter;
@property (nonatomic) BOOL showsTraffic;
@end

#ifdef __cplusplus
}
#endif
