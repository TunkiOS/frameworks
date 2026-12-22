#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(27.0), watchos(27.0)) API_UNAVAILABLE(visionos)
@interface HKLiveWorkoutZoneUpdate : NSObject
@property (readonly, copy, nonatomic, nullable) NSDate *lastSampleProcessedDate;
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
