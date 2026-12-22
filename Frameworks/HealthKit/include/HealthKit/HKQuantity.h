#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

@class HKUnit;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKQuantity : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)quantityWithUnit:(nonnull HKUnit *)unit doubleValue:(double)value;
- (BOOL)isCompatibleWithUnit:(nonnull HKUnit *)unit;
- (double)doubleValueForUnit:(nonnull HKUnit *)unit;
- (NSComparisonResult)compare:(nonnull HKQuantity *)quantity;
@end

#ifdef __cplusplus
}
#endif
