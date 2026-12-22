#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLLocation.h>
#import <CoreLocation/CLCondition.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_private)) __attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(watchos, tvos, visionos)
@interface CLCircularGeographicCondition : CLCondition <NSSecureCoding>
@property (readonly) CLLocationCoordinate2D center;
@property (readonly) CLLocationDistance radius;
- (nonnull instancetype)initWithCenter:(CLLocationCoordinate2D)center radius:(CLLocationDistance)radius;
@end

#ifdef __cplusplus
}
#endif
