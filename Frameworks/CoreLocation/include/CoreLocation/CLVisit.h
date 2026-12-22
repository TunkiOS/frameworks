#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLLocation.h>
#import <CoreLocation/CLAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos)
@interface CLVisit : NSObject <NSSecureCoding, NSCopying>
@property (readonly, copy, nonatomic) NSDate * _Nonnull arrivalDate;
@property (readonly, copy, nonatomic) NSDate * _Nonnull departureDate;
@property (readonly, nonatomic) CLLocationCoordinate2D coordinate;
@property (readonly, nonatomic) CLLocationAccuracy horizontalAccuracy;
@end

#ifdef __cplusplus
}
#endif
