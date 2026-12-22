#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class CLLocation;
@class INImage;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), watchos(3.0)) API_UNAVAILABLE(macos, tvos)
@interface INRideVehicle : NSObject <NSCopying, NSSecureCoding>
@property (readwrite, copy, atomic, nullable) CLLocation *location;
@property (readwrite, copy, atomic, nullable) NSString *registrationPlate;
@property (readwrite, copy, atomic, nullable) NSString *manufacturer;
@property (readwrite, copy, atomic, nullable) NSString *model;
@property (readwrite, copy, atomic, nullable) INImage *mapAnnotationImage;
@end

#ifdef __cplusplus
}
#endif
