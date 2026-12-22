#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

@class HKAudiogramSensitivityPointClampingRange;
@class HKAudiogramSensitivityTest;
@class HKQuantity;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0))
@interface HKAudiogramSensitivityPoint : NSObject <NSSecureCoding>
@property (readonly, copy) HKQuantity * _Nonnull frequency;
@property (readonly, copy, nullable) HKQuantity *leftEarSensitivity API_DEPRECATED("No longer supported.", ios(13.0, 18.1), watchos(6.0, 11.1));
@property (readonly, copy, nullable) HKQuantity *rightEarSensitivity API_DEPRECATED("No longer supported.", ios(13.0, 18.1), watchos(6.0, 11.1));
@property (readonly, copy, nonatomic) NSArray<HKAudiogramSensitivityTest *> * _Nonnull tests API_AVAILABLE(ios(18.1), macCatalyst(18.1), macos(15.1), watchos(11.1), visionos(2.1));
+ (nullable instancetype)sensitivityPointWithFrequency:(nonnull HKQuantity *)frequency leftEarSensitivity:(nullable HKQuantity *)leftEarSensitivity rightEarSensitivity:(nullable HKQuantity *)rightEarSensitivity error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", ios(13.0, 18.1), watchos(6.0, 11.1));
+ (nullable instancetype)sensitivityPointWithFrequency:(nonnull HKQuantity *)frequency tests:(nonnull NSArray<HKAudiogramSensitivityTest *> *)tests error:(NSError * _Nullable * _Nullable)errorOut API_AVAILABLE(ios(18.1), watchos(11.1), macCatalyst(18.1), macos(15.1), visionos(2.1));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
