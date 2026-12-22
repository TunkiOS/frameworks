#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKObject.h>
#import <HealthKit/HKSample.h>

@class HKCategoryType;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKCategorySample : HKSample
@property (readonly, strong) HKCategoryType * _Nonnull categoryType;
@property (readonly) NSInteger value;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)categorySampleWithType:(nonnull HKCategoryType *)type value:(NSInteger)value startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate metadata:(nullable NSDictionary<NSString *,id> *)metadata;
+ (nonnull instancetype)categorySampleWithType:(nonnull HKCategoryType *)type value:(NSInteger)value startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate;
+ (nonnull instancetype)categorySampleWithType:(nonnull HKCategoryType *)type value:(NSInteger)value startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathCategoryValue API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0));

#ifdef __cplusplus
}
#endif
