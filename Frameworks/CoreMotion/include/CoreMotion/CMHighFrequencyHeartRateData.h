#pragma once
#include <os/availability.h>
#import <CoreMotion/CMAvailability.h>
#import <CoreMotion/CMLogItem.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CMHighFrequencyHeartRateDataConfidence : NSInteger;
typedef enum CMHighFrequencyHeartRateDataConfidence CMHighFrequencyHeartRateDataConfidence;

enum API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos, tvos) CMHighFrequencyHeartRateDataConfidence : NSInteger {
    CMHighFrequencyHeartRateDataConfidenceLow = 0,
    CMHighFrequencyHeartRateDataConfidenceMedium,
    CMHighFrequencyHeartRateDataConfidenceHigh,
    CMHighFrequencyHeartRateDataConfidenceHighest
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos, tvos, visionos)
@interface CMHighFrequencyHeartRateData : CMLogItem
@property (readonly, nonatomic) double heartRate;
@property (readonly, nonatomic) CMHighFrequencyHeartRateDataConfidence confidence;
@property (readonly, nonatomic, nullable) NSDate *date;
@end

#ifdef __cplusplus
}
#endif
