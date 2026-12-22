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

/// Whether headphones are connected.
enum __attribute__((swift_name("CMHeadphoneActivityManager.Status"))) CMHeadphoneActivityStatus : NSInteger {
    /// They aren't.
    CMHeadphoneActivityStatusDisconnected = 0,
    /// They are.
    CMHeadphoneActivityStatusConnected
};
/// Is told when headphones are connected or not.
typedef void (^CMHeadphoneActivityStatusHandler)(CMHeadphoneActivityStatus, NSError * _Nullable) __attribute__((swift_name("CMHeadphoneActivityManager.StatusHandler")));
/// Gets what the user is doing.
typedef void (^CMHeadphoneActivityHandler)(CMMotionActivity * _Nullable __strong, NSError * _Nullable) __attribute__((swift_name("CMHeadphoneActivityManager.ActivityHandler"))) API_UNAVAILABLE(visionos, tvos);

/// Tells what the user does, by their headphones.
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0)) API_UNAVAILABLE(visionos, tvos)
@interface CMHeadphoneActivityManager : NSObject
/// Whether the user lets the program have this data.
+ (CMAuthorizationStatus)authorizationStatus;
/// Whether that can be told.
@property (readonly, getter=isActivityAvailable, nonatomic) BOOL activityAvailable;
/// Whether it is being told.
@property (readonly, getter=isActivityActive, nonatomic) BOOL activityActive;
/// Whether the connection can be followed.
@property (readonly, getter=isStatusAvailable, nonatomic) BOOL statusAvailable;
/// Whether the connection is being followed.
@property (readonly, getter=isStatusActive, nonatomic) BOOL statusActive;
/// Starts to tell what the user does.
- (void)startActivityUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMHeadphoneActivityHandler)handler;
/// Stops telling what the user does.
- (void)stopActivityUpdates;
/// Starts to follow the connection.
- (void)startStatusUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMHeadphoneActivityStatusHandler)handler;
/// Stops following the connection.
- (void)stopStatusUpdates;
@end

#ifdef __cplusplus
}
#endif
