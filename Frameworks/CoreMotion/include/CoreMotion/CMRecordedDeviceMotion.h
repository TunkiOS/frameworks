#pragma once
#include <os/availability.h>
#import <CoreMotion/CMDeviceMotion.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A motion that was recorded.
__attribute__((visibility("default"))) API_AVAILABLE(ios(27), watchos(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos)
@interface CMRecordedDeviceMotion : CMDeviceMotion
/// The number of the measurement.
@property (readonly) uint64_t identifier;
/// When it began.
@property (readonly) NSDate * _Nonnull startDate;
@end

#ifdef __cplusplus
}
#endif
