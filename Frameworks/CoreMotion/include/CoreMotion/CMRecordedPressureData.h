#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMAmbientPressure.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, visionos)
@interface CMRecordedPressureData : CMAmbientPressureData
@property (readonly) uint64_t identifier;
@property (readonly) NSDate * _Nonnull startDate;
@end

#ifdef __cplusplus
}
#endif
