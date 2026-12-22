#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMMotionActivity.h>
#import <CoreMotion/CMAvailability.h>
#import <CoreMotion/CMAuthorization.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CMHeadphoneActivityStatus : NSInteger;
typedef enum CMHeadphoneActivityStatus CMHeadphoneActivityStatus;

enum __attribute__((swift_name("CMHeadphoneActivityManager.Status"))) CMHeadphoneActivityStatus : NSInteger {
    CMHeadphoneActivityStatusDisconnected = 0,
    CMHeadphoneActivityStatusConnected
};
typedef void (^CMHeadphoneActivityStatusHandler)(CMHeadphoneActivityStatus, NSError * _Nullable) __attribute__((swift_name("CMHeadphoneActivityManager.StatusHandler")));
typedef void (^CMHeadphoneActivityHandler)(CMMotionActivity * _Nullable __strong, NSError * _Nullable) __attribute__((swift_name("CMHeadphoneActivityManager.ActivityHandler"))) API_UNAVAILABLE(visionos, tvos);

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0)) API_UNAVAILABLE(visionos, tvos)
@interface CMHeadphoneActivityManager : NSObject
+ (CMAuthorizationStatus)authorizationStatus;
@property (readonly, getter=isActivityAvailable, nonatomic) BOOL activityAvailable;
@property (readonly, getter=isActivityActive, nonatomic) BOOL activityActive;
@property (readonly, getter=isStatusAvailable, nonatomic) BOOL statusAvailable;
@property (readonly, getter=isStatusActive, nonatomic) BOOL statusActive;
- (void)startActivityUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMHeadphoneActivityHandler)handler;
- (void)stopActivityUpdates;
- (void)startStatusUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMHeadphoneActivityStatusHandler)handler;
- (void)stopStatusUpdates;
@end

#ifdef __cplusplus
}
#endif
