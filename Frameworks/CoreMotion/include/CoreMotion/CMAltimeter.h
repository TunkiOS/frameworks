#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMAltitude.h>
#import <CoreMotion/CMAvailability.h>
#import <CoreMotion/CMAuthorization.h>
#import <CoreMotion/CMAbsoluteAltitude.h>

typedef void (^CMAltitudeHandler)(CMAltitudeData * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(visionos, macos);
typedef void (^CMAbsoluteAltitudeHandler)(CMAbsoluteAltitudeData * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(15.0), watchos(8.0)) API_UNAVAILABLE(macos, tvos);

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos, visionos)
@interface CMAltimeter : NSObject
+ (BOOL)isRelativeAltitudeAvailable;
+ (CMAuthorizationStatus)authorizationStatus API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
- (void)startRelativeAltitudeUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMAltitudeHandler)handler;
- (void)stopRelativeAltitudeUpdates;
+ (BOOL)isAbsoluteAltitudeAvailable API_AVAILABLE(ios(15.0), watchos(8.0)) API_UNAVAILABLE(macos, tvos);
- (void)startAbsoluteAltitudeUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMAbsoluteAltitudeHandler)handler API_AVAILABLE(ios(15.0), watchos(8.0)) API_UNAVAILABLE(macos, tvos);
- (void)stopAbsoluteAltitudeUpdates API_AVAILABLE(ios(15.0), watchos(8.0)) API_UNAVAILABLE(macos, tvos);
@end

#ifdef __cplusplus
}
#endif
