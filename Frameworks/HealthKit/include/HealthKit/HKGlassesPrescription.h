#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKVisionPrescription.h>

@class HKDevice;
@class HKQuantity;
@class HKGlassesLensSpecification;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0))
@interface HKGlassesPrescription : HKVisionPrescription <NSSecureCoding, NSCopying>
@property (readonly, copy, nonatomic, nullable) HKGlassesLensSpecification *rightEye;
@property (readonly, copy, nonatomic, nullable) HKGlassesLensSpecification *leftEye;
+ (nonnull instancetype)prescriptionWithRightEyeSpecification:(nullable HKGlassesLensSpecification *)rightEyeSpecification leftEyeSpecification:(nullable HKGlassesLensSpecification *)leftEyeSpecification dateIssued:(nonnull NSDate *)dateIssued expirationDate:(nullable NSDate *)expirationDate device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)prescriptionWithType:(HKVisionPrescriptionType)type dateIssued:(nonnull NSDate *)dateIssued expirationDate:(nullable NSDate *)expirationDate device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
