#pragma once
#include <os/availability.h>
#import <CoreLocation/CLAvailability.h>
#import <CoreLocation/CLLocation.h>
#import <Foundation/Foundation.h>

typedef double CLHeadingComponentValue;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const CLLocationDegrees kCLHeadingFilterNone;

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.7), ios(3.0), watchos(2.0)) API_UNAVAILABLE(tvos, visionos)
@interface CLHeading : NSObject <NSCopying, NSSecureCoding> {
@private
    id _internal;
}
@property (readonly, nonatomic) CLLocationDirection magneticHeading;
@property (readonly, nonatomic) CLLocationDirection trueHeading;
@property (readonly, nonatomic) CLLocationDirection headingAccuracy;
@property (readonly, nonatomic) CLHeadingComponentValue x;
@property (readonly, nonatomic) CLHeadingComponentValue y;
@property (readonly, nonatomic) CLHeadingComponentValue z;
@property (readonly, copy, nonatomic) NSDate * _Nonnull timestamp;
@end

#ifdef __cplusplus
}
#endif
