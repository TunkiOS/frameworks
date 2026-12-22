#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

@class HKSource;
@class HKSourceRevision;
@class HKDevice;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKObject : NSObject <NSSecureCoding>
@property (readonly, strong) NSUUID * _Nonnull UUID;
@property (readonly, strong) HKSource *source API_DEPRECATED("No longer supported.", ios(8.0, 9.0));
@property (readonly, strong) HKSourceRevision * _Nonnull sourceRevision API_AVAILABLE(ios(9.0), macCatalyst(13.0), macos(13.0), watchos(2.0));
@property (readonly, strong, nullable) HKDevice *device API_AVAILABLE(ios(9.0), macCatalyst(13.0), macos(13.0), watchos(2.0));
@property (readonly, copy, nullable) NSDictionary<NSString *,id> *metadata;
- (nonnull instancetype)init __attribute__((unavailable));
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathUUID API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathSource API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathMetadata API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathCorrelation API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathWorkout API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathDevice API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathSourceRevision API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathWorkoutEffortRelationship API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0));

#ifdef __cplusplus
}
#endif
