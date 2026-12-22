#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMMotionActivity.h>
#import <CoreMotion/CMAvailability.h>
#import <CoreMotion/CMAuthorization.h>

/// Gets what the user is doing.
typedef void (^CMMotionActivityHandler)(CMMotionActivity * _Nullable) API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(macos, visionos);
/// Gets what the user did.
typedef void (^CMMotionActivityQueryHandler)(NSArray<CMMotionActivity *> * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(macos, visionos);

#ifdef __cplusplus
extern "C" {
#endif

/// Tells what the user does.
__attribute__((visibility("default"))) API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(macos, visionos)
@interface CMMotionActivityManager : NSObject
/// Whether this device can tell.
+ (BOOL)isActivityAvailable;
/// Whether the user lets the program have this data.
+ (CMAuthorizationStatus)authorizationStatus __attribute__((visibility("default"))) API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
/// Finds what the user did between two dates.
- (void)queryActivityStartingFromDate:(nonnull NSDate *)start toDate:(nonnull NSDate *)end toQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMMotionActivityQueryHandler)handler;
/// Starts to tell of changes.
- (void)startActivityUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMMotionActivityHandler)handler;
/// Stops telling of changes.
- (void)stopActivityUpdates;
@end

#ifdef __cplusplus
}
#endif
