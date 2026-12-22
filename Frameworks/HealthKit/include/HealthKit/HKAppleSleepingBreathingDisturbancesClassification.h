#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

@class HKQuantity;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) HKAppleSleepingBreathingDisturbancesClassification : NSInteger;
typedef enum HKAppleSleepingBreathingDisturbancesClassification HKAppleSleepingBreathingDisturbancesClassification;

enum API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0)) HKAppleSleepingBreathingDisturbancesClassification : NSInteger {
    HKAppleSleepingBreathingDisturbancesClassificationNotElevated,
    HKAppleSleepingBreathingDisturbancesClassificationElevated
};
__attribute__((visibility("default"))) extern NSNumber * _Nullable HKAppleSleepingBreathingDisturbancesClassificationForQuantity(HKQuantity * _Nonnull value) API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0)) __attribute__((swift_private));
__attribute__((visibility("default"))) extern HKQuantity * _Nonnull HKAppleSleepingBreathingDisturbancesMinimumQuantityForClassification(HKAppleSleepingBreathingDisturbancesClassification classification) API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0)) __attribute__((swift_name("getter:HKAppleSleepingBreathingDisturbancesClassification.minimum(self:)")));

#ifdef __cplusplus
}
#endif
