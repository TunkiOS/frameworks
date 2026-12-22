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
@interface HKGlassesLensSpecification : HKLensSpecification <NSSecureCoding, NSCopying>
@property (readonly, copy, nonatomic, nullable) HKQuantity *vertexDistance;
@property (readonly, copy, nonatomic, nullable) HKVisionPrism *prism;
@property (readonly, copy, nonatomic, nullable) HKQuantity *farPupillaryDistance;
@property (readonly, copy, nonatomic, nullable) HKQuantity *nearPupillaryDistance;
- (nonnull instancetype)initWithSphere:(nonnull HKQuantity *)sphere cylinder:(nullable HKQuantity *)cylinder axis:(nullable HKQuantity *)axis addPower:(nullable HKQuantity *)addPower vertexDistance:(nullable HKQuantity *)vertexDistance prism:(nullable HKVisionPrism *)prism farPupillaryDistance:(nullable HKQuantity *)farPupillaryDistance nearPupillaryDistance:(nullable HKQuantity *)nearPupillaryDistance;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
