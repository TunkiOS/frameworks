#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKSeriesBuilder.h>

@class HKHealthStore;
@class HKDevice;
@class HKHeartbeatSeriesSample;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0))
@interface HKHeartbeatSeriesBuilder : HKSeriesBuilder
@property (readonly, class) NSUInteger maximumCount;
- (nonnull instancetype)initWithHealthStore:(nonnull HKHealthStore *)healthStore device:(nullable HKDevice *)device startDate:(nonnull NSDate *)startDate __attribute__((objc_designated_initializer));
- (void)addHeartbeatWithTimeIntervalSinceSeriesStartDate:(NSTimeInterval)timeIntervalSinceStart precededByGap:(BOOL)precededByGap completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_name("addHeartbeat(at:precededByGap:)"))) __attribute__((swift_async_error(zero_argument, 1)));
- (void)addMetadata:(nonnull NSDictionary<NSString *,id> *)metadata completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1)));
- (void)finishSeriesWithCompletion:(nonnull void (^)(HKHeartbeatSeriesSample * _Nullable __strong, NSError * _Nullable))completion;
@end

#ifdef __cplusplus
}
#endif
