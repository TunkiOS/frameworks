#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKQuery.h>

@class HKHeartbeatSeriesSample;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0))
@interface HKHeartbeatSeriesQuery : HKQuery
- (nonnull instancetype)initWithHeartbeatSeries:(nonnull HKHeartbeatSeriesSample *)heartbeatSeries dataHandler:(nonnull void (^)(HKHeartbeatSeriesQuery * _Nonnull __strong, NSTimeInterval, BOOL, BOOL, NSError * _Nullable))dataHandler __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
