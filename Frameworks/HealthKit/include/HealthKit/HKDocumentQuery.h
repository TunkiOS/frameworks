#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKQuery.h>

@class HKDocumentSample;
@class HKDocumentType;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), macos(13.0))
@interface HKDocumentQuery : HKQuery
@property (readonly) NSUInteger limit;
@property (readonly, copy, nullable) NSArray<NSSortDescriptor *> *sortDescriptors;
@property (readonly) BOOL includeDocumentData;
- (nonnull instancetype)initWithDocumentType:(nonnull HKDocumentType *)documentType predicate:(nullable NSPredicate *)predicate limit:(NSUInteger)limit sortDescriptors:(nullable NSArray<NSSortDescriptor *> *)sortDescriptors includeDocumentData:(BOOL)includeDocumentData resultsHandler:(nonnull void (^)(HKDocumentQuery * _Nonnull __strong, NSArray<__kindof HKDocumentSample *> * _Nullable __strong, BOOL, NSError * _Nullable))resultsHandler;
@end

#ifdef __cplusplus
}
#endif
