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

/// How a ride is.
API_AVAILABLE(ios(10.0), watchos(3.0)) API_UNAVAILABLE(macos, tvos)
@interface INRideStatus : NSObject <NSCopying, NSSecureCoding>
/// The ride identifier.
@property (readwrite, copy, atomic, nullable) NSString *rideIdentifier;
/// The phase.
@property (assign, readwrite, atomic) INRidePhase phase;
/// The completion status.
@property (readwrite, copy, atomic, nullable) INRideCompletionStatus *completionStatus;
/// The vehicle.
@property (readwrite, copy, atomic, nullable) INRideVehicle *vehicle;
/// The driver.
@property (readwrite, copy, atomic, nullable) INRideDriver *driver;
/// The estimated pickup date.
@property (readwrite, copy, atomic, nullable) NSDate *estimatedPickupDate;
/// The estimated drop off date.
@property (readwrite, copy, atomic, nullable) NSDate *estimatedDropOffDate;
/// The estimated pickup end date.
@property (readwrite, copy, atomic, nullable) NSDate *estimatedPickupEndDate;
/// The scheduled pickup time.
@property (readwrite, copy, atomic, nullable) INDateComponentsRange *scheduledPickupTime API_AVAILABLE(ios(10.3), watchos(3.2));
/// The pickup location.
@property (readwrite, copy, atomic, nullable) CLPlacemark *pickupLocation;
/// The waypoints.
@property (readwrite, copy, atomic, nullable) NSArray<CLPlacemark *> *waypoints;
/// The drop off location.
@property (readwrite, copy, atomic, nullable) CLPlacemark *dropOffLocation;
/// The ride option.
@property (readwrite, copy, atomic, nullable) INRideOption *rideOption;
/// The user activity for canceling in application.
@property (readwrite, atomic, strong, nullable) NSUserActivity *userActivityForCancelingInApplication;
/// The additional action activities.
@property (readwrite, copy, atomic, nullable) NSArray<NSUserActivity *> *additionalActionActivities;
@end

#ifdef __cplusplus
}
#endif
