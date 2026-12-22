#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKQuery.h>
#import <HealthKit/HKQueryDescriptor.h>

#ifdef __cplusplus
extern "C" {
#endif

static const NSUInteger HKObjectQueryNoLimit = 0;

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKSampleQuery : HKQuery
@property (readonly) NSUInteger limit;
@property (readonly, copy, nullable) NSArray<NSSortDescriptor *> *sortDescriptors;
- (nonnull instancetype)initWithSampleType:(nonnull HKSampleType *)sampleType predicate:(nullable NSPredicate *)predicate limit:(NSUInteger)limit sortDescriptors:(nullable NSArray<NSSortDescriptor *> *)sortDescriptors resultsHandler:(nonnull void (^)(HKSampleQuery * _Nonnull __strong, NSArray<__kindof HKSample *> * _Nullable __strong, NSError * _Nullable))resultsHandler;
- (nonnull instancetype)initWithQueryDescriptors:(nonnull NSArray<HKQueryDescriptor *> *)queryDescriptors limit:(NSInteger)limit resultsHandler:(nonnull void (^)(HKSampleQuery * _Nonnull __strong, NSArray<__kindof HKSample *> * _Nullable __strong, NSError * _Nullable))resultsHandler API_AVAILABLE(ios(15.0), watchos(8.0), macCatalyst(15.0), macos(13.0));
- (nonnull instancetype)initWithQueryDescriptors:(nonnull NSArray<HKQueryDescriptor *> *)queryDescriptors limit:(NSInteger)limit sortDescriptors:(nonnull NSArray<NSSortDescriptor *> *)sortDescriptors resultsHandler:(nonnull void (^)(HKSampleQuery * _Nonnull __strong, NSArray<__kindof HKSample *> * _Nullable __strong, NSError * _Nullable))resultsHandler API_AVAILABLE(ios(15.0), watchos(8.0), macCatalyst(15.0), macos(13.0));
@end

#ifdef __cplusplus
}
#endif
