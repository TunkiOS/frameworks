#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKQuery.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKSourceQuery : HKQuery
- (nonnull instancetype)initWithSampleType:(nonnull HKSampleType *)sampleType samplePredicate:(nullable NSPredicate *)objectPredicate completionHandler:(nonnull void (^)(HKSourceQuery * _Nonnull __strong, NSSet<HKSource *> * _Nullable __strong, NSError * _Nullable))completionHandler;
@end

#ifdef __cplusplus
}
#endif
