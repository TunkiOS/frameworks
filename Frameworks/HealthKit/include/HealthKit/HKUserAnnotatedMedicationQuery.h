#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKQuery.h>

@class HKUserAnnotatedMedication;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0))
@interface HKUserAnnotatedMedicationQuery : HKQuery
- (nonnull instancetype)initWithPredicate:(nullable NSPredicate *)predicate limit:(NSUInteger)limit resultsHandler:(nonnull void (^)(HKUserAnnotatedMedicationQuery * _Nonnull __strong, __kindof HKUserAnnotatedMedication * _Nullable __strong, BOOL, NSError * _Nullable))resultsHandler;
@end

#ifdef __cplusplus
}
#endif
