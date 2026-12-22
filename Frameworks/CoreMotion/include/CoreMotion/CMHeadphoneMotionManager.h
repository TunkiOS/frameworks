#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMDeviceMotion.h>
#import <CoreMotion/CMAvailability.h>
#import <CoreMotion/CMAuthorization.h>

typedef void (^CMHeadphoneDeviceMotionHandler)(CMDeviceMotion * _Nullable __strong, NSError * _Nullable) API_UNAVAILABLE(tvos) __attribute__((swift_name("CMHeadphoneMotionManager.DeviceMotionHandler")));
@protocol CMHeadphoneMotionManagerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(14.0), watchos(7.0)) API_UNAVAILABLE(visionos, tvos)
@interface CMHeadphoneMotionManager : NSObject
+ (CMAuthorizationStatus)authorizationStatus;
@property (nonatomic, weak, nullable) id<CMHeadphoneMotionManagerDelegate> delegate;
@property (readonly, getter=isConnectionStatusActive, nonatomic) BOOL connectionStatusActive;
@property (readonly, getter=isDeviceMotionAvailable, nonatomic) BOOL deviceMotionAvailable;
@property (readonly, getter=isDeviceMotionActive, nonatomic) BOOL deviceMotionActive;
@property (readonly, nullable) CMDeviceMotion *deviceMotion;
- (void)startDeviceMotionUpdates;
- (void)startDeviceMotionUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMHeadphoneDeviceMotionHandler)handler;
- (void)stopDeviceMotionUpdates;
- (void)startConnectionStatusUpdates;
- (void)stopConnectionStatusUpdates;
@end

#ifdef __cplusplus
}
#endif
