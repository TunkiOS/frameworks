#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMMotionActivity.h>
#import <CoreMotion/CMAvailability.h>
#import <CoreMotion/CMAuthorization.h>

typedef void (^CMMotionActivityHandler)(CMMotionActivity * _Nullable) API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(macos, visionos);
typedef void (^CMMotionActivityQueryHandler)(NSArray<CMMotionActivity *> * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(macos, visionos);

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(macos, visionos)
@interface CMMotionActivityManager : NSObject
+ (BOOL)isActivityAvailable;
+ (CMAuthorizationStatus)authorizationStatus __attribute__((visibility("default"))) API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
- (void)queryActivityStartingFromDate:(nonnull NSDate *)start toDate:(nonnull NSDate *)end toQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMMotionActivityQueryHandler)handler;
- (void)startActivityUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMMotionActivityHandler)handler;
- (void)stopActivityUpdates;
@end

#ifdef __cplusplus
}
#endif
