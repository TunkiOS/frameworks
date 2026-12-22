#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKQuery.h>
#import <HealthKit/HKVerifiableClinicalRecord.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(13.0)) API_UNAVAILABLE(watchos)
@interface HKVerifiableClinicalRecordQuery : HKQuery
@property (readonly, copy) NSArray<NSString *> * _Nonnull recordTypes;
@property (readonly, copy) NSArray<HKVerifiableClinicalRecordSourceType> * _Nonnull sourceTypes API_AVAILABLE(ios(15.4), macCatalyst(15.4), macos(13.0));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithRecordTypes:(nonnull NSArray<NSString *> *)recordTypes predicate:(nullable NSPredicate *)predicate resultsHandler:(nonnull void (^)(HKVerifiableClinicalRecordQuery * _Nonnull __strong, NSArray<HKVerifiableClinicalRecord *> * _Nullable __strong, NSError * _Nullable))resultsHandler;
- (nonnull instancetype)initWithRecordTypes:(nonnull NSArray<NSString *> *)recordTypes sourceTypes:(nonnull NSArray<HKVerifiableClinicalRecordSourceType> *)sourceTypes predicate:(nullable NSPredicate *)predicate resultsHandler:(nonnull void (^)(HKVerifiableClinicalRecordQuery * _Nonnull __strong, NSArray<HKVerifiableClinicalRecord *> * _Nullable __strong, NSError * _Nullable))resultsHandler API_AVAILABLE(ios(15.4), macCatalyst(15.4), macos(13.0));
@end

#ifdef __cplusplus
}
#endif
