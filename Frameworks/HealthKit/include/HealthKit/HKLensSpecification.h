#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

@class HKQuantity;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0))
@interface HKLensSpecification : NSObject
@property (readonly, copy, nonatomic) HKQuantity * _Nonnull sphere;
@property (readonly, copy, nonatomic, nullable) HKQuantity *cylinder;
@property (readonly, copy, nonatomic, nullable) HKQuantity *axis;
@property (readonly, copy, nonatomic, nullable) HKQuantity *addPower;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
