#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKQuery.h>

@class HKCorrelationType;
@class HKCorrelation;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKCorrelationQuery : HKQuery
@property (readonly, copy) HKCorrelationType * _Nonnull correlationType;
@property (readonly, copy, nullable) NSDictionary<__kindof HKSampleType *,NSPredicate *> *samplePredicates;
- (nonnull instancetype)initWithType:(nonnull HKCorrelationType *)correlationType predicate:(nullable NSPredicate *)predicate samplePredicates:(nullable NSDictionary<HKSampleType *,NSPredicate *> *)samplePredicates completion:(nonnull void (^)(HKCorrelationQuery * _Nonnull __strong, NSArray<HKCorrelation *> * _Nullable __strong, NSError * _Nullable))completion;
@end

#ifdef __cplusplus
}
#endif
