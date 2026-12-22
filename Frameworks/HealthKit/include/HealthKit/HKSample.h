#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKObject.h>

@class HKSampleType;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKSample : HKObject
@property (readonly, copy) HKSampleType * _Nonnull sampleType;
@property (readonly, strong) NSDate * _Nonnull startDate;
@property (readonly, strong) NSDate * _Nonnull endDate;
@property (readonly) BOOL hasUndeterminedDuration API_AVAILABLE(ios(14.3), macCatalyst(14.3), macos(13.0), watchos(7.2));
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull HKSampleSortIdentifierStartDate API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKSampleSortIdentifierEndDate API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathStartDate API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathEndDate API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0));

#ifdef __cplusplus
}
#endif
