#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKLensSpecification.h>

@class HKQuantity;
@class HKVisionPrism;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0))
@interface HKContactsLensSpecification : HKLensSpecification <NSSecureCoding, NSCopying>
@property (readonly, copy, nonatomic, nullable) HKQuantity *baseCurve;
@property (readonly, copy, nonatomic, nullable) HKQuantity *diameter;
- (nonnull instancetype)initWithSphere:(nonnull HKQuantity *)sphere cylinder:(nullable HKQuantity *)cylinder axis:(nullable HKQuantity *)axis addPower:(nullable HKQuantity *)addPower baseCurve:(nullable HKQuantity *)baseCurve diameter:(nullable HKQuantity *)diameter;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
