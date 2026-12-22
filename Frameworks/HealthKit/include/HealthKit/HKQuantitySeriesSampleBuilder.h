#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

@class HKDevice;
@class HKHealthStore;
@class HKQuantity;
@class HKQuantitySample;
@class HKQuantityType;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), watchos(5.0), macCatalyst(13.0), macos(13.0))
@interface HKQuantitySeriesSampleBuilder : NSObject
- (nonnull instancetype)initWithHealthStore:(nonnull HKHealthStore *)healthStore quantityType:(nonnull HKQuantityType *)quantityType startDate:(nonnull NSDate *)startDate device:(nullable HKDevice *)device __attribute__((swift_name("init(healthStore:quantityType:startDate:device:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy) HKQuantityType * _Nonnull quantityType;
@property (readonly, copy) NSDate * _Nonnull startDate;
@property (readonly, copy, nullable) HKDevice *device;
- (BOOL)insertQuantity:(nonnull HKQuantity *)quantity dateInterval:(nonnull NSDateInterval *)dateInterval error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("insert(_:for:)"))) API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0));
- (BOOL)insertQuantity:(nonnull HKQuantity *)quantity date:(nonnull NSDate *)date error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("insert(_:at:)")));
- (void)finishSeriesWithMetadata:(nullable NSDictionary<NSString *,id> *)metadata endDate:(nullable NSDate *)endDate completion:(nonnull void (^)(NSArray<__kindof HKQuantitySample *> * _Nullable __strong, NSError * _Nullable))completion __attribute__((swift_name("finishSeries(metadata:endDate:completion:)")));
- (void)finishSeriesWithMetadata:(nullable NSDictionary<NSString *,id> *)metadata completion:(nonnull void (^)(NSArray<__kindof HKQuantitySample *> * _Nullable __strong, NSError * _Nullable))completion __attribute__((swift_name("finishSeries(metadata:completion:)")));
- (void)discard;
@end

#ifdef __cplusplus
}
#endif
