#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INRidePhase.h>

@class CLPlacemark;
@class INDateComponentsRange;
@class INRideVehicle;
@class INRideDriver;
@class INRideOption;
@class INRideCompletionStatus;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), watchos(3.0)) API_UNAVAILABLE(macos, tvos)
@interface INRideStatus : NSObject <NSCopying, NSSecureCoding>
@property (readwrite, copy, atomic, nullable) NSString *rideIdentifier;
@property (assign, readwrite, atomic) INRidePhase phase;
@property (readwrite, copy, atomic, nullable) INRideCompletionStatus *completionStatus;
@property (readwrite, copy, atomic, nullable) INRideVehicle *vehicle;
@property (readwrite, copy, atomic, nullable) INRideDriver *driver;
@property (readwrite, copy, atomic, nullable) NSDate *estimatedPickupDate;
@property (readwrite, copy, atomic, nullable) NSDate *estimatedDropOffDate;
@property (readwrite, copy, atomic, nullable) NSDate *estimatedPickupEndDate;
@property (readwrite, copy, atomic, nullable) INDateComponentsRange *scheduledPickupTime API_AVAILABLE(ios(10.3), watchos(3.2));
@property (readwrite, copy, atomic, nullable) CLPlacemark *pickupLocation;
@property (readwrite, copy, atomic, nullable) NSArray<CLPlacemark *> *waypoints;
@property (readwrite, copy, atomic, nullable) CLPlacemark *dropOffLocation;
@property (readwrite, copy, atomic, nullable) INRideOption *rideOption;
@property (readwrite, atomic, strong, nullable) NSUserActivity *userActivityForCancelingInApplication;
@property (readwrite, copy, atomic, nullable) NSArray<NSUserActivity *> *additionalActionActivities;
@end

#ifdef __cplusplus
}
#endif
