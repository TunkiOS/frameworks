#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKVisionPrescription.h>

@class HKContactsLensSpecification;
@class HKDevice;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0))
@interface HKContactsPrescription : HKVisionPrescription <NSSecureCoding, NSCopying>
@property (readonly, copy, nonatomic, nullable) HKContactsLensSpecification *rightEye;
@property (readonly, copy, nonatomic, nullable) HKContactsLensSpecification *leftEye;
@property (readonly, copy, nonatomic) NSString * _Nonnull brand;
+ (nonnull instancetype)prescriptionWithRightEyeSpecification:(nullable HKContactsLensSpecification *)rightEyeSpecification leftEyeSpecification:(nullable HKContactsLensSpecification *)leftEyeSpecification brand:(nonnull NSString *)brand dateIssued:(nonnull NSDate *)dateIssued expirationDate:(nullable NSDate *)expirationDate device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)prescriptionWithType:(HKVisionPrescriptionType)type dateIssued:(nonnull NSDate *)dateIssued expirationDate:(nullable NSDate *)expirationDate device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
