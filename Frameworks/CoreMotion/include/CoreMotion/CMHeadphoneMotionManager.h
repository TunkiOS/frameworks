#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMDeviceMotion.h>
#import <CoreMotion/CMAvailability.h>
#import <CoreMotion/CMAuthorization.h>

/// Gets the motion of the headphones.
typedef void (^CMHeadphoneDeviceMotionHandler)(CMDeviceMotion * _Nullable __strong, NSError * _Nullable) API_UNAVAILABLE(tvos) __attribute__((swift_name("CMHeadphoneMotionManager.DeviceMotionHandler")));
@protocol CMHeadphoneMotionManagerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

/// Measures how the user's head moves, by their headphones.
__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(14.0), watchos(7.0)) API_UNAVAILABLE(visionos, tvos)
@interface CMHeadphoneMotionManager : NSObject
/// Whether the user lets the program have this data.
+ (CMAuthorizationStatus)authorizationStatus;
/// Is told when headphones are connected or not.
@property (nonatomic, weak, nullable) id<CMHeadphoneMotionManagerDelegate> delegate;
/// Whether the connection is being followed.
@property (readonly, getter=isConnectionStatusActive, nonatomic) BOOL connectionStatusActive;
/// Whether motion can be measured.
@property (readonly, getter=isDeviceMotionAvailable, nonatomic) BOOL deviceMotionAvailable;
/// Whether motion is being measured.
@property (readonly, getter=isDeviceMotionActive, nonatomic) BOOL deviceMotionActive;
/// The latest motion.
@property (readonly, nullable) CMDeviceMotion *deviceMotion;
/// Starts to measure.
- (void)startDeviceMotionUpdates;
/// Starts to measure, and calls a handler each time.
- (void)startDeviceMotionUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMHeadphoneDeviceMotionHandler)handler;
/// Stops measuring.
- (void)stopDeviceMotionUpdates;
/// Starts to follow the connection.
- (void)startConnectionStatusUpdates;
/// Stops following the connection.
- (void)stopConnectionStatusUpdates;
@end

#ifdef __cplusplus
}
#endif
