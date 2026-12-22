#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKSample.h>

@class HKQuantity;
@class HKQuantityType;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKQuantitySample : HKSample
@property (readonly, copy) HKQuantityType * _Nonnull quantityType;
@property (readonly, copy) HKQuantity * _Nonnull quantity;
@property (readonly, assign) NSInteger count API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(13.0), watchos(5.0));
+ (nonnull instancetype)quantitySampleWithType:(nonnull HKQuantityType *)quantityType quantity:(nonnull HKQuantity *)quantity startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate;
+ (nonnull instancetype)quantitySampleWithType:(nonnull HKQuantityType *)quantityType quantity:(nonnull HKQuantity *)quantity startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate metadata:(nullable NSDictionary<NSString *,id> *)metadata;
+ (nonnull instancetype)quantitySampleWithType:(nonnull HKQuantityType *)quantityType quantity:(nonnull HKQuantity *)quantity startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathQuantity API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathCount API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0));

#ifdef __cplusplus
}
#endif
