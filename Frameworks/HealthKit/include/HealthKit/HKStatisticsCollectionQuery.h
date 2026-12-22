#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKQuery.h>
#import <HealthKit/HKStatistics.h>

@class HKStatistics;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKStatisticsCollection : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable HKStatistics *)statisticsForDate:(nonnull NSDate *)date;
- (void)enumerateStatisticsFromDate:(nonnull NSDate *)startDate toDate:(nonnull NSDate *)endDate withBlock:(nonnull void (^)(HKStatistics * _Nonnull __strong, BOOL * _Nonnull))block;
- (nonnull NSArray<HKStatistics *> *)statistics;
- (nonnull NSSet<HKSource *> *)sources;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKStatisticsCollectionQuery : HKQuery
@property (readonly, strong) NSDate * _Nonnull anchorDate;
@property (readonly) HKStatisticsOptions options;
@property (readonly, copy) NSDateComponents * _Nonnull intervalComponents;
@property (copy, nonatomic, nullable) void (^initialResultsHandler)(HKStatisticsCollectionQuery * _Nonnull __strong, HKStatisticsCollection * _Nullable __strong, NSError * _Nullable);
@property (copy, nonatomic, nullable) void (^statisticsUpdateHandler)(HKStatisticsCollectionQuery * _Nonnull __strong, HKStatistics * _Nullable __strong, HKStatisticsCollection * _Nullable __strong, NSError * _Nullable);
- (nonnull instancetype)initWithQuantityType:(nonnull HKQuantityType *)quantityType quantitySamplePredicate:(nullable NSPredicate *)quantitySamplePredicate options:(HKStatisticsOptions)options anchorDate:(nonnull NSDate *)anchorDate intervalComponents:(nonnull NSDateComponents *)intervalComponents;
@end

#ifdef __cplusplus
}
#endif
