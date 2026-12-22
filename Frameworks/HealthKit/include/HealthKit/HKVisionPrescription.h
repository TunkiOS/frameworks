#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKSample.h>

@class HKDevice;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) HKVisionPrescriptionType : NSUInteger;
typedef enum HKVisionPrescriptionType HKVisionPrescriptionType;

enum API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) HKVisionPrescriptionType : NSUInteger {
    HKVisionPrescriptionTypeGlasses = 1,
    HKVisionPrescriptionTypeContacts
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0))
@interface HKVisionPrescription : HKSample <NSSecureCoding, NSCopying>
@property (readonly, assign, nonatomic) HKVisionPrescriptionType prescriptionType;
@property (readonly, copy, nonatomic) NSDate * _Nonnull dateIssued;
@property (readonly, copy, nonatomic, nullable) NSDate *expirationDate;
+ (nonnull instancetype)prescriptionWithType:(HKVisionPrescriptionType)type dateIssued:(nonnull NSDate *)dateIssued expirationDate:(nullable NSDate *)expirationDate device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
