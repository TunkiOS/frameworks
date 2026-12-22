#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKQuery.h>

@class HKActivitySummary;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(9.3), watchos(2.2), macCatalyst(13.0), macos(13.0))
@interface HKActivitySummaryQuery : HKQuery
@property (copy, nonatomic, nullable) void (^updateHandler)(HKActivitySummaryQuery * _Nonnull __strong, NSArray<HKActivitySummary *> * _Nullable __strong, NSError * _Nullable);
- (nonnull instancetype)initWithPredicate:(nullable NSPredicate *)predicate resultsHandler:(nonnull void (^)(HKActivitySummaryQuery * _Nonnull __strong, NSArray<HKActivitySummary *> * _Nullable __strong, NSError * _Nullable))handler;
@end

#ifdef __cplusplus
}
#endif
