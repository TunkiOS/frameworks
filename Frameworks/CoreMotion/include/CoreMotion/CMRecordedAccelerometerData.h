#pragma once
#include <os/availability.h>
#import <CoreMotion/CMAccelerometer.h>

#ifdef __cplusplus
extern "C" {
#endif

/// An acceleration that was recorded.
__attribute__((visibility("default"))) API_AVAILABLE(ios(9.0), watchos(2.0)) API_UNAVAILABLE(macos, tvos)
@interface CMRecordedAccelerometerData : CMAccelerometerData
/// The number of the measurement.
@property (readonly) uint64_t identifier;
/// When it began.
@property (readonly) NSDate * _Nonnull startDate;
@end

#ifdef __cplusplus
}
#endif
