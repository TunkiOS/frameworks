#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

@class HKQuantity;
@class HKQuantityType;
@class HKSource;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) HKStatisticsOptions : NSUInteger;
typedef enum HKStatisticsOptions HKStatisticsOptions;

enum API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0)) HKStatisticsOptions : NSUInteger {
    HKStatisticsOptionNone = 0,
    HKStatisticsOptionSeparateBySource = 1 << 0,
    HKStatisticsOptionDiscreteAverage = 1 << 1,
    HKStatisticsOptionDiscreteMin = 1 << 2,
    HKStatisticsOptionDiscreteMax = 1 << 3,
    HKStatisticsOptionCumulativeSum = 1 << 4,
    HKStatisticsOptionMostRecent API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0)) = 1 << 5,
    HKStatisticsOptionDiscreteMostRecent API_DEPRECATED("No longer supported.", ios(12.0, 13.0), watchos(5.0, 6.0)) = HKStatisticsOptionMostRecent,
    HKStatisticsOptionDuration API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0)) = 1 << 6
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKStatistics : NSObject <NSSecureCoding, NSCopying>
@property (readonly, strong) HKQuantityType * _Nonnull quantityType;
@property (readonly, strong) NSDate * _Nonnull startDate;
@property (readonly, strong) NSDate * _Nonnull endDate;
@property (readonly, strong, nullable) NSArray<HKSource *> *sources;
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable HKQuantity *)averageQuantityForSource:(nonnull HKSource *)source;
- (nullable HKQuantity *)averageQuantity;
- (nullable HKQuantity *)minimumQuantityForSource:(nonnull HKSource *)source;
- (nullable HKQuantity *)minimumQuantity;
- (nullable HKQuantity *)maximumQuantityForSource:(nonnull HKSource *)source;
- (nullable HKQuantity *)maximumQuantity;
- (nullable HKQuantity *)mostRecentQuantityForSource:(nonnull HKSource *)source API_AVAILABLE(ios(12.0), watchos(5.0), macCatalyst(13.0), macos(13.0));
- (nullable HKQuantity *)mostRecentQuantity API_AVAILABLE(ios(12.0), watchos(5.0), macCatalyst(13.0), macos(13.0));
- (nullable NSDateInterval *)mostRecentQuantityDateIntervalForSource:(nonnull HKSource *)source API_AVAILABLE(ios(12.0), watchos(5.0), macCatalyst(13.0), macos(13.0));
- (nullable NSDateInterval *)mostRecentQuantityDateInterval API_AVAILABLE(ios(12.0), watchos(5.0), macCatalyst(13.0), macos(13.0));
- (nullable HKQuantity *)sumQuantityForSource:(nonnull HKSource *)source;
- (nullable HKQuantity *)sumQuantity;
- (nullable HKQuantity *)duration API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0));
- (nullable HKQuantity *)durationForSource:(nonnull HKSource *)source API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0));
@end

#ifdef __cplusplus
}
#endif
