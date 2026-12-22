#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKQuantity.h>
#import <HealthKit/HKSample.h>

@class HKAudiogramSensitivityPoint;
@class HKAudiogramSensitivityPointClampingRange;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0))
@interface HKAudiogramSample : HKSample
@property (readonly, copy) NSArray<HKAudiogramSensitivityPoint *> * _Nonnull sensitivityPoints;
+ (nonnull instancetype)audiogramSampleWithSensitivityPoints:(nonnull NSArray<HKAudiogramSensitivityPoint *> *)sensitivityPoints startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate metadata:(nullable NSDictionary<NSString *,id> *)metadata API_DEPRECATED("No longer supported.", ios(13.0, 18.1), watchos(6.0, 11.1));
+ (nonnull instancetype)audiogramSampleWithSensitivityPoints:(nonnull NSArray<HKAudiogramSensitivityPoint *> *)sensitivityPoints startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata API_AVAILABLE(ios(18.1), watchos(11.1), macCatalyst(18.1), macos(15.1), visionos(2.1));
@end

#ifdef __cplusplus
}
#endif
