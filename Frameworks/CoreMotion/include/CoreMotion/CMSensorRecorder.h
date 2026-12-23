#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMRecordedAccelerometerData.h>
#import <CoreMotion/CMAvailability.h>
#import <CoreMotion/CMAuthorization.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Measurements to go through one after another.
__attribute__((visibility("default"))) API_AVAILABLE(ios(9.0), watchos(2.0)) API_UNAVAILABLE(macos, visionos)
@interface CMSensorDataList : NSObject <NSFastEnumeration>
@end

/// Records acceleration even while the program doesn't run.
__attribute__((visibility("default"))) API_AVAILABLE(ios(9.0), watchos(2.0)) API_UNAVAILABLE(macos, visionos)
@interface CMSensorRecorder : NSObject
/// Whether this device can.
+ (BOOL)isAccelerometerRecordingAvailable;
/// Whether the user lets the program have this data.
+ (CMAuthorizationStatus)authorizationStatus __attribute__((visibility("default"))) API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
/// Whether the user lets the program record.
+ (BOOL)isAuthorizedForRecording API_DEPRECATED("No longer supported.", ios(9.0, 11.0), watchos(2.0, 4.0));
/// What was recorded between two dates, or nil.
- (nullable CMSensorDataList *)accelerometerDataFromDate:(nonnull NSDate *)fromDate toDate:(nonnull NSDate *)toDate;
/// Records for some seconds.
- (void)recordAccelerometerForDuration:(NSTimeInterval)duration;
@end

#ifdef __cplusplus
}
#endif
