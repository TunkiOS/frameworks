#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKQuery.h>
#import <HealthKit/HKQueryDescriptor.h>

typedef void (^HKObserverQueryCompletionHandler)(void);

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKObserverQuery : HKQuery
- (nonnull instancetype)initWithSampleType:(nonnull HKSampleType *)sampleType predicate:(nullable NSPredicate *)predicate updateHandler:(nonnull void (^)(HKObserverQuery * _Nonnull __strong, HKObserverQueryCompletionHandler _Nonnull __strong, NSError * _Nullable))updateHandler;
- (nonnull instancetype)initWithQueryDescriptors:(nonnull NSArray<HKQueryDescriptor *> *)queryDescriptors updateHandler:(nonnull void (^)(HKObserverQuery * _Nonnull __strong, NSSet<HKSampleType *> * _Nullable __strong, HKObserverQueryCompletionHandler _Nonnull __strong, NSError * _Nullable))updateHandler API_AVAILABLE(ios(15.0), watchos(8.0), macCatalyst(15.0), macos(13.0));
@end

#ifdef __cplusplus
}
#endif
