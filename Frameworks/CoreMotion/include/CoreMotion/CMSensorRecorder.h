#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMRecordedAccelerometerData.h>
#import <CoreMotion/CMAvailability.h>
#import <CoreMotion/CMAuthorization.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(9.0), watchos(2.0)) API_UNAVAILABLE(macos, visionos)
@interface CMSensorDataList : NSObject <NSFastEnumeration>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(9.0), watchos(2.0)) API_UNAVAILABLE(macos, visionos)
@interface CMSensorRecorder : NSObject
+ (BOOL)isAccelerometerRecordingAvailable;
+ (CMAuthorizationStatus)authorizationStatus __attribute__((visibility("default"))) API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
+ (BOOL)isAuthorizedForRecording API_DEPRECATED("No longer supported.", ios(9.0, 11.0), watchos(2.0, 4.0));
- (nullable CMSensorDataList *)accelerometerDataFromDate:(nonnull NSDate *)fromDate toDate:(nonnull NSDate *)toDate;
- (void)recordAccelerometerForDuration:(NSTimeInterval)duration;
@end

#ifdef __cplusplus
}
#endif
