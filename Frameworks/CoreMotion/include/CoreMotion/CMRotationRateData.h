#pragma once
#include <os/availability.h>
#import <CoreMotion/CMGyro.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A rotation rate.
__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0), watchos(7.0))
@interface CMRotationRateData : CMLogItem {
@private
    id _internal;
}
/// How fast the device turned.
@property (readonly, nonatomic) CMRotationRate rotationRate;
@end

/// A rotation rate that was recorded.
__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0), watchos(7.0))
@interface CMRecordedRotationRateData : CMRotationRateData
/// When it began.
@property (readonly) NSDate * _Nonnull startDate;
@end

#ifdef __cplusplus
}
#endif
