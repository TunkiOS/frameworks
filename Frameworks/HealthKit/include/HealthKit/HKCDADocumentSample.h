#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKDocumentSample.h>

@class HKCDADocument;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), macos(13.0)) API_UNAVAILABLE(watchos)
@interface HKCDADocumentSample : HKDocumentSample
@property (readonly, nullable) HKCDADocument *document;
+ (nullable instancetype)CDADocumentSampleWithData:(nonnull NSData *)documentData startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate metadata:(nullable NSDictionary<NSString *,id> *)metadata validationError:(NSError * _Nullable * _Nullable)validationError API_UNAVAILABLE(watchos);
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(13.0)) API_UNAVAILABLE(watchos)
@interface HKCDADocument : NSObject
@property (readonly, copy, nullable) NSData *documentData API_AVAILABLE(ios(10.0), macCatalyst(13.0), macos(13.0));
@property (readonly, copy) NSString * _Nonnull title API_AVAILABLE(ios(10.0), macCatalyst(13.0), macos(13.0));
@property (readonly, copy) NSString * _Nonnull patientName API_AVAILABLE(ios(10.0), macCatalyst(13.0), macos(13.0));
@property (readonly, copy) NSString * _Nonnull authorName API_AVAILABLE(ios(10.0), macCatalyst(13.0), macos(13.0));
@property (readonly, copy) NSString * _Nonnull custodianName API_AVAILABLE(ios(10.0), macCatalyst(13.0), macos(13.0));
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathCDATitle API_AVAILABLE(ios(10.0), watchos(3.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathCDAPatientName API_AVAILABLE(ios(10.0), watchos(3.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathCDAAuthorName API_AVAILABLE(ios(10.0), watchos(3.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathCDACustodianName API_AVAILABLE(ios(10.0), watchos(3.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKDetailedCDAValidationErrorKey API_AVAILABLE(ios(10.0), watchos(3.0), macCatalyst(13.0), macos(13.0));

#ifdef __cplusplus
}
#endif
