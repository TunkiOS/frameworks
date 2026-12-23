#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMAltitude.h>
#import <CoreMotion/CMAvailability.h>
#import <CoreMotion/CMAuthorization.h>
#import <CoreMotion/CMAbsoluteAltitude.h>

/// Gets changes of the altitude.
typedef void (^CMAltitudeHandler)(CMAltitudeData * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(visionos, macos);
/// Gets altitudes above sea level.
typedef void (^CMAbsoluteAltitudeHandler)(CMAbsoluteAltitudeData * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(15.0), watchos(8.0)) API_UNAVAILABLE(macos, tvos);

#ifdef __cplusplus
extern "C" {
#endif

/// Measures how high the device is, by the pressure of the air.
__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos, visionos)
@interface CMAltimeter : NSObject
/// Whether changes can be measured.
+ (BOOL)isRelativeAltitudeAvailable;
/// Whether the user lets the program have this data.
+ (CMAuthorizationStatus)authorizationStatus API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
/// Starts to measure changes from here.
- (void)startRelativeAltitudeUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMAltitudeHandler)handler;
/// Stops measuring changes.
- (void)stopRelativeAltitudeUpdates;
/// Whether the altitude above sea level can be measured.
+ (BOOL)isAbsoluteAltitudeAvailable API_AVAILABLE(ios(15.0), watchos(8.0)) API_UNAVAILABLE(macos, tvos);
/// Starts to measure the altitude above sea level.
- (void)startAbsoluteAltitudeUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMAbsoluteAltitudeHandler)handler API_AVAILABLE(ios(15.0), watchos(8.0)) API_UNAVAILABLE(macos, tvos);
/// Stops measuring the altitude above sea level.
- (void)stopAbsoluteAltitudeUpdates API_AVAILABLE(ios(15.0), watchos(8.0)) API_UNAVAILABLE(macos, tvos);
@end

#ifdef __cplusplus
}
#endif
