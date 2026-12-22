#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKSample.h>

@class HKObjectType;
@class HKCorrelationType;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKCorrelation : HKSample
@property (readonly) HKCorrelationType * _Nonnull correlationType;
@property (readonly, copy) NSSet<__kindof HKSample *> * _Nonnull objects;
+ (nonnull instancetype)correlationWithType:(nonnull HKCorrelationType *)correlationType startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate objects:(nonnull NSSet<HKSample *> *)objects;
+ (nonnull instancetype)correlationWithType:(nonnull HKCorrelationType *)correlationType startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate objects:(nonnull NSSet<HKSample *> *)objects metadata:(nullable NSDictionary<NSString *,id> *)metadata;
+ (nonnull instancetype)correlationWithType:(nonnull HKCorrelationType *)correlationType startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate objects:(nonnull NSSet<HKSample *> *)objects device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
- (nonnull NSSet<__kindof HKSample *> *)objectsForType:(nonnull HKObjectType *)objectType;
@end

#ifdef __cplusplus
}
#endif
