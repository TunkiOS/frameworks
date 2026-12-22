#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKQuery.h>
#import <HealthKit/HKQueryAnchor.h>
#import <HealthKit/HKQueryDescriptor.h>

@class HKDeletedObject;

#define HKAnchoredObjectQueryNoAnchor (0)

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKAnchoredObjectQuery : HKQuery
@property (copy, nonatomic, nullable) void (^updateHandler)(HKAnchoredObjectQuery * _Nonnull __strong, NSArray<__kindof HKSample *> * _Nullable __strong, NSArray<HKDeletedObject *> * _Nullable __strong, HKQueryAnchor * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(9.0), watchos(2.0));
- (nonnull instancetype)initWithType:(nonnull HKSampleType *)type predicate:(nullable NSPredicate *)predicate anchor:(nullable HKQueryAnchor *)anchor limit:(NSUInteger)limit resultsHandler:(nonnull void (^)(HKAnchoredObjectQuery * _Nonnull __strong, NSArray<__kindof HKSample *> * _Nullable __strong, NSArray<HKDeletedObject *> * _Nullable __strong, HKQueryAnchor * _Nullable __strong, NSError * _Nullable))handler API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
- (nonnull instancetype)initWithType:(nonnull HKSampleType *)type predicate:(nullable NSPredicate *)predicate anchor:(NSUInteger)anchor limit:(NSUInteger)limit completionHandler:(nonnull void (^)(HKAnchoredObjectQuery * _Nonnull __strong, NSArray<__kindof HKSample *> * _Nullable __strong, NSUInteger, NSError * _Nullable))handler API_DEPRECATED("No longer supported.", ios(8.0, 9.0));
- (nonnull instancetype)initWithQueryDescriptors:(nonnull NSArray<HKQueryDescriptor *> *)queryDescriptors anchor:(nullable HKQueryAnchor *)anchor limit:(NSInteger)limit resultsHandler:(nonnull void (^)(HKAnchoredObjectQuery * _Nonnull __strong, NSArray<__kindof HKSample *> * _Nullable __strong, NSArray<HKDeletedObject *> * _Nullable __strong, HKQueryAnchor * _Nullable __strong, NSError * _Nullable))handler API_AVAILABLE(ios(15.0), watchos(8.0), macCatalyst(15.0), macos(13.0));
@end

#ifdef __cplusplus
}
#endif
