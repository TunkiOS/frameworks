#pragma once
#include <os/availability.h>
#import <CoreMotion/CMGyro.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0), watchos(7.0))
@interface CMRotationRateData : CMLogItem {
@private
    id _internal;
}
@property (readonly, nonatomic) CMRotationRate rotationRate;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0), watchos(7.0))
@interface CMRecordedRotationRateData : CMRotationRateData
@property (readonly) NSDate * _Nonnull startDate;
@end

#ifdef __cplusplus
}
#endif
