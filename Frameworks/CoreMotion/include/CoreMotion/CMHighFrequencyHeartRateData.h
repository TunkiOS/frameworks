#pragma once
#include <os/availability.h>
#import <CoreMotion/CMAvailability.h>
#import <CoreMotion/CMLogItem.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CMHighFrequencyHeartRateDataConfidence : NSInteger;
typedef enum CMHighFrequencyHeartRateDataConfidence CMHighFrequencyHeartRateDataConfidence;

/// How sure a heart rate is.
enum API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos, tvos) CMHighFrequencyHeartRateDataConfidence : NSInteger {
    /// Not very.
    CMHighFrequencyHeartRateDataConfidenceLow = 0,
    /// Rather sure.
    CMHighFrequencyHeartRateDataConfidenceMedium,
    /// Sure.
    CMHighFrequencyHeartRateDataConfidenceHigh,
    /// As sure as can be.
    CMHighFrequencyHeartRateDataConfidenceHighest
};

/// A heart rate.
__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos, tvos, visionos)
@interface CMHighFrequencyHeartRateData : CMLogItem
/// Beats a minute.
@property (readonly, nonatomic) double heartRate;
/// How sure it is.
@property (readonly, nonatomic) CMHighFrequencyHeartRateDataConfidence confidence;
/// When it was measured.
@property (readonly, nonatomic, nullable) NSDate *date;
@end

#ifdef __cplusplus
}
#endif
