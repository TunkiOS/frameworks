#pragma once
#include <os/availability.h>
#import <MapKit/MKMapConfiguration.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A map of photographs.
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface MKImageryMapConfiguration : MKMapConfiguration
/// Makes a flat one.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes one with or without hills.
- (nonnull instancetype)initWithElevationStyle:(MKMapElevationStyle)elevationStyle;
@end

#ifdef __cplusplus
}
#endif
