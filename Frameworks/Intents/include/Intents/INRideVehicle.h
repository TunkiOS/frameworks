#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class CLLocation;
@class INImage;

#ifdef __cplusplus
extern "C" {
#endif

/// The car of a ride.
API_AVAILABLE(ios(10.0), watchos(3.0)) API_UNAVAILABLE(macos, tvos)
@interface INRideVehicle : NSObject <NSCopying, NSSecureCoding>
/// The location.
@property (readwrite, copy, atomic, nullable) CLLocation *location;
/// The registration plate.
@property (readwrite, copy, atomic, nullable) NSString *registrationPlate;
/// The manufacturer.
@property (readwrite, copy, atomic, nullable) NSString *manufacturer;
/// The model.
@property (readwrite, copy, atomic, nullable) NSString *model;
/// The map annotation image.
@property (readwrite, copy, atomic, nullable) INImage *mapAnnotationImage;
@end

#ifdef __cplusplus
}
#endif
